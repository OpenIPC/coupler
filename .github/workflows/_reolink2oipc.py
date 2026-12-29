#!/usr/bin/env python3
"""
Reolink DB_566128M5MP_P (Video Doorbell PoE) -> OpenIPC, from the stock web UI.

The stock firmware's upgrade page takes a Reolink '#Yr2' .pak. Its name must start
with the hardware id. The app checks the header CRC, then pairs section slot i with
mtd-table entry i of the .pak and turns each pair whose names are equal into a record
(destination and space from that mtd entry) of an update blob it writes to the
`download` partition, and reboots. Slots and entries with empty names are skipped.
The whole file has to fit `download` (59 MiB).

At start the Reolink U-Boot applies the blob: it erases each destination partition
whole and writes the record. It rejects the whole blob if any record's size is not
strictly below its space, so each section here stays at least one block short of its
partition.

The stock layout up to `uboot` is the one OpenIPC's U-Boot image for this board has,
so the tree and U-Boot go to their own partitions. Block 0 keeps the board's loader,
which starts U-Boot where the tree's /nvt_memory_cfg/uboot says. A tree with another
address there is refused.

  fdt          0x040000   the tree
  fdt.restore  0x080000   the tree again
  uboot        0x0C0000   U-Boot
  kernel       0x280000   empty to 0x300000 (the environment), then UBI
  rootfs       0x700000   UBI
  app          0x2700000  UBI, one block or more
  para         0x3C00000  UBI, one block

UBI finds its blocks by their headers, so the image is split by erase block. `app`
and `para` hold UBI devices of the stock firmware, and their image sequence numbers
stop an attach across the flash. A section in each makes the Reolink U-Boot erase
them. `sp`, `ext_para` and `download` are not named. OpenIPC's U-Boot reads the
factory MAC from `sp` on its first start, before UBI takes those blocks.

usage: _reolink2oipc.py <out.pak> <u-boot-nt98566-reolink-db-566128m5mp-p.bin> <rootfs.ubi>
"""
import struct, sys, zlib
MAGIC, TYPE, SLOTS = b'#Yr2', 0x3602, 13
SEC, MTD, DATA = 64, 76, 0x728
PEB = 0x20000
# The header's type word carries the board, 0x36 for this one. The partition
# table is the one in Reolink's own package for it: every entry on the
# whole-flash device, mtd12. A package with another board's type, or with
# per-partition devices, is stored in download and then never applied.
# slot: (name, flash offset, partition size)
PARTS = {0: ('loader', 0x0, 0x40000), 1: ('fdt', 0x40000, 0x40000),
         2: ('fdt.restore', 0x80000, 0x40000), 3: ('uboot', 0xc0000, 0x180000),
         4: ('uenv', 0x240000, 0x40000), 5: ('kernel', 0x280000, 0x480000),
         6: ('rootfs', 0x700000, 0x2000000), 7: ('app', 0x2700000, 0x1500000),
         8: ('para', 0x3c00000, 0x800000), 9: ('sp', 0x4400000, 0x80000),
         10: ('ep', 0x4480000, 0x80000), 11: ('ptzmcu', 0xffffffff, 0x20000),
         12: ('NOUSE', 0xffffffff, 0)}
DOWNLOAD = 0x3b00000
UBI = 0x300000
TEXT_BASE = 0x3900000


def fdt_prop(blob, want):
    """The value of one property, by its path, in a flattened device tree."""
    magic, total, off_struct, off_strings = struct.unpack_from('>IIII', blob, 0)
    if magic != 0xd00dfeed or total > len(blob):
        sys.exit('no device tree at 0x%x of the U-Boot image' % PARTS[1][1])
    path, p = [], off_struct
    while True:
        tok, = struct.unpack_from('>I', blob, p)
        p += 4
        if tok == 1:
            end = blob.index(b'\0', p)
            path.append(blob[p:end].decode())
            p = (end + 4) & ~3
        elif tok == 2:
            path.pop()
        elif tok == 3:
            ln, nameoff = struct.unpack_from('>II', blob, p)
            name = blob[off_strings + nameoff:blob.index(b'\0', off_strings + nameoff)].decode()
            if '/'.join(path + [name]) == want:
                return blob[p + 8:p + 8 + ln]
            p = (p + 8 + ln + 3) & ~3
        elif tok == 9:
            return None
        elif tok != 4:
            sys.exit('bad device tree in the U-Boot image')


def sections(image, ubi):
    tree = image[PARTS[1][1]:PARTS[2][1]].rstrip(b'\xff')
    uboot = image[PARTS[3][1]:].rstrip(b'\xff')
    reg = fdt_prop(tree, '/nvt_memory_cfg/uboot/reg')
    if reg is None or struct.unpack('>I', reg[:4])[0] != TEXT_BASE:
        sys.exit("the tree's /nvt_memory_cfg/uboot is not at 0x%x" % TEXT_BASE)
    if uboot[:4] != b'BCL1' or len(uboot) >= PARTS[3][2]:
        sys.exit('no U-Boot at 0x%x of the image, or it is larger than its partition' % PARTS[3][1])
    if ubi[:4] != b'UBI#' or len(ubi) % PEB:
        sys.exit('rootfs.ubi is not a UBI image of whole erase blocks')
    pebs = [ubi[i:i + PEB] for i in range(0, len(ubi), PEB)]
    pad = UBI - PARTS[5][1]
    head = (PARTS[5][2] - pad) // PEB - 1
    # app and para each need a block: the section is what makes U-Boot erase the stock UBI
    room = min(PARTS[6][2] // PEB - 1, len(pebs) - head - 2)
    app = b''.join(pebs[head + room:-1])
    if room < 1 or not app or len(app) >= PARTS[7][2]:
        sys.exit('rootfs.ubi does not fit kernel, rootfs and app with a block in each and one for para')
    return {1: tree, 2: tree, 3: uboot,
            5: b'\xff' * pad + b''.join(pebs[:head]),
            6: b''.join(pebs[head:head + room]), 7: app, 8: pebs[-1]}


def build(data):
    table = bytearray(SLOTS * SEC)
    mtd = bytearray(SLOTS * MTD)
    payload = b''
    for slot in range(SLOTS):
        name, addr, space = PARTS[slot]
        struct.pack_into('<32sI32sII', mtd, slot * MTD, name.encode(), addr,
                         b'/dev/mtd12', addr, space)
        if slot not in data:
            continue
        blob = data[slot]
        assert len(blob) < space
        struct.pack_into('<32s24sII', table, slot * SEC, name.encode(), b'v1.0.0.1',
                         DATA + len(payload), len(blob))
        payload += blob
    crc = zlib.crc32(payload, 0xffffffff)
    crc = zlib.crc32(struct.pack('<I', 2), crc)
    crc = zlib.crc32(bytes(table), crc) ^ 0xffffffff
    head = MAGIC + struct.pack('<II', crc & 0xffffffff, TYPE) + table + mtd
    pak = head.ljust(DATA, b'\0') + payload
    if len(pak) >= DOWNLOAD:
        sys.exit('the package does not fit the download partition')
    return pak


if __name__ == '__main__':
    out, image, ubi = sys.argv[1:4]
    pak = build(sections(open(image, 'rb').read(), open(ubi, 'rb').read()))
    open(out, 'wb').write(pak)
    print(out, len(pak), 'bytes')
