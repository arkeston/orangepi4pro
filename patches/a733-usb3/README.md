# Orange Pi 4 Pro / A733 — USB 3.0, патч 0014

Патч для vendor-ядра `6.6.98-vendor-sun60iw2` из `linux-orangepi` (коммит
`2ac08e8c7cdc28abbdc5c9a9dd812f887ae9c79f`). В Armbian его нужно положить в:

```text
userpatches/kernel/archive/sun60iw2-opi-vendor/0014-a733-usb3-superspeed.patch
```

- **Файл:** [`0014-a733-usb3-superspeed.patch`](0014-a733-usb3-superspeed.patch)
- **Размер:** 10 747 байт
- **SHA-256:** `931ce093f83f9ac1ef2bd27a29afe73030db7e2189efd7b2f9c5a5cb4c1d2015`
- **Основа:** портированная upstream-серия
  [A733 USB 3.0 support v2](https://patchwork.kernel.org/series/1226301/)
  от 30.11.2026; в mainline серия не принята.

Патч входит в готовый образ `usb3-20261227`; в архив `op4pro-main-patches-2026-12-09.tar.gz` (0001–0013) он не входит и опубликован отдельно, как дополнение к релизу `v2026.12.26`.

## Что меняет

- `usbc2`: подключает клоки `usb_sys_ahb`, `msi_lite`, `mbus_msilite2`,
  `usb_u3_utmi` и `usb_u2_pipe`;
- `sunxi-cadence-combophy`: включает `usb2-u2-pipe` / `usb2-u3-utmi` для
  режима `both`, выставляет BGR/ONLY-биты и снимает их после сброса xHCI;
- `dwc3`: вызывает `phy_calibrate()` после xHCI reset в
  `dwc3_xhci_plat_start()`;
- xHCI: добавляет квирк `xhci-w1c-port-change-quirk` (W1C port-change,
  warm reset для SuperSpeed);
- `sun60iw2p1.dtsi`: добавляет квирк в узел xHCI USB 3.0.

## Проверка

Проверено 26.12.2026 на Orange Pi 4 Pro с установленным ядром из этой сборки:

- `xhci-hcd` видит USB 3.0 SuperSpeed Plus Gen 2x1;
- Netac определяется как `10000M`, интерфейс UAS;
- чтение 512 MiB — около 212 МБ/с;
- `msi-lite2`, `usb2-u2-pipe`, `usb2-u3-utmi` включены и имеют потребителя;
- после cold boot флешку может потребоваться физически переподключить.

## Сборка

```bash
cd armbian
./compile.sh kernel BOARD=orangepi4pro BRANCH=vendor RELEASE=trixie \
  PREFER_DOCKER=no KERNEL_CONFIGURE=no KERNEL_BTF=no CPUTHREADS=8
```

Патч сохраняет версию ядра `6.6.98-vendor-sun60iw2`; дата сборки в `uname -v`
меняется.
