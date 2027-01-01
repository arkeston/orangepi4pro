# Orange Pi 4 Pro (A733) — Armbian main patches + a733 extension

Дата: 2027-01-01
База: Armbian `main` commit `1683d47ab24e04b15ae5461ddf0f3237652b20dc` (2027-01-01),
kernel `6.6.98-vendor-sun60iw2`.

## Kernel (`kernel/`)

В архиве лежат upstream-патчи Armbian main `0001`–`0025`, а также два наших
патча, перенумерованных после новых upstream-патчей:

- `0001`–`0012` — board-патчи A733/Zero3W/Cubie/ArmSoM;
- `0013` — **MSI-X** (`MSI_FLAG_PCI_MSIX` для sunxi PCIe);
- `0014` — сброс/переобучение PCIe endpoint при каждой загрузке;
- `0015` — USB0 в host-режиме (USB 2.0 синего порта Orange Pi 4 Pro);
- `0016`–`0025` — DP/eDP, ASoC и thermal-исправления A733;
- `0026-a733-usb3-superspeed.patch` — **USB 3.0** (наш патч, бывший 0014);
- `0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch` — **HDMI HPD**
  (наш патч, бывший 0015): не выключать выход в `hpd_plugout` вручную;
- `fix-CVE-2026-98432.patch` — security fix;
- `tools-libbpf-const-next-path-gcc15.patch` — gcc15.

MSI-X в main уже есть (`0013`): `MSI_FLAG_PCI_MSIX` для sunxi PCIe. Без него
Intel Optane M10 / Samsung PM9B1 (только MSI-X) зависают на INTx.

## U-Boot (`u-boot/`)

- `0001-orangepi4pro-pcie-3v3-dc1sw1.patch` — питание M.2 от dc1sw1.
- `0003-video-sunxi-hdmi-top-phy-...patch` — HDMI PLL.
- `0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch` — не
  перезаписывать SPI `boot_param` на обычной загрузке.

`0001` и `0004` продублированы в `userpatches/u-boot/u-boot-sun60iw2/`: в
Armbian main файл 0001 содержит некорректный hunk и применяется как пустой;
исправленный 0001 из userpatches имеет приоритет. 0004 в main отсутствует.

## a733 extension (`userpatches/`)

- `extensions/a733.sh` — пакеты GPU/VPU/десктоп/сборка.
- `customize-image.sh`, `config/sources/families/sun60iw2.conf`,
  `u-boot/u-boot-sun60iw2/0004-...`.

## Проверка

Orange Pi 4 Pro: патчи `0001`–`0027` проверены `git apply` на чистом дереве
`linux-orangepi@2ac08e8c`. U-Boot `0001`/`0003`/`0004` собраны и проверены
на SPI-NOR (PR 0004 — `orangepi-xunlong/u-boot-orangepi#26`).
