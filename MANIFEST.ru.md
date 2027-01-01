# Orange Pi 4 Pro / Allwinner A733 — Armbian, драйверы, U-Boot и медиастек — Релиз v2027.01.01

[Русский](MANIFEST.ru.md) | [English](MANIFEST.en.md)

**Кратко** Патчи Armbian, драйверы A733, kernel-пакет, U-Boot, Frigate NPU и медиастек ffmpeg/mpv/VLC с h264_cedar.

- **Репозиторий:** https://github.com/arkeston/orangepi4pro
- **Релиз:** https://github.com/arkeston/orangepi4pro/releases/tag/v2027.01.01
- **OTA:** https://ota.7geo7.ru/a733/
- **Дата:** 2027-01-01
- **Платформа:** Orange Pi 4 Pro / Allwinner A733 (sun60iw2) / arm64
- **Ядро:** 6.6.98-vendor-sun60iw2

## Состав и особенности

- Образ hdmi-20270101 на Armbian main 1683d47 + kernel 0001–0027; HDMI HPD 0027 и USB 3.0 0026.
- a733-drivers 1.4.0: vlc-plugin-samba, self-test PASS=102; патчи 0026/0027 включены.
- U-Boot 0001/0003/0004, проверенный boot_package.fex и скрипт install-uboot.sh.
- Kernel-пакет 6.6.98-20270101 для существующих систем содержит 0027.
- USB 3.0 0026 проверен на живой плате; HDMI 0027 проверен после kernel-only установки и перезагрузки (short HPD; lightdm greeter).

## Артефакты

| Компонент | Версия | Файл | Размер | SHA-256 |
|---|---:|---|---:|---|
| Патчи Armbian | 2027-01-01 | [op4pro-main-patches-2027-01-01.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-main-patches-2027-01-01.tar.gz) | 64826 | `cb10576cb3816f3c961ede32f78c567c62fbdd4e329817c92e0d689bf55c3be9` |
| Драйверы A733 | 1.4.0 | [a733-drivers-1.4.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-drivers-1.4.0.tar.gz) | 95941885 | `8b2efaed59d59655eb9045e90f0af766504aa7ae7d247020613f09a4b01baaaf` |
| Kernel-драйвер 6.6.98 | 6.6.98-20270101 | [op4pro-kernel-6.6.98-20270101.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-kernel-6.6.98-20270101.tar.gz) | 41968350 | `f18b4eb91ea19a491a850a1fdc40d827b1d41b8a8a744a08c4f214b0bba49588` |
| U-Boot | 2018.07-Sb791-P502d-HFIX1+ | [op4pro-uboot-20270101.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-uboot-20270101.tar.gz) | 1380545 | `493cfdc71945b2dc1c79cb844f5c8caf9280b485b8d20c81323bda6a26663c44` |
| Frigate + NPU | 1.2.0 | [frigate-a733-npu-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/frigate-a733-npu-1.2.0.tar.gz) | 19554554 | `2e66f868ad72ad9eef6c4d86a5214f893e866ebb98242804979cb43b03017800` |
| Media / ffmpeg-cedar | 1.2.0 | [a733-ffmpeg-cedar-1.2.0.tar.gz](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-ffmpeg-cedar-1.2.0.tar.gz) | 31170104 | `5070fa930dc3d80725b26ac71574d380b61a7f04b10511d398b18e5b99e09107` |
| Патч USB 3.0 | 0026 | [0026-a733-usb3-superspeed.patch](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0026-a733-usb3-superspeed.patch) | 10747 | `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015` |
| Патч HDMI HPD | 0027 | [0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch](https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch) | 1165 | `1543a9fe1ae0e1ccb50854040eface6b02e69564dcf963132a36ea1da13e4aee` |

## Базовый образ

- **Файл:** `Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz`
- **Размер:** 1509154080 B
- **SHA-256:** `e5c1935284762776352bceb0d90faacfaf3f325e9ae8f06cdd452b014fb2a0ee`
- **Ядро:** `6.6.98-vendor-sun60iw2`
- **Armbian main:** `1683d47ab24e04b15ae5461ddf0f3237652b20dc` (2027-01-01)
- **OTA:** https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz
- **Манифест образа:** https://ota.7geo7.ru/a733/op4pro-image-hdmi-20270101.json

Рекомендуемый образ для первой загрузки с microSD; доступен на OTA и в GitHub Release. Включает kernel 0001–0027, U-Boot 0001/0003/0004, HDMI HPD 0027, USB 3.0 0026, a733 extension; firstboot ставит a733-drivers 1.4.0. Первая загрузка на плате не проверялась.

## Патчи Armbian

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-main-patches-2027-01-01.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/op4pro-main-patches-2027-01-01.tar.gz

Набор патчей для сборки и аудита образа Armbian main 1683d47: kernel 6.6.98, U-Boot 0001/0003/0004, пользовательские 0026/0027 и a733 userpatches.

**Детали:** Armbian `1683d47ab24e04b15ae5461ddf0f3237652b20dc`; kernel `6.6.98-vendor-sun60iw2`; 29 kernel patches; 3 U-Boot patches.

## Драйверы A733 — 1.4.0

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-drivers-1.4.0.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/a733-drivers-1.4.0.tar.gz

Офлайн-архив драйверов и прикладных пакетов для уже установленной Armbian: GPU, VPU, NPU, WiFi/BT, Chromium, ffmpeg-cedar, mpv/VLC, Frigate 1.2.0. В 1.4.0 добавлен vlc-plugin-samba и патчи 0026/0027 в patches/.

**Детали:** self-test `PASS=102 FAIL=0 WARN=0`; kernel patches 0026 and 0027 included under `patches/`.

## Kernel-драйвер — 6.6.98-20270101

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-kernel-6.6.98-20270101.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/op4pro-kernel-6.6.98-20270101.tar.gz

Обновление ядра для существующей системы: linux-image, linux-dtb, linux-headers с патчами 0001–0027 (включая HDMI HPD 0027) и install-kernel.sh. Не перезагружает плату и не трогает SPI.

**Детали:** `linux-image`, `linux-dtb`, `linux-headers`; patches 0001–0027; reboots: false; touches SPI: false.

## U-Boot — 2018.07-HFIX1+

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/op4pro-uboot-20270101.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/op4pro-uboot-20270101.tar.gz

boot_package.fex с патчами 0001 dc1sw1, 0003 HDMI PLL и 0004 SPI boot_param, скрипт install-uboot.sh и инструкция. Обновляет только boot_package по 0x40000.

**Детали:** boot_package sha256 `00acb6e172d4e867c49725af713bf94ab7a72e346e42e43b37949d86142733ad`; base `u-boot-orangepi b791be84 v2018.05-sun60iw2`; PR https://github.com/orangepi-xunlong/u-boot-orangepi/pull/26.

## Frigate + NPU — 1.2.0

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/frigate-a733-npu-1.2.0.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/frigate-a733-npu-1.2.0.tar.gz

Установочный пакет Frigate 1.2.0 с NPU-детектором Vivante, YOLOv5s/YOLO11s/YOLO26s и VPU-декодом.

## Media / ffmpeg-cedar — 1.2.0

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/a733-ffmpeg-cedar-1.2.0.tar.gz  
**OTA:** https://ota.7geo7.ru/a733/a733-ffmpeg-cedar-1.2.0.tar.gz

ffmpeg-cedar 1.2.0: CLI ffmpeg 7.1.5 с h264_cedar и shared FFmpeg 7.1.6 для mpv/VLC.

## Патч USB 3.0 — 0026

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0026-a733-usb3-superspeed.patch  
**OTA:** https://ota.7geo7.ru/a733/0026-a733-usb3-superspeed.patch

USB 3.0 SuperSpeed для vendor 6.6.98 (0026 в новом main).

## Патч HDMI HPD — 0027

**Скачать:** https://github.com/arkeston/orangepi4pro/releases/download/v2027.01.01/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch  
**OTA:** https://ota.7geo7.ru/a733/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch

Не выключать HDMI-выход в hpd_plugout (0027 в новом main).

## Проверка

| Проверка | Статус | Результат | Область |
|---|---|---|---|
| patches_build | pass | Патчи 0001–0027 применены чисто на 2ac08e8c; U-Boot 0001/0003/0004 | Проверка git apply на чистом дереве |
| image_verify | pass | PASS=38 WARN=0 FAIL=0 | verify-image.sh, образ hdmi-20270101 (статически) |
| image_boot | not_tested | Первая загрузка на плате не выполнялась | Образ hdmi-20270101 |
| drivers_selftest | pass | PASS=102 FAIL=0 WARN=0 | Распакованный архив a733-drivers 1.4.0; прогон на плате |
| drivers_dry_run | pass | install.sh --dry-run --media --no-apt: код 0 | Orange Pi 4 Pro, 01.01.2027 |
| uboot_board_check | pass | Скрипт --check прочитал SPI; sha256 совпал | Orange Pi 4 Pro 01.01.2027; запись не нужна |
| usb3_live | pass | Netac 10000M, UAS, ~212 МБ/с | Патч 0014 на живой плате; в новом main тот же патч 0026 |
| hdmi_hpd_live_kernel | pass | driver output=on после hpd_mask 0x10→0x11→0; нет atomic disable; X: HDMI-1 connected | Orange Pi 4 Pro; kernel-пакет + перезагрузка 01.01.2027 20:35 UTC; lightdm greeter; full image не загружался |
| frigate_container | not_rerun | Полный Docker-прогон 1.2.0 не повторялся; 1.1.0 PASS=20 | На плате не было Docker |

## Ограничения

- Первая загрузка образа hdmi-20270101 на плате не проверялась; ядро с 0027 проверено отдельно.
- HDMI 0027 проверен после kernel-only установки и перезагрузки; проверка была на lightdm greeter, активная XFCE-сессия и длинный disconnect не проверялись.
- U-Boot-пакет не содержит пропатченный boot0 и обновляет только boot_package.
- a733-drivers не меняет ядро: для 0027 на существующей системе нужен kernel-пакет или новый образ.
- Frigate 1.2.0 — версия пакета; полный Docker-прогон 1.2.0 не повторялся.
- VPU декодирует только H.264; HEVC отключён; 10-bit H.264 идёт как 8-bit NV12.
- NPU-модели привязаны к A733; 4 GiB RAM достаточно для одного Frigate без большого запаса.
- Патчи рассчитаны на Armbian main 1683d47; для другой ревизии может потребоваться перебазирование.

## Примечания

- Размеры файлов указаны в байтах.
- Контрольные суммы в SHA256SUMS относятся к ассетам GitHub Release.
- Образ Armbian доступен на OTA; его SHA-256 указан в base_image.
- 0026 и 0027 — перенумерация наших 0014 и 0015 после upstream-патчей 0014–0025 Armbian main.
- Проверены upstream-ветки: linux-orangepi 2ac08e8c без изменений; rk-rootfs head dbb47d73 не применён; jonas5 репозиторий deprecated.
- Сторонние бинарные пакеты и модели распространяются по лицензиям правообладателей.

## Источники

| Компонент | Версия |
|---|---|
| [Armbian build](https://github.com/armbian/build) | `1683d47ab24e04b15ae5461ddf0f3237652b20dc` |
| [linux-orangepi](https://github.com/orangepi-xunlong/linux-orangepi) | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| [u-boot-orangepi](https://github.com/orangepi-xunlong/u-boot-orangepi) | `b791be842935b27268ae3d00e943a9075495f30a` |
| [rk-rootfs-build](https://github.com/orangepi-xunlong/rk-rootfs-build) | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` |
| [jonas5/orangepi-4pro-armbian](https://github.com/jonas5/orangepi-4pro-armbian) | `5a91c44bedc5c3b9a4c231b62997dea1dd2dc2fc` |
| [Radxa AWNPU Model Zoo](https://dl.radxa.com/cubie/allwinner-model-zoo.tar.gz) | `v0.9.0` |
| [frigate_npu_vivante](https://github.com/unnamedwild-ux/frigate_npu_vivante) | `unnamedwild-ux/frigate_npu_vivante` |
| [Frigate container](https://ghcr.io/blakeblackshear/frigate) | `ghcr.io/blakeblackshear/frigate:stable (0.18.2)` |
