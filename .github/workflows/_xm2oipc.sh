#!/bin/bash

#####
## Creates XiongMai-compatible firmware file
## Dependencies : u-boot-tools, dd, tr, zip
#####

case $SOC in
  xm53*)
    ENV=ENV_xm530
    ;;
  *"xm232"*)
    ENV=ENV_xm530
    ;;
  *"xm510"*)
    ENV=ENV_xm510
    ;;
  hi3516cv100 | hi3518cv100 | hi3518ev100 )
    if [ "$DEVID" = "00001532" ] || [ "$DEVID" = "00001905" ] || [ "$DEVID" = "00001906" ]; then
        ENV_A="0x40000"
        ENV_E="0x80000"
        KERNEL_A="0x80000"
        KERNEL_E="0x280000"
        ROOTFS_A="0x280000"
        ROOTFS_E="0x780000"
        ENVSIZE="0x40000"
        ENV=ENV_hi3516cv100_2
    else
        ENV=ENV_hi3516cv100
    fi
    ;;
  *"hi3516dv100"*)
    ENV_A="0x40000"
    ENV_E="0x80000"
    KERNEL_A="0x80000"
    KERNEL_E="0x280000"
    ROOTFS_A="0x280000"
    ROOTFS_E="0x780000"
    ENVSIZE="0x40000"
    ENV=ENV_hi3516dv100
    ;;
  *"hi3516ev100"*)
    ENV_A="0x20000"
    ENV_E="0x30000"
    ENV=ENV_hi3516cv300
    ;;
  *"hi3516ev"*)
    ENV=ENV_hi3516ev200
    ;;
  *"hi3518ev300"*)
    ENV=ENV_hi3516ev200
    ;;
  hi3516cv200 | hi3518ev200 )
    ENV_A="0x40000"
    ENV_E="0x50000"
    ENV=ENV_hi3518ev200
    ;;
  *"hi3516cv300"*)
    ENV_A="0x20000"
    ENV_E="0x30000"
    ENV=ENV_hi3516cv300
    ;;
  *"hi3536cv100"*)
    ENV_A="0x40000"
    ENV_E="0x50000"
    ENV=ENV_hi3536dv100
    ;;
  *"hi3536dv100"*)
    ENV_A="0x40000"
    ENV_E="0x50000"
    ENV=ENV_hi3536dv100
    ;;
  *"hi3520dv200"*)
    # XM DVR boot area: mini-boot + LZMA U-Boot to 0x20000, then the
    # validated env the vendor U-Boot 2010.06-svn1041 reads (ENV_SIZE
    # 0xfffc, i.e. mkenvimage -s 0x10000). Hence ENV_A=0x20000 and the
    # kernel on the stock romfs slot at 0x30000, unlike the 0x50000
    # OpenIPC U-Boot layout this SoC's -split package was cut for.
    if [ "$DEVID" = "00000117" ]; then
        # MBD6304T (U-Boot 2010.06-svn342): the older 512K boot area,
        # 256K U-Boot + 256K env as on the other 512K-boot XM boards,
        # with the stock romfs (kernel) slot at 0x80000.
        ENV_A="0x40000"
        ENV_E="0x80000"
        KERNEL_A="0x80000"
        ENVSIZE="0x40000"
    else
        ENV_A="0x20000"
        ENV_E="0x30000"
        KERNEL_A="0x30000"
        ENVSIZE="0x10000"
    fi
    ENV=ENV_hi3520dv200
    ;;
  *"hi3520dv300"*)
    # XM DVR boot area: mini-boot + LZMA U-Boot 2010.06 (Hi3521A) to
    # 0x40000, its env at 0x40000 (0x10000 bytes, read and saved whole by
    # the vendor sf env code), and the kernel on the stock romfs slot at
    # 0x50000, which is the default KERNEL_A.
    ENV_A="0x40000"
    ENV_E="0x50000"
    ENVSIZE="0x10000"
    ENV=ENV_hi3520dv300
    ;;
  xm8536d | xm8536e)
    ENV_A="0x30000"
    ENV_E="0x40000"
    ENVSIZE="0x10000"
    KERNEL_A="0x40000"
    KERNEL_E="0x240000"
    ENV=ENV_xm8536
    ;;
  ax620e)
    ENV_A="0x50000"
    ENV_E="0x60000"
    ENVSIZE="0x10000"
    KERNEL_A="0x60000"
    KERNEL_E="0x260000"
    ROOTFS_A="0x260000"
    ROOTFS_E="0x760000"
    ENV=ENV_ax620e
    ;;
  ssr621q)
    ENV_A="0x40000"
    ENV_E="0x50000"
    ENVSIZE="0x10000"
    ENV=ENV_ssr621q
    ;;
  *"gk7205v"* | *"gk7201v"* | *"gk7206"*)
    ENV=ENV_gk7205v200
    ;;
  *"gk7202v"*)
    ENV=ENV_gk7205v200
    ;;
  *"gk7605v"*)
    ENV=ENV_gk7205v200
    ;;
  *"gk7205v500"*)
    ENV=ENV_gk7205v200
    ;;
  *"gm8136"*)
    ENV=ENV_gm8136
    ;;
  *"nt98332"*)
    ENV_A="0x50000"
    ENV_E="0x60000"
    KERNEL_A="0x60000"
    KERNEL_E="0x360000"
    ENVSIZE="0x10000"
    ENV=ENV_nt98332
    ;;
  *"nt9832"*)
    # XM NA51068 DVR/NVR, 16 MiB NOR: loader 0x0, the board's device tree
    # 0x10000 (copy 0x30000), U-Boot 2016.07 0x50000, its env 0xA0000
    # (0x10000 bytes), the kernel on the stock romfs slot at 0xB0000. The
    # uImage is over 2 MiB, so its slot is 3 MiB.
    ENV_A="0xa0000"
    ENV_E="0xb0000"
    KERNEL_A="0xb0000"
    KERNEL_E="0x3b0000"
    ENVSIZE="0x10000"
    ENV=ENV_nt9832x
    ;;
  *"nt9856"*)
    ENV=ENV_nt98562
    ;;
  *)
    echo "Error: no ENV matched!"
    exit 1
    ;;
esac

TAG=$(date +"%Y-%m-%d %H:%M:%S")

ENV_A="${ENV_A:=0x30000}"
ENV_E="${ENV_E:=0x40000}"
ENVSIZE="${ENVSIZE:-0x10000}"

KERNEL_A="${KERNEL_A:-0x50000}"
KERNEL_E="${KERNEL_E:-0x250000}"

ROOTFS_A="${ROOTFS_A:-0x250000}"
ROOTFS_E="${ROOTFS_E:-0x750000}"

HARDWARE="${HARDWARE:-HI3516EV200_85H30AI_S38}"
DEVID="${DEVID:-000559B0}"
COMPAT="${COMPAT:-2}"

OSMEM="${OSMEM:-32M}"
TOTALMEM="${TOTALMEM:-64M}"
SOC="${SOC:-hi3516ev200}"
[[ ${SENSOR} ]] && SENSOR="sensor=${SENSOR}"
# The /etc/wireless profile that brings up a Wi-Fi-only board's radio
# (S40network loads it when wlandev is set). The network to join, wlanssid
# and wlanpass, is the owner's to set, so it is never written here.
[[ ${WLANDEV} ]] && WLANDEV="wlandev=${WLANDEV}"

FLASH_SIZE="${FLASH_SIZE:-0x800000}"

WORKDIR="workdir"
OUTPUTDIR="${OUTPUTDIR:-..}"

###

IFS=" "

mkdir -p ${WORKDIR}
mkdir -p ${OUTPUTDIR}

PACKAGE=${PACKAGE:-openipc.${SOC}-nor-${RELEASE:-lite}}
if [ -f ${PACKAGE}.tgz ]; then
  tar -xvz -f ${PACKAGE}.tgz -C ${WORKDIR}/ --exclude "*.md5sum" || exit 1

  # Check if give files exceed partition boundaries
  [[ $(stat --printf="%s" ${WORKDIR}/rootfs*) -gt $(($ROOTFS_E - $ROOTFS_A)) ]] || [[ $(stat --printf="%s" ${WORKDIR}/uImage*) -gt $(($KERNEL_E - $KERNEL_A)) ]] && echo "Filesize exceeds boundaries" && exit 1
elif [ -f ${PACKAGE}-split.tgz ]; then
  # The split NOR layout (OpenIPC/firmware#2668): firmware.bin is the uImage,
  # padded to 64 KiB, then the squashfs, written whole at the kernel's address.
  # The kernel finds the squashfs after itself and takes rootfs_data from the
  # rest of the chip, whatever mtdparts and root= the env below passes, so a
  # board ships this once its rootfs outgrows the fixed slot. It is burned as
  # the same two images as the fixed slots, cut at the squashfs, which lands
  # firmware.bin on the flash byte for byte; only the boundaries move.
  tar -xvz -f ${PACKAGE}-split.tgz -C ${WORKDIR}/ --exclude "*.md5sum" || exit 1
  FIRMWARE=$(ls ${WORKDIR}/firmware.bin*)
  FIRMWARE_SIZE=$(stat --printf="%s" ${FIRMWARE})
  # The uImage header's data size (bytes 12..15, big-endian), plus the 64-byte
  # header, in whole 64 KiB blocks: where the squashfs starts.
  [ "$(od -An -tx1 -N4 ${FIRMWARE} | tr -d ' \n')" = "27051956" ] || { echo "${FIRMWARE} does not start with a uImage"; exit 1; }
  KERNEL_BLOCKS=$(( (64 + 0x$(od -An -tx1 -j12 -N4 ${FIRMWARE} | tr -d ' \n') + 0xFFFF) / 0x10000 ))
  # The bootcmd reads 2 MiB from the kernel's address; the firmware build
  # checks the uImage against that, and so does this.
  [ $((KERNEL_BLOCKS * 0x10000)) -le $(($KERNEL_E - $KERNEL_A)) ] || { echo "Filesize exceeds boundaries"; exit 1; }
  ROOTFS_A=$(printf "0x%x" $(($KERNEL_A + KERNEL_BLOCKS * 0x10000)))
  KERNEL_READ=$(($KERNEL_E - $KERNEL_A))
  KERNEL_E=${ROOTFS_A}
  ROOTFS_E=$(printf "0x%x" $(( ($KERNEL_A + FIRMWARE_SIZE + 0xFFFF) / 0x10000 * 0x10000 )))
  # The firmware build leaves at least 256 KiB of rootfs_data; so does this.
  [ $(($ROOTFS_E + 0x40000)) -le $(($FLASH_SIZE)) ] || { echo "Filesize exceeds boundaries"; exit 1; }
  head -c $((KERNEL_BLOCKS * 0x10000)) ${FIRMWARE} > ${WORKDIR}/uImage
  tail -c +$((KERNEL_BLOCKS * 0x10000 + 1)) ${FIRMWARE} > ${WORKDIR}/rootfs.squashfs
  rm -f ${FIRMWARE}
else
  echo "Neither ${PACKAGE}.tgz nor ${PACKAGE}-split.tgz is here"
  exit 1
fi

ROOTFS_DATA="${ROOTFS_DATA:-$(($FLASH_SIZE - $ROOTFS_E ))}"

# Generate Readme
README=$(cat <<-EOF

DevID:\t\t${DEVID}
Hardware:\t${HARDWARE}
Flash:\t\t${FLASH_SIZE}
Built:\t\t${TAG}

EOF
)
echo -e ${README} > ${WORKDIR}/Readme.txt

# The blank rootfs_data image, burned last. Not on XM232: its stock keeps the
# "mtd" partition (0x7b0000 up) on 4 KiB erase blocks, and its /usr/bin/upgrader
# takes the sector size of the partition it compared last for the whole write
# pass. An image that reaches "mtd" makes it read 64 KiB blocks into a 4 KiB
# buffer, and it hangs at 50% with nothing written until the camera restarts
# (OpenIPC/firmware#3491). OpenIPC's /init formats the vendor's leftovers.
DATA_IMG="mtd-x.jffs2.img"
[ "${SOC}" = "xm232" ] && DATA_IMG=""
BURN_DATA=${DATA_IMG:+", {
      \"Command\":  \"Burn\",
      \"FileName\": \"${DATA_IMG}\"
  }"}

# Generate InstallDesc
JSON=$(cat <<-EOF
{
  "UpgradeCommand": [{
      "Command":  "Burn",
      "FileName": "uImage.img"
  }, {
      "Command":  "Burn",
      "FileName": "rootfs.img"
  }, {
      "Command":  "Burn",
      "FileName": "u-boot.env.img"
  }${BURN_DATA}],
  "SupportFlashType": [
    {
      "FlashID": "SkipCheck"
    }
  ],
  "Hardware": "${HARDWARE}",
  "HardWareVersion": 1,
  "DevID": "${DEVID}XXXXX000000000000",
  "CompatibleVersion" : ${COMPAT},
  "Vendor": "SkipCheck",
  "Mx8QCheck": "SkipCheck",
  "Mx8Q": "0"
}
EOF
)
echo ${JSON} > ${WORKDIR}/InstallDesc

# Generate U-Boot ENV
ENV_hi3516cv100=$(cat <<-EOF
bootcmd=run setbootargs; run boot
setbootargs=setenv setargs setenv bootargs \${bootargs}; run setargs
boot=sf probe 0; sf read 0x82000000 ${KERNEL_A} 0x200000; bootm 0x82000000
bootdelay=1
baudrate=115200
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
ua=mw.b 0x82000000 ff 1000000;tftp 0x82000000 upall_verify.img;sf probe 0;flwrite
tk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage; bootm 0x82000000
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.\${soc}; sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x82000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.\${soc}; sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x82000000 ${ROOTFS_A} \${filesize}
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.255.0
gatewayip=192.168.1.1
ethaddr=00:00:23:34:45:66
bootargs=mem=\${osmem} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:256k(boot),64k(wtf),2048k(kernel),5120k(rootfs),-(rootfs_data)
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_hi3516cv100_2=$(cat <<-EOF
bootcmd=run setbootargs; run boot
setbootargs=setenv setargs setenv bootargs \${bootargs}; run setargs
boot=sf probe 0; sf read 0x82000000 ${KERNEL_A} 0x200000; bootm 0x82000000
bootdelay=1
baudrate=115200
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
ua=mw.b 0x82000000 ff 1000000;tftp 0x82000000 upall_verify.img;sf probe 0;flwrite
tk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage; bootm 0x82000000
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.${SOC} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x82000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.${SOC} && sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x82000000 ${ROOTFS_A} \${filesize}
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.255.0
gatewayip=192.168.1.1
ethaddr=00:00:23:34:45:66
bootargs=mem=\${osmem} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock2 rootfstype=squashfs init=/init mtdparts=hi_sfc:512k(boot),2048k(kernel),5120k(rootfs),-(rootfs_data)
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_hi3518ev200=$(cat <<-EOF
bootcmd=sf probe 0; sf lock 0; setenv bootcmd 'setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x82000000 ${KERNEL_A} 0x200000; bootm 0x82000000';sa;re
bootdelay=1
baudrate=115200
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
ua=mw.b 0x82000000 ff 1000000;tftp 0x82000000 upall_verify.img;sf probe 0;flwrite
tk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage; bootm 0x82000000
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x82000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x82000000 ${ROOTFS_A} \${filesize}
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.255.0
gatewayip=192.168.1.1
ethaddr=00:00:23:34:45:66
bootargs=mem=\${osmem} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:256k(boot),64k(wtf),2048k(kernel),5120k(rootfs),-(rootfs_data)
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_hi3516cv300=$(cat <<-EOF
bootcmd=sf probe 0; sf lock 0; setenv bootcmd 'setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x82000000 ${KERNEL_A} 0x200000; bootm 0x82000000';sa;re
bootdelay=1
baudrate=115200
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
ua=mw.b 0x82000000 ff 1000000;tftp 0x82000000 upall_verify.img;sf probe 0;flwrite
tk=tftp 0x82000000 uImage;setenv setargs setenv bootargs ${bootargs};run setargs;bootm 0x82000000
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x82000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x82000000 ${ROOTFS_A} \${filesize}
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
bootargs=mem=\${osmem} totalmem=\${totalmem} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:256k(boot),64k(wtf),2048k(kernel),5120k(rootfs),-(rootfs_data)
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_hi3516dv100=$(cat <<-EOF
bootdelay=0
baudrate=115200
mdio_intf=rmii
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
tk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.img; bootm 0x82000000
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
de=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.env.bin.img;sf probe 0;flwrite
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.${SOC} && sf probe 0;sf erase 0x80000 0x200000; sf write 0x82000000 0x80000 \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.${SOC} && sf probe 0;sf erase 0x280000 0x500000; sf write 0x82000000 0x280000 \${filesize}
bootargs=mem=\${osmem} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:256k(boot),256k(env),2048k(kernel),5120k(rootfs),-(rootfs_data)
bootcmd=sf probe 0; sf lock 0; setenv bootcmd 'setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x82000000 0x80000 0x200000; bootm 0x82000000';sa;re
muxctl0=0x200f0080
muxval0=0
gpio0=0x94
gpioval0=0x0
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_hi3516ev200=$(cat <<-EOF
bootdelay=0
baudrate=115200
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
bootfile="uImage"
da=mw.b 0x42000000 ff 1000000;tftp 0x42000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x42000000 ff 1000000;tftp 0x42000000 u-boot.env.img;sf probe 0;flwrite
dl=mw.b 0x42000000 ff 1000000;tftp 0x42000000 logo-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x42000000 ff 1000000;tftp 0x42000000 romfs-x.cramfs.img;sf probe 0;flwrite
du=mw.b 0x42000000 ff 1000000;tftp 0x42000000 user-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x42000000 ff 1000000;tftp 0x42000000 custom-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x42000000 ff 1000000;tftp 0x42000000 web-x.cramfs.img;sf probe 0;flwrite
dd=mw.b 0x42000000 ff 1000000;tftp 0x42000000 mtd-x.jffs2.img;sf probe 0;flwrite
up=mw.b 0x42000000 ff 1000000;tftp 0x42000000 update.img;sf probe 0;flwrite
ua=mw.b 0x42000000 ff 1000000;tftp 0x42000000 upall_verify.img;sf probe 0;flwrite
tk=tftp 0x42000000 uImage;setenv setargs setenv bootargs \${bootargs};run setargs;bootm 0x42000000
uk=mw.b 0x42000000 ff 1000000;tftp 0x42000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x42000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x42000000 ff 1000000;tftp 0x42000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x42000000 ${ROOTFS_A} \${filesize}
bootargs=mem=\${osmem} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:256k(boot),64k(wtf),2048k(kernel),5120k(rootfs),-(rootfs_data)
bootcmd=sf probe 0; sf lock 0; setenv bootcmd 'setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x42000000 ${KERNEL_A} 0x200000; bootm 0x42000000';sa;re
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_hi3536dv100=$(cat <<-EOF
bootdelay=0
baudrate=115200
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
tk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 zImage.img; bootm 0x82000000
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
de=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.env.bin.img;sf probe 0;flwrite
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.${SOC} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x82000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.${SOC} && sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x82000000 ${ROOTFS_A} \${filesize}
commonargs=console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:$(( ENV_A / 1024 ))k(u-boot),$(( ENVSIZE / 1024 ))k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data)
setbootargs=setenv bootargs mem=\${osmem} \${commonargs}
bootcmd=run setbootargs; sf probe 0; sf read 0x82000000 ${KERNEL_A} 0x200000; bootm 0x82000000
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_gk7205v200=$(cat <<-EOF
bootdelay=0
baudrate=115200
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
bootfile="uImage"
da=mw.b 0x42000000 ff 1000000;tftp 0x42000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x42000000 ff 1000000;tftp 0x42000000 u-boot.env.img;sf probe 0;flwrite
dl=mw.b 0x42000000 ff 1000000;tftp 0x42000000 logo-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x42000000 ff 1000000;tftp 0x42000000 romfs-x.cramfs.img;sf probe 0;flwrite
du=mw.b 0x42000000 ff 1000000;tftp 0x42000000 user-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x42000000 ff 1000000;tftp 0x42000000 custom-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x42000000 ff 1000000;tftp 0x42000000 web-x.cramfs.img;sf probe 0;flwrite
dd=mw.b 0x42000000 ff 1000000;tftp 0x42000000 mtd-x.jffs2.img;sf probe 0;flwrite
up=mw.b 0x42000000 ff 1000000;tftp 0x42000000 update.img;sf probe 0;flwrite
ua=mw.b 0x42000000 ff 1000000;tftp 0x42000000 upall_verify.img;sf probe 0;flwrite
tk=tftp 0x42000000 uImage;setenv setargs setenv bootargs \${bootargs};run setargs;bootm 0x42000000
uk=mw.b 0x42000000 ff 1000000;tftp 0x42000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x42000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x42000000 ff 1000000;tftp 0x42000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x42000000 ${ROOTFS_A} \${filesize}
bootargs=mem=\${osmem} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=sfc:256k(boot),64k(wtf),2048k(kernel),5120k(rootfs),-(rootfs_data)
bootcmd=sf probe 0; sf lock 0; setenv bootcmd 'setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x42000000 ${KERNEL_A} 0x200000; bootm 0x42000000';sa;re
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_gm8136=$(cat <<-EOF
baudrate=115200
bootargs=mem=\${totalmem} gmmem=\${osmem} console=ttyS0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=nor-flash:192k(boot),64k(env),64k(pad),2048k(kernel),5120k(rootfs),-(rootfs_data)
bootcmd=sf probe 0; sf lock 0; setenv bootcmd 'setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x2000000 ${KERNEL_A} 0x200000; bootm 0x2000000';sa;re
bootdelay=1
cmd1=mem=\${totalmem} gmmem=\${osmem} console=ttyS0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=nor-flash:192k(boot),64k(env),64k(pad),2048k(kernel),5120k(rootfs),-(rootfs_data)
cmd2=mem=\${totalmem} gmmem=\${osmem} console=ttyS0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=nor-flash:192k(boot),64k(env),64k(pad),2048k(kernel),5120k(rootfs),-(rootfs_data)
da=tftp 0x2000000 u-boot.bin.img;flwrite
dc=tftp 0x2000000 custom-x.cramfs.img;flwrite
dd=mw.b 0x2000000 ff 1000000;tftp 0x2000000 mtd-x.jffs2.img;flwrite
dr=tftp 0x2000000 romfs-x.cramfs.img;flwrite
du=tftp 0x2000000 user-x.cramfs.img;flwrite
dw=tftp 0x2000000 web-x.cramfs.img;flwrite
ethact=eth0
ethaddr=00:00:23:34:45:66
gatewayip=192.168.1.1
ipaddr=192.168.1.10
netmask=255.255.0.0
serverip=192.168.1.254
stderr=serial
stdin=serial
stdout=serial
tk=tftp 0x2000000 uImage; run setargs;bootm 0x2000000
ua=mw.b 0x2000000 ff 1000000;tftp 0x2000000 upall_verify.img;flwrite
up=tftp 0x2000000 update.img;flwrite
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
EOF
)

ENV_nt98562=$(cat <<-EOF
arch=arm
baudrate=115200
board=nvt-na51055
board_name=nvt-na51055
bootdelay=0
cpu=armv7
ethaddr=00:00:23:34:45:66
eth1addr=00:00:23:34:45:77
ethprime=eth0
fdt_high=0x04000000
gatewayip=192.168.1.1
hostname=oaalnx
ipaddr=192.168.1.10
netmask=255.255.255.0
serverip=192.168.1.254
ld=mw.b 0x01000000 ff 100000;tftpboot 0x01000000 loader.bin.img;flwrite
df=mw.b 0x01000000 ff 100000;tftpboot 0x01000000 fdt.bin.img;flwrite
da=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 u-boot.env.img;sf probe 0;flwrite
dl=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 logo-x.squashfs.img;sf probe 0;flwrite
dr=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 romfs-x.squashfs.img;sf probe 0;flwrite
du=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 user-x.squashfs.img;sf probe 0;flwrite
dc=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 custom-x.squashfs.img;sf probe 0;flwrite
dw=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 web-x.squashfs.img;sf probe 0;flwrite
dd=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 mtd-x.jffs2.img;sf probe 0;flwrite
up=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 update.img;sf probe 0;flwrite
ua=mw.b 0x01000000 ff 0x800000;tftpboot 0x01000000 upall_verify.img;sf probe 0;flwrite
tk=tftpboot 0x01000000 uImage;setenv setargs setenv bootargs ${bootargs};run setargs;nvt_boot 0x01000000
loadlogo=sf probe 0;sf read 0x02000000  ;logoload 0x02000000;decjpg 0;bootlogo
loadromfs=sf probe 0;sf read 0x02000000 0x40000 0x2E0000;squashfsload;nvt_boot
uknor8m=mw.b 0x01000000 ff 1000000;tftp 0x01000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x01000000 ${KERNEL_A} \${filesize}
urnor8m=mw.b 0x01000000 ff 1000000;tftp 0x01000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x01000000 ${ROOTFS_A} \${filesize}
bootcmd=sf probe 0; sf lock 0; setenv bootcmd 'setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x03100000 ${KERNEL_A} 0x200000; sf read 0x03500000 ${KERNEL_A} 0x200000; nvt_boot';sa;re
bootargs=earlyprintk console=ttyS0,115200 mem=\${osmem} panic=20 nprofile_irq_duration=on root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=spi_nor.0:64k(loader),256k(boot),2048k(kernel),5120k(rootfs),-(rootfs_data)
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stderr=ns16550_serial
stdin=ns16550_serial
stdout=ns16550_serial
vendor=novatek

EOF
)

ENV_xm530=$(cat <<-EOF
bootcmd=sf probe 0; sf read 0x80007fc0 0x50000 0x200000; bootm 0x80007fc0
bootdelay=1
baudrate=115200
cramfsaddr=0x60040000
da=mw.b 0x81000000 ff 800000;tftp 0x81000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x81000000 ff 800000;tftp 0x81000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x81000000 ff 800000;tftp 0x81000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x81000000 ff 800000;tftp 0x81000000 web-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x81000000 ff 800000;tftp 0x81000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x81000000 ff 800000;tftp 0x81000000 update.img;sf probe 0;flwrite
ua=mw.b 0x81000000 ff 800000;tftp 0x81000000 upall_verify.img;sf probe 0;flwrite
tk=mw.b 0x81000000 ff 800000;tftp 0x81000000 uImage; bootm 0x81000000
dd=mw.b 0x81000000 ff 800000;tftp 0x81000000 mtd-x.jffs2.img;sf probe 0;flwrite
uk=mw.b 0x81000000 ff 1000000;tftp 0x81000000 uImage.${SOC};sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x81000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x81000000 ff 1000000;tftp 0x81000000 rootfs.squashfs.${SOC};sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x81000000 ${ROOTFS_A} \${filesize}
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
ethact=dwmac.10010000
ethaddr=00:00:23:34:45:66
bootargs=mem=${OSMEM} console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=xm_sfc:256k(boot),64k(env),2048k(kernel),5120k(rootfs),-(rootfs_data)
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_xm510=$(cat <<-EOF
bootcmd=sf probe 0; sf read 0x80007fc0 0x50000 0x200000; bootm 0x80007fc0
bootdelay=1
baudrate=115200
cramfsaddr=0x60040000
da=mw.b 0x81000000 ff 800000;tftp 0x81000000 u-boot.bin.img;sf probe 0;flwrite
du=mw.b 0x81000000 ff 800000;tftp 0x81000000 user-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x81000000 ff 800000;tftp 0x81000000 romfs-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x81000000 ff 800000;tftp 0x81000000 web-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x81000000 ff 800000;tftp 0x81000000 custom-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x81000000 ff 800000;tftp 0x81000000 update.img;sf probe 0;flwrite
ua=mw.b 0x81000000 ff 800000;tftp 0x81000000 upall_verify.img;sf probe 0;flwrite
tk=mw.b 0x81000000 ff 800000;tftp 0x81000000 uImage; bootm 0x81000000
dd=mw.b 0x81000000 ff 800000;tftp 0x81000000 mtd-x.jffs2.img;sf probe 0;flwrite
uk=mw.b 0x81000000 ff 800000;tftp 0x81000000 uImage.${SOC};sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x81000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x81000000 ff 800000;tftp 0x81000000 rootfs.squashfs.${SOC};sf probe 0;sf erase ${ROOTFS_A} 0x500000; sf write 0x81000000 ${ROOTFS_A} \${filesize}
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
ethaddr=00:00:23:34:45:66
bootargs=mem=18M console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=xm_sfc:256k(boot),64k(env),2048k(kernel),5120k(rootfs),-(rootfs_data)
osmem=18M
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

ENV_hi3520dv200=$(cat <<-EOF
bootdelay=1
baudrate=115200
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.env.bin.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
tk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 zImage.img; bootm 0x82000000
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x82000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} $(printf 0x%x $(( ROOTFS_E - ROOTFS_A ))); sf write 0x82000000 ${ROOTFS_A} \${filesize}
commonargs=console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:$(( ENV_A / 1024 ))k(u-boot),$(( ENVSIZE / 1024 ))k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data)
setargs=setenv bootargs mem=\${osmem} \${commonargs}
bootcmd=run setargs; sf probe 0; sf read 0x82000000 ${KERNEL_A} 0x200000; bootm 0x82000000
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)
# The vendor U-Boot 2010.06-svn1041 of this SoC has no 'sa'/'re' command
# aliases, so the self-rewrite bootcmd other XM SoCs use would stall the
# autoboot; the burned env image already carries a valid CRC for its
# ENV_SIZE 0xfffc format, so a direct bootcmd boots without any saveenv.
# bootargs is built on every boot by 'run setargs': this U-Boot hands a stored
# bootargs to the kernel as is, so mem=\${osmem} in it reached the kernel
# unexpanded, while its parser does expand \${osmem} in a command it runs.

ENV_hi3520dv300=$(cat <<-EOF
bootdelay=1
baudrate=115200
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.0.0
gatewayip=192.168.1.1
bootfile="uImage"
da=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x82000000 ff 1000000;tftp 0x82000000 u-boot.env.bin.img;sf probe 0;flwrite
dl=mw.b 0x82000000 ff 1000000;tftp 0x82000000 logo-x.cramfs.img;sf probe 0;flwrite
dr=mw.b 0x82000000 ff 1000000;tftp 0x82000000 romfs-x.cramfs.img;sf probe 0;flwrite
du=mw.b 0x82000000 ff 1000000;tftp 0x82000000 user-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x82000000 ff 1000000;tftp 0x82000000 custom-x.cramfs.img;sf probe 0;flwrite
dw=mw.b 0x82000000 ff 1000000;tftp 0x82000000 web-x.cramfs.img;sf probe 0;flwrite
up=mw.b 0x82000000 ff 1000000;tftp 0x82000000 update.img;sf probe 0;flwrite
tk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 zImage.img; bootm 0x82000000
dd=mw.b 0x82000000 ff 1000000;tftp 0x82000000 mtd-x.jffs2.img;sf probe 0;flwrite
uk=mw.b 0x82000000 ff 1000000;tftp 0x82000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x200000; sf write 0x82000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x82000000 ff 1000000;tftp 0x82000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} $(printf 0x%x $(( ROOTFS_E - ROOTFS_A ))); sf write 0x82000000 ${ROOTFS_A} \${filesize}
commonargs=console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=hi_sfc:256k(boot),64k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data)
setargs=setenv bootargs mem=\${osmem} \${commonargs}
bootcmd=run setargs; sf probe 0; sf read 0x82000000 ${KERNEL_A} 0x200000; bootm 0x82000000
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)
# As on hi3520dv200, a direct bootcmd: the burned env image carries a valid
# CRC for the vendor U-Boot's 0x10000 env, so it boots without a saveenv.
# bootargs is built on every boot by 'run setargs' from osmem, which OpenIPC
# changes with fw_setenv, as on hi3520dv200.

ENV_nt98332=$(cat <<-EOF
arch=arm
baudrate=115200
board=nvt-na51103-a64
board_name=nvt-na51103-a64
bootdelay=1
cpu=armv8
ethaddr=00:00:23:34:45:66
eth1addr=00:00:23:34:45:77
gatewayip=192.168.1.1
hostname=oaalnx
ipaddr=192.168.1.10
netmask=255.255.255.0
serverip=192.168.1.254
xmuart=0
ld=mw.b 0x02000000 ff 100000;tftpboot 0x02000000 loader.bin.img;flwrite
da=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 u-boot.env.img;sf probe 0;flwrite
dl=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 logo-x.squashfs.img;sf probe 0;flwrite
dr=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 romfs-x.squashfs.img;sf probe 0;flwrite
du=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 user-x.squashfs.img;sf probe 0;flwrite
dc=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 custom-x.squashfs.img;sf probe 0;flwrite
dd=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 mtd-x.jffs2.img;sf probe 0;flwrite
up=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 update.img;sf probe 0;flwrite
ua=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 upall_verify.img;sf probe 0;flwrite
uk=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} $(printf 0x%x $(( KERNEL_E - KERNEL_A ))); sf write 0x02000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} $(printf 0x%x $(( ROOTFS_E - ROOTFS_A ))); sf write 0x02000000 ${ROOTFS_A} \${filesize}
commonargs=earlycon console=ttyS0,115200 panic=20 root=/dev/mtdblock4 rootfstype=squashfs init=/init mtdparts=spi_nor.0:128k(loader),192k(boot),64k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data) nprofile_irq_duration=on
setargs=setenv bootargs mem=\${osmem} \${commonargs}
bootcmd=run setargs; sf probe 0; sf read 0x1c700000 ${KERNEL_A} $(printf 0x%x ${KERNEL_READ:-$(( KERNEL_E - KERNEL_A ))}); nvt_boot
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
vendor=novatek

EOF
)

ENV_nt9832x=$(cat <<-EOF
arch=arm
baudrate=115200
board=nvt-na51068
board_name=nvt-na51068
bootdelay=1
cpu=armv7
ethaddr=00:00:23:34:45:66
eth1addr=00:00:23:34:45:77
ethprime=eth0
fdt_high=0xffffffff
gatewayip=192.168.1.1
hostname=oaalnx
ipaddr=192.168.1.10
netmask=255.255.255.0
serverip=192.168.1.254
ld=eth_init;mw.b 0x02000000 ff 100000;tftpboot 0x02000000 loader.bin.img;flwrite
df=eth_init;mw.b 0x02000000 ff 100000;tftpboot 0x02000000 fdt.bin.img;flwrite
da=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 u-boot.bin.img;sf probe 0;flwrite
de=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 u-boot.env.img;sf probe 0;flwrite
dl=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 logo-x.cramfs.img;sf probe 0;flwrite
dr=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 romfs-x.cramfs.img;sf probe 0;flwrite
du=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 user-x.cramfs.img;sf probe 0;flwrite
dc=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 custom-x.cramfs.img;sf probe 0;flwrite
dw=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 web-x.cramfs.img;sf probe 0;flwrite
dd=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 mtd-x.jffs2.img;sf probe 0;flwrite
up=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 update.img;sf probe 0;flwrite
ua=eth_init;mw.b 0x02000000 ff 0x1000000;tftpboot 0x02000000 upall_verify.img;sf probe 0;flwrite
uk=eth_init;mw.b 0x03000000 ff 0x1000000;tftpboot 0x03000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} 0x300000; sf write 0x03000000 ${KERNEL_A} \${filesize}
ur=eth_init;mw.b 0x03000000 ff 0x1000000;tftpboot 0x03000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} 0x900000; sf write 0x03000000 ${ROOTFS_A} \${filesize}
commonargs=earlyprintk console=ttyS0,115200 panic=20 nprofile_irq_duration=on root=/dev/mtdblock5 rootfstype=squashfs init=/init mtdparts=spi_nor.0:64k(loader),256k(fdt),320k(boot),64k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data)
setargs=setenv bootargs mem=\${osmem} \${commonargs}
bootcmd=run setargs; sf probe 0; sf read 0x02000000 0x10000 0x20000; sf read 0x03000000 ${KERNEL_A} 0x300000; bootm 0x03000000 - 0x02000000
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stderr=ns16550_serial
stdin=ns16550_serial
stdout=ns16550_serial
vendor=novatek

EOF
)
# The vendor U-Boot's bootm gives Linux the board's own device tree from its
# fdt partition (fdt_high: used in place), with the first \${osmem} of DDR
# and the rest for /hdal-memory/media. bootargs is built by 'run setargs'
# on every boot from osmem, which OpenIPC changes with fw_setenv.

ENV_ax620e=$(cat <<-EOF
baudrate=115200
board=ax620q
board_name=ax620q
bootdelay=2
ethprime=eth0
fdt_high=0xffffffffffffffff
initrd_high=0xffffffffffffffff
gatewayip=192.168.1.254
ipaddr=192.168.1.101
netmask=255.255.255.0
serverip=192.168.1.100
soc=${SOC}
dl=eth_init;mw.b 0x44200000 ff 100000;tftpboot 0x44200000 spl.bin.img;flwrite
da=eth_init;mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 u-boot.bin.img;sf probe 0;flwrite
de=eth_init;mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 u-boot.env.img;sf probe 0;flwrite
dr=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 romfs-x.squashfs.img;sf probe 0;flwrite
du=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 user-x.squashfs.img;sf probe 0;flwrite
dc=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 custom-x.squashfs.img;sf probe 0;flwrite
dw=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 web-x.squashfs.img;sf probe 0;flwrite
dd=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 mtd-x.jffs2.img;sf probe 0;flwrite
up=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 update.img;sf probe 0;flwrite
ua=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 update_all.img;sf probe 0;flwrite
tk=tftpboot 0x44200000 uImage;setenv setargs setenv bootargs \${bootargs};run setargs;bootm 0x44200000
uk=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} $(printf 0x%x $(( KERNEL_E - KERNEL_A ))); sf write 0x44200000 ${KERNEL_A} \${filesize}
ur=mw.b 0x44200000 ff 0x1000000;tftpboot 0x44200000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} $(printf 0x%x $(( ROOTFS_E - ROOTFS_A ))); sf write 0x44200000 ${ROOTFS_A} \${filesize}
bootcmd=setenv setargs setenv bootargs \${bootargs};run setargs;sf probe 0;sf read 0x44200000 ${KERNEL_A} $(printf 0x%x ${KERNEL_READ:-$(( KERNEL_E - KERNEL_A ))});bootm 0x44200000
bootargs=mem=\${osmem} console=ttyS0,115200n8 panic=20 root=/dev/mtdblock4 rootfstype=squashfs init=/init mtdparts=spi_nor.0:64k(spl),256k(boot),64k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data)
osmem=${OSMEM}
totalmem=${TOTALMEM}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stderr=serial
stdin=serial
stdout=serial
vendor=axera

EOF
)

ENV_ssr621q=$(cat <<-EOF
bootargs=console=ttyS0,115200 root=/dev/mtdblock4 rootfstype=squashfs init=/init LX_MEM=0xF400000 mma_heap=mma_heap_name0,miu=0,sz=0xA000000 cma=2M mma_memblock_remove=1 mtdparts=NOR_FLASH:64k(ipl),192k(boot),64k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data)
bootcmd=setenv setargs setenv bootargs \${bootargs};run setargs;gpio output 25 1;sf probe 0;sf read 0x22000000 ${KERNEL_A} $(printf 0x%x ${KERNEL_READ:-$(( KERNEL_E - KERNEL_A ))});bootm 0x22000000
bootdelay=0
baudrate=115200
ipaddr=192.168.1.10
serverip=192.168.1.107
gatewayip=192.168.1.1
netmask=255.255.255.0
hostname=XM_DVR
da=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 u-boot.env.img;sf probe 0;flwrite
dl=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 logo-x.squashfs.img;sf probe 0;flwrite
dr=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 romfs-x.squashfs.img;sf probe 0;flwrite
du=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 user-x.squashfs.img;sf probe 0;flwrite
dc=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 custom-x.squashfs.img;sf probe 0;flwrite
dw=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 web-x.squashfs.img;sf probe 0;flwrite
dd=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 mtd-x.jffs2.img;sf probe 0;flwrite
up=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 update.img;sf probe 0;flwrite
ua=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 upall_verify.img;sf probe 0;flwrite
tk=tftpboot 0x22000000 uImage;setenv setargs setenv bootargs \${bootargs};run setargs;bootm 0x22000000
di=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 ipl.bin.img;sf probe 0;flwrite
ic=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 ipl_cust.bin.img;sf probe 0;flwrite
dm=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 mxpt.bin.img;sf probe 0;flwrite
uk=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} $(printf 0x%x $(( KERNEL_E - KERNEL_A ))); sf write 0x22000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x22000000 ff 0x1000000;tftpboot 0x22000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} $(printf 0x%x $(( ROOTFS_E - ROOTFS_A ))); sf write 0x22000000 ${ROOTFS_A} \${filesize}
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
vendor=sigmastar

EOF
)

ENV_xm8536=$(cat <<-EOF
bootdelay=1
baudrate=115200
ethaddr=00:00:23:34:45:66
ipaddr=192.168.1.10
serverip=192.168.1.254
netmask=255.255.255.0
gatewayip=192.168.1.1
da=mw.b 0x81000000 ff 800000;tftp 0x81000000 u-boot.bin.img;sf probe 0;flwrite
de=mw.b 0x81000000 ff 800000;tftp 0x81000000 u-boot.env.img;sf probe 0;flwrite
dr=mw.b 0x81000000 ff 800000;tftp 0x81000000 romfs-x.cramfs.img;sf probe 0;flwrite
du=mw.b 0x81000000 ff 800000;tftp 0x81000000 user-x.cramfs.img;sf probe 0;flwrite
dc=mw.b 0x81000000 ff 800000;tftp 0x81000000 custom-x.cramfs.img;sf probe 0;flwrite
dl=mw.b 0x81000000 ff 800000;tftp 0x81000000 logo-x.cramfs.img;sf probe 0;flwrite
dd=mw.b 0x81000000 ff 800000;tftp 0x81000000 mtd-x.jffs2.img;sf probe 0;flwrite
up=mw.b 0x81000000 ff 800000;tftp 0x81000000 update.img;sf probe 0;flwrite
ua=mw.b 0x81000000 ff 800000;tftp 0x81000000 upall_verify.img;sf probe 0;flwrite
tk=mw.b 0x81000000 ff 800000;tftp 0x81000000 uImage; bootm 0x81000000
uk=mw.b 0x81000000 ff 800000;tftp 0x81000000 uImage.\${soc} && sf probe 0;sf erase ${KERNEL_A} $(printf 0x%x $(( ROOTFS_A - KERNEL_A ))); sf write 0x81000000 ${KERNEL_A} \${filesize}
ur=mw.b 0x81000000 ff 800000;tftp 0x81000000 rootfs.squashfs.\${soc} && sf probe 0;sf erase ${ROOTFS_A} $(printf 0x%x $(( ROOTFS_E - ROOTFS_A ))); sf write 0x81000000 ${ROOTFS_A} \${filesize}
commonargs=console=ttyAMA0,115200 panic=20 root=/dev/mtdblock3 rootfstype=squashfs init=/init mtdparts=xm_sfc:192k(boot),64k(env),$(( (ROOTFS_A - KERNEL_A) / 1024 ))k(kernel),$(( (ROOTFS_E - ROOTFS_A) / 1024 ))k(rootfs),-(rootfs_data)
setargs=setenv bootargs mem=\${osmem} \${commonargs}
bootcmd=run setargs; sf probe 0; sf read 0x81000000 ${KERNEL_A} $(printf 0x%x ${KERNEL_READ:-$(( KERNEL_E - KERNEL_A ))}); bootm 0x81000000
osmem=${OSMEM}
totalmem=${TOTALMEM}
soc=${SOC}
${SENSOR}
${WLANDEV}
hardware=${HARDWARE}
devid=${DEVID}
manufacturer=Xiongmai
stdin=serial
stdout=serial
stderr=serial
verify=n

EOF
)

echo -ne ${!ENV} | mkenvimage -s ${ENVSIZE:-0x10000} -o ${WORKDIR}/u-boot.env - &&
  mkimage -A arm -O linux -T kernel -n "uboot_env" -a ${ENV_A} -e ${ENV_E} -d ${WORKDIR}/u-boot.env ${WORKDIR}/u-boot.env.img

# Generate JFFS2 placeholder
dd if=/dev/zero count=${ROOTFS_DATA} ibs=1 | tr "\000" "\377" > ${WORKDIR}/mtd-x &&
  mkimage -A arm -O linux -T standalone -n "rootfs_data" -a ${ROOTFS_E} -e ${FLASH_SIZE} -d ${WORKDIR}/mtd-x ${WORKDIR}/mtd-x.jffs2.img

# Generate firmware file
mkimage -A arm -O linux -T kernel -n "kernel" -a ${KERNEL_A} -e ${KERNEL_E} -d ${WORKDIR}/uImage* ${WORKDIR}/uImage.img &&
mkimage -A arm -O linux -T kernel -n "rootfs" -a ${ROOTFS_A} -e ${ROOTFS_E} -d ${WORKDIR}/rootfs* ${WORKDIR}/rootfs.img &&
cd ${WORKDIR} && zip ${OUTPUTDIR}/${DEVID}_${RELEASE:-OpenIPC}_${HARDWARE}.bin u-boot.env.img rootfs.img uImage.img ${DATA_IMG:+"${DATA_IMG}"} InstallDesc Readme.txt && cd .. &&
# One line per image for openipc.org's push (_push_openipc_org.py): the chip it is for.
if [ -n "${MANIFEST}" ]; then printf '%s\t%s\t%s\n' "${DEVID}_${RELEASE:-OpenIPC}_${HARDWARE}.bin" "${SOC}" "${DEVID}" >> "${MANIFEST}"; fi
rm -rf ${WORKDIR}
