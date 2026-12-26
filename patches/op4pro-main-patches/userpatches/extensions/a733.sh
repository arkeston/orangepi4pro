#!/bin/bash
# userpatches/extensions/a733.sh — пакеты нашего стека через штатный механизм фреймворка.
#
# Включается параметром ENABLE_EXTENSIONS=a733 (build.sh делает это сам).
# ВАЖНО: файл расширения должен содержать ТОЛЬКО определения функций — ничего исполняемого.
# add_packages_to_image не инвалидирует кэш rootfs (в отличие от add_packages_to_rootfs).

function extension_prepare_config__a733() {
	display_alert "a733" "пакеты стека Orange Pi 4 Pro (GPU/VPU/десктоп/сборка)" "info"

	# --- инструменты проверки и сборки ---
	add_packages_to_image \
		git curl ca-certificates dpkg-dev build-essential cmake make zstd pv \
		libvulkan-dev glslc spirv-headers libcurl4-openssl-dev

	# --- GPU: Vulkan / OpenCL / GLES ---
	add_packages_to_image \
		vulkan-tools clinfo mesa-utils mesa-utils-extra glmark2-es2 \
		libvulkan1 libegl1 libgles2 libgbm1

	# --- VPU: GStreamer ---
	add_packages_to_image \
		gstreamer1.0-tools gstreamer1.0-plugins-base gstreamer1.0-plugins-good \
		gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav ffmpeg

	# --- десктоп: Xorg (modesetting+glamor) + XFCE + lightdm ---
	# xserver-xorg-core ставится из репозитория, затем вендорский deb xserver-xorg-img-bxm (1.21.1-2)
	# раскладывается поверх на первой загрузке. Семейство sun60iw2 уже делает apt-mark hold
	# xserver-xorg-core — это защита от подмены ABI-связанного Xorg обновлением.
	add_packages_to_image \
		xserver-xorg-core xserver-xorg-input-libinput xinit x11-xserver-utils x11-utils \
		xfce4 xfce4-terminal lightdm lightdm-gtk-greeter dbus-x11 scrot

	# --- заголовки ядра ---
	# ПРАВКА 12.10.2026 (первая реальная сборка): НЕ добавляем
	# linux-headers-vendor-sun60iw2 в add_packages_to_image.
	# Семейство sun60iw2 уже содержит INSTALL_HEADERS="yes"
	# (config/sources/families/sun60iw2.conf:14), и фреймворк ставит заголовки
	# локально через install_artifact_deb_chroot "linux-headers"
	# (lib/functions/rootfs/distro-agnostic.sh:386-388) — заголовки в образе есть.
	# Дубль же в списке пакетов ломал сборку: apt в chroot проверяет список
	# dry-run'ом по РЕПОЗИТОРИЯМ, а локально установленный пакет ему не виден →
	# "E: Unable to locate package linux-headers-vendor-sun60iw2" → exit 1.
	# add_packages_to_image "linux-headers-vendor-sun60iw2"
}
