# Swiper — Native apps

Swiper is a native Flutter/Dart application. It is not an Electron wrapper and does not load a hosted HTML app as its desktop interface.

## Downloads

- [Windows 10/11 x64](downloads/Swiper-Windows.zip)
- [macOS Apple Silicon](downloads/Swiper-macOS-arm64.dmg)
- [macOS Intel](downloads/Swiper-macOS-x64.dmg)
- [Linux x64](downloads/Swiper-Linux-x64.tar.gz)
- [Android APK](downloads/Swiper-Android.apk)

The downloadable binaries are stored in this repository with Git LFS. This project does not publish GitHub Releases. Rebuild and replace these files after signing each new version; do not publish unsigned binaries as official releases.

## Native app features

- Native Flutter interface with animated lighting and transitions.
- Local Practice game rendered by Flutter CustomPainter.
- Swipe/tap lane controls, pause, restart, score, and timer.
- Practice runs offline without a third-party hosted backend.
- Online play opens the first-party https://playswiper.com website in the system browser; the online multiplayer website has not yet been ported into the native Flutter client.
- Native bottom dock with Full screen, Exit, and More actions.
- Publisher branding: Mystarsnight · https://www.mystarsnight.com

## Build locally

Install Flutter stable and each platform's official build tools. Then:

```bash
cd native
flutter pub get
flutter run
```

Build on the target operating system:

```bash
flutter build windows --release
flutter build macos --release
flutter build linux --release
flutter build apk --release
```

See [SIGNING.md](SIGNING.md) before distributing builds. Never commit certificates, private keys, passwords, or signing keystores.

## Distribution status

The repository contains previously generated LFS binaries. Their signatures and runtime behavior must be verified on the target operating systems before describing them as signed or production-ready. Source changes alone do not update the binaries in `downloads/`.
