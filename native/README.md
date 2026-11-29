# Swiper — Native apps

Swiper is being rebuilt as a native Flutter application. The interface, animation system, and offline Practice game are written in Dart/Flutter rather than Electron or a hosted HTML page.

## Downloads

- [Windows 10/11 (x64)](downloads/Swiper-Windows.zip)
- [macOS (Apple Silicon)](downloads/Swiper-macOS.dmg)
- [Linux x64](downloads/Swiper-Linux-x64.tar.gz)
- [Android APK](downloads/Swiper-Android.apk)

Release binaries are stored in the repository's `downloads/` folder using Git LFS. Build locally on each target OS, sign with the publisher's verified identity, verify the signature, and only then replace the published file. No GitHub Releases are used.

## Native app features

- Native Flutter interface with smooth animated ambient lighting and transitions.
- Native Practice game rendered with Flutter CustomPainter and frame-driven gameplay.
- Swipe/tap lane controls, randomized obstacles, pause, restart, score and timer.
- Online play opens the official live Swiper website in the system browser.
- Native black-glass bottom dock with Full screen, Exit, and More actions.
- Mystarsnight publisher branding; platform signatures must be created with the verified certificates described in `../SIGNING.md`.
- No Electron runtime and no HTML-based desktop shell.

## Build locally

Install the stable Flutter SDK and the platform toolchain:

```bash
cd native
flutter create --project-name swiper --org com.playswiper --platforms=windows,macos,linux,android .
flutter pub get
flutter run
```

Desktop builds:

```bash
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

Android:

```bash
flutter build apk --release
```

## Current boundary

Native Practice is self-contained. Online play currently opens playswiper.com in the device browser; the full online multiplayer website has not yet been ported into the native Flutter client.
