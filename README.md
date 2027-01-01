# Orange Pi 4 Pro / Allwinner A733 — Armbian, драйверы, U-Boot и медиастек

[Русский](README.md) | [English](README.en.md)

Открытый набор материалов для **Orange Pi 4 Pro** на Allwinner A733 (`sun60iw2`):
патчи ядра и U-Boot для Armbian, драйверы GPU/VPU/NPU/WiFi, интеграция
**Frigate + NPU**, медиастек **ffmpeg / mpv / VLC** с аппаратным H.264-декодером
`h264_cedar` и отдельный U-Boot-пакет.

| | |
|---|---|
| **Релиз** | [v2027.01.01](https://github.com/arkeston/orangepi4pro/releases/tag/v2027.01.01) |
| **Зеркало / OTA** | [ota.7geo7.ru/a733](https://ota.7geo7.ru/a733/) |
| **Платформа** | Orange Pi 4 Pro, Allwinner A733 (`sun60iw2`), arm64 |
| **Ядро** | `6.6.98-vendor-sun60iw2` |
| **Базовый образ** | Armbian `main` `1683d47ab24e04b15ae5461ddf0f3237652b20dc` (2027-01-01) |
| **Готовый образ** | [hdmi-20270101](https://ota.7geo7.ru/a733/Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz) · 1.51 ГБ · [OTA](https://ota.7geo7.ru/a733/) |

## Что нового в 2027.01.01

* Образ пересобран на Armbian main `1683d47a` (2027-01-01): в нём upstream-патчи
  `0001`–`0025`, наши перенумерованные патчи `0026` (USB 3.0) и `0027`
  (HDMI HPD), U-Boot `0001`/`0003`/`0004` и `a733-drivers 1.4.0`.
* **HDMI HPD (0027, бывший 0015):** `_sunxi_drv_hdmi_hpd_plugout()` больше не
  выключает HDMI-выход вручную. Короткое отключение/подключение HPD не оставляет
  DRM-контроллер с `driver output: off`; выход гасит `atomic_disable`, когда
  disconnect действительно обработан. Проверено на плате после установки
  kernel-пакета и перезагрузки (short HPD; lightdm greeter): выход остался
  включён, X видит `HDMI-1`.
* **a733-drivers 1.4.0:** `--media` ставит `vlc-plugin-samba` для `smb://`;
  в архив добавлены ядерные патчи 0026/0027 для справки. Self-test:
  `PASS=102 FAIL=0`.
* **U-Boot:** опубликован `op4pro-uboot-20270101.tar.gz` с `boot_package.fex`,
  скриптом обновления и инструкцией. Сборка 01.01.2027 воспроизвела проверенный
  на плате образ байт-в-байт.
* **Kernel-пакет:** для уже установленных систем отдельно публикуется
  `op4pro-kernel-6.6.98-20270101.tar.gz` с ядром, DTB, headers и скриптом
  установки; он включает 0027 и не трогает SPI.

## Состав релиза

| Компонент | Версия | Архив | Размер | SHA-256 (начало / конец) |
|---|---|---|---:|---|
| Патчи Armbian | 2027-01-01 | `op4pro-main-patches-2027-01-01.tar.gz` | 64 826 Б | `cb10576c…55c3be9` |
| Драйверы A733 | 1.4.0 | `a733-drivers-1.4.0.tar.gz` | 95 941 885 Б | `8b2efaed…1baaaf` |
| Kernel-драйвер | 6.6.98-20270101 | `op4pro-kernel-6.6.98-20270101.tar.gz` | 41 968 350 Б | `f18b4eb9…ba49588` |
| U-Boot | 2018.07-HFIX1+ | `op4pro-uboot-20270101.tar.gz` | 1 380 545 Б | `493cfdc7…63c44` |
| Frigate NPU | 1.2.0 | `frigate-a733-npu-1.2.0.tar.gz` | 19 554 554 Б | `2e66f868…017800` |
| Media / ffmpeg-cedar | 1.2.0 | `a733-ffmpeg-cedar-1.2.0.tar.gz` | 31 170 104 Б | `5070fa93…e09107` |

Полные контрольные суммы, ссылки и технические детали — в
[MANIFEST.ru.md](MANIFEST.ru.md) и [MANIFEST.ru.json](MANIFEST.ru.json).
Готовый образ доступен на OTA и в GitHub Release; его SHA-256 и состав — в
`op4pro-image-hdmi-20270101.json`.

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
| ОС образа | Armbian 27.02.0-trunk, Debian 13 trixie |

## 1. Патчи Armbian

**Архив:** `op4pro-main-patches-2027-01-01.tar.gz`  
**База:** Armbian `main` `1683d47a` (2027-01-01)  
**Ядро:** `6.6.98-vendor-sun60iw2` (`linux-orangepi` `2ac08e8c`, без изменений)

Архив содержит:

- `kernel/` — upstream-патчи `0001`–`0025`, `fix-CVE-2026-98432`,
  `tools-libbpf-const-next-path-gcc15`, наши `0026` (USB 3.0) и `0027` (HDMI HPD);
- `u-boot/` — `0001` (питание M.2 `dc1sw1`), `0003` (HDMI PLL) и `0004`
  (не перезаписывать SPI `boot_param`);
- `userpatches/` — `extensions/a733.sh`, `customize-image.sh`, конфигурация
  family `sun60iw2` и U-Boot-патчи 0001/0004.

Ключевые патчи:

- **0013** — MSI-X для встроенного sunxi PCIe (Optane M10, Samsung PM9B1);
- **0014** — сброс/переобучение PCIe endpoint при каждой загрузке;
- **0015** — USB0 в host-режиме (USB 2.0 синего порта);
- **0016–0025** — DP/eDP, ASoC и thermal-исправления A733;
- **0026** — USB 3.0 SuperSpeed (бывший 0014);
- **0027** — HDMI HPD (бывший 0015).

Распакованные патчи — в [patches/op4pro-main-patches/](patches/op4pro-main-patches/).

### USB 3.0 — патч 0026

**Файлы:** [`0026-a733-usb3-superspeed.patch`](patches/a733-usb3/0026-a733-usb3-superspeed.patch)
(новый main) · [`0014-a733-usb3-superspeed.patch`](patches/a733-usb3/0014-a733-usb3-superspeed.patch)
(старый main)  
**SHA-256:** `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015`

Проверено на Orange Pi 4 Pro: USB 3.0 SuperSpeed Plus Gen 2x1, Netac `10000M`,
UAS, около 212 МБ/с.

### HDMI HPD — патч 0027

**Файл:** [`0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch`](patches/hdmi-hpd/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch)  
**SHA-256:** `1543a9fe1ae0e1ccb50854040eface6b02e69564dcf963132a36ea1da13e4aee`

Убирает `_sunxi_drv_hdmi_disable()` из `_sunxi_drv_hdmi_hpd_plugout()`:
HPD-переключение является уведомлением, а не командой выключения. Без этого
при коротком disconnect/reconnect X не успевал обработать событие, KMS считал
CRTC включённым и не делал `atomic_enable`, поэтому пропадал сигнал.

Проверено на Orange Pi 4 Pro после установки kernel-пакета
`op4pro-kernel-6.6.98-20270101.tar.gz` и перезагрузки (01.01.2027, 20:35 UTC):
короткий HPD (`hpd_mask` `0x10` → `0x11` → `0`, паузы 0,35 с) не выключил
выход — `driver output` остался `on`, X видит
`HDMI-1 connected primary 1360x768`. Проверка была на lightdm greeter;
активная XFCE-сессия и длинный disconnect не проверялись. First boot самого
образа `hdmi-20270101` не выполнялся.

## 2. U-Boot 2018.07 — пакет 20270101

**Архив:** `op4pro-uboot-20270101.tar.gz`  
**Размер:** 1 380 545 Б  
**SHA-256:** `493cfdc71945b2dc1c79cb844f5c8caf9280b485b8d20c81323bda6a26663c44`  
**`boot_package.fex`:** 1 392 640 Б, sha256 `00acb6e1…42733ad`  
**Основа:** vendor `u-boot-orangepi` `b791be84` (`v2018.05-sun60iw2`)

Применены `0001`, `0003`, `0004`; сборка 01.01.2027 совпала с проверенным на
плате образом 30.12.2026. В архиве — `boot_package.fex`, `u-boot.fex`, все три
патча, defconfig, README и безопасный `install-uboot.sh`: проверка размера SPI
и sha256, полный бэкап, стирание 22 блоков с `0x40000`, запись, readback и
сверка. `boot0` не затрагивается.

```bash
tar -xzf op4pro-uboot-20270101.tar.gz
cd op4pro-uboot-20270101
sudo ./install-uboot.sh --check
sudo ./install-uboot.sh
```

После трёх успешных перезагрузок старую службу-обход
`op4pro-bootparam-repair.service` можно отключить. PR патча 0004:
<https://github.com/orangepi-xunlong/u-boot-orangepi/pull/26> (открыт).

## 3. Драйверы A733 — 1.4.0

**Архив:** `a733-drivers-1.4.0.tar.gz`  
**Размер:** 95 941 885 Б  
**SHA-256:** `8b2efaed59d59655eb9045e90f0af766504aa7ae7d247020613f09a4b01baaaf`  
**Self-test:** `PASS=102 FAIL=0 WARN=0`

В одном архиве: GPU PowerVR DDK 24.2, VPU `libcedarc` 2.0.0 + OMX,
NPU VIPLite 2.0.3, WiFi/BT AIC8800D80, Chromium ANGLE-Vulkan, `ffmpeg-cedar`,
`mpv`/`VLC` с `h264_cedar`, Frigate 1.2.0 (YOLOv5s/YOLO11s/YOLO26s). В 1.4.0
добавлен `vlc-plugin-samba` для `smb://`; в `patches/` лежат 0026 и 0027.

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

Установщик **не трогает SPI, загрузчик и ядро**; патчи 0026/0027 в архиве —
для справки. Проверены self-test и `--dry-run` на плате.

## 4. Kernel-драйвер пакет — 6.6.98-20270101

**Архив:** `op4pro-kernel-6.6.98-20270101.tar.gz`  
**Размер / SHA-256:** 41 968 350 Б / `f18b4eb91ea19a491a850a1fdc40d827b1d41b8a8a744a08c4f214b0bba49588`

Для уже установленной системы: `linux-image`, `linux-dtb`, `linux-headers`
с патчами `0001`–`0027` (включая HDMI HPD 0027 и USB 3.0 0026) и
`install-kernel.sh`. Скрипт проверяет платформу, сохраняет `/boot` и
`/lib/modules/6.6.98-vendor-sun60iw2` в `/root/kernel-bak-*`, ставит пакеты,
удерживает их через `apt-mark hold` и **не перезагружает плату**. SPI не
затрагивается. Для чистой установки используйте новый образ.

Проверено на Orange Pi 4 Pro 01.01.2027: kernel-only установка и перезагрузка
прошли, короткий HPD-цикл не выключил HDMI (подробности — в разделе HDMI HPD).

```bash
tar -xzf op4pro-kernel-6.6.98-20270101.tar.gz
cd op4pro-kernel-6.6.98-20270101
sudo ./install-kernel.sh --check
sudo ./install-kernel.sh
```

## 5. Frigate + NPU и Media

- **Frigate NPU 1.2.0** — `frigate-a733-npu-1.2.0.tar.gz`
  (sha256 `2e66f868…017800`): Frigate 0.18.2 в Docker, плагин `vivante.py`,
  модели YOLOv5s/YOLO11s/YOLO26s, тестовый RTSP `:8555`.
- **Media / ffmpeg-cedar 1.2.0** — `a733-ffmpeg-cedar-1.2.0.tar.gz`
  (sha256 `5070fa93…e09107`): CLI ffmpeg 7.1.5 с `h264_cedar` и shared-библиотеки
  FFmpeg 7.1.6 для mpv/VLC.

Оба архива входят в тот же Release и доступны на OTA. Подробности — в
`MANIFEST.ru.md` и README внутри архивов. Frigate 1.2.0 уже включён в
`a733-drivers 1.4.0`, но не включается автоматически: нужны Docker, сеть и
около 15 ГБ свободного места.

## Рекомендуемый образ

```text
Armbian-unofficial_27.02.0-trunk_Orangepi4pro_trixie_vendor_6.6.98_xfce_desktop_hdmi-20270101.img.xz
размер: 1509154080 Б
SHA-256: e5c1935284762776352bceb0d90faacfaf3f325e9ae8f06cdd452b014fb2a0ee
```

Доступен на [OTA](https://ota.7geo7.ru/a733/). В образе: Armbian main
`1683d47a`, ядро 6.6.98 с патчами `0001`–`0027`, U-Boot `0001`/`0003`/`0004`,
MSI-X, USB 3.0, HDMI HPD, `a733 extension` и `a733-drivers 1.4.0` через
firstboot. Статическая проверка: `PASS=38 WARN=0 FAIL=0`, `dpkg --audit` пуст.
Первая загрузка именно этого образа на плате не выполнялась; ядро с патчем
0027 проверено отдельно после kernel-only установки и перезагрузки (короткий
HPD; lightdm greeter). Активная XFCE-сессия, длинный disconnect и first boot
самого образа не проверялись.

## Проверка контрольных сумм

```bash
sha256sum -c SHA256SUMS
```

Полные значения — в `SHA256SUMS` релиза и `MANIFEST.ru.md`. Образ и его
`.sha256` лежат на OTA.

## Источники

| Источник | Версия / коммит |
|---|---|
| Armbian `main` | `1683d47ab24e04b15ae5461ddf0f3237652b20dc` |
| `linux-orangepi` | `2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f` |
| `u-boot-orangepi` | `b791be842935b27268ae3d00e943a9075495f30a` (`v2018.05-sun60iw2`) |
| `rk-rootfs-build` | `7b6d78d4f5eaefd5456777fbea5057a0876e8f4d` (проверен head `dbb47d73`, не применён) |
| `jonas5/orangepi-4pro-armbian` | `5a91c44b` (deprecated; новый `jonas5/Allwinner-A733-kernel` проверен) |
| Radxa AWNPU Model Zoo | v0.9.0 |
| `frigate_npu_vivante` | `unnamedwild-ux/frigate_npu_vivante` (MIT) |

## Ограничения

- Первая загрузка образа `hdmi-20270101` на плате не проверялась. Ядро с
  HDMI 0027 проверено отдельно после kernel-only установки и перезагрузки
  (short HPD; lightdm greeter); активная XFCE-сессия и длинный disconnect не
  проверялись.
- U-Boot-пакет обновляет только `boot_package` и не содержит пропатченный
  `boot0`; не используйте его на другой плате/раскладке SPI.
- `a733-drivers` не меняет ядро; для установки 0027 на существующую систему
  используйте kernel-пакет или новый образ.
- Frigate 1.2.0 — версия пакета, upstream Frigate в контейнере 0.18.2; полный
  Docker-прогон 1.2.0 не повторялся.
- VPU декодирует только H.264; HEVC отключён; H.264 10-bit идёт как 8-bit NV12.
- NPU-модели привязаны к A733 (PID0X1000003B); 4 GiB RAM достаточно для одного
  контура Frigate без большого запаса.
- Сторонние бинарные пакеты и модели распространяются по лицензиям
  правообладателей.

## Ссылки

- [Релиз v2027.01.01](https://github.com/arkeston/orangepi4pro/releases/tag/v2027.01.01)
- [OTA Orange Pi 4 Pro / A733](https://ota.7geo7.ru/a733/)
- [Манифест RU](MANIFEST.ru.md) · [Manifest EN](MANIFEST.en.md)
- [JSON RU](MANIFEST.ru.json) · [JSON EN](MANIFEST.en.json)
