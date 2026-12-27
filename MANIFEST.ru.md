# Orange Pi 4 Pro / Allwinner A733 — Armbian, драйверы, Frigate NPU и VPU media — Релиз v2026.12.26

[Русский](MANIFEST.ru.md) | [English](MANIFEST.en.md)

**Кратко** Патчи Armbian, драйверы A733, интеграция Frigate + NPU и медиастек ffmpeg / mpv / VLC с h264_cedar для Orange Pi 4 Pro.

- **Репозиторий:** https://github.com/arkeston/orangepi4pro
- **Релиз:** https://github.com/arkeston/orangepi4pro/releases/tag/v2026.12.26
- **OTA:** https://ota.7geo7.ru/a733/
- **Дата:** 2026-12-26 (образ 2026-12-27)
- **Платформа:** Orange Pi 4 Pro / Allwinner A733 (sun60iw2) / arm64
- **Ядро:** 6.6.98-vendor-sun60iw2

## Состав и особенности

- Патчи ядра 0001–0013, U-Boot dc1sw1 и HDMI PLL, расширение a733.
- USB 3.0: патч 0014 для vendor-ядра 6.6.98 (отдельный файл, добавлен 26.12.2026; входит в образ 2026-12-27).
- Образ 2026-12-27 для microSD: ядро 0001–0014, USB 3.0, MSI-X, a733 extension и драйверы 1.3.3 через firstboot.
- Драйверы A733 1.3.3: GPU/VPU/NPU/WiFi, Chromium, ffmpeg-cedar, mpv/VLC и Frigate 1.2.0.
- Frigate NPU 1.2.0: модели YOLOv5s, YOLO11s и YOLO26s; Frigate core 0.18.2 в Docker.
- Media 1.2.0: аппаратный H.264 h264_cedar в ffmpeg, mpv и VLC.

## Артефакт

| Компонент | Версия | Файл | Размер | SHA-256 |
|---|---:|---|---:|---|
| Патчи Armbian | 2026-12-09 | [op4pro-main-patches-2026-12-09.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/op4pro-main-patches-2026-12-09.tar.gz) | 46637 B | `45403a32441ffa26ec68db273be9db84fbda5f0e74118a86f6b1b40415a74695` |
| Драйверы A733 | 1.3.3 | [a733-drivers-1.3.3.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz) | 95939868 B | `7051b6123a0c02ee05badb627e21dc2e54614ae0e01cf9992509495e0381a9a5` |
| Frigate + NPU | 1.2.0 | [frigate-a733-npu-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/frigate-a733-npu-1.2.0.tar.gz) | 19554554 B | `2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800` |
| Media / ffmpeg-cedar | 1.2.0 | [a733-ffmpeg-cedar-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-ffmpeg-cedar-1.2.0.tar.gz) | 31170104 B | `5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107` |

### USB 3.0 — патч 0014 (2026-12-26)

Портированная серия A733 USB 3.0 v2 для vendor-ядра `6.6.98-vendor-sun60iw2`;
в архив 0001–0013 не входит; входит в готовый образ 2026-12-27.

- **Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/0014-a733-usb3-superspeed.patch
- **Исходник:** https://github.com/arkeston/orangepi4pro/blob/main/patches/a733-usb3/0014-a733-usb3-superspeed.patch
- **SHA-256:** `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015`
- **Размер:** 10747 B
- **Проверено:** Orange Pi 4 Pro, USB 3.0 SuperSpeed Plus Gen 2x1, Netac `10000M`,
  UAS, чтение 512 MiB около 212 МБ/с.

### Патчи Armbian — 2026-12-09

Исходный набор патчей для сборки и аудита образа Armbian main accce43ec: ядро 6.6.98-vendor-sun60iw2, U-Boot, MSI-X и расширение a733.

- **Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/op4pro-main-patches-2026-12-09.tar.gz
- **Зеркало OTA:** https://ota.7geo7.ru/a733/op4pro-main-patches-2026-12-09.tar.gz
- **SHA-256:** `45403a32441ffa26ec68db273be9db84fbda5f0e74118a86f6b1b40415a74695`
- **Размер:** 46637 B

**Состав и особенности:**

- Ядро: 0001–0013, fix-CVE-2026-98432, tools-libbpf-const-next-path-gcc15.
- 0013 включает MSI-X для sunxi PCIe (Optane M10, Samsung PM9B1).
- U-Boot: питание M.2 через dc1sw1 и расчёт PLL HDMI top PHY.
- userpatches: extensions/a733.sh, customize-image.sh, family sun60iw2.

_Архив не содержит образ системы; распакованные патчи лежат в каталоге patches/op4pro-main-patches/._

**Детали:** Armbian `accce43ec5cff7337e84c8df44fe2834d49c70ab`; kernel `6.6.98-vendor-sun60iw2`; 15 kernel files; 2 U-Boot patches; unpacked: `patches/op4pro-main-patches/`.

### Драйверы A733 — 1.3.3

Единый офлайн-архив драйверов и прикладных пакетов для уже установленной Armbian. Включает GPU, VPU, NPU, WiFi/BT, Chromium, ffmpeg-cedar, mpv/VLC и Frigate 1.2.0.

- **Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-drivers-1.3.3.tar.gz
- **Зеркало OTA:** https://ota.7geo7.ru/a733/a733-drivers-1.3.3.tar.gz
- **SHA-256:** `7051b6123a0c02ee05badb627e21dc2e54614ae0e01cf9992509495e0381a9a5`
- **Размер:** 95939868 B

**Состав и особенности:**

- GPU PowerVR DDK 24.2: Vulkan 1.3.277, OpenCL 3.0, GLES 3.2, pvrsrvkm.ko.
- VPU libcedarc 2.0.0 и GStreamer OMX (12 элементов).
- NPU VIPLite 2.0.3: libNBGlinker, libVIPhal, vpm_run.
- WiFi/BT AIC8800D80, Chromium ANGLE-Vulkan, ffmpeg-cedar, media, Frigate 1.2.0.
- Флаг --media ставит mpv/VLC с h264_cedar; флаг --frigate-model выбирает модель.

_Установщик не трогает SPI-NOR, загрузчик и ядро; для Frigate нужно не менее 15 ГБ свободного места._

**Детали:** self-test `PASS=100 FAIL=0 WARN=0`; install `sudo ./install.sh --all --desktop --chromium --ffmpeg --media`; test `sudo ./smoke-test.sh`; Frigate `1.2.0`, media `1.2.0`.

### Frigate + NPU — 1.2.0

Установочный пакет 1.2.0 для Frigate (Docker, upstream 0.18.2) с кастомным детектором Vivante VIP9000, NBG-моделями YOLOv5s / YOLO11s / YOLO26s, тестовым RTSP и поддержкой VPU-декода.

- **Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/frigate-a733-npu-1.2.0.tar.gz
- **Зеркало OTA:** https://ota.7geo7.ru/a733/frigate-a733-npu-1.2.0.tar.gz
- **SHA-256:** `2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800`
- **Размер:** 19554554 B

**Состав и особенности:**

- Плагин vivante.py через ctypes и VIPLite 2.0.
- YOLO11s: DFL-голова; YOLO26s: direct-box без DFL.
- Тестовый RTSP на :8555 и проверка dog / car / bicycle.
- Модели собраны для VIP9000NANODI_PLUS_PID0X1000003B (A733).

_1.2.0 — версия пакета, а не upstream Frigate. Полный Docker-прогон 1.2.0 не повторялся; для 1.1.0 self-test контейнера PASS=20 FAIL=0._

**Детали:** Frigate core `0.18.2`; NPU `VIPLite 2.0.3.2-AW-2024-08-30`; models: yolov5s, yolo11s, yolo26s; select `--model yolov5s|yolo11s|yolo26s`.

### Media / ffmpeg-cedar — 1.2.0

ffmpeg-cedar 1.2.0: CLI ffmpeg 7.1.5 с h264_cedar и отдельная сборка shared-библиотек FFmpeg 7.1.6 для mpv/VLC. Системный libavcodec не заменяется.

- **Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2026.12.26/a733-ffmpeg-cedar-1.2.0.tar.gz
- **Зеркало OTA:** https://ota.7geo7.ru/a733/a733-ffmpeg-cedar-1.2.0.tar.gz
- **SHA-256:** `5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107`
- **Размер:** 31170104 B

**Состав и особенности:**

- Аппаратный H.264-декодер h264_cedar через /dev/cedar_dev.
- Обёртки mpv, vlc, mpv-cedar, vlc-cedar, mpv-sw, vlc-sw.
- H264_CEDAR=0 — откат на системный FFmpeg.
- HEVC отключён; H.264 10-bit декодируется в 8-bit NV12 не bit-exact.

_H.264 1080p и 4K проверены; VPU использует /dev/cedar_dev, остальные кодеки идут программно._

**Детали:** CLI ffmpeg `7.1.5`; shared FFmpeg `7.1.6`; decoder `h264_cedar`; libs `/opt/ffmpeg-cedar/lib`; wrappers mpv, vlc, mpv-cedar, vlc-cedar, mpv-sw, vlc-sw.

## Базовый образ

- **Файл:** `Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz`
- **Размер:** 1424949764 B
- **SHA-256:** `e3992d540993ce952a8dbd596714ddb4bdc23a938cb727db53eedc92524ab110`
- **Ядро:** `6.6.98-vendor-sun60iw2` (патчи 0001–0014, USB 3.0)
- **OTA:** https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_usb3-20261227.img.xz
- **Манифест образа:** https://ota.7geo7.ru/a733/op4pro-image-usb3-20261227.json

Рекомендуемый образ для первой загрузки с microSD; в GitHub Release не включён из-за размера и доступен на OTA. Firstboot ставит `a733-drivers 1.3.3` (Chromium ANGLE-Vulkan, ffmpeg-cedar, mpv/VLC); Frigate 1.2.0 лежит в архиве драйверов и включается вручную. Статическая проверка: `PASS=37 WARN=0 FAIL=0`, `dpkg --audit` пуст. Первая загрузка именно этого образа на плате не выполнялась; USB 3.0 (0014) проверен на живой плате.

## Проверка

| Компонент | Статус | Результат | Что проверено |
|---|---|---|---|
| patches_build | pass | Применены в образе usb3-20261227; USB 3.0 0014, MSI-X и U-Boot dc1sw1 учтены | Манифест образа Armbian от 2026-12-27 |
| image_verify | pass | PASS=37 WARN=0 FAIL=0; dpkg --audit пуст | verify-image.sh, образ usb3-20261227 (статически) |
| image_boot | not_tested | Первая загрузка на плате не выполнялась | Образ usb3-20261227 |
| drivers_selftest | pass | PASS=100 FAIL=0 WARN=0 | Распакованный архив a733-drivers 1.3.3 |
| drivers_smoke_live | pass | PASS=28 FAIL=0 WARN=0 | GPU/VPU/NPU/WiFi/BT + Frigate (указано в манифесте 1.3.3) |
| drivers_media | pass | 52/52 (пакетный манифест); 53/53 (исходный отчёт стенда) | mpv и VLC, dummy-вывод; H.264 1080p/4K — /dev/cedar_dev |
| frigate_plugin | pass | YOLO26s: dog 0.913, truck 0.878, bicycle 0.722; detect_raw 57.9 мс | Плагин vivante.py на .78, 640×640 |
| frigate_container | not_rerun | Полный Docker-прогон 1.2.0 не повторялся; 1.1.0: PASS=20 FAIL=0 | На тестовой плате не был установлен Docker |

## Ограничения

- Frigate 1.2.0 — версия пакета; upstream Frigate в контейнере — 0.18.2.
- Полный Docker-прогон Frigate 1.2.0 не выполнялся; проверены плагин и модели.
- VPU декодирует только H.264; HEVC в libcedarc 2.0.0 сломан и отключён.
- H.264 10-bit через VPU отдаётся как 8-bit NV12 и не является bit-exact.
- NPU-модели привязаны к A733 (PID0X1000003B), на T527 не подойдут.
- 4 GiB RAM достаточно для одного контура Frigate, но без большого запаса.
- Пакеты не трогают загрузчик и не исправляют аппаратные особенности PCIe A733.
- Первая загрузка именно образа usb3-20261227 на плате не проверялась.

## Примечания

- Размеры файлов указаны в байтах.
- Контрольные суммы в SHA256SUMS относятся к архивам из GitHub Release.
- Готовый образ Armbian доступен на OTA; его SHA-256 указан в манифесте.
- Патчи рассчитаны на Armbian main accce43ec; для другой ревизии может потребоваться перебазирование.
- Сторонние бинарные пакеты и модели распространяются по лицензиям правообладателей; см. README и NOTICE в архивах.

## Источники

| Компонент | Версия |
|---|---|
| [Armbian build](https://github.com/armbian/build) | `accce43ec5cff7337e84c8df44fe2834d49c70ab` |
| [linux-orangepi](https://github.com/orangepi-xunlong/linux-orangepi) | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| [rk-rootfs-build](https://github.com/orangepi-xunlong/rk-rootfs-build) | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` |
| [jonas5/orangepi-4pro-armbian](https://github.com/jonas5/orangepi-4pro-armbian) | `5a91c44bedc5c3b9a4c231b62997dea1dd2dc2fc` |
| [Radxa AWNPU Model Zoo](https://dl.radxa.com/cubie/allwinner-model-zoo.tar.gz) | `v0.9.0` |
| [frigate_npu_vivante](https://github.com/unnamedwild-ux/frigate_npu_vivante) | `unnamedwild-ux/frigate_npu_vivante` |
| [Frigate container](https://ghcr.io/blakeblackshear/frigate) | `ghcr.io/blakeblackshear/frigate:stable (0.18.2)` |
