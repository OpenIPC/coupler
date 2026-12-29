![OpenIPC Logo](https://cdn.themactep.com/images/logo_openipc.png)

# Coupler

Transition firmware that moves IP cameras and recorders from their stock firmware to [OpenIPC](https://openipc.org), installed through the vendor's own upgrade path (web page, vendor tool or SD card), mostly without opening the case.

Every package is built by a GitHub workflow from the latest OpenIPC images and published as a release.

> [!WARNING]
> These packages come with no warranty: you flash them at your own risk. A failed flash needs a [UART/TFTP recovery](https://github.com/OpenIPC/wiki/blob/master/en/installation.md), so read it, back up your flash, and check the [open issues](https://github.com/OpenIPC/coupler/issues) before you start.

## Vendors

| Vendor | Release | Install from | Back to stock |
|---|---|---|---|
| [XiongMai](#xiongmai) | [xiongmai](https://github.com/OpenIPC/coupler/releases/tag/xiongmai) | web page or DeviceManager / IPCam_DMS | TFTP, [stock images](https://github.com/OpenIPC/coupler/releases/tag/xiongmai-original) |
| [Longse / Cantonk / Herospeed](#longse--cantonk--herospeed) | [longse](https://github.com/OpenIPC/coupler/releases/tag/longse) | web page | not possible, back up first |
| [Tiandy](#tiandy) | [tiandy](https://github.com/OpenIPC/coupler/releases/tag/tiandy) | web page | backup + UART |
| [Anjoy / Anjvision](#anjoy-huishi-camhi) | [anjoy](https://github.com/OpenIPC/coupler/releases/tag/anjoy) | vendor updater | backup + UART |
| [Huishi](#anjoy-huishi-camhi) | [huishi](https://github.com/OpenIPC/coupler/releases/tag/huishi) | vendor updater | backup + UART |
| [CamHi / HiChip / Xin](#anjoy-huishi-camhi) | [camhi](https://github.com/OpenIPC/coupler/releases/tag/camhi) | vendor updater | backup + UART |
| [Zenointel](#zenointel) | [zenointel](https://github.com/OpenIPC/coupler/releases/tag/zenointel) | DHIP (`python-dhip`) | backup + UART, U-Boot kept |
| [Rostelecom / Uniview](#rostelecom--uniview-videocomfort) | [rostelecom](https://github.com/OpenIPC/coupler/releases/tag/rostelecom) | SD card | backup + UART |
| [SMTSEC](#smtsec) | [smtsec](https://github.com/OpenIPC/coupler/releases/tag/smtsec) | vendor network upgrade | backup + programmer |
| [Jabsco](#jabsco) | [jabsco](https://github.com/OpenIPC/coupler/releases/tag/jabsco) | web page | backup + programmer or UART |
| [Reolink](#reolink) | [reolink](https://github.com/OpenIPC/coupler/releases/tag/reolink) | web page | not possible, back up first |

## XiongMai

Update the camera to its latest stock firmware first.

### 1. Find your Device ID

It is the fourth field of the stock **System version**: V5.00.R02.**000659A7**.10010.040400.0020000 → `000659A7`. You can read it in:

- the camera's web page (Device Config → Info → Version), or XiongMai DeviceManager;
- [IPCam_DMS](https://team.openipc.org/ipcam_dms/IPCam_DMS_20201121_EN.zip) (Windows, also runs under Wine);
- [ipctool](https://openipc.github.io/ipctool/).

### 2. Download

Take `<DeviceID>_OpenIPC_<board>.bin` from the [XiongMai release](https://github.com/OpenIPC/coupler/releases/tag/xiongmai). Its Device ID must match **exactly**; a package for another ID can brick the camera.

<details>
<summary>Supported Device IDs</summary>

| SoC | Device IDs |
|---|---|
| Hi3518Cv100 | `00001510` `00001531` `00001905` `00002510` `00002531` |
| Hi3516Cv100 | `00001520` `00001532` `00001906` `00002520` `00002532` |
| Hi3518Ev100 | `00006510` `00006531` `C2106510` |
| Hi3518Ev200 | `00018510` `00018520` `00018531` `00020510` |
| Hi3518Ev300 | `00052520` |
| Hi3516Cv200 | `00018532` |
| Hi3516Dv100 | `00010850` `00014830` `00014840` `00014843` `00014911` `00014914` `00014927` `00014960` `00014978` |
| Hi3516Ev100 | `00035520` `00040520` |
| Hi3516Cv300 | `00022520` `00031520` `000319AB` |
| Hi3516Ev200 | `000559A7` `000559B0` `000559CD` `000559D8` |
| Hi3516Ev300 | `000529B2` `000529D9` `000529E9` `000589C9` |
| GK7205v200 | `000659A7` `000659AG` `000659CD` `000659H9` `000659I1` `000659I7` `000659MB` `000659MJ` `000659N4` `000659N7` `000659QA` `000659SQ` `000739AG` `000739N7` |
| GK7201v200 | `000929QB` `000929ST` `000929TA` `000929ZR` |
| GK7201v300 | `000949T9` `000949U5` |
| GK7202v300 | `000759L5` `000759LK` `000759R5` |
| GK7205v300 | `000699H7` `000699N5` `000699Q3` `000709HC` `K40699Q3` |
| GK7605v100 | `000669HC` `000829N6` |
| GK7205v500 | `000889S2` `000889S3` `000889SE` `000889TV` `000889ZW` `000889ZX` |
| GK7206v11A | `000B9A0D` |
| XM530 | `00030665` `00030674` `00030677` `00030678` `00030679` `0003067B` `0003067F` `00030682` `00030683` `0003068b` `0003068D` `00030695` `000306BF` `00030736` `00030737` `00030744` `00030747` `00030749` `00030751` `000309C1` `000309E5` `000309EC` `000309ED` |
| XM232 | `000A19WS` |
| XM510 | `00023650` `00023651` |
| XM530v200 | `000806cc` `00080760` `000807AB` `000807B1` `000807B5` `000807C1` `000807CA` `000807D5` `000807D8` `000807DB` `000807DD` `000807DE` `00080801` `000809O2` |
| XM533 | `000847E1` `000847FB` |
| XM535D1 | `000A07F3` |
| GM8136 | `00017504` |
| NT98562 | `0006292A` `000629G3` |
| NT98566 | `000639H4` `000639I0` `000639I2` `000639LE` `000639N0` `000749L6` `000749N8` `000749O7` |
| AX620E | `000979TU` |

NVR / DVR:

| SoC | Device IDs |
|---|---|
| Hi3536Cv100 | `00000197` |
| Hi3536Dv100 | `00000202` `00000203` |
| Hi3520Dv200 | `00000117` |
| Hi3520Dv300 | `00000142` |
| NT98321 | `00000228` |
| NT98332 | `C638025B` |
| XM8536D | `00031235` |
| XM8536E | `00031251` |
| SSR621Q | `00000233` |

</details>

Your ID is missing? Open an [issue](https://github.com/OpenIPC/coupler/issues) with the Device ID, the stock firmware file (or its name) and, if you have it, the boot log.

### 3. Flash

Upload the `.bin` like a stock update: on the camera's web page, or with DeviceManager or IPCam_DMS.

### 4. First boot

The camera takes an address by DHCP and answers on the web interface and SSH (`root` / `12345`). Then:

```sh
firstboot                       # clears the overlay once, after the transition
fw_printenv -n sensor           # "unknown" or empty: no image yet
fw_setenv sensor imx291_i2c     # set it; HiSilicon names are in /usr/bin/load_hisilicon
```

The package may not carry the newest OpenIPC: upgrade from the web interface or with `sysupgrade`. More in the [OpenIPC docs](https://openipc.org/firmware/).

### Back to stock

Connect the UART and run a TFTP recovery, or let [ExIPCam](https://team.openipc.org/exipcam/) do it. Stock images per board are in [XiongMai (original)](https://github.com/OpenIPC/coupler/releases/tag/xiongmai-original). Without UART, from OpenIPC:

1. Run a TFTP server; put your board's `recovery.img` in its root, renamed to `update.img`.
2. Set your computer to the `serverip` from `fw_printenv serverip`.
3. Make U-Boot load `update.img` on the next boot, then `reboot`:

   HiSilicon / Goke:
   ```sh
   fw_setenv bootcmd "run up && re; setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x42000000 0x50000 0x200000; bootm 0x42000000"
   ```
   XM530:
   ```sh
   fw_setenv bootargs "mem=32M console=ttyAMA0,115200 root=/dev/mtdblock2 rootfstype=cramfs mtdparts=xm_sfc:256K(boot),1536K(kernel),1280K(romfs),4544K(user),256K(custom),320K(mtd)"
   fw_setenv bootcmd "run up;sf probe 0;sf read 80007fc0 40000 180000;bootm 80007fc0"
   ```
   Novatek:
   ```sh
   fw_setenv bootcmd "run up && re; setenv setargs setenv bootargs \${bootargs}; run setargs; sf probe 0; sf read 0x03100000 0x50000 0x200000; sf read 0x03500000 0x50000 0x200000; nvt_boot"
   ```

## Longse / Cantonk / Herospeed

> [!CAUTION]
> Back up the flash first: there is no way back to stock.

The first 8 bytes of the stock firmware file are the model, the next 8 the sensor (e.g. `16AV300 IMX415b`). Take the matching [package](https://github.com/OpenIPC/coupler/releases/tag/longse) and flash it on the web page.

## Tiandy

Flash the [package for your model](https://github.com/OpenIPC/coupler/releases/tag/tiandy) on the web page. When it shows up on the network as OpenIPC, power-cycle it once, then log in over SSH (`root` / `12345`) and run:

```sh
fw_setenv ethaddr xx:xx:xx:xx:xx:xx   # the MAC from the camera's label
firstboot
```

## Anjoy, Huishi, CamHi

Packages for [Anjoy / Anjvision](https://github.com/OpenIPC/coupler/releases/tag/anjoy), [Huishi](https://github.com/OpenIPC/coupler/releases/tag/huishi) and [CamHi / HiChip / Xin](https://github.com/OpenIPC/coupler/releases/tag/camhi) go in through the vendor's own updater. The file name carries the product codes it is built for (e.g. Huishi `P21H_H54_H5A`); flash only the one that matches your board, and back up first.

## Zenointel

For Dahua-derived Zenointel boards such as the **SD-2N-4G** (`NC-IPTC2200_DL_4G-4`, GK7205V510, 128 MB SPI NAND). They speak DHIP, not XiongMai's protocol; [python-dhip](https://github.com/OpenIPC/python-dhip) does everything over the network:

```sh
pip install "git+https://github.com/OpenIPC/python-dhip.git"
dhip <ip> -u admin -P <password> nanddump ./stock-backup --shell-pass ivideo   # full NAND backup, keep it
dhip <ip> -u admin -P <password> call magicBox.getSystemInfo                  # check Cpu, Vendor and model
dhip <ip> -u admin -P <password> upgrade NC-IPTC2200_DL_4G-4_OpenIPC_gk7205v510.bin --confirm
```

The package replaces only `kernel` and `root`; U-Boot stays, so the backup can go back by UART (U-Boot password `zenotech`) with `tftpboot` and `nand write`.

## Rostelecom / Uniview (VideoComfort)

For VideoComfort cameras such as the **Rostelecom IPC8232SWC-WE** (Uniview C1L-2WN, Hi3516EV300). The stock U-Boot flashes partitions from an SD card at power-on, so no UART or network is needed:

1. Back up the stock NAND.
2. Unpack the [package](https://github.com/OpenIPC/coupler/releases/tag/rostelecom) (`boot`, `tech`, `kernel`, `app`) to the root of a FAT32 SD card.
3. Insert it, power on, wait about a minute until OpenIPC boots, then remove the card.

## SMTSEC

**SIP-K662C6S** (Hi3516CV610 + IMX662, 16 MB NOR). The [package](https://github.com/OpenIPC/coupler/releases/tag/smtsec) goes in through the stock firmware's network upgrade.

> [!CAUTION]
> Make a full flash backup first: there is no way back without it.

## Jabsco

**JCO-H42-HB** (Ingenic T31N, 8 MB NOR): upload `JCO-H42-HB_T31N-openipc.tgz` from the [Jabsco release](https://github.com/OpenIPC/coupler/releases/tag/jabsco) on the camera's firmware page, without renaming it, and wait a few minutes. It replaces the whole flash, U-Boot included, so make a full backup first. After boot, set the MAC from the label with `fw_setenv ethaddr ...` and reboot.

## Reolink

| Hardware id | Sold as | Package |
|---|---|---|
| DB_566128M5MP_P | Video Doorbell PoE | `DB_566128M5MP_P.openipc-coupler.pak` |

Upload the package for your hardware id from the [Reolink release](https://github.com/OpenIPC/coupler/releases/tag/reolink) on the stock firmware upgrade page, without renaming it, and wait a few minutes without cutting the power. The stock settings are erased and the factory MAC address is kept.

> [!CAUTION]
> Make a full flash backup first: there is no way back without it.

## Adding a board

Each vendor has a workflow in [`.github/workflows`](.github/workflows) with one line per board; XiongMai boards are a line in [`xm.yml`](.github/workflows/xm.yml) (SoC, Device ID, board name, flash size and RAM from the stock firmware). Pull requests are welcome.

## Support

Community help in the [Telegram groups](https://openipc.org/#telegram-chat-groups) and [discussions](https://github.com/OpenIPC/firmware/discussions). For commercial support, [contact us](mailto:flyrouter@gmail.com); to support the project, [Open Collective](https://opencollective.com/openipc/contribute/backer-14335/checkout).
