# Swiper — All-platform downloads

<div align="center">

# SWIPER

### One game. Every device.

**[▶ PLAY SWIPER ONLINE](https://playswiper.com)**

[![Windows](https://img.shields.io/badge/Windows-Download-77BFFF?style=for-the-badge&logo=windows&logoColor=08111e)](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-Windows.zip)
[![macOS](https://img.shields.io/badge/macOS-Download-9AA8BA?style=for-the-badge&logo=apple&logoColor=08111e)](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-macOS-arm64.dmg)
[![Linux](https://img.shields.io/badge/Linux-Download-EAC36F?style=for-the-badge&logo=linux&logoColor=08111e)](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-Linux-x64.AppImage)
[![Android](https://img.shields.io/badge/Android-Download-77D6A5?style=for-the-badge&logo=android&logoColor=08111e)](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-Android.apk)

**[Open the download center source](index.html)**

</div>

---

## Download Swiper

The repository's `index.html` is the official download center. It lists the current installers for every supported platform. Build files are stored in the `downloads/` folder using Git LFS and published by GitHub Actions. **This project does not publish GitHub Releases.**

| Platform | Download | Format |
|---|---|---|
| Windows 10/11, x64 | [Swiper for Windows](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-Windows.zip) | ZIP |
| macOS Apple Silicon | [Swiper for Apple Silicon](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-macOS-arm64.dmg) | DMG |
| macOS Intel | [Swiper for Intel Mac](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-macOS-x64.dmg) | DMG |
| Linux x64 | [Swiper AppImage](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-Linux-x64.AppImage) | AppImage |
| Debian / Ubuntu x64 | [Swiper DEB](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-Linux-x64.deb) | DEB |
| Android 8.0+ | [Swiper Android](https://github.com/playswiper/Download/raw/refs/heads/main/downloads/Swiper-Android.apk) | APK |

If a file link is not present yet, open the repository's **Actions** tab and check the latest **Build Swiper for every platform** run. The workflow publishes the files after all platform builds pass.

## App features

- **Online:** opens the live game at [playswiper.com](https://playswiper.com), including the website's supported sign-in and online game features.
- **Offline desktop practice:** Windows, macOS, and Linux desktop builds include a local Practice mode if the network is unavailable.
- **Android:** a native Android WebView app opens the live Swiper website and falls back to the bundled local Practice page if the initial connection fails.
- **Fullscreen and exit:** desktop builds have a dark bottom control dock; Android has a native bottom dock with Full screen and Exit controls.

Offline Practice records stay on the device and are not uploaded to online leaderboards.

## Install

### Windows
1. Download the Windows ZIP.
2. Extract the entire ZIP folder.
3. Open the extracted folder and run `Swiper.exe`.

### macOS
1. Download the DMG matching your Mac (Apple Silicon or Intel).
2. Open the DMG and move Swiper to Applications.
3. On first launch, macOS may require approval because the app is not signed and notarized with an Apple Developer identity.

### Linux
- **AppImage:** download, then run `chmod +x Swiper-Linux-x64.AppImage` and launch it.
- **Debian / Ubuntu:** install the DEB with your package manager or `sudo apt install ./Swiper-Linux-x64.deb`.

### Android
1. Download `Swiper-Android.apk` on the Android device.
2. Open the APK and approve installation from that source if Android asks.
3. Launch Swiper.

The Android APK is a debug-signed build for direct testing. It is not a Play Store release.

## Desktop controls

| Input | Action |
|---|---|
| **↑ / W** | Upper lane |
| **↓ / S** | Lower lane |
| **Space** | Pause / resume offline Practice |
| **R** | Restart offline Practice |
| **F11** | Toggle fullscreen |
| **Ctrl + Shift + O** | Open online Swiper |
| **Ctrl + Shift + P** | Open offline Practice |
| **Ctrl + Q** | Exit |

## Build from source

Requirements: Node.js 22+.

```bash
git clone https://github.com/playswiper/Download.git
cd Download
npm install
npm start
```

Desktop package commands:

```bash
npm run build:win
npm run build:mac
npm run build:linux
```

Android requirements: Node.js 22+, Android SDK platform 35, Android build tools 35, Java 17, and Gradle 8.9. Generate the official launcher icons before building.

```bash
npm install
npm run build:icon
cd android
gradle assembleDebug
```

The cross-platform GitHub Actions workflow builds each target and commits the resulting installers into `downloads/`. It does not create tags or GitHub Releases. The Windows app is currently unsigned, and the macOS app is not signed or notarized; operating systems may display security warnings on first launch.

## Official links

- [Play Swiper](https://playswiper.com)
- [Browser game repository](https://github.com/playswiper/Swiper)
- [Download repository](https://github.com/playswiper/Download)
- [Report an issue](https://github.com/playswiper/Download/issues)

---

*Swiper is an independent game project by playswiper.*
