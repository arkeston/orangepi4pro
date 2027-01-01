#!/bin/bash
# =============================================================================
# customize-image.sh — хук Armbian build, выполняется ВНУТРИ образа (chroot)
# на этапе customize. Задаёт всё, что можно сделать без живой платы:
#   * пакеты (GPU/VPU-инструменты, GStreamer, XFCE/lightdm, инструменты сборки);
#   * «статичные» файлы конфигурации (ICD, ld.so, udev, xorg.conf.d, modules-load);
#   * раскладку артефактов и набора op4pro внутрь образа;
#   * systemd-юнит первичной установки (он доведёт стек на первой загрузке);
#   * фиксацию (hold) вендорского ядра.
#
# ВАЖНО: здесь НЕТ ничего про загрузку с NVMe/Optane — образ грузится штатно
# с microSD/USB. SPI-NOR не трогается ни на одном шаге.
#
# Аргументы, которые передаёт фреймворк (проверено по armbian/build main @ f0a8f85):
#   $1 = RELEASE  $2 = LINUXFAMILY  $3 = BOARD  $4 = BUILD_DESKTOP  $5 = ARCH
#   (шапка шаблона фреймворка документирует только 4 — это устарело)
#
# Особенности этапа (проверено по lib/functions/rootfs/customize.sh):
#   * это chroot внутри rootfs образа: НЕТ $SDCARD, `systemctl start` не работает (enable — работает);
#   * наш overlay смонтирован read-only и виден как /tmp/overlay;
#   * код исполняется для arm64 (нативно или через qemu-user-static), поэтому тяжёлые сборки
#     здесь медленные — модуль ядра лучше предсобирать флагом --prebuild-ko.
# =============================================================================
set -u
LOG=/root/a733-customize.log
exec > >(tee -a "$LOG") 2>&1
hdr(){ echo; echo "===== $* ====="; }
ok(){  echo "  [ok]   $*"; }
wrn(){ echo "  [warn] $*"; }

echo "a733 customize-image.sh: $(date -Is)"
echo "аргументы: RELEASE=${1:-?} LINUXFAMILY=${2:-?} BOARD=${3:-?} DESKTOP=${4:-?} ARCH=${5:-?}"

FAILED=()
apti(){ # apti <пакеты...>
  local p
  for p in "$@"; do
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold "$p" >/dev/null 2>&1 \
      && ok "пакет: $p" || { wrn "пакет не поставлен: $p"; FAILED+=("$p"); }
  done
}

# Под qemu каждый apt-get запускает MOTD-хук armbian-apt-updates (два раза
# `apt-get upgrade -s`), что добавляет минуты к каждой установке. На время
# сборки его отключаем и возвращаем перед выходом; в образе он остаётся.
APT_MOTD_HOOK=/etc/apt/apt.conf.d/02-armbian-postupdate
if [ -f "$APT_MOTD_HOOK" ]; then
  mv -f "$APT_MOTD_HOOK" "$APT_MOTD_HOOK.a733-build-off"
  ok "MOTD-хук armbian-apt-updates отключён на время сборки"
fi

# --- 0. где лежит наш payload ------------------------------------------------
hdr "0. Поиск payload (overlay)"
OV=""
for r in /opt/a733/overlay /root/overlay /overlay /tmp/overlay /; do
  if [ -d "$r/opt/a733/image-blobs" ] || [ -d "$r/opt/a733/op4pro" ]; then OV="$r"; break; fi
done
if [ -z "$OV" ]; then
  wrn "payload не найден — образ получится без нашего софта!"
else
  ok "payload: $OV"
fi

# --- 1. версия ядра образа ---------------------------------------------------
hdr "1. Ядро образа"
# ВНИМАНИЕ: uname -r в chroot возвращает ядро ХОСТА — берём из /lib/modules
KREL=$(ls -1 /lib/modules 2>/dev/null | head -1)
if [ -n "${KREL:-}" ]; then ok "ядро образа: $KREL"; else wrn "/lib/modules пуст — версия ядра неизвестна"; fi
case "${KREL:-}" in
  *vendor-sun60iw2*) ok "это вендорское ядро — то, что нужно" ;;
  *) wrn "ядро «${KREL:-?}» не *-vendor-sun60iw2: стек PowerVR может не заработать" ;;
esac

# --- 2. hold ядра ------------------------------------------------------------
hdr "2. Фиксация пакетов ядра (apt-mark hold)"
for p in "linux-image-${KREL:-}" "linux-dtb-${KREL:-}" "linux-headers-${KREL:-}" \
         linux-image-vendor-sun60iw2 linux-dtb-vendor-sun60iw2 linux-headers-vendor-sun60iw2; do
  [ -n "$p" ] && dpkg -l "$p" >/dev/null 2>&1 && apt-mark hold "$p" >/dev/null 2>&1 && ok "hold: $p"
done

# --- 3. пакеты ---------------------------------------------------------------
hdr "3. Пакеты: инструменты GPU/VPU, десктоп, сборка"
# Основная часть пакетов уже запрошена штатным механизмом фреймворка
# (userpatches/extensions/a733.sh → add_packages_to_image, ENABLE_EXTENSIONS=a733),
# поэтому здесь мы ДОставляем и терпим неудачи: отсутствие необязательного пакета
# не должно валить всю сборку образа.
timeout 60 apt-get -o Acquire::http::Timeout=10 -o Acquire::https::Timeout=10 update -qq >/dev/null 2>&1 || wrn "apt-get update не прошёл"
apti vulkan-tools clinfo mesa-utils mesa-utils-extra glmark2-es2 libvulkan1 libegl1 libgles2 libgbm1
apti gstreamer1.0-tools gstreamer1.0-plugins-base gstreamer1.0-plugins-good \
     gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav ffmpeg
apti xserver-xorg-core xserver-xorg-input-libinput xinit x11-xserver-utils x11-utils \
     xfce4 xfce4-terminal lightdm lightdm-gtk-greeter dbus-x11 scrot
apti git curl ca-certificates dpkg-dev build-essential cmake make zstd pv
apti chromium mpv vlc libxcb-dri2-0
apti libvulkan-dev glslc spirv-headers libcurl4-openssl-dev
# заголовки ядра нужны, чтобы собрать pvrsrvkm.ko на первой загрузке
apti "linux-headers-${KREL:-}" linux-headers-vendor-sun60iw2

# --- 4. набор op4pro и артефакты внутрь образа -------------------------------
hdr "4. Раскладка набора и артефактов"
install -d /opt/a733 /opt/a733/image-blobs /opt/a733/op4pro /var/lib/a733
if [ -n "$OV" ]; then
  [ -d "$OV/opt/a733/op4pro" ]     && cp -a "$OV/opt/a733/op4pro/."     /opt/a733/op4pro/     && ok "op4pro → /opt/a733/op4pro"
  [ -d "$OV/opt/a733/image-blobs" ] && cp -a "$OV/opt/a733/image-blobs/." /opt/a733/image-blobs/ && ok "артефакты → /opt/a733/image-blobs ($(du -sh /opt/a733/image-blobs | cut -f1))"
fi
chmod +x /opt/a733/op4pro/03-scripts/*.sh /opt/a733/op4pro/06-image-build/*.sh 2>/dev/null || true
chmod +x /opt/a733/op4pro/06-image-build/payload/firstboot/a733-image-firstboot.sh 2>/dev/null || true
chmod +x /opt/a733/image-blobs/npu/opt/vpm_run/vpm_run 2>/dev/null || true

# --- 5. статические конфиги (не зависят от наличия вендорских библиотек) -----
hdr "5. Конфигурация: Vulkan/OpenCL ICD, ld.so, udev, Xorg"
install -d /usr/share/vulkan/icd.d /etc/OpenCL/vendors /etc/ld.so.conf.d \
           /etc/X11/xorg.conf.d /etc/modules-load.d /etc/udev/rules.d
cat > /usr/share/vulkan/icd.d/img_icd.json <<'EOF'
{
    "file_format_version": "1.0.0",
    "ICD": {
        "library_path": "/usr/lib/libVK_IMG.so.1",
        "api_version": "1.3.277"
    }
}
EOF
echo "/usr/lib/libPVROCL.so.1" > /etc/OpenCL/vendors/pvr.icd
printf '/usr/local/lib\n' > /etc/ld.so.conf.d/00-vendor-powervr.conf   # 00- обязательно: иначе glamor уйдёт на llvmpipe
printf 'pvrsrvkm\n'      > /etc/modules-load.d/a733-gpu.conf
cat > /etc/udev/rules.d/80-sun60iw2-video.rules <<'EOF'
SUBSYSTEM=="misc", KERNEL=="cedar_dev*", GROUP="video", MODE="0660"
SUBSYSTEM=="misc", KERNEL=="vipcore", GROUP="video", MODE="0660"
KERNEL=="dma_heap", GROUP="video", MODE="0660"
KERNEL=="renderD*", GROUP="render", MODE="0660"
EOF
cat > /etc/X11/xorg.conf.d/20-modesetting.conf <<'EOF'
Section "Device"
    Identifier "PowerVR"
    Driver     "modesetting"
    Option     "AccelMethod" "glamor"
EndSection
EOF
cat > /etc/X11/xorg.conf.d/30-disable-glx.conf <<'EOF'
# Вендорский PowerVR DDK не предоставляет GLX: с включённым GLX GTK-клиенты зависают.
Section "Extensions"
    Option "GLX" "Disable"
EndSection
EOF
grep -q '/usr/local/lib' /etc/environment 2>/dev/null || \
  echo 'export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/local/lib' >> /etc/environment
ok "ICD, ld.so.conf.d, modules-load.d, udev, xorg.conf.d — на месте"

# --- 6. юнит первичной установки --------------------------------------------
hdr "6. systemd-юнит первичной установки"
if [ -f /opt/a733/op4pro/06-image-build/payload/firstboot/a733-image-firstboot.service ]; then
  install -m644 /opt/a733/op4pro/06-image-build/payload/firstboot/a733-image-firstboot.service \
      /etc/systemd/system/a733-image-firstboot.service
  if systemctl enable a733-image-firstboot.service >/dev/null 2>&1; then
    ok "юнит включён (systemctl enable)"
  else
    install -d /etc/systemd/system/multi-user.target.wants
    ln -sf /etc/systemd/system/a733-image-firstboot.service \
           /etc/systemd/system/multi-user.target.wants/a733-image-firstboot.service
    ok "юнит включён (симлинк вручную)"
  fi
else
  wrn "не найден .service — первичная установка не запустится автоматически"
fi
# lightdm НЕ включаем: X поднимется только после установки вендорских библиотек
# (на первой загрузке это делает a733-image-firstboot.sh)
systemctl disable lightdm >/dev/null 2>&1 || true
systemctl set-default multi-user.target >/dev/null 2>&1 || true
ok "lightdm выключен до первой загрузки, default target = multi-user"

# --- 6b. (опционально) предсборка модуля ядра прямо в образе -------------------
# Включается флагом build.sh --prebuild-ko или переменной A733_PREBUILD_KO=1.
# Тогда GPU работает уже на первой загрузке, без компиляции на плате.
if [ -e /opt/a733/image-blobs/prebuilt/.prebuild-requested ] || [ "${A733_PREBUILD_KO:-0}" = 1 ]; then
  hdr "6b. Предсборка pvrsrvkm.ko (в chroot; может занять 10–40 минут)"
  ARCH=$(ls /opt/a733/image-blobs/linux-orangepi-gpu.tar.* 2>/dev/null | head -1)
  if [ -n "${KREL:-}" ] && [ -d "/lib/modules/$KREL/build" ] && [ -n "$ARCH" ]; then
    install -d /opt/a733/linux-orangepi/bsp/modules
    tar -xf "$ARCH" -C /opt/a733/linux-orangepi && ok "исходники развёрнуты"
    cd /opt/a733/linux-orangepi/bsp/modules/gpu || true
    find . -type d -name binary_sunxi_linux_nulldrmws_release -prune -exec rm -rf {} + 2>/dev/null || true
    grep -rl '\.SECONDARY' . 2>/dev/null | while read -r f; do
      sed -i 's/^\([[:space:]]*\)\.SECONDARY/\1#.SECONDARY/' "$f"; done
    if LICHEE_KERN_DIR="/lib/modules/$KREL/build" LICHEE_OUT_DIR=/opt/a733/pvr-out \
         make -j"$(nproc)" >/tmp/pvr-build-chroot.log 2>&1; then
      KO=$(find /opt/a733/pvr-out /opt/a733/linux-orangepi -name pvrsrvkm.ko -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -1 | cut -d' ' -f2-)
      if [ -n "$KO" ]; then
        install -d "/lib/modules/$KREL/extra" /opt/a733/image-blobs/prebuilt
        install -m644 "$KO" "/lib/modules/$KREL/extra/pvrsrvkm.ko"
        cp -f "$KO" /opt/a733/image-blobs/prebuilt/pvrsrvkm.ko
        ok "pvrsrvkm.ko собран и установлен в образ: $KO"
      else
        wrn "make прошёл, но pvrsrvkm.ko не найден"
      fi
    else
      wrn "предсборка не удалась (см. /tmp/pvr-build-chroot.log) — модуль соберётся на первой загрузке"
    fi
  else
    wrn "нет исходников/заголовков для предсборки (KREL=${KREL:-?}) — модуль соберётся на первой загрузке"
  fi
fi

# --- 7. проверки образа ------------------------------------------------------
hdr "7. Проверка: в образе не должно быть следов загрузки с Optane/NVMe"
if grep -rIE 'e0f38353-a752-491a-9399-1a8980173ac1|f9f6d5b4-01|nvme0n1' \
     /etc/fstab /etc/default /boot 2>/dev/null | grep -v '^Binary' | head -5; then
  wrn "НАЙДЕНЫ ссылки на Optane/NVMe — это противоречит задаче (образ только для SD/USB)"
else
  ok "ссылок на Optane/NVMe нет"
fi
echo "  /etc/fstab:"; grep -vE '^\s*#|^\s*$' /etc/fstab 2>/dev/null | sed 's/^/    /'
[ -d /boot ] && echo "  /boot — каталог (не bind-mount)" || wrn "/boot отсутствует"


# --- 7b. OTA-обновление: скрипт a733-update + версия образа -------------------
hdr "7b. Обновление по воздуху (ota.7geo7.ru)"
OTA_BASE="${OTA_BASE:-https://ota.7geo7.ru/a733}"
if curl -fsSL --connect-timeout 10 --max-time 60 "$OTA_BASE/a733-update" -o /usr/local/sbin/a733-update 2>/dev/null; then
  chmod 755 /usr/local/sbin/a733-update
  ok "a733-update установлен (источник $OTA_BASE)"
else
  wrn "не удалось скачать a733-update с $OTA_BASE — образ собран без OTA (поставится позже: bootstrap.sh)"
fi

cat > /etc/systemd/system/a733-update-check.service <<'EOF'
[Unit]
Description=A733: проверка наличия нового образа
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/a733-update --check
EOF

cat > /etc/systemd/system/a733-update-check.timer <<'EOF'
[Unit]
Description=A733: ежедневная проверка обновления образа

[Timer]
OnCalendar=daily
RandomizedDelaySec=1h
Persistent=true

[Install]
WantedBy=timers.target
EOF

printf '%s\n' "${OTA_VERSION:-$(date +%Y.%m.%d-%H%M)}" > /etc/a733-image-version
if [ -x /usr/local/sbin/a733-update ]; then
  systemctl enable a733-update-check.timer >/dev/null 2>&1 || true
  ok "таймер ежедневной проверки включён; версия образа: $(cat /etc/a733-image-version)"
fi

# --- 8. манифест внутри образа ----------------------------------------------
hdr "8. Манифест образа"
{
  echo "Orange Pi 4 Pro — образ со стеком A733 (собран $(date -Is))"
  echo "ядро: ${KREL:-?}"
  echo "аргументы фреймворка: RELEASE=${1:-?} LINUXFAMILY=${2:-?} BOARD=${3:-?} DESKTOP=${4:-?}"
  echo
  echo "--- пакеты, которые не удалось поставить:"
  [ "${#FAILED[@]}" = 0 ] && echo "  (нет)" || printf '  %s\n' "${FAILED[@]}"
  echo
  echo "--- артефакты в образе:"
  ls -1 /opt/a733/image-blobs/vendor 2>/dev/null | sed 's/^/  vendor: /'
  ls -1 /opt/a733/image-blobs/a733-drivers-*.tar.gz 2>/dev/null | sed 's/^/  драйверы: /'
  du -sh /opt/a733/image-blobs 2>/dev/null | sed 's/^/  всего: /'
  echo
  echo "--- последние дополнения (ставятся на первой загрузке):"
  echo "  USB 3.0: kernel 0026-a733-usb3-superspeed.patch"
  echo "  HDMI HPD: kernel 0027-sunxi-hdmi-do-not-disable-on-hpd-disconnect.patch"
  echo "  a733-drivers 1.4.0: Chromium (ANGLE-Vulkan), ffmpeg-cedar, mpv/VLC (h264_cedar)"
  echo "  Frigate 1.2.0: в архиве, включается вручную (--frigate), нужны Docker и сеть"
  echo
  echo "--- что дальше: первая загрузка выполнит /opt/a733/op4pro/06-image-build/payload/firstboot/a733-image-firstboot.sh"
  echo "    лог: /var/log/a733-firstboot.log, приёмка: bash /opt/a733/op4pro/03-scripts/a733_verify.sh"
  echo "    LLM: bash /opt/a733/op4pro/03-scripts/a733-llm-setup.sh --patch-rte --model --bench"
} > /etc/a733-image-manifest.txt
ok "/etc/a733-image-manifest.txt записан"

if [ -f "$APT_MOTD_HOOK.a733-build-off" ]; then
  mv -f "$APT_MOTD_HOOK.a733-build-off" "$APT_MOTD_HOOK"
  ok "MOTD-хук armbian-apt-updates возвращён в образ"
fi

hdr "ГОТОВО (customize-image.sh)"
echo "  лог: $LOG"
echo "  не поставлено пакетов: ${#FAILED[@]}"
exit 0
