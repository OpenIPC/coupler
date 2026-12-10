![OpenIPC Logo](https://cdn.themactep.com/images/logo_openipc.png)

# Coupler
[![XM to OpenIPC](https://github.com/OpenIPC/coupler/actions/workflows/xm.yml/badge.svg)](https://github.com/OpenIPC/coupler/releases/tag/xiongmai)
[![Longse to OpenIPC](https://github.com/OpenIPC/coupler/actions/workflows/longse.yml/badge.svg)](https://github.com/OpenIPC/coupler/releases/tag/longse)
[![Tiandy to OpenIPC](https://github.com/OpenIPC/coupler/actions/workflows/tiandy.yml/badge.svg)](https://github.com/OpenIPC/coupler/releases/tag/tiandy)
[![Anjoy to OpenIPC](https://github.com/OpenIPC/coupler/actions/workflows/anjoy.yml/badge.svg)](https://github.com/OpenIPC/coupler/releases/tag/anjoy)
[![Zenointel to OpenIPC](https://github.com/OpenIPC/coupler/actions/workflows/zenointel.yml/badge.svg)](https://github.com/OpenIPC/coupler/releases/tag/zenointel)
[![SMTSEC to OpenIPC](https://github.com/OpenIPC/coupler/actions/workflows/smtsec.yml/badge.svg)](https://github.com/OpenIPC/coupler/releases/tag/smtsec)
[![Jabsco to OpenIPC](https://github.com/OpenIPC/coupler/actions/workflows/jabsco.yml/badge.svg)](https://github.com/OpenIPC/coupler/releases/tag/jabsco)
![GitHub repo size](https://img.shields.io/github/repo-size/OpenIPC/coupler)
![GitHub issues](https://img.shields.io/github/issues/OpenIPC/coupler)
![GitHub pull requests](https://img.shields.io/github/issues-pr/OpenIPC/coupler)
[![License](https://img.shields.io/github/license/OpenIPC/openipc-2.1)](https://opensource.org/licenses/MIT)

Releases contain automatically generated firmware files for transition from stock to [OpenIPC](https://openipc.org)

**WARNING**! Coupler is a work-in-progress. If the firmware update fails, then it will be necessary to [to carry out a tftp recovery process](https://github.com/OpenIPC/wiki/blob/master/en/installation.md). You are **strongly advised** to **carefully** review the [recovery process documentation](https://github.com/OpenIPC/wiki/blob/master/en/installation.md) **and** check for any relevant [open issues](https://github.com/OpenIPC/coupler/issues), **before** proceeding.

# Supported vendors

* [XiongMai](#xiongmai) → [XiongMai](https://github.com/OpenIPC/coupler/releases/tag/xiongmai); stock firmware and recovery files → [XiongMai (original)](https://github.com/OpenIPC/coupler/releases/tag/xiongmai-original)
* [Longse/Cantonk/Herospeed](#longsecantonkherospeed) → [Longse/Cantonk/Herospeed](https://github.com/OpenIPC/coupler/releases/tag/longse)
* [Tiandy](#tiandy) → [Tiandy](https://github.com/OpenIPC/coupler/releases/tag/tiandy)
* [Anjoy](#anjoy) → [Anjoy](https://github.com/OpenIPC/coupler/releases/tag/anjoy)
* [Huishi](#huishi) → [Huishi](https://github.com/OpenIPC/coupler/releases/tag/huishi)
* [Zenointel](#zenointel) → [Zenointel](https://github.com/OpenIPC/coupler/releases/tag/zenointel)
* [CamHi/HiChip/Xin](#camhihichipxin) → [CamHi/HiChip/Xin](https://github.com/OpenIPC/coupler/releases/tag/camhi)
* [Rostelecom/Uniview (VideoComfort)](#rostelecomuniview-videocomfort) → [Rostelecom/Uniview](https://github.com/OpenIPC/coupler/releases/tag/rostelecom)
* [SMTSEC](#smtsec) → [SMTSEC](https://github.com/OpenIPC/coupler/releases/tag/smtsec)
* [Jabsco](#jabsco) → [Jabsco](https://github.com/OpenIPC/coupler/releases/tag/jabsco)
* [Reolink](#reolink) → [Reolink](https://github.com/OpenIPC/coupler/releases/tag/reolink)

# XiongMai

It's highly **recommended** to upgrade to latest available stock firmware before transition.

## Download

### Find your Device ID

You can use coupler if a coupler binary is available which matches the "**System version**" for your device.

For example a device running vendor firmware with the version "V5.00.R02.**000059A8**.10010.040400.0020000" has device ID "**000059A8**".

There are several ways to discover the vendor firmware version:

* The IPCam's built-in web interface e.g. "Device Config" → "Info" → "Version".
* The vendor's management software e.g. XiongMai's DeviceManager.
* [IPCam_DMS](https://team.openipc.org/ipcam_dms/IPCam_DMS_20201121_EN.zip) management software (Windows binaries, but also run under Wine on Linux).
* [ipctool](https://openipc.github.io/ipctool/).

Select the firmware from the download list which *exactly* matches **your** device's ID.

### Find your Image Sensor

Many firmwares in the list below are compatible with multiple different image sensor (CCD) types, and must be configured to expect a particular sensor type before images or video can be captured. You should ensure that you know the image sensor (CCD) make/model which your camera uses. This can be found using the methods listed above for determining the device ID, but is also often shown on the item description or model number (e.g. when the item is sold, or on the product packaging).

### Hi3516Cv100/Hi3518Av100/Hi3518Cv100/Hi3518Ev100 (Untested!)
* [00001510](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00001510_OpenIPC_50H10L.bin)
* [00001520](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00001520_OpenIPC_50H20L.bin)
* [00001531](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00001531_OpenIPC_53H13.bin)
* [00001532](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00001532_OpenIPC_53H20L.bin)
* [00002510](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00002510_OpenIPC_50H10L_S39.bin)
* [00002520](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00002520_OpenIPC_50H20L_S39.bin) (No sensor driver)
* [00002531](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00002531_OpenIPC_53H13_S39.bin)
* [00002532](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00002532_OpenIPC_53H20L_S39.bin) (If IMX291. No sensor driver)
* [00006510](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00006510_OpenIPC_HI3518E_50H10L_S39.bin)
* [00006531](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00006531_OpenIPC_HI3518E_53H13_S39.bin)

### Hi3516Cv200/Hi3518Ev200
* [00018510](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00018510_OpenIPC_50H10L_S38.bin)
* [00018520](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00018520_OpenIPC_50H20L_18EV200_S38.bin)
* [00018532](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00018532_OpenIPC_53H20L_16CV200_S38.bin)

### Hi3516Cv300/Hi3516Ev100 + IMX291/IMX307/SC2235
* [00022520](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00022520_OpenIPC_50H20L.bin)
* [00031520](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00031520_OpenIPC_50H20L.bin)
* [00035520](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00035520_OpenIPC_HI3516EV100_50H20L_S38.bin)
* [000319AB](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000319AB_OpenIPC_50H20L_SG.bin)

### Hi3516Av100/Hi3516Dv100
* [00014830](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00014830_OpenIPC_HI3516D_83H30.bin)
* [00014840](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00014840_OpenIPC_HI3516D_83H40.bin)
* [00014911](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00014911_OpenIPC_HI3516D_83H20.bin)
* [00014914](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00014914_OpenIPC_HI3516D_N81820.bin)

### Hi3516Ev200 + IMX307/SC2315E/SC2239
* [000559A7](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000559A7_OpenIPC_HI3516EV200_50H20AI_S38.bin)
* [000559B0](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000559B0_OpenIPC_HI3516EV200_85H30AI_S38.bin)
* [000559CD](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000559CD_OpenIPC_HI3516EV200_85HF30T_S38.bin)

### Hi3516Ev300 +IMX335/SC4236/SC2239
* [000529B2](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000529B2_OpenIPC_HI3516EV300_85H50AI.bin)
* [000529D9](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000529D9_OpenIPC_HI3516EV300_N80050YA.bin)
* [000529E9](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000529E9_OpenIPC_HI3516EV300_85HF50T.bin)
* [000589C9](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000589C9_OpenIPC_HI3516EV300_83H50AI_S38.bin)

### GK7205v200 + IMX307/SC2315E/SC2239
* [000659A7](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000659A7_OpenIPC_IPC_GK7205V200_50H20AI_S38.bin)
* [000659CD](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000659CD_OpenIPC_IPC_GK7205V200_85HF30T_S38.bin)
* [000659I7](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000659I7_OpenIPC_IPC_GK7205V200_85K40T_S38.bin)

### GK7205v210 + IMX307  
* [000739AG](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000739AG_OpenIPC_IPC_GK7205V200_G3S.bin)

### GK7205v300 + IMX335
* [000699H7](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000699H7_OpenIPC_IPC_GK7205V300_85K50T.bin)
* [K40699Q3](https://github.com/OpenIPC/coupler/releases/download/xiongmai/K40699Q3_OpenIPC_IPC_GK7205V300_G6S.bin) (G6S with the 20x zoom block, IVG-G5S-20X)

### GK7605v100 + SC2239
* [000669HC](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000669HC_OpenIPC_IPC_GK7605V100_83K50W_S38.bin)

### XM530V200
* [000807DD](https://github.com/OpenIPC/coupler/releases/download/xiongmai/000807DD_OpenIPC_XM530V200_X6C-WEQ_8M.bin)

### Hi3536CV100 / Hi3536DV100
**WARNING!** Provides linux rootfs ! Manual Rollback only !
* [00000197](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00000197_OpenIPC_NBD8008R-U.bin)
* [00000202](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00000202_OpenIPC_NBD8008R-PL.bin)
* [00000203](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00000203_OpenIPC_NBD8004R-PL.bin)

### Hi3520DV200
**WARNING!** Provides linux rootfs ! Manual Rollback only !
* [00000117](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00000117_OpenIPC_MBD6304T.bin)

### Hi3520DV300
**WARNING!** Provides linux rootfs ! Manual Rollback only !
* [00000142](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00000142_OpenIPC_AHB7004T-MHV2.bin)

### NT98321
**WARNING!** Provides linux rootfs ! Manual Rollback only !
* [00000228](https://github.com/OpenIPC/coupler/releases/download/xiongmai/00000228_OpenIPC_AHB8008R-LME-NVT.bin)

### NT98332
**WARNING!** Provides linux rootfs ! Manual Rollback only !
* [C638025B](https://github.com/OpenIPC/coupler/releases/download/xiongmai/C638025B_OpenIPC_NBD80N36RA-KL-V3.bin)

## Flashing
Use vendor-specific software (e.g. XiongMai DeviceManager), [IPCam_DMS](https://team.openipc.org/ipcam_dms/IPCam_DMS_20201121_EN.zip), or the camera's built-in web server (n.b. not all vendor firmwares support browser based updates) to install the OpenIPC coupler firmware binary.

## Initial configuration
After flashing and rebooting, the camera will request an IP from a DHCP server. It will listen for web based management (e.g. http://w.x.y.z/ where the w.x.y.z is replaced with the IP address is the one that your local DHCP server has assigned), and also on ssh. After the first boot with the new firmware you need to clean the overlay partition. Run this command in your terminal window: ```firstboot``` . The coupler firmware build may not be the latest, so you may want to upgrade the firmware further at this point.

If no image is available via the web interface, then the sensor may need to be manually configured. This can be checked via ssh with `fw_printenv -n sensor`, which may respond `unknown`. On HiSilicon SoCs, a list of known sensor types can be found in the `/usr/bin/load_hisilicon` script. Once you have a matching sensor type, it can be set with e.g. `fw_setenv sensor imx291_i2c`.

## Usage
Check the main [project docs](https://openipc.org/firmware/) and [wiki](https://github.com/OpenIPC/openipc-2.1/wiki) for more info.

## Rollback
To rollback firmware to stock, you will have to connect UART console and do TFTP recovery

Our [ExIPCam](https://team.openipc.org/exipcam/) software can do that in semi-automatic mode.

##### Alternative TFTP recovery:
* Setup a TFTP server
* Make sure that the network to which the camera is connected has internet access.
* Download appropriate recovery.img file for you IPC board from Releases page/XiongMai (original) (https://github.com/OpenIPC/coupler/releases/tag/xiongmai-original), place it to TFTP root folder and rename to update.img
* ```ipctool printenv (review serverip and ipaddr)```
In the output of this command, we are looking for the value "serverip" (e.g. serverip=192.168.1.254), set the received IP address on the computer with TFTP and launch the TFTP server.

###### HiSilicon
* ```ipctool``` 
This is to download the latest version of ipctool from the repository
* ```/tmp/ipctool setenv bootcmd "run up && re; setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x42000000 0x50000 0x200000; bootm 0x42000000"```
* ```reboot```

###### XM530
* ```ipctool```
This is to download the latest version of ipctool from the repository
* ```/tmp/ipctool setenv bootargs "mem=32M console=ttyAMA0,115200 root=/dev/mtdblock2 rootfstype=cramfs mtdparts=xm_sfc:256K(boot),1536K(kernel),1280K(romfs),4544K(user),256K(custom),320K(mtd)"```
* ```/tmp/ipctool setenv bootcmd "run up;sf probe 0;sf read 80007fc0 40000 180000;bootm 80007fc0" ```
* ```reboot```

# Longse/Cantonk/Herospeed
## WARNING! BACKUP IS MANDATORY! ROLLBACK IS NOT POSSIBLE!
## Device ID's 

Obtain stock firmware file and open it in an editor. First 8 bytes are **NAME** and next 8 bytes are **SENSOR**

For example:  ```16AV300 IMX415b```

## Flashing
Get appropriate [file for your model](https://github.com/OpenIPC/coupler/releases/tag/longse) and flash it via web.

# Tiandy

## Download
Get appropriate [file for your model](https://github.com/OpenIPC/coupler/releases/tag/tiandy).

## After flashing
After a new camera appears on the network (with the description openipc-gk7205v2x0), immediately reboot it by power.

After rebooting (this must be done!), log in to the camera via SSH using the username root and the password 12345 and execute the following commands:

```
fw_setenv ethaddr e4:e6:6c:23:84:89

firstboot
```

The camera will set the original MAC address of the device, perform all necessary configurations, and reboot.

# Zenointel

Transition firmware for Zenointel (Hangzhou Zenointel) OEM cameras (e.g.
**SD-2N-4G** / `NC-IPTC2200_DL_4G-4`, Goke **GK7205V510**, 128 MiB SPI-NAND)
is available on the [Zenointel release page](https://github.com/OpenIPC/coupler/releases/tag/zenointel):

* [NC-IPTC2200_DL_4G-4](https://github.com/OpenIPC/coupler/releases/download/zenointel/NC-IPTC2200_DL_4G-4_OpenIPC_gk7205v510.bin)

These cameras run a Dahua-derived `hunter` userland and speak Dahua DHIP
(TCP 5000), not XiongMai DVRIP. The package is the vendor's own Dahua "zzip"
upgrade container (a ZIP with the leading `PK` mangled to `ZL`; repair the
magic with a hex editor to list it) and carries only the `kernel` and `root`
partitions, so u-boot and its TFTP recovery always survive the flash.

## Back up the full NAND first (no soldering required)

Before flashing, back up the stock partitions over the network with
[`python-dhip`](https://github.com/OpenIPC/python-dhip). It enables the
camera's built-in telnet server via DHIP, then reads every raw MTD partition
through the vendor shell (`dd | base64`) and verifies each file against the
size declared in `/proc/mtd` -- no UART, TFTP or disassembly needed:

```bash
pip install "git+https://github.com/OpenIPC/python-dhip.git"
dhip 192.168.1.10 -u admin -P <web-password> nanddump ./stock-backup --shell-pass ivideo
```

* `-u/-P` are the camera's web admin credentials; `--shell-pass` is the root
  shell account password (stock units observed with `root` / `ivideo`).
* The output directory gets one `mtdN-<name>.bin` per raw partition (about
  128 MiB in total); store it somewhere safe -- it is your way back to stock.

## Download

There is no XiongMai-style Device ID. The upgrade package is gated on `Cpu`
(`GK7205V510`), `Vendor` (the unit's OEM, e.g. `Rostelecom`) and a `Devices`
allow-list of `[model, hardware-version]` pairs; match all three against your
unit before flashing. Read them over DHIP:

```bash
dhip 192.168.1.10 -u admin -P <web-password> call magicBox.getSystemInfo
```

## Flashing

Push the downloaded package over DHIP with the same tool:

```bash
dhip 192.168.1.10 -u admin -P <web-password> upgrade NC-IPTC2200_DL_4G-4_OpenIPC_gk7205v510.bin --confirm
```

The upgrade is asynchronous: `upgrader.execute` replies as soon as the upload
is accepted, then `hunter` writes both partitions and reboots the camera into
OpenIPC (about a minute on 128 MiB NAND). The camera keeps its DHCP network
settings; OpenIPC answers on SSH and RTSP with the default OpenIPC passwords.

## Rollback

u-boot is never touched. Restore the backup by UART: interrupt u-boot (the
console password is `zenotech` on stock units) and `tftpboot` + `nand write`
the saved `mtdN-<name>.bin` files back, or flash the stock `kernel`/`root`
partitions from the OpenIPC shell with `dd`.

# Anjoy

Transition firmware for Anjoy/Anjvision boards is available on the
[Anjoy release page](https://github.com/OpenIPC/coupler/releases/tag/anjoy).

# Huishi

Transition firmware for Huishi boards is available on the
[Huishi release page](https://github.com/OpenIPC/coupler/releases/tag/huishi).

# CamHi/HiChip/Xin

-----

# Rostelecom/Uniview (VideoComfort)

Rostelecom / Uniview cameras built on the "VideoComfort" (VC) stack — e.g. the
**Rostelecom IPC8232SWC-WE** (Uniview **C1L-2WN**, HiSilicon **hi3516ev300** +
SP2305 sensor) — can be moved to OpenIPC **from an SD card, with no UART and no
network**. The stock U-Boot runs an on-board SD auto-updater on every power-on:
it reads files named after each NAND partition from the first FAT partition of
the card, writes each to flash, and reboots.

Transition files are on the
[Rostelecom/Uniview release page](https://github.com/OpenIPC/coupler/releases/tag/rostelecom)
(generated by [`_rostelecom2oipc.py`](.github/workflows/_rostelecom2oipc.py)
from the OpenIPC `hi3516ev300-nand` build).

## Install

1. **Back up your stock NAND first** (recovery from a failed flash needs UART).
2. Format an SD card as **FAT32**.
3. Extract the zip for your model to the card root — it contains the files
   `boot`, `tech`, `kernel`, `app`.
4. Insert the card, power the camera on, and wait ~1 minute. It flashes the
   partitions and reboots into OpenIPC.
5. Power off, remove the card. Done.

> The updater only verifies a magic number and CRC (no signature), which is why
> the transition works. **WARNING**: Coupler is work-in-progress — if the update
> fails you will need a [UART TFTP recovery](https://github.com/OpenIPC/wiki/blob/master/en/installation.md).

-----

# SMTSEC

Transition firmware for SMTSEC (Shenzhen Shimaite) camera modules is on the
[SMTSEC release page](https://github.com/OpenIPC/coupler/releases/tag/smtsec).

## WARNING! A full manual flash backup is mandatory before flashing. Revert is not possible.

Supported: **SIP-K662C6S** (Hi3516CV610 + Sony IMX662, 16 MB NOR, 128 MB DDR3).

# Jabsco

Transition firmware for Jabsco cameras is on the
[Jabsco release page](https://github.com/OpenIPC/coupler/releases/tag/jabsco)
(generated by [`_jabsco2oipc.py`](.github/workflows/_jabsco2oipc.py)).

## WARNING! A full manual flash backup is mandatory before flashing. The whole flash, U-Boot included, is replaced; going back to stock needs that backup and a programmer or UART.

Supported: **jco-h42-hb** (Ingenic T31N, 8 MB NOR):
`JCO-H42-HB_T31N-openipc.tgz`.

## Flashing

1. Log in to the camera's web interface.
2. Upload `JCO-H42-HB_T31N-openipc.tgz` on its firmware upgrade page (the
   page accepts only a file named `*.tgz`; do not rename or unpack it).
3. Wait a few minutes. The camera writes OpenIPC U-Boot, kernel and rootfs
   over the whole flash and reboots into OpenIPC. Do not power it off
   meanwhile.

The package is the stock upgrade format: the stock app checks its MD5 and
runs its install script, which writes the OpenIPC image partition by
partition with `flashcp`.

## After flashing

The camera gets its address by DHCP. OpenIPC starts without the stock MAC
address; set it from the OpenIPC shell with
`fw_setenv ethaddr xx:xx:xx:xx:xx:xx` (the MAC is on the camera's label or in
your backup) and reboot.

> Tested in QEMU on a stock jco-h42-hb image (install script run as the stock
> app runs it, then a cold boot to the OpenIPC login). The web upload itself
> has not been tried on a real camera yet.

# Reolink

Reolink hardware **DB_566128M5MP_P** (NT98566 + OmniVision OS05A10, 128 MB SPI NAND),
sold as the **Video Doorbell PoE**, moves to OpenIPC from its own web UI, with no UART
and no opening. The hardware id is on the stock web UI's device info page.

The package is on the [Reolink release page](https://github.com/OpenIPC/coupler/releases/tag/reolink)
(generated by [`_reolink2oipc.py`](.github/workflows/_reolink2oipc.py) from the
`nt98566_ultimate_reolink-db-566128m5mp-p` builder profile and OpenIPC's U-Boot for
this board).

## WARNING! A full manual flash backup is mandatory before flashing. Revert is not possible.

## Install

1. In the stock web UI open the firmware upgrade page and upload
   `DB_566128M5MP_P.openipc-coupler.pak`. Keep its name: the doorbell reads the
   hardware id from it.
2. The doorbell reboots, its U-Boot writes the package, and it boots into OpenIPC.
   It takes a few minutes. Do not cut the power meanwhile.

The package replaces the device tree, U-Boot and the stock `kernel`, `rootfs`, `app`
and `para` partitions, so the stock settings are gone. The loader stays. OpenIPC's
U-Boot copies the factory MAC address into its environment on the first start, and
OpenIPC then uses the rest of the flash.

-----

# Support

OpenIPC offers two levels of support.

- Free support through the community (via [chat](https://openipc.org/#telegram-chat-groups) and [mailing lists](https://github.com/OpenIPC/firmware/discussions)).
- Paid commercial support (from the team of developers).

Please consider subscribing for paid commercial support if you intend to use our product for business.
As a paid customer, you will get technical support and maintenance services directly from our skilled team.
Your bug reports and feature requests will get prioritized attention and expedited solutions. It's a win-win
strategy for both parties, that would contribute to the stability your business, and help core developers
to work on the project full-time.

If you have any specific questions concerning our project, feel free to [contact us](mailto:flyrouter@gmail.com).

# Participating and Contribution

If you like what we do, and willing to intensify the development, please consider participating.

You can improve existing code and send us patches. You can add new features missing from our code.

You can help us to write a better documentation, proofread and correct our websites.

You can just donate some money to cover the cost of development and long-term maintaining of what we believe
is going to be the most stable, flexible, and open IP Network Camera Framework for users like yourself.

You can make a financial contribution to the project at [Open Collective](https://opencollective.com/openipc/contribute/backer-14335/checkout).

Thank you.

<p align="center">
<a href="https://opencollective.com/openipc/contribute/backer-14335/checkout" target="_blank"><img src="https://opencollective.com/webpack/donate/button@2x.png?color=blue" width="375" alt="Open Collective donate button"></a>
</p>
