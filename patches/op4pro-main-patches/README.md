# Orange Pi 4 Pro (A733) — Armbian main patches + a733 extension

Дата: 2026-12-09
База: Armbian `main` commit `accce43ec` (2026-12-08), kernel `6.6.98-vendor-sun60iw2`.

> **USB 3.0:** патч `0014-a733-usb3-superspeed.patch` (26.12.2026) добавлен
> отдельно и в этот архив не входит. См. [`../a733-usb3/`](../a733-usb3/).
>
> **U-Boot 0004:** патч `0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch`
> (30.12.2026) добавлен отдельно в `u-boot/` и в этот архив не входит.

## Kernel (`kernel/`)

Патчи 0001–0010 — board-патчи A733/Zero3W/Cubie.
0011 — combophy DP/USB, 0012 — ArmSoM Sige6, 0013 — **MSI-X**.
`fix-CVE-2026-98432.patch` — security fix.
`tools-libbpf-const-next-path-gcc15.patch` — gcc15.

MSI-X в main уже есть (0013): `MSI_FLAG_PCI_MSIX` для sunxi PCIe.
Без него Intel Optane M10 / Samsung PM9B1 (только MSI-X) зависают на INTx.

## U-Boot (`u-boot/`)

- `0001-orangepi4pro-pcie-3v3-dc1sw1.patch` — питание M.2 от dc1sw1.
- `0003-video-sunxi-hdmi-top-phy-...patch` — HDMI PLL.
- `0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch` — не
  перезаписывать SPI boot_param на обычной загрузке (отдельно, 30.12.2026).

## a733 extension (`userpatches/`)

- `extensions/a733.sh` — пакеты GPU/VPU/десктоп/сборка.
- `customize-image.sh`, `config/sources/families/sun60iw2.conf`.

## Проверка

Orange Pi 4 Pro, Optane M10, загрузка только с NVMe через SPI U-Boot:
PCIe Gen3 x1, MSI-X Count=9, 8 очередей, NPU/VPU/GPU smoke-test PASS.
