# Orange Pi 4 Pro / Allwinner A733 — Armbian, drivers, Frigate NPU and VPU media — Release v2026.12.26

[Русский](MANIFEST.ru.md) | [English](MANIFEST.en.md)

**Summary** Armbian patches, A733 drivers, Frigate + NPU integration, and the ffmpeg / mpv / VLC media stack with h264_cedar for Orange Pi 4 Pro.

- **Repository:** https://github.com/arkeston/orangepi4pro
- **Release:** https://github.com/arkeston/orangepi4pro/releases/tag/v2026.12.26
- **OTA:** https://ota.7geo7.ru/a733/
- **Date:** 2026-12-26 (image 2026-12-27)
- **Platform:** Orange Pi 4 Pro / Allwinner A733 (sun60iw2) / arm64
- **Kernel:** 6.6.98-vendor-sun60iw2

## Contents and features

- Kernel patches 0001–0013, U-Boot dc1sw1 and HDMI PLL, a733 extension.
- USB 3.0: patch 0014 for the vendor 6.6.98 kernel (separate file, added 2026-12-26; included in the 2026-12-27 image).
- 2026-12-27 microSD image: kernel 0001–0014, USB 3.0, MSI-X, a733 extension and drivers 1.3.3 via firstboot.
- A733 drivers 1.3.3: GPU/VPU/NPU/WiFi, Chromium, ffmpeg-cedar, mpv/VLC, and Frigate 1.2.0.
- Frigate NPU 1.2.0: YOLOv5s, YOLO11s, YOLO26s; Frigate core 0.18.2 in Docker.
- Media 1.2.0: hardware H.264 h264_cedar in ffmpeg, mpv, and VLC.

## Artifact

| Component | Version | File | Size | SHA-256 |
|---|---:|---|---:|---|
| Armbian patches | 2026-12-09 | [op4pro-main-patches-2026-12-09.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/op4pro-main-patches-2026-12-09.tar.gz) | 46637 B | `45403a32441ffa26ec68db273be9db84fbda5f0e74118a86f6b1b40415a74695` |
| A733 drivers | 1.3.3 | [a733-drivers-1.3.3.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz) | 95939868 B | `7051b6123a0c02ee05badb627e21dc2e54614ae0e01cf9992509495e0381a9a5` |
| Frigate + NPU | 1.2.0 | [frigate-a733-npu-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/frigate-a733-npu-1.2.0.tar.gz) | 19554554 B | `2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800` |
| Media / ffmpeg-cedar | 1.2.0 | [a733-ffmpeg-cedar-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-ffmpeg-cedar-1.2.0.tar.gz) | 31170104 B | `5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107` |

### USB 3.0 — patch 0014 (2026-12-26)

Backported A733 USB 3.0 v2 series for the vendor `6.6.98-vendor-sun60iw2` kernel;
it is not included in the 0001–0013 archive; it is included in the 2026-12-27 image.

- **Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/0014-a733-usb3-superspeed.patch
- **Source:** https://github.com/arkeston/orangepi4pro/blob/main/patches/a733-usb3/0014-a733-usb3-superspeed.patch
- **SHA-256:** `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015`
- **Size:** 10747 B
- **Tested:** Orange Pi 4 Pro, USB 3.0 SuperSpeed Plus Gen 2x1, Netac `10000M`,
  UAS, 512 MiB read at about 212 MB/s.

### Armbian patches — 2026-12-09

Source patch set for building and auditing an Armbian main accce43ec image: kernel 6.6.98-vendor-sun60iw2, U-Boot, MSI-X, and the a733 extension.

- **Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/op4pro-main-patches-2026-12-09.tar.gz
- **OTA mirror:** https://ota.7geo7.ru/a733/op4pro-main-patches-2026-12-09.tar.gz
- **SHA-256:** `45403a32441ffa26ec68db273be9db84fbda5f0e74118a86f6b1b40415a74695`
- **Size:** 46637 B

**Contents and features:**

- Kernel: 0001–0013, fix-CVE-2026-98432, tools-libbpf-const-next-path-gcc15.
- 0013 enables MSI-X for the sunxi PCIe controller (Optane M10, Samsung PM9B1).
- U-Boot: M.2 power through dc1sw1 and HDMI top PHY PLL calculation.
- userpatches: extensions/a733.sh, customize-image.sh, sun60iw2 family.

_The archive does not contain an OS image; unpacked patches are in patches/op4pro-main-patches/._

**Details:** Armbian `accce43ec5cff7337e84c8df44fe2834d49c70ab`; kernel `6.6.98-vendor-sun60iw2`; 15 kernel files; 2 U-Boot patches; unpacked: `patches/op4pro-main-patches/`.

### A733 drivers — 1.3.3

One offline archive of drivers and application packages for an installed Armbian system: GPU, VPU, NPU, WiFi/BT, Chromium, ffmpeg-cedar, mpv/VLC, and Frigate 1.2.0.

- **Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz
- **OTA mirror:** https://ota.7geo7.ru/a733/a733-drivers-1.3.3.tar.gz
- **SHA-256:** `7051b6123a0c02ee05badb627e21dc2e54614ae0e01cf9992509495e0381a9a5`
- **Size:** 95939868 B

**Contents and features:**

- PowerVR DDK 24.2 GPU: Vulkan 1.3.277, OpenCL 3.0, GLES 3.2, pvrsrvkm.ko.
- libcedarc 2.0.0 VPU and GStreamer OMX (12 elements).
- VIPLite 2.0.3 NPU: libNBGlinker, libVIPhal, vpm_run.
- AIC8800D80 WiFi/BT, Chromium ANGLE-Vulkan, ffmpeg-cedar, media, Frigate 1.2.0.
- --media installs mpv/VLC with h264_cedar; --frigate-model selects the model.

_The installer does not touch SPI-NOR, the bootloader, or the kernel. Frigate needs at least 15 GB free space._

**Details:** self-test `PASS=100 FAIL=0 WARN=0`; install `sudo ./install.sh --all --desktop --chromium --ffmpeg --media`; test `sudo ./smoke-test.sh`; Frigate `1.2.0`, media `1.2.0`.

### Frigate + NPU — 1.2.0

Installation package 1.2.0 for Frigate (Docker, upstream 0.18.2) with the custom Vivante VIP9000 detector, YOLOv5s / YOLO11s / YOLO26s NBG models, a test RTSP stream, and VPU decoding support.

- **Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/frigate-a733-npu-1.2.0.tar.gz
- **OTA mirror:** https://ota.7geo7.ru/a733/frigate-a733-npu-1.2.0.tar.gz
- **SHA-256:** `2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800`
- **Size:** 19554554 B

**Contents and features:**

- vivante.py uses ctypes and VIPLite 2.0.
- YOLO11s: DFL head; YOLO26s: direct-box without DFL.
- Test RTSP on :8555 and dog / car / bicycle validation.
- Models target VIP9000NANODI_PLUS_PID0X1000003B (A733).

_1.2.0 is the package version, not the upstream Frigate version. A full Docker run of 1.2.0 was not repeated; 1.1.0 container self-test PASS=20 FAIL=0._

**Details:** Frigate core `0.18.2`; NPU `VIPLite 2.0.3.2-AW-2024-08-30`; models: yolov5s, yolo11s, yolo26s; select `--model yolov5s|yolo11s|yolo26s`.

### Media / ffmpeg-cedar — 1.2.0

ffmpeg-cedar 1.2.0: ffmpeg 7.1.5 CLI with h264_cedar and a private shared FFmpeg 7.1.6 build for mpv/VLC. The system libavcodec is not replaced.

- **Download:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-ffmpeg-cedar-1.2.0.tar.gz
- **OTA mirror:** https://ota.7geo7.ru/a733/a733-ffmpeg-cedar-1.2.0.tar.gz
- **SHA-256:** `5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107`
- **Size:** 31170104 B

**Contents and features:**

- Hardware H.264 decoder h264_cedar through /dev/cedar_dev.
- Wrappers: mpv, vlc, mpv-cedar, vlc-cedar, mpv-sw, vlc-sw.
- H264_CEDAR=0 falls back to the system FFmpeg.
- HEVC is disabled; 10-bit H.264 is decoded to 8-bit NV12 and is not bit-exact.

_H.264 1080p and 4K were validated; the VPU uses /dev/cedar_dev, while other codecs use software._

**Details:** CLI ffmpeg `7.1.5`; shared FFmpeg `7.1.6`; decoder `h264_cedar`; libs `/opt/ffmpeg-cedar/lib`; wrappers mpv, vlc, mpv-cedar, vlc-cedar, mpv-sw, vlc-sw.

## Base image

- **File:** `Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz`
- **Size:** 1424949764 B
- **SHA-256:** `e3992d540993ce952a8dbd596714ddb4bdc23a938cb727db53eedc92524ab110`
- **Kernel:** `6.6.98-vendor-sun60iw2` (patches 0001–0014, USB 3.0)
- **OTA:** https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz
- **Image manifest:** https://ota.7geo7.ru/a733/op4pro-image-usb3-20261227.json

Recommended image for the first microSD boot; not included in the GitHub release due to its size and available on OTA. Firstboot installs `a733-drivers 1.3.3` (Chromium ANGLE-Vulkan, ffmpeg-cedar, mpv/VLC); Frigate 1.2.0 is bundled in the drivers archive and must be enabled manually. Static check: `PASS=37 WARN=0 FAIL=0`, `dpkg --audit` clean. The first boot of this exact image on the board has not been tested; USB 3.0 (0014) was validated on the live board.

## Verification

| Component | Status | Result | Scope |
|---|---|---|---|
| patches_build | pass | Applied in the usb3-20261227 image; USB 3.0 0014, MSI-X and U-Boot dc1sw1 accounted for | Armbian image manifest dated 2026-12-27 |
| image_verify | pass | PASS=37 WARN=0 FAIL=0; dpkg --audit clean | verify-image.sh, usb3-20261227 image (static) |
| image_boot | not_tested | First boot on the board has not been tested | usb3-20261227 image |
| drivers_selftest | pass | PASS=100 FAIL=0 WARN=0 | Unpacked a733-drivers 1.3.3 archive |
| drivers_smoke_live | pass | PASS=28 FAIL=0 WARN=0 | GPU/VPU/NPU/WiFi/BT + Frigate (reported in the 1.3.3 manifest) |
| drivers_media | pass | 52/52 (package manifest); 53/53 (original bench report) | mpv and VLC, dummy output; H.264 1080p/4K through /dev/cedar_dev |
| frigate_plugin | pass | YOLO26s: dog 0.913, truck 0.878, bicycle 0.722; detect_raw 57.9 ms | vivante.py plugin on .78, 640x640 |
| frigate_container | not_rerun | Full Docker run of 1.2.0 was not repeated; 1.1.0: PASS=20 FAIL=0 | Docker was not installed on the test board |

## Limitations

- Frigate 1.2.0 is the package version; upstream Frigate in the container is 0.18.2.
- A full Docker run of Frigate 1.2.0 was not performed; the plugin and models were validated.
- The VPU decodes H.264 only; HEVC is broken in libcedarc 2.0.0 and is disabled.
- 10-bit H.264 through the VPU is returned as 8-bit NV12 and is not bit-exact.
- NPU models target A733 (PID0X1000003B) and will not work on T527.
- 4 GiB RAM is sufficient for one Frigate pipeline but leaves little headroom.
- The packages do not touch the bootloader and do not fix A733 PCIe hardware quirks.
- The first boot of the usb3-20261227 image on the board has not been tested.

## Notes

- File sizes are in bytes.
- SHA256SUMS covers the archives attached to the GitHub Release.
- The ready Armbian image is available on OTA; its SHA-256 is in the manifest.
- The patches target Armbian main accce43ec; another revision may require rebasing.
- Third-party binary packages and models are distributed under their owners' licenses; see README and NOTICE inside the archives.

## Sources

| Component | Version |
|---|---|
| [Armbian build](https://github.com/armbian/build) | `accce43ec5cff7337e84c8df44fe2834d49c70ab` |
| [linux-orangepi](https://github.com/orangepi-xunlong/linux-orangepi) | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| [rk-rootfs-build](https://github.com/orangepi-xunlong/rk-rootfs-build) | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` |
| [jonas5/orangepi-4pro-armbian](https://github.com/jonas5/orangepi-4pro-armbian) | `5a91c44bedc5c3b9a4c231b62997dea1dd2dc2fc` |
| [Radxa AWNPU Model Zoo](https://dl.radxa.com/cubie/allwinner-model-zoo.tar.gz) | `v0.9.0` |
| [frigate_npu_vivante](https://github.com/unnamedwild-ux/frigate_npu_vivante) | `unnamedwild-ux/frigate_npu_vivante` |
| [Frigate container](https://ghcr.io/blakeblackshear/frigate) | `ghcr.io/blakeblackshear/frigate:stable (0.18.2)` |
