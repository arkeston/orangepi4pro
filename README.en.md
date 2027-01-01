# Orange Pi 4 Pro / Allwinner A733 — Armbian, drivers, U-Boot and media stack

[Русский](README.md) | [English](README.en.md)

Open materials for **Orange Pi 4 Pro** (Allwinner A733 / `sun60iw2`): Armbian
kernel and U-Boot patches, GPU/VPU/NPU/WiFi drivers, **Frigate + NPU**, the
**ffmpeg / mpv / VLC** stack with hardware `h264_cedar`, and a standalone
U-Boot update package.

| | |
|---|---|
| **Release** | [v2027.01.01](https://github.com/arkeston/orangepi4pro/releases/tag/v2027.01.01) |
| **Mirror / OTA** | [ota.7geo7.ru/a733](https://ota.7geo7.ru/a733/) |
| **Platform** | Orange Pi 4 Pro, Allwinner A733 (`sun60iw2`), arm64 |
| **Kernel** | `6.6.98-vendor-sun60iw2` |
| **Base image** | Armbian `main` `1683d47ab24e04b15ae5461ddf0f3237652b20dc` (2027-01-01) |
| **Image** | [hdmi-20270101](https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz) · 1.51 GB |

## What changed in 2027.01.01

* Rebuilt on Armbian main `1683d47a`: upstream patches `0001`–`0025`, our
  renumbered `0026` (USB 3.0) and `0027` (HDMI HPD), U-Boot
  `0001`/`0003`/`0004`, `a733 extension` and `a733-drivers 1.4.0`.
* **HDMI HPD (0027, formerly 0015):** `_sunxi_drv_hdmi_hpd_plugout()` no longer
  disables the HDMI output directly. A short HPD disconnect/reconnect cannot
  leave DRM with `driver output: off`; output is disabled by `atomic_disable`
  only when the disconnect is actually handled. Live-tested after a kernel-only
  install and reboot (short HPD; lightdm greeter): the output stayed on and X
  reports `HDMI-1`.
* **a733-drivers 1.4.0:** `--media` installs `vlc-plugin-samba` for `smb://`;
  the archive includes kernel patch files 0026/0027 for reference. Self-test:
  `PASS=102 FAIL=0`.
* **U-Boot:** `op4pro-uboot-20270101.tar.gz` contains `boot_package.fex`, a safe
  update script and instructions. The 2027-01-01 rebuild reproduced the tested
  board image byte-for-byte.
* **Kernel package:** for existing installations,
  `op4pro-kernel-6.6.98-20270101.tar.gz` contains the new image, DTB, headers
  and installer; it includes 0027 and does not touch SPI.

## Release contents

| Component | Version | Archive | Size | SHA-256 |
|---|---|---:|---:|---|
| Armbian patches | 2027-01-01 | `op4pro-main-patches-2027-01-01.tar.gz` | 64,826 B | `cb10576c…55c3be9` |
| A733 drivers | 1.4.0 | `a733-drivers-1.4.0.tar.gz` | 95,941,885 B | `8b2efaed…1baaaf` |
| Kernel driver package | 6.6.98-20270101 | `op4pro-kernel-6.6.98-20270101.tar.gz` | 41,968,350 B | `f18b4eb9…ba49588` |
| U-Boot | 2018.07-HFIX1+ | `op4pro-uboot-20270101.tar.gz` | 1,380,545 B | `493cfdc7…63c44` |
| Frigate NPU | 1.2.0 | `frigate-a733-npu-1.2.0.tar.gz` | 19,554,554 B | `2e66f868…017800` |
| Media / ffmpeg-cedar | 1.2.0 | `a733-ffmpeg-cedar-1.2.0.tar.gz` | 31,170,104 B | `5070fa93…e09107` |

Full checksums and details: [MANIFEST.en.md](MANIFEST.en.md) and
[MANIFEST.en.json](MANIFEST.en.json). The image is available on OTA and in the GitHub Release; its hash and
composition are in `op4pro-image-hdmi-20270101.json`.

## 1. Armbian patches

**Archive:** `op4pro-main-patches-2027-01-01.tar.gz`  
**Base:** Armbian main `1683d47a` (2027-01-01)  
**Kernel:** `6.6.98-vendor-sun60iw2` (`linux-orangepi` `2ac08e8c`)

The archive has kernel patches `0001`–`0025` from upstream, `fix-CVE-2026-98432`,
`tools-libbpf-const-next-path-gcc15`, our `0026` (USB 3.0) and `0027` (HDMI
HPD); U-Boot `0001`/`0003`/`0004`; and the `a733` userpatches.

Key patches:

- **0013** — MSI-X for sunxi PCIe (Optane M10, Samsung PM9B1);
- **0014** — reset/retrain the PCIe endpoint on every boot;
- **0015** — USB0 host mode (USB 2.0 of the blue port);
- **0016–0025** — DP/eDP, ASoC and thermal fixes for A733;
- **0026** — USB 3.0 SuperSpeed (formerly 0014);
- **0027** — HDMI HPD (formerly 0015).

Unpacked patches are in [patches/op4pro-main-patches/](patches/op4pro-main-patches/).

### HDMI HPD — patch 0027

**File:** [`0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch`](patches/hdmi-hpd/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch)  
**SHA-256:** `1543a9fe1ae0e1ccb50854040eface6b02e69564dcf963132a36ea1da13e4aee`

The HPD disconnect handler is only a notification; it must not call
`_sunxi_drv_hdmi_disable()`. Otherwise a short disconnect/reconnect can escape
X's notice, KMS keeps the CRTC enabled and never calls `atomic_enable`.

Live-tested on Orange Pi 4 Pro after installing the kernel package
`op4pro-kernel-6.6.98-20270101.tar.gz` and rebooting (2027-01-01, 20:35 UTC):
a short HPD (`hpd_mask` `0x10` → `0x11` → `0`, 0.35 s pauses) did not turn the
output off — `driver output` stayed `on`, and X reports
`HDMI-1 connected primary 1360x768`. The test was on the lightdm greeter; an
active XFCE session and a long disconnect were not tested. The
`hdmi-20270101` image itself has not been first-booted.

### USB 3.0 — patch 0026

**Files:** [`0026-a733-usb3-superspeed.patch`](patches/a733-usb3/0026-a733-usb3-superspeed.patch)
(new main) · [`0014-a733-usb3-superspeed.patch`](patches/a733-usb3/0014-a733-usb3-superspeed.patch)
(old main)  
**SHA-256:** `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015`

Tested: USB 3.0 SuperSpeed Plus Gen 2x1, Netac `10000M`, UAS, about 212 MB/s.

## 2. U-Boot 2018.07 — package 20270101

**Archive:** `op4pro-uboot-20270101.tar.gz`  
**SHA-256:** `493cfdc71945b2dc1c79cb844f5c8caf9280b485b8d20c81323bda6a26663c44`  
**`boot_package.fex`:** 1,392,640 B, sha256 `00acb6e1…42733ad`  
**Base:** `u-boot-orangepi` `b791be84` (`v2018.05-sun60iw2`)

Patches `0001`, `0003`, `0004` are applied. The 2027-01-01 build is identical
to the image verified on the board on 2026-12-30. The archive contains
`boot_package.fex`, `u-boot.fex`, the patches, defconfig, README and
`install-uboot.sh`: it checks the 16 MiB SPI size and sha256, backs up the whole
SPI, erases 22 64-KiB blocks at `0x40000`, writes, reads back and verifies.
`boot0` is not touched.

```bash
tar -xzf op4pro-uboot-20270101.tar.gz
cd op4pro-uboot-20270101
sudo ./install-uboot.sh --check
sudo ./install-uboot.sh
```

After three successful boots, the old workaround service
`op4pro-bootparam-repair.service` can be disabled. PR for 0004:
<https://github.com/orangepi-xunlong/u-boot-orangepi/pull/26> (open).

## 3. A733 drivers — 1.4.0

**Archive:** `a733-drivers-1.4.0.tar.gz`  
**SHA-256:** `8b2efaed59d59655eb9045e90f0af766504aa7ae7d247020613f09a4b01baaaf`  
**Self-test:** `PASS=102 FAIL=0 WARN=0`

Includes GPU PowerVR DDK 24.2, `libcedarc` 2.0.0 + OMX, VIPLite 2.0.3,
AIC8800D80 WiFi/BT, Chromium ANGLE-Vulkan, `ffmpeg-cedar`, mpv/VLC with
`h264_cedar`, Frigate 1.2.0 (YOLOv5s/YOLO11s/YOLO26s), and `vlc-plugin-samba`
for SMB in VLC. Patches 0026/0027 are included under `patches/` for reference;
the installer does not change the kernel.

```bash
curl -fLO https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-drivers-1.4.0.tar.gz
curl -fLO https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-drivers-1.4.0.tar.gz.sha256
sha256sum -c a733-drivers-1.4.0.tar.gz.sha256
tar -xzf a733-drivers-1.4.0.tar.gz && cd a733-drivers
bash self-test.sh
sudo ./install.sh --dry-run
sudo ./install.sh --all --desktop --chromium --ffmpeg --media
sudo ./smoke-test.sh
```

Self-test and `--dry-run` were also run on the board.

## 4. Kernel driver package — 6.6.98-20270101

**Archive:** `op4pro-kernel-6.6.98-20270101.tar.gz`  
**Size / SHA-256:** 41,968,350 B / `f18b4eb91ea19a491a850a1fdc40d827b1d41b8a8a744a08c4f214b0bba49588`

For existing installations: `linux-image`, `linux-dtb`, `linux-headers` with
patches `0001`–`0027` (including HDMI 0027 and USB 3.0 0026) and
`install-kernel.sh`. The script backs up `/boot` and
`/lib/modules/6.6.98-vendor-sun60iw2`, installs the packages, holds them with
`apt-mark` and does not reboot or touch SPI.

Live-tested on Orange Pi 4 Pro on 2027-01-01: the kernel-only install and reboot
completed, and a short HPD cycle did not turn HDMI off (details in the HDMI HPD
section).

```bash
tar -xzf op4pro-kernel-6.6.98-20270101.tar.gz
cd op4pro-kernel-6.6.98-20270101
sudo ./install-kernel.sh --check
sudo ./install-kernel.sh
```

## 5. Frigate + NPU and media

* **Frigate NPU 1.2.0** — `frigate-a733-npu-1.2.0.tar.gz`
  (sha256 `2e66f868…017800`): Frigate 0.18.2 in Docker, `vivante.py`, models
  YOLOv5s/YOLO11s/YOLO26s, test RTSP `:8555`.
* **Media / ffmpeg-cedar 1.2.0** — `a733-ffmpeg-cedar-1.2.0.tar.gz`
  (sha256 `5070fa93…e09107`): ffmpeg 7.1.5 with `h264_cedar` and shared FFmpeg
  7.1.6 libraries for mpv/VLC.

Both archives are in the same release. Frigate 1.2.0 is bundled in
`a733-drivers 1.4.0` but is not enabled automatically: it needs Docker, network
and about 15 GB of free space.

## Recommended image

```text
Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz
size: 1509154080 B
SHA-256: e5c1935284762776352bceb0d90faacfaf3f325e9ae8f06cdd452b014fb2a0ee
```

Available on [OTA](https://ota.7geo7.ru/a733/). It includes Armbian main
`1683d47a`, kernel 6.6.98 with patches `0001`–`0027`, U-Boot
`0001`/`0003`/`0004`, MSI-X, USB 3.0, HDMI HPD, `a733 extension` and
`a733-drivers 1.4.0` via firstboot. Static check: `PASS=38 WARN=0 FAIL=0`, `dpkg --audit`
clean. First boot of this exact image was not performed; HDMI patch 0027 was
checked separately after a kernel-only install and reboot (short HPD; lightdm
greeter). An active XFCE session, long disconnect and first boot of the image
itself were not tested.

## Checksums

```bash
sha256sum -c SHA256SUMS
```

The image and its `.sha256` are on OTA; the hashes above are in `SHA256SUMS`
and `MANIFEST.en.md`.

## Sources

| Source | Version / commit |
|---|---|
| Armbian `main` | `1683d47ab24e04b15ae5461ddf0f3237652b20dc` |
| `linux-orangepi` | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| `u-boot-orangepi` | `b791be842935b27268ae3d00e943a9075495f30a` |
| `rk-rootfs-build` | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` (head `dbb47d73` checked, not adopted) |
| `jonas5/orangepi-4pro-armbian` | `5a91c44b` (deprecated; successor repo checked) |
| Radxa AWNPU Model Zoo | v0.9.0 |
| `frigate_npu_vivante` | `unnamedwild-ux/frigate_npu_vivante` (MIT) |

## Limitations

- First boot of `hdmi-20270101` was not tested. The kernel with HDMI 0027 was
  tested separately after a kernel-only install and reboot (short HPD; lightdm
  greeter); an active XFCE session and a long disconnect were not tested.
- U-Boot updates only `boot_package`; it does not contain the modified `boot0`.
  Do not use it on another board/SPI layout.
- `a733-drivers` does not change the kernel; use the new image or kernel package
  to install 0027 on an existing system.
- Frigate 1.2.0 is the package version; upstream Frigate in Docker is 0.18.2.
  The full 1.2.0 Docker test was not repeated.
- VPU decodes H.264 only; HEVC is disabled; 10-bit H.264 is output as 8-bit
  NV12, not bit-exact.
- NPU models target A733 (PID0X1000003B). 4 GiB RAM is sufficient for one
  Frigate instance without much headroom.
- Third-party binaries and models are distributed under their owners' licenses.

## Links

- [Release v2027.01.01](https://github.com/arkeston/orangepi4pro/releases/tag/v2027.01.01)
- [OTA Orange Pi 4 Pro / A733](https://ota.7geo7.ru/a733/)
- [Manifest RU](MANIFEST.ru.md) · [Manifest EN](MANIFEST.en.md)
- [JSON RU](MANIFEST.ru.json) · [JSON EN](MANIFEST.en.json)
