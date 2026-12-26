# DJNeed — All-in-One DJ & Producer Utility (`v1.0.0`)

**DJNeed** (`com.djneed.app`) is a **100% offline-first, Rp0-cost** Flutter audio utility for DJs and producers featuring full-track low-memory BPM analysis, interactive Camelot Wheel calculations, and local mashup pair management.

## Features (v1.0.0 MVP)
- **Lab (Harmonic & Tempo)**
  - Interactive 24-key Camelot Wheel (`CustomPainter`) highlighting Same Key, `+1`/`-1` Energy Shift, and Relative Major/Minor.
  - Pitch-Shift Calculator displaying shortest chromatic distance in **semitones** and **cents**.
  - Tap Tempo pad & Delay/Reverb calculator (`1/4`, `1/8`, `1/8D`, `1/16`, `1/4T` ms).
- **Inspect (Audio File & Full-Track BPM Analyzer)**
  - Reads `.mp3`, `.wav`, `.flac`, and `.m4a` metadata, cover art, and quality badge (*Lossless*, *High 320 kbps*, *Compressed*).
  - On-device native chunked streaming decoder (`MediaExtractor`/`MediaCodec` on Android, sequential `AVAudioFile`/`AVAudioConverter` on iOS) that computes a ~100 Hz low-band onset envelope and discards raw PCM in native (**< ~5 MB** audio RAM).
  - Dart `Isolate` autocorrelation engine with BPM Range selector (`68–135`, `88–175`, `100–200`, `Auto`), confidence score, tempo drift detection, beat energy bar chart, `÷2`/`×2` quick fix, and **Send to Lab**.
  - Fast SHA-256 hash cache (`fileSize + 64KB head + 64KB tail`) stored in Drift SQLite (`analysis_cache`).
- **Vault (Saved Mashup Pairs & Notes)**
  - Local CRUD for Track A/B pairs with `targetBpm`, pitch shift, and transition notes.
  - Search & filter by title, notes, Camelot key, and BPM range.
  - JSON Backup & Restore preserving 100% of fields.

## Native Platform Channels
- `MethodChannel`: `com.djneed.app/decoder` (`analyzeFile`, `cancelAnalysis`, `readMetadata`)
- `EventChannel`: `com.djneed.app/decoder_progress` (`{ progress, stage }`)

## Hard Constraints
- Zero backend, zero login, zero ads, no `INTERNET` permission in `AndroidManifest.xml`.
- No `ffmpeg_kit_flutter` dependency.
- iOS deployment target `15.0` with **no App Extensions** (safe for free Apple ID sideloading).

## Local Development
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs --force-jit
flutter analyze
flutter test
```

## Releases & Installation
Two separate GitHub Actions workflows are provided so you can build/release **Android** or **iOS** independently (via **Actions → Run workflow** or by pushing tags):
- **Android:** [`.github/workflows/release-android.yml`](.github/workflows/release-android.yml) — triggers on `v*` or `android-v*` tags (or manual run), outputs **`DJNeed-android-arm64-v8a.apk`** (direct install).
- **iOS (Unsigned):** [`.github/workflows/release-ios.yml`](.github/workflows/release-ios.yml) — triggers on `v*` or `ios-v*` tags (or manual run), outputs **`DJNeed-unsigned.ipa`** (sideload via SideStore, AltStore Classic, or Sideloadly).
