# Orange Pi 4 Pro / A733 — HDMI HPD, патч 0027

Патч для vendor-ядра `6.6.98-vendor-sun60iw2` (`linux-orangepi`,
`2ac08e8c`). В новом Armbian main (2027-01-01) после upstream-патчей
0014–0025 он называется `0027`; на старом main (2026-12-08) тот же патч
назывался `0015`.

```text
userpatches/kernel/archive/sun60iw2-opi-vendor/0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch
```

- **Файл:** [`0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch`](0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch)
- **Размер:** 1 165 байт
- **SHA-256:** `1543a9fe1ae0e1ccb50854040eface6b02e69564dcf963132a36ea1da13e4aee`

## Причина

В `_sunxi_drv_hdmi_hpd_plugout()` (`bsp/drivers/drm/sunxi_drm_hdmi.c`)
драйвер сам вызывал `_sunxi_drv_hdmi_disable()`. При коротком
disconnect/reconnect X не успевал обработать отключение, KMS считал CRTC
включённым, и `atomic_enable` уже не выполнялся. HDMI-выход оставался
выключенным, телевизор показывал «нет сигнала».

Патч убирает прямое выключение из HPD-обработчика. Выход гасит
`atomic_disable`, когда DRM действительно обработает disconnect; при
коротком HPD-переключении он остаётся включённым.

## Проверка

2027-01-01 20:35 UTC на Orange Pi 4 Pro установлен kernel-пакет
`op4pro-kernel-6.6.98-20270101.tar.gz` и выполнена перезагрузка. После
загрузки короткий HPD (`hpd_mask` `0x10` → `0x11` → `0`, паузы 0,35 с):
`driver output` остался `on`, `HDMI-1` — `connected primary 1360x768`, в
`dmesg` есть `hpd disconnect`/`hpd connect`, но нет `drm hdmi atomic disable`.
Проверка была на lightdm greeter; активная XFCE-сессия и длинный disconnect не
проверялись. First boot самого образа `hdmi-20270101` не выполнялся.

Патч входит в образ `hdmi-20270101` и в новый U-Boot/ядро; watchdog
`opi-hdmi-watchdog.sh` после проверки ядра можно отключить.
