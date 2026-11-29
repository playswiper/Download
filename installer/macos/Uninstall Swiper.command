#!/bin/bash
set -e
APP="/Applications/Swiper.app"
printf '\033[1;37m\n  SWIPER  /  UNINSTALLER\n\033[0m'
printf '\033[0;37m  Remove Swiper from this Mac?\033[0m\n\n'
read -r -p "  Type YES to uninstall: " answer
if [ "$answer" != "YES" ]; then echo "  Cancelled. Swiper is unchanged."; exit 0; fi
rm -rf "$APP"
rm -rf "$HOME/Library/Caches/com.playswiper.swiper"
printf "\n  \033[1;37mSwiper has been removed.\033[0m\n\n"