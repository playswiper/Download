#!/usr/bin/env bash
set -euo pipefail
DEST="$HOME/.local/opt/swiper"
APPS="$HOME/.local/share/applications"
printf '\033[1;37m\n  SWIPER  /  UNINSTALLER\n\033[0m'
printf '\033[0;37m  Remove Swiper from this device?\033[0m\n\n'
read -r -p "  Type YES to uninstall: " answer
if [[ "$answer" != "YES" ]]; then echo "  Cancelled. Swiper is unchanged."; exit 0; fi
rm -rf "$DEST"
rm -f "$APPS/swiper.desktop" "$APPS/uninstall-swiper.desktop"
printf '\n  \033[1;37mSwiper has been removed.\033[0m\n\n'