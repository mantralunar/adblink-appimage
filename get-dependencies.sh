#!/usr/bin/env bash
set -euo pipefail

pacman -Syu --needed --noconfirm \
    base-devel cmake ninja git openssl qt6-base qt6-svg qt6-imageformats \
    xorg-server-xvfb xorg-xauth wget

# Replace stock Mesa after pacman finishes so quick-sharun can bundle it without LLVM.
installer=$(mktemp)
trap 'rm -f -- "$installer"' EXIT
wget --https-only -O "$installer" \
    https://raw.githubusercontent.com/pkgforge-dev/Anylinux-AppImages/main/useful-tools/get-debloated-pkgs.sh
sh "$installer" --add-opengl --prefer-nano
