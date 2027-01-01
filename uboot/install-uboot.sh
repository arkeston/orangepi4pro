#!/bin/bash
# =============================================================================
# install-uboot.sh — записать boot_package.fex в SPI-NOR Orange Pi 4 Pro.
#
# Обновляет ТОЛЬКО boot_package по смещению 0x40000 (16-МиБ SPI).
# boot0 и остальные разделы SPI не изменяются. Перед записью делается полный
# бэкап SPI. После записи выполняется обратное чтение и сверка sha256.
#
# Использование:
#   sudo ./install-uboot.sh --check     # только сверить текущий SPI с пакетом
#   sudo ./install-uboot.sh --yes       # записать без интерактивного вопроса
#   sudo ./install-uboot.sh             # записать после подтверждения
# =============================================================================
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEV="/dev/mtd0"
MTD_SIZE=16777216
MTD_SYSFS="/sys/class/mtd/mtd0/size"
PKG="$HERE/boot_package.fex"
EXPECT_SHA="00acb6e172d4e867c49725af713bf94ab7a72e346e42e43b37949d86142733ad"
EXPECT_SIZE=1392640
OFFSET=0x40000
ERASE_COUNT=22
SECTOR=512
SKIP=$((OFFSET / SECTOR))
COUNT=$((EXPECT_SIZE / SECTOR))

MODE="write"
YES=0
for a in "$@"; do
  case "$a" in
    --check) MODE="check" ;;
    --yes|-y) YES=1 ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "неизвестная опция: $a" >&2; exit 2 ;;
  esac
done

die(){ echo "ОШИБКА: $*" >&2; exit 1; }
ok(){ echo "  [ok]   $*"; }
wrn(){ echo "  [warn] $*"; }

[ "$(id -u)" = 0 ] || die "нужен root: sudo $0 $@"
[ -e "$DEV" ] || die "нет $DEV (SPI-NOR не найден)"
[ -r "$MTD_SYSFS" ] || die "нет $MTD_SYSFS"
[ "$(cat "$MTD_SYSFS")" = "$MTD_SIZE" ] || die "неожиданный размер SPI: $(cat "$MTD_SYSFS") (ожидался $MTD_SIZE)"
for t in sha256sum dd flash_erase; do command -v "$t" >/dev/null || die "нет утилиты $t"; done

[ -s "$PKG" ] || die "нет $PKG"
[ "$(stat -c%s "$PKG")" = "$EXPECT_SIZE" ] || die "неверный размер $PKG: $(stat -c%s "$PKG")"
PKG_SHA="$(sha256sum "$PKG" | awk '{print $1}')"
[ "$PKG_SHA" = "$EXPECT_SHA" ] || die "sha256 $PKG не совпал: $PKG_SHA"
ok "пакет: $PKG ($EXPECT_SIZE Б, sha256 совпал)"

CUR_SHA="$(dd if="$DEV" bs="$SECTOR" skip="$SKIP" count="$COUNT" status=none | sha256sum | awk '{print $1}')"
[ -n "$CUR_SHA" ] || die "не удалось прочитать boot_package из $DEV"
echo "  текущий SPI: $CUR_SHA"

if [ "$CUR_SHA" = "$EXPECT_SHA" ]; then
  ok "в SPI уже установлен этот boot_package — запись не требуется"
  exit 0
fi

if [ "$MODE" = "check" ]; then
  wrn "в SPI другой boot_package; для обновления запустите: sudo $0"
  exit 1
fi

STAMP="$(date '+%Y%m%d-%H%M%S')"
BACKUP="/root/spi-nor-uboot-before-${STAMP}.bin"
echo "1) Полный бэкап SPI: $BACKUP"
dd if="$DEV" of="$BACKUP" bs=1M count=16 conv=fsync status=none
sync
[ "$(stat -c%s "$BACKUP")" = "$MTD_SIZE" ] || die "бэкап неполный: $BACKUP"
sha256sum "$BACKUP" > "$BACKUP.sha256"
ok "бэкап: $(sha256sum "$BACKUP")"

if [ "$YES" != 1 ]; then
  echo
  echo "Будет затёрт диапазон SPI $OFFSET..$((OFFSET + ERASE_COUNT * 65536 - 1)) и записан boot_package."
  echo "boot0 по смещению 0 и остальные разделы не затрагиваются."
  echo "Бэкап: $BACKUP"
  read -r -p "Введите YES для продолжения: " ANSWER
  [ "$ANSWER" = "YES" ] || { echo "Отменено пользователем."; exit 1; }
fi

echo "2) Стирание области boot_package"
flash_erase "$DEV" "$OFFSET" "$ERASE_COUNT"

echo "3) Запись boot_package.fex"
dd if="$PKG" of="$DEV" bs="$SECTOR" seek="$SKIP" conv=notrunc status=none
sync

echo "4) Обратное чтение и сверка"
READ_SHA="$(dd if="$DEV" bs="$SECTOR" skip="$SKIP" count="$COUNT" status=none | sha256sum | awk '{print $1}')"
if [ "$READ_SHA" != "$EXPECT_SHA" ]; then
  echo "ОШИБКА: readback sha256 не совпал: $READ_SHA" >&2
  echo "Восстановление из полного бэкапа:" >&2
  echo "  dd if=$BACKUP of=$DEV bs=1M conv=fsync" >&2
  echo "  sync" >&2
  exit 1
fi
ok "readback sha256 совпал: $READ_SHA"

echo
echo "Готово. Перезагрузите плату и проверьте UART:"
echo "  U-Boot 2018.07_armbian-2018.07-Sb791-P502d-HFIX1+"
echo "  нет 'boot param - magic error' и 'SF: write offset not multiple of erase size'"
echo
if command -v systemctl >/dev/null 2>&1 && systemctl is-enabled op4pro-bootparam-repair.service >/dev/null 2>&1; then
  wrn "на системе включён op4pro-bootparam-repair.service; после трёх успешных перезагрузок его можно отключить:"
  echo "  systemctl disable --now op4pro-bootparam-repair.service"
fi
