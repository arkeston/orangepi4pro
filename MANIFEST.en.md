# Orange Pi 4 Pro / Allwinner A733 — Armbian, drivers, U-Boot and media stack — Release v2027.01.01

[Русский](MANIFEST.ru.md) | [English](MANIFEST.en.md)

**Summary** Armbian patches, A733 drivers, kernel package, U-Boot, Frigate NPU and ffmpeg/mpv/VLC media with h264_cedar.

- **Repository:** https://github.com/arkeston/orangepi4pro
- **Release:** https://github.com/arkeston/orangepi4pro/releases/tag/v2027.01.01
- **OTA:** https://ota.7geo7.ru/a733/
- **Date:** 2027-01-01
- **Platform:** Orange Pi 4 Pro / Allwinner A733 (sun60iw2) / arm64
- **Kernel:** 6.6.98-vendor-sun60iw2

## Highlights

- hdmi-20270101 image on Armbian main 1683d47 + kernel 0001–0027; HDMI HPD 0027 and USB 3.0 0026.
- a733-drivers 1.4.0: vlc-plugin-samba, self-test PASS=102; patches 0026/0027 included.
- U-Boot 0001/0003/0004, verified boot_package.fex and install-uboot.sh.
- Kernel package 6.6.98-20270101 for existing systems contains 0027.
- USB 3.0 0026 tested on the board; HDMI 0027 live-tested after a kernel-only install and reboot (short HPD; lightdm greeter).

## Artifacts

| Component | Version | File | Size | SHA-256 |
|---|---:|---|---:|---|
| Armbian patches | 2027-01-01 | [op4pro-main-patches-2027-01-01.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-main-patches-2027-01-01.tar.gz) | 64826 | `cb10576cb3816f3c961ede32f78c567c62fbdd4e329817c92e0d689bf55c3be9` |
| A733 drivers | 1.4.0 | [a733-drivers-1.4.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-drivers-1.4.0.tar.gz) | 95941885 | `8b2efaed59d59655eb9045e90f0af766504aa7ae7d247020613f09a4b01baaaf` |
| Kernel driver 6.6.98 | 6.6.98-20270101 | [op4pro-kernel-6.6.98-20270101.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-kernel-6.6.98-20270101.tar.gz) | 41968350 | `f18b4eb91ea19a491a850a1fdc40d827b1d41b8a8a744a08c4f214b0bba49588` |
| U-Boot | 2018.07-Sb791-P502d-HFIX1+ | [op4pro-uboot-20270101.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-uboot-20270101.tar.gz) | 1380545 | `493cfdc71945b2dc1c79cb844f5c8caf9280b485b8d20c81323bda6a26663c44` |
| Frigate + NPU | 1.2.0 | [frigate-a733-npu-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/frigate-a733-npu-1.2.0.tar.gz) | 19554554 | `2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800` |
| Media / ffmpeg-cedar | 1.2.0 | [a733-ffmpeg-cedar-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-ffmpeg-cedar-1.2.0.tar.gz) | 31170104 | `5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107` |
| USB 3.0 patch | 0026 | [0026-a733-usb3-superspeed.patch](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0026-a733-usb3-superspeed.patch) | 10747 | `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015` |
| HDMI HPD patch | 0027 | [0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch) | 1165 | `1543a9fe1ae0e1ccb50854040eface6b02e69564dcf963132a36ea1da13e4aee` |

## Base image

- **File:** `Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz`
- **Size:** 1509154080 B
- **SHA-256:** `e5c1935284762776352bceb0d90faacfaf3f325e9ae8f06cdd452b014fb2a0ee`
- **Kernel:** `6.6.98-vendor-sun60iw2`
- **Armbian main:** `1683d47ab24e04b15ae5461ddf0f3237652b20dc` (2027-01-01)
- **OTA:** https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz
- **Image manifest:** https://ota.7geo7.ru/a733/op4pro-image-hdmi-20270101.json

Recommended image for first microSD boot; available on OTA and in the GitHub Release. Includes kernel 0001–0027, U-Boot 0001/0003/0004, HDMI HPD 0027, USB 3.0 0026, a733 extension; firstboot installs a733-drivers 1.4.0. First boot on the board was not tested.

## Armbian patches

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-main-patches-2027-01-01.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/op4pro-main-patches-2027-01-01.tar.gz

Patch set for building and auditing the Armbian main 1683d47 image: kernel 6.6.98, U-Boot 0001/0003/0004, custom 0026/0027 and a733 userpatches.

**Details:** Armbian `1683d47ab24e04b15ae5461ddf0f3237652b20dc`; kernel `6.6.98-vendor-sun60iw2`; 29 kernel patches; 3 U-Boot patches.

## A733 drivers — 1.4.0

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-drivers-1.4.0.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/a733-drivers-1.4.0.tar.gz

Offline driver and userspace archive for an existing Armbian installation: GPU, VPU, NPU, WiFi/BT, Chromium, ffmpeg-cedar, mpv/VLC, Frigate 1.2.0. 1.4.0 adds vlc-plugin-samba and patches 0026/0027 under patches/.

**Details:** self-test `PASS=102 FAIL=0 WARN=0`; kernel patches 0026 and 0027 included under `patches/`.

## Kernel driver — 6.6.98-20270101

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-kernel-6.6.98-20270101.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/op4pro-kernel-6.6.98-20270101.tar.gz

Kernel update for an existing system: linux-image, linux-dtb, linux-headers with patches 0001–0027 (including HDMI HPD 0027) and install-kernel.sh. Does not reboot or touch SPI.

**Details:** `linux-image`, `linux-dtb`, `linux-headers`; patches 0001–0027; reboots: false; touches SPI: false.

## U-Boot — 2018.07-HFIX1+

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-uboot-20270101.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/op4pro-uboot-20270101.tar.gz

boot_package.fex with patches 0001 dc1sw1, 0003 HDMI PLL and 0004 SPI boot_param, install-uboot.sh and instructions. Updates only boot_package at 0x40000.

**Details:** boot_package sha256 `00acb6e172d4e867c49725af713bf94ab7a72e346e42e43b37949d86142733ad`; base `u-boot-orangepi b791be84 v2018.05-sun60iw2`; PR https://github.com/orangepi-xunlong/u-boot-orangepi/pull/26.

## Frigate + NPU — 1.2.0

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/frigate-a733-npu-1.2.0.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/frigate-a733-npu-1.2.0.tar.gz

Frigate 1.2.0 package with Vivante NPU detector, YOLOv5s/YOLO11s/YOLO26s and VPU decode.

## Media / ffmpeg-cedar — 1.2.0

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-ffmpeg-cedar-1.2.0.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/a733-ffmpeg-cedar-1.2.0.tar.gz

ffmpeg-cedar 1.2.0: ffmpeg 7.1.5 CLI with h264_cedar and shared FFmpeg 7.1.6 for mpv/VLC.

## USB 3.0 patch — 0026

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0026-a733-usb3-superspeed.patch  
**OTA:** https://ota.7geo7.ru/a733/0026-a733-usb3-superspeed.patch

USB 3.0 SuperSpeed for vendor 6.6.98 (0026 in the new main).

## HDMI HPD patch — 0027

**Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch  
**OTA:** https://ota.7geo7.ru/a733/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch

Do not disable HDMI in hpd_plugout (0027 in the new main).

## Verification

| Check | Status | Result | Scope |
|---|---|---|---|
| patches_build | pass | Patches 0001–0027 apply cleanly on 2ac08e8c; U-Boot 0001/0003/0004 | git apply on a clean tree |
| image_verify | pass | PASS=38 WARN=0 FAIL=0 | verify-image.sh, hdmi-20270101 image (static) |
| image_boot | not_tested | First boot on the board was not performed | hdmi-20270101 image |
| drivers_selftest | pass | PASS=102 FAIL=0 WARN=0 | Unpacked a733-drivers 1.4.0; also run on the board |
| drivers_dry_run | pass | install.sh --dry-run --media --no-apt: exit 0 | Orange Pi 4 Pro, 2027-01-01 |
| uboot_board_check | pass | --check read SPI; sha256 matched | Orange Pi 4 Pro 2027-01-01; no write needed |
| usb3_live | pass | Netac 10000M, UAS, ~212 MB/s | Patch 0014 on the board; the new main uses the same patch as 0026 |
| hdmi_hpd_live_kernel | pass | driver output=on after hpd_mask 0x10→0x11→0; no atomic disable; X: HDMI-1 connected | Orange Pi 4 Pro; kernel package + reboot 2027-01-01 20:35 UTC; lightdm greeter; full image not booted |
| frigate_container | not_rerun | Full Docker test of 1.2.0 was not repeated; 1.1.0 PASS=20 | Docker was absent on the test board |

## Limitations

- First boot of the hdmi-20270101 image on the board was not tested; the kernel with 0027 was tested separately.
- HDMI 0027 was live-tested after a kernel-only install and reboot; the test was on the lightdm greeter, and an active XFCE session and long disconnect were not tested.
- The U-Boot package does not contain the modified boot0 and updates only boot_package.
- a733-drivers does not change the kernel; use the kernel package or new image for 0027 on an existing system.
- Frigate 1.2.0 is the package version; the full Docker test of 1.2.0 was not repeated.
- VPU decodes H.264 only; HEVC disabled; 10-bit H.264 is output as 8-bit NV12.
- NPU models target A733; 4 GiB RAM is enough for one Frigate without much headroom.
- Patches target Armbian main 1683d47; another revision may require rebasing.

## Notes

- File sizes are in bytes.
- SHA256SUMS covers the GitHub Release assets.
- The Armbian image is on OTA; its SHA-256 is in base_image.
- 0026 and 0027 are our former 0014 and 0015 renumbered after upstream Armbian main patches 0014–0025.
- Upstream checked: linux-orangepi 2ac08e8c unchanged; rk-rootfs head dbb47d73 not adopted; jonas5 repository deprecated.
- Third-party binaries and models are distributed under their owners licenses.

## Sources

| Source | Version |
|---|---|
| [Armbian build](https://github.com/armbian/build) | `1683d47ab24e04b15ae5461ddf0f3237652b20dc` |
| [linux-orangepi](https://github.com/orangepi-xunlong/linux-orangepi) | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| [u-boot-orangepi](https://github.com/orangepi-xunlong/u-boot-orangepi) | `b791be842935b27268ae3d00e943a9075495f30a` |
| [rk-rootfs-build](https://github.com/orangepi-xunlong/rk-rootfs-build) | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` |
| [jonas5/orangepi-4pro-armbian](https://github.com/jonas5/orangepi-4pro-armbian) | `5a91c44bedc5c3b9a4c231b62997dea1dd2dc2fc` |
| [Radxa AWNPU Model Zoo](https://dl.radxa.com/cubie/allwinner-model-zoo.tar.gz) | `v0.9.0` |
| [frigate_npu_vivante](https://github.com/unnamedwild-ux/frigate_npu_vivante) | `unnamedwild-ux/frigate_npu_vivante` |
| [Frigate container](https://ghcr.io/blakeblackshear/frigate) | `ghcr.io/blakeblackshear/frigate:stable (0.18.2)` |
