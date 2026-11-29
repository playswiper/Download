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

## One desktop app. Two ways to play.

Swiper Desktop is a Windows application—not just a website shortcut and not an offline-only clone.

- **Online:** when connected, it opens the real Swiper game at [playswiper.com](https://playswiper.com). Your existing online experience, account sign-in, multiplayer, shop, profiles, and other live services remain part of the website.
- **Offline:** if there is no internet connection, or the live game cannot be reached, the app automatically opens a built-in, playable local Practice mode. It has its own polished desktop interface and saves your personal best on that computer.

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

Swiper Desktop includes native app menus, keyboard shortcuts, clickable lane controls in offline Practice, and game-controller support. The built-in offline Practice interface now has a language selector with **41 languages**: English, Spanish, French, German, Italian, Portuguese, Russian, Arabic, Japanese, Korean, Simplified Chinese, Hindi, Indonesian, Vietnamese, Dutch, Polish, Turkish, Swedish, Norwegian, Danish, Finnish, Greek, Hebrew, Thai, Bengali, Urdu, Persian, Malay, Filipino, Ukrainian, Czech, Slovak, Romanian, Hungarian, Bulgarian, Croatian, Serbian, Swahili, Afrikaans, Catalan, and Traditional Chinese. The language list is bundled in the app, works offline, and remembers the selected language on that computer. Your language choice is saved locally on that computer.

| Key / input | Action |
|---|---|
| **↑** or **W** | Move to the upper lane |
| **↓** or **S** | Move to the lower lane |
| **Space** or **Esc** | Pause or resume offline Practice |
| **R** | Restart the current offline run |
| **Ctrl + Shift + O** | Open the live online game |
| **Ctrl + Shift + P** | Open local offline Practice |
| **F11** | Toggle fullscreen |
| **Ctrl + + / - / 0** | Zoom in / out / reset zoom |

**Game controllers:** D-pad or left stick moves between lanes. The A button starts a run, and the Start button pauses or resumes. Controller support is available in the built-in offline Practice mode; online controller support depends on the live game's own controls.

The **Swiper** menu also lets you switch between online play and offline Practice without closing the desktop app. The **Controls** menu lists the main inputs, and **Help** links to the official website and desktop issue tracker.

Your offline Practice best is stored locally in the app's computer profile. Clearing app data or using a different Windows profile may reset that local record.



### Animated desktop experience

The offline Practice screen includes an animated ambient particle field, animated panel entrances, responsive button highlights, smooth eased lane switching, glowing player and obstacle effects, obstacle motion trails, particle bursts when switching lanes and on collisions, and a milestone celebration every 10 seconds. A **Visual experience** panel lets players toggle the animated background and gameplay effects independently, or enable Reduced motion. These preferences are saved locally. The ambient scene continues animating on the idle screen and pauses its animation loop when the app window is hidden.

## What needs internet?

| Feature | Internet required? |
|---|---|
| Live Swiper game | Yes |
| Account sign-in and cloud profile | Yes |
| Multiplayer and matchmaking | Yes |
| Online shop, coins, and orbs | Yes |
| Cloud leaderboards | Yes |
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

```powershell
git clone https://github.com/playswiper/Download.git
cd Download
npm install
npm start
npm run build:win
```

The packaged application is generated in `dist/win-unpacked`. To make a distributable ZIP, compress the contents of that folder—not the folder itself—so that `Swiper.exe` is immediately visible after extraction.

## Official links

- [Play Swiper](https://playswiper.com)
- [Swiper game repository](https://github.com/playswiper/Swiper)
- [Download repository and releases](https://github.com/playswiper/Download)
- [Report a desktop issue](https://github.com/playswiper/Download/issues)

---

*Swiper is an independent game project by playswiper.*
