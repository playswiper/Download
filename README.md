# Swiper Desktop

<div align="center">

# SWIPER

### Your game. Your desktop. Online or offline.

**[▶ PLAY SWIPER ONLINE](https://playswiper.com)**

[![Download for Windows](https://img.shields.io/badge/DOWNLOAD-WINDOWS%20DESKTOP-77BFFF?style=for-the-badge&logo=windows&logoColor=08111e)](https://github.com/playswiper/Download/releases/latest/download/Swiper-Windows.zip)

**[⬇ Download Swiper for Windows — ZIP](https://github.com/playswiper/Download/releases/latest/download/Swiper-Windows.zip)**

Extract the ZIP folder, open it, and double-click **Swiper.exe**.

</div>

---

## A desktop launcher built for Swiper

Swiper Desktop opens to a custom, native-app launcher bundled inside the Windows application. **The launcher is not part of the Swiper website** and does not add launcher code to the browser game.

- **Home:** launch online Swiper or local Practice with one click.
- **Controls center:** view keyboard shortcuts and game-controller inputs.
- **Settings:** tune animated backgrounds, interface motion, reduced motion, and compact layout.
- **About:** see what belongs to the desktop app and what requires internet.

The launcher uses a dark, layered interface with animated ambient particles, a custom animated Swiper mark, polished hover states, smooth page transitions, connection status, and locally saved preferences.

## One desktop app. Two ways to play.

- **Online:** opens the real Swiper game at [playswiper.com](https://playswiper.com). Your existing online experience, account sign-in, multiplayer, shop, profiles, and other live services remain part of the website.
- **Offline:** opens a built-in, playable local Practice mode. It saves your personal best on that computer.

The app does not pretend that online services work offline. Local practice results are not sent to cloud leaderboards, and offline mode does not invent coins, accounts, matches, or friends.

## Download and install

1. Select **Download Swiper for Windows — ZIP** above.
2. Wait for the ZIP to download.
3. Right-click the ZIP and choose **Extract All**.
4. Open the extracted folder.
5. Double-click **Swiper.exe**.

<details>
<summary><strong>Windows security note</strong></summary>

This early desktop build is not code-signed. Windows SmartScreen may show an unknown-publisher warning the first time you open it. Only use a build downloaded from this official repository. Do not run the executable from inside the ZIP preview; extract the complete folder first.
</details>

## Desktop controls

| Key / input | Action |
|---|---|
| **Ctrl + Shift + H** | Return to the desktop launcher |
| **Ctrl + Shift + O** | Open the live online game |
| **Ctrl + Shift + P** | Open local offline Practice |
| **↑** or **W** | Move to the upper lane |
| **↓** or **S** | Move to the lower lane |
| **Space** or **Esc** | Pause or resume offline Practice |
| **R** | Restart the current offline run |
| **F11** | Toggle fullscreen |
| **Ctrl + + / - / 0** | Zoom in / out / reset zoom |

**Game controllers:** D-pad or left stick moves between lanes. The A button starts a run, and the Start button pauses or resumes. Controller support is available in built-in offline Practice mode; online controller support depends on the live game's own controls.

## What needs internet?

| Feature | Internet required? |
|---|---|
| Live Swiper game | Yes |
| Account sign-in and cloud profile | Yes |
| Multiplayer and matchmaking | Yes |
| Online shop, coins, and orbs | Yes |
| Cloud leaderboards | Yes |
| Desktop launcher | No |
| Built-in offline Practice | No |
| Local Practice personal best | No |

## Release status

The Windows desktop build is an early release (version 1.0.1). It is intended for Windows 10/11 x64. The downloadable ZIP contains the executable and the runtime files it needs; keep the extracted files together.

## Apple App Store release preparation

**$1,100 in project funding is needed before Swiper's planned Apple App Store release.**

This is the project's estimated budget for development, device testing, compliance preparation, and release work. It is not an Apple fee and does not guarantee App Store approval. Apple's Developer Program enrollment and any applicable fees are separate and should be confirmed with Apple before release.

The Windows desktop edition and an Apple App Store edition are separate releases. This Windows download does not install an iPhone or iPad app.

## Build from source

Requirements: Node.js 22+ and Windows x64.

\`\`\`powershell
git clone https://github.com/playswiper/Download.git
cd Download
npm install
npm start
npm run build:win
\`\`\`

The packaged application is generated in \`dist/win-unpacked\`. To make a distributable ZIP, compress the contents of that folder—not the folder itself—so that \`Swiper.exe\` is immediately visible after extraction.

## Official links

- [Play Swiper](https://playswiper.com)
- [Swiper game repository](https://github.com/playswiper/Swiper)
- [Download repository and releases](https://github.com/playswiper/Download)
- [Report a desktop issue](https://github.com/playswiper/Download/issues)

---

*Swiper is an independent game project by playswiper.*
