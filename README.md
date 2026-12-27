<p align="center">
  <img src="assets/branding/app_icon.png" width="84" alt="DJNeed App Icon" />
</p>

<h1 align="center">DJNeed</h1>

<p align="center">
  Minimalist, 100% offline-first DJ companion for harmonic mixing and quick song capture.<br/>
  <strong>v1.1.0</strong> · Rp0 Permanently · No Login · No Ads · Android & iOS (Sideload Safe)
</p>

---

## Preview

| Camelot (`Safe`) | Camelot (`Pro`) | Library |
| :---: | :---: | :---: |
| <img src="docs/screenshots/camelot_safe.png" width="240" alt="Camelot Wheel Safe Mode" /> | <img src="docs/screenshots/camelot_pro.png" width="240" alt="Camelot Wheel Pro Mode" /> | <img src="docs/screenshots/library.png" width="240" alt="Offline Song Library" /> |

---

## Features (`v1.1.0`)

### 1. Camelot (Harmonic Wheel & Compatible Keys)
- **Interactive 24-Key Camelot Wheel** (`CustomPainter`, 60 fps) with minor (`1A–12A`) inner ring and major (`1B–12B`) outer ring.
- **Smooth Sliding Switch — `Safe` | `Pro`:**
  - **`Safe`:** Highlights `Selected`, `+1 Energy`, `-1 Energy`, and `Relative Major/Minor` with concise mixing tips.
  - **`Pro`:** Highlights `+2 Boost` (*peak-hour lift*), `+1 Semitone` (*dramatic lift*), `Parallel Major/Minor` (*same root bass*), and `Mood Shift` (*emotional blend*).
- **Key Details:** Displays **Camelot + Standard Key**, **Traktor Open Key** (`8A → 1m`, `9A → 2m`, etc.), and all **7 diatonic scale notes**.
- **Quick Save Shortcut:** 1-tap bookmark button opens **Add Song** with the active Camelot key pre-filled.

### 2. BPM (BPM Calculator & Tempo Bridges) *(New in `v1.1.0`)*
- **Tap Tempo & Precision Readout:** Tactile **Tap** pad (8-tap rolling average, 2.5s auto-reset), tap readout to edit BPM directly, and `-1` / `Reset` / `+1` controls.
- **Tempo Bridges (2×2 Grid):** Live calculations for **`÷2` Half-Time**, **`×2` Double-Time**, **`3/4` Bridge** (`House → Hip-hop`), and **`4/3` Bridge** (`Hip-hop → House`). Tap any tile to apply it as the active BPM.
- **Pitch Fader `%` Calculator:** Compare **Track A BPM → Track B BPM** (with 1-tap swap) to see the exact pitch `%`, BPM delta, and safe fader range tag (`±6%`, `±8%`, `±10%`, or `Wide`).
- **Quick Save Shortcut:** 1-tap bookmark button opens **Add Song** with the active BPM pre-filled.

### 3. Library (Offline Song Queue)
- **Fast Capture:** Only **`Song Title`** is required; **`Artist`**, **`Tag`** (`Idea`, `Opener`, `Peak`, `Sample`, `Mashup`), **`Key`**, **`BPM`**, and **`Notes`** are optional.
- **Checklist Status:** Track songs you heard that haven't been added to your DJ software yet (`All` | `To Add` | `Added`).
- **Search & Symmetrical Filters:** Search by title, artist, tag, key, or notes; filter by status and tag.
- **Local JSON Backup & Restore:** Export and import your entire Library to a local `.json` file (preserves 100% of fields).

---

## Tech Stack & Hard Constraints
- **Framework:** Flutter `3.38.10` (Dart `3.10.9`)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Database:** Drift (SQLite) running in a background isolate (`track_ideas` table, schema v2)
- **UI & Design System:** Matte charcoal dark minimalism (`#0E1013`), symmetrical rounded geometry (`12px` unified gaps, concentric radii), floating pill header & bottom navbar with smooth sliding pill animations, zero neon/glow/clutter.
- **Hard Constraints:**
  - **100% Offline-First & Rp0:** Zero backend, zero analytics, no `INTERNET` permission in `android/app/src/main/AndroidManifest.xml`.
  - **No `ffmpeg_kit_flutter`:** Keeps binary size lean and license clean.
  - **iOS Sideload Safe:** Deployment target `15.0` with **no App Extensions** (safe for free Apple ID limits).
  - **Android Target:** `minSdk 24` (`arm64-v8a` release APK).

---

## Releases & Installation (GitHub Actions)

Two independent workflows let you build/release **Android** or **iOS** separately (via **Actions → Run workflow** or by pushing tags):

| Platform | Workflow | Output Artifact | Install Method |
| :--- | :--- | :--- | :--- |
| **Android** | [`.github/workflows/release-android.yml`](.github/workflows/release-android.yml) (`v*` / `android-v*`) | `DJNeed-android-arm64-v8a.apk` | Direct install |
| **iOS (Unsigned)** | [`.github/workflows/release-ios.yml`](.github/workflows/release-ios.yml) (`v*` / `ios-v*`) | `DJNeed-unsigned.ipa` | Sideload via SideStore, AltStore Classic, or Sideloadly |

---

## Local Development

```bash
flutter pub get
dart run build_runner build --force-jit
flutter analyze
flutter test
```

> Note: `--force-jit` is used for `build_runner` on Flutter `3.38.10` / Dart `3.10.9` due to transitive build hooks from `sqlite3`; it does not affect runtime AOT release builds.

To regenerate launcher icons and native splash screens from `assets/branding/`:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

---

## Roadmap
See [`docs/roadmap_pengembangan_v1_0_0_v2_0.md`](docs/roadmap_pengembangan_v1_0_0_v2_0.md) for planned features in `v1.2`–`v2.0` (Pitch-Shift Key Calculator, Delay Matrix, Full-Track BPM Inspector with native Kotlin/Swift streaming decoders, Spectrogram, Live Mic BPM, Waveform/Cue Points, and RTA).
