#!/usr/bin/env python3
# OpenIPC full NOR image -> Jabsco (jco_server) web upgrade package.
#
# The stock app (upgrade/update.c in jco_server) takes a .tgz upload on
# /webs/updateCfg, saves it as /tmp/upgrade.tgz and reads it from the end:
#
#   payload | script | script size (6 ASCII digits) | MD5 (32 ASCII hex)
#
# The MD5 covers everything before it. The script (1..20479 bytes) becomes
# /tmp/updateExt.sh, the file is cut back to the payload, and the app runs
# "/tmp/updateExt.sh /tmp/upgrade.tgz" as root.
#
# Here the payload is a tar.gz of the OpenIPC image cut at the stock
# partition boundaries (mtd0.bin .. mtdN.bin), and the script writes each
# piece to its /dev/mtdN with flashcp: U-Boot first, the stock rootfs (which
# the running busybox comes from) last, then reboots. The stock busybox has no
# chroot. The whole chip is replaced: stock U-Boot and env too.
import argparse, gzip, hashlib, io, os, tarfile

SCRIPT = r'''#!/bin/sh
# OpenIPC coupler for Jabsco cameras: writes the OpenIPC image over the whole flash.
PKG="$1"
B=busybox    # applets by name: not every one has a link on the stock rootfs
log() { echo "coupler: $*"; echo "coupler: $*" > /dev/console 2>/dev/null; }
$B grep -q '^mtd@LAST@:' /proc/mtd || { log "unexpected /proc/mtd"; exit 1; }
cd /tmp && $B tar xzf "$PKG" MD5SUMS || { log "bad package"; exit 1; }
# Stop the vendor app (it waits for this script) and freeze its jffs2.
$B killall -STOP jco_server 2>/dev/null
$B mount -o remount,ro /opt 2>/dev/null
# Keep the hardware watchdog fed while writing, in case the stopped app had
# left it running (no-op if the app still holds /dev/watchdog).
$B watchdog -t 5 /dev/watchdog 2>/dev/null
$B sync
# U-Boot first, while the stock rootfs is intact; the stock rootfs (where
# busybox lives) last, after which only flashcp from the page cache and the
# reboot remain.
for i in @ORDER@; do
    f=mtd$i.bin
    $B tar xzf "$PKG" $f || { log "extract $f failed"; exit 1; }
    $B grep " $f\$" MD5SUMS | $B md5sum -c - >/dev/null || { log "$f md5 mismatch"; exit 1; }
    log "writing /dev/mtd$i"
    $B flashcp $f /dev/mtd$i || { log "flashcp mtd$i failed"; exit 1; }
    $B rm -f $f
done
log "done, rebooting into OpenIPC"
$B sync
$B reboot -f
echo b > /proc/sysrq-trigger
'''


def parse_size(tok):
    tok = tok.strip().lower()
    mul = {"k": 1024, "m": 1024 * 1024}.get(tok[-1:], 1)
    return int(tok[:-1] if mul != 1 else tok, 0) * mul


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--uboot", required=True, help="u-boot-<soc>-nor.bin")
    ap.add_argument("--firmware", required=True, help="firmware.bin.<soc> of the -split package")
    ap.add_argument("--parts", required=True,
                    help="stock partition sizes in order, e.g. 256k,32k,1280k,992k,4928k,704k")
    ap.add_argument("--kernel-offset", type=lambda x: int(x, 0), default=0x50000)
    ap.add_argument("--flash-size", type=lambda x: int(x, 0), default=0x800000)
    ap.add_argument("-o", "--output", required=True)
    a = ap.parse_args()

    sizes = [parse_size(s) for s in a.parts.split(",")]
    if sum(sizes) != a.flash_size:
        raise SystemExit("partitions sum 0x%x != flash 0x%x" % (sum(sizes), a.flash_size))
    uboot = open(a.uboot, "rb").read()
    fw = open(a.firmware, "rb").read()
    if len(uboot) > sizes[0] or len(uboot) > 0x40000:
        raise SystemExit("U-Boot 0x%x does not fit" % len(uboot))
    if a.kernel_offset + len(fw) > a.flash_size:
        raise SystemExit("firmware 0x%x does not fit" % len(fw))

    img = bytearray(b"\xff" * a.flash_size)
    img[0:len(uboot)] = uboot                    # env 0x40000..0x50000 stays erased
    img[a.kernel_offset:a.kernel_offset + len(fw)] = fw

    tbuf = io.BytesIO()
    sums = []
    # gzip mtime 0: the same release always gives the same package
    with gzip.GzipFile(fileobj=tbuf, mode="wb", compresslevel=9, mtime=0) as gz, \
            tarfile.open(fileobj=gz, mode="w") as t:
        base = 0
        blobs = []
        for i, size in enumerate(sizes):
            blob = bytes(img[base:base + size]); base += size
            name = "mtd%d.bin" % i
            sums.append("%s  %s\n" % (hashlib.md5(blob).hexdigest(), name))
            blobs.append((name, blob))
        for name, blob in [("MD5SUMS", "".join(sums).encode())] + blobs:
            ti = tarfile.TarInfo(name); ti.size = len(blob); ti.mode = 0o644
            t.addfile(ti, io.BytesIO(blob))
    payload = tbuf.getvalue()

    n = len(sizes)
    root = 3                                     # stock rootfs: mtdblock3
    order = " ".join(str(i) for i in [i for i in range(n) if i != root] + [root])
    script = SCRIPT.replace("@ORDER@", order).replace("@LAST@", str(n - 1)).encode()
    if not 0 < len(script) < 0x5000:
        raise SystemExit("script too large")
    body = payload + script + b"%06d" % len(script)
    out = body + hashlib.md5(body).hexdigest().encode()
    open(a.output, "wb").write(out)
    print("%s: %d bytes, image sha256 %s" % (a.output, len(out), hashlib.sha256(img).hexdigest()))
    open(a.output + ".image", "wb").write(img) if os.environ.get("KEEP_IMAGE") else None


if __name__ == "__main__":
    main()
