#!/usr/bin/env bash
set -euo pipefail

pacman -Syu --needed --noconfirm \
    base-devel cmake ninja git openssl qt6-base qt6-svg qt6-imageformats \
    xorg-server-xvfb xorg-xauth
