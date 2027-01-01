# Orange Pi 4 Pro — U-Boot 2018.07 с патчами 0001, 0003, 0004

Готовый `boot_package.fex` и скрипт обновления лежат в GitHub Release
[`v2027.01.01`](https://github.com/arkeston/orangepi4pro/releases/tag/v2027.01.01)
в архиве `op4pro-uboot-20270101.tar.gz` (зеркало — OTA:
<https://ota.7geo7.ru/a733/op4pro-uboot-20270101.tar.gz>).

Обновляется **только `boot_package`** в SPI-NOR по смещению `0x40000`;
`boot0` и остальные разделы SPI не затрагиваются. Скрипт проверяет размер
SPI и sha256, делает полный бэкап, стирает 22 блока по 64 КиБ, пишет образ,
читает обратно и сверяет sha256. Если пакет уже установлен — ничего не пишет.

```bash
tar -xzf op4pro-uboot-20270101.tar.gz
cd op4pro-uboot-20270101
sudo ./install-uboot.sh --check   # только проверка
sudo ./install-uboot.sh           # обновление с подтверждением
```

Основа: vendor `u-boot-orangepi`, ветка `v2018.05-sun60iw2`, коммит
`b791be842935b27268ae3d00e943a9075495f30a`.

Применены:

- `0001-orangepi4pro-pcie-3v3-dc1sw1.patch` — питание M.2 3.3 В;
- `0003-video-sunxi-hdmi-top-phy-calculate-the-pll-for-clocks-not-in-the-table.patch`
  — PLL HDMI для 1360×768 / 85.5 МГц;
- `0004-spi-sunxi-do-not-update-bootparam-on-normal-boot.patch` — не
  перезаписывать SPI `boot_param` при обычной загрузке
  (PR `orangepi-xunlong/u-boot-orangepi#26`).

Образ собран 01.01.2027 и совпал байт-в-байт с проверенным на плате
30.12.2026:

```text
boot_package.fex  1392640 B  sha256 00acb6e172d4e867c49725af713bf94ab7a72e346e42e43b37949d86142733ad
u-boot.fex        1196032 B  sha256 787758246fcfb98e78fc45cbd8989a1fb9fbae3a677306c2f9d771fb90f9724f
```

Баннер: `U-Boot 2018.07_armbian-2018.07-Sb791-P502d-HFIX1+`.
После трёх успешных перезагрузок можно отключить старую службу-обход
`systemctl disable --now op4pro-bootparam-repair.service` (если она была
установлена).

**Внимание:** архив не содержит пропатченный `boot0` (NOP вместо `memset`) и
не пишет смещение 0. Не используйте его на другой плате/раскладке SPI.
