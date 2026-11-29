# Swiper publisher signing

Publisher branding is **Mystarsnight — https://www.mystarsnight.com**. Branding text is not a cryptographic signature. Public releases must be signed with certificates issued to the verified publisher identity; never use a self-signed certificate for public distribution.

## Required signing identities

### Windows

Obtain a commercial Authenticode OV code-signing certificate whose verified subject is the legal publisher that owns the Mystarsnight brand. Keep the PFX and password outside the repository. Sign the app executable and installer with SHA-256 and a trusted RFC 3161 timestamp, then verify with:

```powershell
signtool verify /pa /v .\Swiper.exe
```

A valid signature displays the verified publisher, but SmartScreen reputation still accumulates over time. A new signed app can still show an initial warning.

### macOS

A website name alone cannot issue a Developer ID signature. The publisher must enroll in the Apple Developer Program and obtain a **Developer ID Application** certificate for the verified account identity. Sign with Hardened Runtime and a secure timestamp, submit for Apple notarization, and staple the ticket before distributing the DMG.

Verify with:

```bash
codesign --verify --deep --strict --verbose=2 Swiper.app
spctl --assess --type execute --verbose=4 Swiper.app
```

### Android

Create and retain a private release keystore controlled by the publisher. Configure the Flutter Android Gradle release signing block to read the keystore path, alias, and passwords from local environment variables or a secure secrets manager. Never commit the keystore or `key.properties`. Keep the same signing key for every update or Android will treat it as a different app.

Verify with:

```bash
apksigner verify --verbose --print-certs Swiper-Android.apk
```

### Linux

Create a publisher-controlled GPG signing key and publish its fingerprint on the official Mystarsnight website. Sign the final TAR.GZ or AppImage with a detached signature:

```bash
gpg --armor --detach-sign Swiper-Linux-x64.tar.gz
gpg --verify Swiper-Linux-x64.tar.gz.asc Swiper-Linux-x64.tar.gz
```

## Local build and signing policy

- Build each target using its native toolchain (Windows on Windows, macOS on macOS, Linux on Linux, Android with the Android SDK).
- Do not add analytics, hosted databases, remote update services, or third-party web dependencies to the native Practice app.
- Practice must remain playable offline. Online multiplayer may open the first-party playswiper.com service.
- Never put signing secrets in Git, source files, issue comments, or chat messages.
- Do not label a build signed until its signature and publisher identity have been verified on the corresponding OS.
