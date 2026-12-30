# Orange Pi 4 Pro / Allwinner A733 — Armbian, drivers, Frigate NPU and VPU media

[Русский](README.md) | [English](README.en.md)

An open collection of materials for the **Orange Pi 4 Pro** based on Allwinner
A733 (`sun60iw2`): Armbian kernel and U-Boot patches, GPU/VPU/NPU/Wi-Fi drivers,
**Frigate + NPU** integration, and the **ffmpeg / mpv / VLC** media stack with
the hardware H.264 decoder `h264_cedar`.

This repository contains the detailed documentation, manifests, and unpacked
patches. Binary archives are published under **Releases**; the ready system image is in the [OTA](https://ota.7geo7.ru/a733/) section.

| | |
|---|---|
| **Release** | [v2026.12.26](https://github.com/arkeston/orangepi4pro/releases/tag/v2026.12.26) |
| **Mirror / OTA** | [ota.7geo7.ru/a733](https://ota.7geo7.ru/a733/) |
| **Platform** | Orange Pi 4 Pro, Allwinner A733 (`sun60iw2`), arm64 |
| **Kernel** | `6.6.98-vendor-sun60iw2` |
| **Base image** | Armbian `main` `accce43ec` (2026-12-08) |
| **Ready image** | [USB 3.0, 2026-12-27](https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz) · 1.42 GB · [OTA](https://ota.7geo7.ru/a733/) |

## Release contents

| Component | Version | Archive | Size | SHA-256 (prefix / suffix) |
|---|---|---|---:|---|
| Armbian patches | 2026-12-09 | `op4pro-main-patches-2026-12-09.tar.gz` | 46,637 B | `45403a32…a74695` |
| A733 drivers | 1.3.3 | `a733-drivers-1.3.3.tar.gz` | 95,939,868 B | `7051b612…81a9a5` |
| Frigate NPU | 1.2.0 | `frigate-a733-npu-1.2.0.tar.gz` | 19,554,554 B | `2e66f868…017800` |
| Media / ffmpeg-cedar | 1.2.0 | `a733-ffmpeg-cedar-1.2.0.tar.gz` | 31,170,104 B | `5070fa93…e09107` |

Full checksums, download URLs, and technical details are in
[MANIFEST.en.md](MANIFEST.en.md) and [MANIFEST.en.json](MANIFEST.en.json).

> **Important:** “Frigate 1.2.0” is the version of the
> `frigate-a733-npu` installation package, not the upstream Frigate version.
> The Docker image used inside is
> `ghcr.io/blakeblackshear/frigate:stable` (Frigate 0.18.2).

## Platform

| Parameter | Value |
|---|---|
| SoC | Allwinner A733 (`sun60iw2`), arm64 |
| CPU | 2× Cortex-A76 + 6× Cortex-A55 |
| GPU | Imagination PowerVR B-Series BXM-4-64 MC1, DDK 24.2 |
| NPU | VeriSilicon VIP9000 / VIPLite 2.0.3.2-AW-2024-08-30 |
| VPU | CedarC, `libcedarc` 2.0.0 |
| Wi-Fi/BT | AIC8800D80 |
| Tested RAM | 4 GiB |
| Tested OS | Armbian 26.11.0-trunk, Debian 13 trixie |

## 1. Armbian patches

**Archive:** `op4pro-main-patches-2026-12-09.tar.gz`  
**Base:** Armbian `main` `accce43ec5cff7337e84c8df44fe2834d49c70ab` (2026-12-08)  
**Kernel:** `6.6.98-vendor-sun60iw2`

The archive contains:

- `kernel/` — patches `0001`–`0013`, the `CVE-2026-98432` fix, and
  `tools-libbpf-const-next-path-gcc15.patch`;
- `u-boot/` — M.2 `dc1sw1` power enable and the HDMI PLL fix;
- `userpatches/` — `extensions/a733.sh`, `customize-image.sh`, and the
  `sun60iw2` family configuration.

Key patches:

- **0013** — `pci-sunxi-rc-allow-msi-x-on-internal-msi-controller`: MSI-X for
  the internal PCIe controller. Required by NVMe drives that only support MSI-X
  (notably Intel Optane M10 and Samsung PM9B1).
- **U-Boot 0001** — enables the M.2 3.3 V rail through `dc1sw1`.
- **U-Boot 0003** — correct PLL calculation for the HDMI top PHY.

The unpacked patches are available for review under
[patches/](patches/op4pro-main-patches/). The archive does not contain an OS
image and is not intended for installation on a running board: it is a build
and audit input for Armbian.

### USB 3.0 — patch 0014 (2026-12-26)

**File:** [`0014-a733-usb3-superspeed.patch`](patches/a733-usb3/0014-a733-usb3-superspeed.patch) ·
[download from Release](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/0014-a733-usb3-superspeed.patch)  
**SHA-256:** `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015`  
**Base:** vendor `linux-orangepi` `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f`,
kernel `6.6.98-vendor-sun60iw2`

Backported **A733 USB 3.0 v2** series (2026-11-30). It is included in the
2026-12-27 image; it is not part of the 2026-12-09 archive and is published separately. The patch enables the USB
clocks (`usb_sys_ahb`, `msi_lite`, `mbus_msilite2`, `usb_u3_utmi`,
`usb_u2_pipe`), turns on U2 PIPE and U3 UTMI in the combophy, calls
`phy_calibrate()` after the xHCI reset, and adds the
`xhci-w1c-port-change-quirk` for SuperSpeed.

Tested on Orange Pi 4 Pro on 2026-12-26: USB 3.0 SuperSpeed Plus Gen 2x1,
Netac is detected at `10000M` over UAS, 512 MiB read at about 212 MB/s.
Installation and details: [patches/a733-usb3/README.md](patches/a733-usb3/README.md).

### U-Boot — patch 0004 (2026-12-30)

**File:** [`0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch`](patches/op4pro-main-patches/u-boot/0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch)  
**SHA-256:** `291073c0649ce56f1678579efacd6fc76d99699c0d75fc9bc23532c0a5d8e686`  
**Base:** vendor `u-boot-orangepi`, branch `v2018.05-sun60iw2`, commit
`b791be842935b27268ae3d00e943a9075495f30a`

**Upstream PR:** https://github.com/orangepi-xunlong/u-boot-orangepi/pull/26

On a normal boot U-Boot no longer rewrites the SPI `boot_param`: the
`update_boot_param()` call in `sunxi_spi.c` and `sunxi_spif.c` is kept only
for USB/card product modes. The vendor write rebuilt the 2048-byte block
from scratch, dropped `chipid`/`boot0_checksum`, and could erase the boot0
copy at `0x3f000`; the next boot0 printed `boot param - magic error` and
spent about 5 s retraining DRAM. The SPI tuning in RAM is kept; only the
flash write is skipped.

Tested on Orange Pi 4 Pro (A733) over three boots without SD: `boot_param`
stayed valid, there were no magic or SPI write errors, and `DRAM ...` →
`Training result` was 0.137 s. Added on 2026-12-30; it is not part of the
`op4pro-main-patches-2026-12-09.tar.gz` archive published on 2026-12-09.

## 2. A733 drivers — 1.3.3

**Archive:** `a733-drivers-1.3.3.tar.gz`  
**Size:** 95,939,868 B (91.5 MiB)  
**Self-test:** `PASS=100 FAIL=0 WARN=0`

The archive includes:

| Subsystem | Contents |
|---|---|
| GPU | PowerVR DDK 24.2: Vulkan 1.3.277, OpenCL 3.0, GLES 3.2, `pvrsrvkm.ko` and module sources |
| VPU | `libcedarc` 2.0.0, GStreamer OMX (12 elements), `libAWIspApi` 602 |
| NPU | VIPLite 2.0.3: `libNBGlinker`, `libVIPhal`, `vpm_run`, YOLOv5 |
| Wi-Fi/BT | AIC8800D80 firmware, `brcm_patchram_plus`, `hciattach_opi` |
| Chromium | ANGLE-Vulkan, a separate profile, launchers |
| ffmpeg-cedar | `ffmpeg` 7.1.5 CLI with `h264_cedar`, plus shared libraries for mpv/VLC |
| Frigate | Frigate NPU 1.2.0, YOLOv5s / YOLO11s / YOLO26s models, test RTSP |
| Media | `--media`: `mpv`/`VLC` with `h264_cedar` through a private FFmpeg build |

### Installation

```bash
curl -fLO https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz
curl -fLO https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz.sha256
sha256sum -c a733-drivers-1.3.3.tar.gz.sha256

tar -xzf a733-drivers-1.3.3.tar.gz
cd a733-drivers

bash self-test.sh                 # archive validation
sudo ./install.sh --dry-run       # installation plan
sudo ./install.sh --all --desktop --chromium --ffmpeg --media
sudo ./smoke-test.sh
```

Useful flags:

```bash
sudo ./install.sh --ffmpeg                 # ffmpeg-cedar only
sudo ./install.sh --media                  # mpv/VLC with h264_cedar
sudo ./install.sh --frigate                # Frigate, YOLOv5s by default
sudo ./install.sh --frigate --frigate-model=yolo26s
sudo ./install.sh --frigate-rtsp='rtsp://user:pass@IP:554/stream'
sudo ./install.sh --all --desktop --chromium --ffmpeg --media --no-apt
```

The installer **does not touch SPI-NOR, the bootloader, or the kernel** and
does not run `apt upgrade`. Frigate requires at least 15 GB of free space and
internet access to pull the Docker image.

## 3. Frigate + NPU — 1.2.0

**Archive:** `frigate-a733-npu-1.2.0.tar.gz`  
**Frigate core:** `ghcr.io/blakeblackshear/frigate:stable` (0.18.2)  
**NPU:** VIPLite 2.0.3.2-AW-2024-08-30, device `/dev/vipcore`

The package installs the Frigate Docker container, the `vivante.py` plugin,
NBG models, and a test RTSP stream. The models target
`VIP9000NANODI_PLUS_PID0X1000003B` (A733). Models built for T527 or other chips
will not work.

| Model | File | Quantization | `vip_run_network` | `detect_raw` | COCO mAP |
|---|---|---:|---:|---:|---:|
| YOLOv5s | `yolov5s_rt_uint8_a733.nb` | uint8 | 24.3 ms | 38.2 ms | 37.4 |
| YOLO11s | `yolo11s_6_uint8_a733.nb` | uint8 | 34.1 ms | 60.7 ms | 47.0 |
| YOLO26s | `yolo26s_6_pcq_a733.nb` | PCQ | 37.8 ms | 57.9 ms | 48.6 |

Measured on an Orange Pi 4 Pro (192.168.120.78) at 640×640. On `dog.jpg`,
YOLO26s produced `dog 0.913`, `truck 0.878`, and `bicycle 0.722`.

### Installation

```bash
tar -xzf frigate-a733-npu-1.2.0.tar.gz
cd frigate-a733-npu

sudo ./install.sh --test                  # test stream on :8555
sudo ./install.sh --model yolo26s --test
sudo ./install.sh --rtsp 'rtsp://user:pass@192.168.1.50:554/stream'
sudo ./install.sh --cedar-ffmpeg /root/a733-drivers/ffmpeg-cedar/bin/ffmpeg --test
```

Updating an existing installation without losing cameras:

```bash
sudo ./install.sh --force --keep-config --model yolo26s \
  --cedar-ffmpeg /root/a733-drivers/ffmpeg-cedar/bin/ffmpeg
```

UI: `http://<board-ip>:5000`. Validation:

```bash
sudo /opt/frigate-a733/scripts/self-test.sh /opt/frigate-a733
curl -s http://127.0.0.1:5000/api/stats | python3 -m json.tool
```

**Validation status:** the 1.2.0 plugin and models were tested on the board; a
full Docker run of 1.2.0 was not repeated because Docker was not installed on
the test board. The 1.1.0 container self-test reported `PASS=20 FAIL=0`. VPU
decoding was not re-tested for 1.2.0; the integration code is unchanged.

## 4. Media / ffmpeg-cedar — 1.2.0

**Archive:** `a733-ffmpeg-cedar-1.2.0.tar.gz`  
**CLI:** ffmpeg 7.1.5 with the `h264_cedar` decoder  
**For mpv/VLC:** a private build of shared FFmpeg 7.1.6 libraries

Install through the combined driver installer:

```bash
sudo ./install.sh --ffmpeg    # CLI ffmpeg-cedar
sudo ./install.sh --media     # mpv/VLC with h264_cedar
```

Or use the standalone archive:

```bash
tar -xzf a733-ffmpeg-cedar-1.2.0.tar.gz
cd ffmpeg-cedar-1.2.0
sudo ./install-ffmpeg-cedar.sh
sudo ./install-media-cedar.sh
```

Usage:

```bash
ffmpeg-cedar -c:v h264_cedar -i in.mp4 -c:v libx264 -preset veryfast out.mp4
mpv film.mkv          # H.264 -> VPU; other codecs use software decoding
vlc film.mkv
H264_CEDAR=0 mpv film.mkv   # fall back to the system FFmpeg
mpv-sw film.mkv             # explicit software path
vlc-sw film.mkv
```

The installer creates `/usr/local/bin/{mpv,vlc,mpv-cedar,vlc-cedar,mpv-sw,vlc-sw}`
and the “mpv (VPU H.264)” / “VLC (VPU H.264)” launchers. The system
`libavcodec` is not replaced: the private libraries live in
`/opt/ffmpeg-cedar/lib` and are selected only by the wrappers.

Checking that a player actually uses the VPU:

```bash
mpv --msg-level=vd=v,ffmpeg=v --vo=null --ao=null --frames=5 film.mkv 2>&1 | grep -i cedar
vlc-cedar --intf dummy --vout=dummy --aout=dummy --play-and-exit film.mkv &
sleep 2; ls -l /proc/*/fd/* 2>/dev/null | grep cedar_dev
```

Limitations:

- only **H.264** is decoded in hardware; HEVC is broken in `libcedarc` 2.0.0
  and is disabled;
- 10-bit H.264 is decoded by the VPU into 8-bit NV12 and is not bit-exact; use
  `mpv-sw` / `vlc-sw` or `H264_CEDAR=0` for an exact 10-bit path;
- mpv/VLC use the VPU for H.264 only; other codecs remain software;
- `--media` requires `/dev/cedar_dev*` and an installed `libcedarc`.

## Recommended base image

An Armbian image suitable for the first microSD boot (includes USB 3.0):

```text
Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz
size: 1,424,949,764 B
SHA-256: e3992d540993ce952a8dbd596714ddb4bdc23a938cb727db53eedc92524ab110
```

It is available on [OTA](https://ota.7geo7.ru/a733/); the GitHub release does not include the image
because of its size. The image applies patches `0001`–`0014` (including USB 3.0),
MSI-X, U-Boot `dc1sw1`, and the `a733` extension; on first boot `firstboot`
installs `a733-drivers 1.3.3` (Chromium ANGLE-Vulkan, ffmpeg-cedar, mpv/VLC).
Frigate 1.2.0 is bundled in the drivers archive but must be enabled manually.
Static image check: `PASS=37 WARN=0 FAIL=0`, `dpkg --audit` clean. The first boot
of this exact image on the board has not been tested; USB 3.0 (patch 0014) was
validated on the live board.

## Verifying checksums

Download the archives and `SHA256SUMS` into one directory, then run:

```bash
sha256sum -c SHA256SUMS
```

Full values:

```text
45403a32441ffa26ec68db273be9db84fbda5f0e74118a86f6b1b40415a74695  op4pro-main-patches-2026-12-09.tar.gz
7051b6123a0c02ee05badb627e21dc2e54614ae0e01cf9992509495e0381a9a5  a733-drivers-1.3.3.tar.gz
2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800  frigate-a733-npu-1.2.0.tar.gz
5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107  a733-ffmpeg-cedar-1.2.0.tar.gz
```

## Sources and reproducibility

| Source | Version / commit |
|---|---|
| Armbian `main` | `accce43ec5cff7337e84c8df44fe2834d49c70ab` |
| `linux-orangepi` | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| `u-boot-orangepi` | `b791be842935b27268ae3d00e943a9075495f30a` (`v2018.05-sun60iw2`) |
| `rk-rootfs-build` | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` |
| `jonas5` (Armbian OP4Pro) | `5a91c44bedc5c3b9a4c231b62997dea1dd2dc2fc` |
| Radxa AWNPU Model Zoo | v0.9.0 |
| `frigate_npu_vivante` | `unnamedwild-ux/frigate_npu_vivante` (MIT) |

## Limitations

- The packages do not replace the bootloader and do not fix A733 PCIe hardware
  quirks; NVMe requires a matching image/U-Boot and the MSI-X patch.
- A full Docker test of Frigate 1.2.0 was not performed; see the Frigate section.
- 4 GiB of RAM is sufficient for one Frigate pipeline but leaves little headroom.
- HEVC is not supported by the VPU decoder in this `libcedarc` version.
- Binary archives and models are distributed under their respective owners'
  licenses; see `README` and `NOTICE` inside the archives.

## Links

- [Release v2026.12.26](https://github.com/arkeston/orangepi4pro/releases/tag/v2026.12.26)
- [Orange Pi 4 Pro / A733 OTA](https://ota.7geo7.ru/a733/)
- [Manifest RU](MANIFEST.ru.md) · [Manifest EN](MANIFEST.en.md)
- [JSON RU](MANIFEST.ru.json) · [JSON EN](MANIFEST.en.json)
