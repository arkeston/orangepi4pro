# Orange Pi 4 Pro / Allwinner A733 — Armbian, драйверы, Frigate NPU и VPU media

[Русский](README.md) | [English](README.en.md)

Открытый набор материалов для **Orange Pi 4 Pro** на Allwinner A733 (`sun60iw2`):
патчи ядра и U-Boot для Armbian, драйверы GPU/VPU/NPU/WiFi, интеграция
**Frigate + NPU** и медиастек **ffmpeg / mpv / VLC** с аппаратным H.264-декодером
`h264_cedar`.

В репозитории лежат подробное описание, манифесты и распакованные патчи.
Бинарные архивы опубликованы в **Releases**; готовый образ системы — в разделе [OTA](https://ota.7geo7.ru/a733/).

| | |
|---|---|
| **Релиз** | [v2026.12.26](https://github.com/arkeston/orangepi4pro/releases/tag/v2026.12.26) |
| **Зеркало / OTA** | [ota.7geo7.ru/a733](https://ota.7geo7.ru/a733/) |
| **Платформа** | Orange Pi 4 Pro, Allwinner A733 (`sun60iw2`), arm64 |
| **Ядро** | `6.6.98-vendor-sun60iw2` |
| **Базовый образ** | Armbian `main` `accce43ec` (2026-12-08) |
| **Готовый образ** | [USB 3.0, 2026-12-27](https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz) · 1,42 ГБ · [OTA](https://ota.7geo7.ru/a733/) |

## Состав релиза

| Компонент | Версия | Архив | Размер | SHA-256 (начало / конец) |
|---|---|---|---:|---|
| Патчи Armbian | 2026-12-09 | `op4pro-main-patches-2026-12-09.tar.gz` | 46 637 Б | `45403a32…a74695` |
| Драйверы A733 | 1.3.3 | `a733-drivers-1.3.3.tar.gz` | 95 939 868 Б | `7051b612…81a9a5` |
| Frigate NPU | 1.2.0 | `frigate-a733-npu-1.2.0.tar.gz` | 19 554 554 Б | `2e66f868…017800` |
| Media / ffmpeg-cedar | 1.2.0 | `a733-ffmpeg-cedar-1.2.0.tar.gz` | 31 170 104 Б | `5070fa93…e09107` |

Полные контрольные суммы, ссылки на скачивание и технические детали —
в [MANIFEST.ru.md](MANIFEST.ru.md) и [MANIFEST.ru.json](MANIFEST.ru.json).

> **Важно:** «Frigate 1.2.0» здесь — версия установочного пакета
> `frigate-a733-npu`, а не версия upstream Frigate. Внутри используется
> Docker-образ `ghcr.io/blakeblackshear/frigate:stable` (Frigate 0.18.2).

## Платформа

| Параметр | Значение |
|---|---|
| SoC | Allwinner A733 (`sun60iw2`), arm64 |
| CPU | 2× Cortex-A76 + 6× Cortex-A55 |
| GPU | Imagination PowerVR B-Series BXM-4-64 MC1, DDK 24.2 |
| NPU | VeriSilicon VIP9000 / VIPLite 2.0.3.2-AW-2024-08-30 |
| VPU | CedarC, `libcedarc` 2.0.0 |
| Wi-Fi/BT | AIC8800D80 |
| Проверенная память | 4 GiB |
| Проверенная ОС | Armbian 26.11.0-trunk, Debian 13 trixie |

## 1. Патчи Armbian

**Архив:** `op4pro-main-patches-2026-12-09.tar.gz`  
**База:** Armbian `main` `accce43ec5cff7337e84c8df44fe2834d49c70ab` (2026-12-08)  
**Ядро:** `6.6.98-vendor-sun60iw2`

Архив содержит:

- `kernel/` — патчи `0001`–`0013`, исправление `CVE-2026-98432` и
  `tools-libbpf-const-next-path-gcc15.patch`;
- `u-boot/` — питание M.2 `dc1sw1` и исправление HDMI PLL;
- `userpatches/` — `extensions/a733.sh`, `customize-image.sh` и конфигурация
  family `sun60iw2`.

Ключевые патчи:

- **0013** — `pci-sunxi-rc-allow-msi-x-on-internal-msi-controller`: MSI-X для
  встроенного PCIe-контроллера. Нужен для NVMe, которые работают только через
  MSI-X (в частности, Intel Optane M10 и Samsung PM9B1).
- **U-Boot 0001** — включает питание M.2 3.3 В через `dc1sw1`.
- **U-Boot 0003** — корректный расчёт PLL HDMI top PHY.

Распакованные патчи для просмотра лежат в [patches/](patches/op4pro-main-patches/).
Архив не содержит образ системы и не предназначен для установки на уже
работающую плату: это набор для сборки и аудита образа Armbian.

### USB 3.0 — патч 0014 (26.12.2026)

**Файл:** [`0014-a733-usb3-superspeed.patch`](patches/a733-usb3/0014-a733-usb3-superspeed.patch) ·
[скачать из Release](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/0014-a733-usb3-superspeed.patch)  
**SHA-256:** `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015`  
**База:** vendor `linux-orangepi` `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f`,
ядро `6.6.98-vendor-sun60iw2`

Портированная серия **A733 USB 3.0 v2** от 30.11.2026. Входит в готовый образ
2026-12-27; в архив от 2026-12-09 не входит и опубликована отдельно. Патч поднимает USB-клоки (`usb_sys_ahb`,
`msi_lite`, `mbus_msilite2`, `usb_u3_utmi`, `usb_u2_pipe`), включает U2 PIPE и
U3 UTMI в combophy, добавляет `phy_calibrate()` после сброса xHCI и квирк
`xhci-w1c-port-change-quirk` для SuperSpeed.

Проверено на Orange Pi 4 Pro 26.12.2026: USB 3.0 SuperSpeed Plus Gen 2x1,
Netac определяется как `10000M`, UAS, чтение 512 MiB — около 212 МБ/с.
Подробности и установка: [patches/a733-usb3/README.md](patches/a733-usb3/README.md).

### U-Boot — патч 0004 (30.12.2026)

**Файл:** [`0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch`](patches/op4pro-main-patches/u-boot/0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch)  
**SHA-256:** `291073c0649ce56f1678579efacd6fc76d99699c0d75fc9bc23532c0a5d8e686`  
**База:** vendor `u-boot-orangepi`, ветка `v2018.05-sun60iw2`, коммит
`b791be842935b27268ae3d00e943a9075495f30a`

**PR в vendor U-Boot:** https://github.com/orangepi-xunlong/u-boot-orangepi/pull/26

На обычной загрузке U-Boot больше не перезаписывает SPI `boot_param`:
в `sunxi_spi.c` и `sunxi_spif.c` вызов `update_boot_param()` оставлен
только для product-режимов USB/card. Штатная запись пересобирала
2048-байтовый блок с нуля, теряла `chipid`/`boot0_checksum` и могла затереть
boot0-копию по `0x3f000`; следующий boot0 писал `boot param - magic error`
и снова тратил около 5 с на тренировку DRAM. Тренировка SPI в RAM
сохраняется, запрещена только запись во флеш.

Проверено на Orange Pi 4 Pro (A733) тремя загрузками без SD: `boot_param`
остаётся валидным, ошибок magic и SPI-записи нет, `DRAM ...` →
`Training result` — 0.137 с. Патч добавлен 30.12.2026; в архив
`op4pro-main-patches-2026-12-09.tar.gz` он не входит, архив опубликован
2026-12-09.

## 2. Драйверы A733 — 1.3.3

**Архив:** `a733-drivers-1.3.3.tar.gz`  
**Размер:** 95 939 868 Б (91,5 MiB)  
**Self-test:** `PASS=100 FAIL=0 WARN=0`

В одном архиве собраны:

| Подсистема | Что внутри |
|---|---|
| GPU | PowerVR DDK 24.2: Vulkan 1.3.277, OpenCL 3.0, GLES 3.2, `pvrsrvkm.ko` и исходники модуля |
| VPU | `libcedarc` 2.0.0, GStreamer OMX (12 элементов), `libAWIspApi` 602 |
| NPU | VIPLite 2.0.3: `libNBGlinker`, `libVIPhal`, `vpm_run`, YOLOv5 |
| Wi-Fi/BT | firmware AIC8800D80, `brcm_patchram_plus`, `hciattach_opi` |
| Chromium | ANGLE-Vulkan, отдельный профиль, ярлыки |
| ffmpeg-cedar | CLI `ffmpeg` 7.1.5 с `h264_cedar` и общие библиотеки для mpv/VLC |
| Frigate | Frigate NPU 1.2.0, модели YOLOv5s / YOLO11s / YOLO26s, тестовый RTSP |
| Media | `--media`: `mpv`/`VLC` с `h264_cedar` через отдельный FFmpeg |

### Установка

```bash
curl -fLO https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz
curl -fLO https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz.sha256
sha256sum -c a733-drivers-1.3.3.tar.gz.sha256

tar -xzf a733-drivers-1.3.3.tar.gz
cd a733-drivers

bash self-test.sh                 # проверка архива
sudo ./install.sh --dry-run       # план установки
sudo ./install.sh --all --desktop --chromium --ffmpeg --media
sudo ./smoke-test.sh
```

Полезные флаги:

```bash
sudo ./install.sh --ffmpeg                 # только ffmpeg-cedar
sudo ./install.sh --media                  # mpv/VLC с h264_cedar
sudo ./install.sh --frigate                # Frigate, модель YOLOv5s по умолчанию
sudo ./install.sh --frigate --frigate-model=yolo26s
sudo ./install.sh --frigate-rtsp='rtsp://user:pass@IP:554/stream'
sudo ./install.sh --all --desktop --chromium --ffmpeg --media --no-apt
```

Установщик **не трогает SPI-NOR, загрузчик и ядро** и не делает `apt upgrade`.
Для Frigate требуется не менее 15 ГБ свободного места и доступ в интернет для
загрузки Docker-образа.

## 3. Frigate + NPU — 1.2.0

**Архив:** `frigate-a733-npu-1.2.0.tar.gz`  
**Frigate core:** `ghcr.io/blakeblackshear/frigate:stable` (0.18.2)  
**NPU:** VIPLite 2.0.3.2-AW-2024-08-30, устройство `/dev/vipcore`

Пакет ставит Docker-контейнер Frigate, плагин `vivante.py`, модели NBG и
тестовый RTSP-поток. Модели собраны для `VIP9000NANODI_PLUS_PID0X1000003B`
(A733). Модели для T527 и других чипов не подойдут.

| Модель | Файл | Квантование | `vip_run_network` | `detect_raw` | COCO mAP |
|---|---|---:|---:|---:|---:|
| YOLOv5s | `yolov5s_rt_uint8_a733.nb` | uint8 | 24,3 мс | 38,2 мс | 37,4 |
| YOLO11s | `yolo11s_6_uint8_a733.nb` | uint8 | 34,1 мс | 60,7 мс | 47,0 |
| YOLO26s | `yolo26s_6_pcq_a733.nb` | PCQ | 37,8 мс | 57,9 мс | 48,6 |

Измерения выполнены на Orange Pi 4 Pro (тестовая плата `192.168.120.78`), 640×640.
Для YOLO26s на `dog.jpg` получены детекции `dog 0.913`, `truck 0.878`,
`bicycle 0.722`.

### Установка

```bash
tar -xzf frigate-a733-npu-1.2.0.tar.gz
cd frigate-a733-npu

sudo ./install.sh --test                  # тестовый поток :8555
sudo ./install.sh --model yolo26s --test
sudo ./install.sh --rtsp 'rtsp://user:pass@192.168.1.50:554/stream'
sudo ./install.sh --cedar-ffmpeg /root/a733-drivers/ffmpeg-cedar/bin/ffmpeg --test
```

Обновление существующей установки без потери камер:

```bash
sudo ./install.sh --force --keep-config --model yolo26s \
  --cedar-ffmpeg /root/a733-drivers/ffmpeg-cedar/bin/ffmpeg
```

UI: `http://<ip-платы>:5000`. Проверка:

```bash
sudo /opt/frigate-a733/scripts/self-test.sh /opt/frigate-a733
curl -s http://127.0.0.1:5000/api/stats | python3 -m json.tool
```

**Статус проверки:** плагин и модели 1.2.0 проверены на плате; полный
Docker-прогон именно 1.2.0 не повторялся, потому что на тестовой плате не был
установлен Docker. Для 1.1.0 контейнерный self-test дал `PASS=20 FAIL=0`.
VPU-декод в 1.2.0 не перепроверялся; код интеграции не менялся.

## 4. Media / ffmpeg-cedar — 1.2.0

**Архив:** `a733-ffmpeg-cedar-1.2.0.tar.gz`  
**CLI:** ffmpeg 7.1.5 с декодером `h264_cedar`  
**Для mpv/VLC:** отдельная сборка shared-библиотек FFmpeg 7.1.6

Установка через общий установщик драйверов:

```bash
sudo ./install.sh --ffmpeg    # CLI ffmpeg-cedar
sudo ./install.sh --media     # mpv/VLC с h264_cedar
```

Либо из отдельного архива:

```bash
tar -xzf a733-ffmpeg-cedar-1.2.0.tar.gz
cd ffmpeg-cedar-1.2.0
sudo ./install-ffmpeg-cedar.sh
sudo ./install-media-cedar.sh
```

Использование:

```bash
ffmpeg-cedar -c:v h264_cedar -i in.mp4 -c:v libx264 -preset veryfast out.mp4
mpv film.mkv          # H.264 -> VPU, остальные кодеки программно
vlc film.mkv
H264_CEDAR=0 mpv film.mkv   # откат на системный FFmpeg
mpv-sw film.mkv             # явный программный вариант
vlc-sw film.mkv
```

Флаги установки создают `/usr/local/bin/{mpv,vlc,mpv-cedar,vlc-cedar,mpv-sw,vlc-sw}`
и ярлыки «mpv (VPU H.264)» / «VLC (VPU H.264)». Системный `libavcodec` не
заменяется: библиотеки лежат в `/opt/ffmpeg-cedar/lib` и подключаются только
обёртками.

Проверка, что плеер действительно использует VPU:

```bash
mpv --msg-level=vd=v,ffmpeg=v --vo=null --ao=null --frames=5 film.mkv 2>&1 | grep -i cedar
vlc-cedar --intf dummy --vout=dummy --aout=dummy --play-and-exit film.mkv &
sleep 2; ls -l /proc/*/fd/* 2>/dev/null | grep cedar_dev
```

Ограничения:

- аппаратно декодируется **H.264**; HEVC в `libcedarc` 2.0.0 сломан и отключён;
- H.264 10-bit декодируется VPU в 8-bit NV12 и не является bit-exact; для
  точного 10-bit используйте `mpv-sw` / `vlc-sw` или `H264_CEDAR=0`;
- mpv/VLC используют VPU только для H.264, остальные кодеки идут штатным
  программным путём;
- для `--media` нужны `/dev/cedar_dev*` и установленный `libcedarc`.

## Рекомендуемый базовый образ

Готовый образ Armbian для первой загрузки с microSD (включает USB 3.0):

```text
Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz
размер: 1 424 949 764 Б
SHA-256: e3992d540993ce952a8dbd596714ddb4bdc23a938cb727db53eedc92524ab110
```

Он доступен на [OTA](https://ota.7geo7.ru/a733/); в GitHub Release образ не включён из-за размера.
В образе применены патчи `0001`–`0014` (включая USB 3.0), MSI-X, U-Boot
`dc1sw1` и расширение `a733`; при первой загрузке `firstboot` устанавливает
`a733-drivers 1.3.3` (Chromium ANGLE-Vulkan, ffmpeg-cedar, mpv/VLC). Frigate 1.2.0
входит в архив драйверов, но включается вручную. Статическая проверка образа:
`PASS=37 WARN=0 FAIL=0`, `dpkg --audit` пуст. Первая загрузка именно этого образа
на плате не выполнялась; USB 3.0 (патч 0014) проверен на живой плате.

## Проверка контрольных сумм

Скачайте архивы и `SHA256SUMS` в один каталог, затем выполните:

```bash
sha256sum -c SHA256SUMS
```

Полные значения:

```text
45403a32441ffa26ec68db273be9db84fbda5f0e74118a86f6b1b40415a74695  op4pro-main-patches-2026-12-09.tar.gz
7051b6123a0c02ee05badb627e21dc2e54614ae0e01cf9992509495e0381a9a5  a733-drivers-1.3.3.tar.gz
2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800  frigate-a733-npu-1.2.0.tar.gz
5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107  a733-ffmpeg-cedar-1.2.0.tar.gz
```

## Источники и воспроизводимость

| Источник | Версия / коммит |
|---|---|
| Armbian `main` | `accce43ec5cff7337e84c8df44fe2834d49c70ab` |
| `linux-orangepi` | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| `u-boot-orangepi` | `b791be842935b27268ae3d00e943a9075495f30a` (`v2018.05-sun60iw2`) |
| `rk-rootfs-build` | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` |
| `jonas5` (Armbian OP4Pro) | `5a91c44bedc5c3b9a4c231b62997dea1dd2dc2fc` |
| Radxa AWNPU Model Zoo | v0.9.0 |
| `frigate_npu_vivante` | `unnamedwild-ux/frigate_npu_vivante` (MIT) |

## Ограничения

- Пакеты не заменяют загрузчик и не исправляют аппаратные особенности PCIe
  A733; для NVMe нужен согласованный образ/U-Boot и патч MSI-X.
- Полный Docker-прогон Frigate 1.2.0 не выполнялся; см. раздел Frigate.
- 4 GiB RAM достаточно для одного Frigate-контура, но без большого запаса.
- H.265/HEVC не поддерживается VPU-декодером в текущей версии `libcedarc`.
- Бинарные архивы и модели распространяются на условиях лицензий их
  правообладателей; см. `README` и `NOTICE` внутри архивов.

## Ссылки

- [Релиз v2026.12.26](https://github.com/arkeston/orangepi4pro/releases/tag/v2026.12.26)
- [OTA Orange Pi 4 Pro / A733](https://ota.7geo7.ru/a733/)
- [Манифест RU](MANIFEST.ru.md) · [Manifest EN](MANIFEST.en.md)
- [JSON RU](MANIFEST.ru.json) · [JSON EN](MANIFEST.en.json)
