#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "\${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.local/opt/swiper"
APPS="$HOME/.local/share/applications"
mkdir -p "$DEST" "$APPS"
printf '\033[1;37m\n  SWIPER  /  INSTALLER\n\033[0m'
printf '\033[0;37m  Black. White. Pure gameplay.\033[0m\n\n'
rm -rf "$DEST"
mkdir -p "$DEST"
cp -a "$ROOT/." "$DEST/"
chmod +x "$DEST/swiper" "$DEST/install.sh" "$DEST/uninstall.sh"
cat > "$APPS/swiper.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Swiper
Comment=Play Swiper
Exec=$DEST/swiper
Icon=$DEST/swiper.png
Terminal=false
Categories=Game;ArcadeGame;
EOF
cat > "$APPS/uninstall-swiper.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Uninstall Swiper
Comment=Remove Swiper from this device
Exec=$DEST/uninstall.sh
Icon=$DEST/swiper.png
Terminal=true
Categories=Game;
EOF
chmod 644 "$APPS/swiper.desktop" "$APPS/uninstall-swiper.desktop"
printf '  \033[1;37mInstalled.\033[0m Open Swiper from your app launcher.\n\n'