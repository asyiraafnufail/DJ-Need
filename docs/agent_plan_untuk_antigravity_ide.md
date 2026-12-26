# Agent Execution Plan (Antigravity IDE)
## Project: DJNeed — Focused Harmonic Utility (`v1.0.0`)

Dokumen ini adalah instruksi kerja terstruktur untuk **AI Agent di Antigravity IDE**. Scope rilis **`v1.0.0`** dirampingkan menjadi **1 layar fokus (Camelot Wheel & Pitch-Shift Calculator)**. Spesifikasi teknis untuk **Inspect**, **Vault**, dan **Tap Tempo** tetap disimpan di bagian **Appendix (Blueprint `v1.1`)** agar tidak hilang saat pengembangan berikutnya.

---

## 0. Hard Constraints (Wajib Dipatuhi)
1. **Rp0 & 100% Offline-First:** Jangan tambahkan Firebase, Supabase, analytics berbayar, atau API eksternal apa pun. Jangan tambahkan permission `INTERNET` di `android/app/src/main/AndroidManifest.xml`.
2. **Dilarang Memakai `ffmpeg_kit_flutter`:** Paket resmi sudah pensiun dan fork GPL membengkakkan ukuran app. (Untuk `v1.1`, gunakan native decoder via `MethodChannel`.)
3. **iOS Sideload Safe:** Set iOS deployment target ke `15.0` (termasuk `ios/Podfile` dan `AppFrameworkInfo.plist`). **Jangan** tambahkan iOS App Extension (Widget, Share Extension, dll.).
4. **Minimalist UI Consistency:** Matte charcoal, *rounded* simetris (`4px` grid & *concentric rounding*), header *centered*, tanpa dot/LED, tanpa emot, dan tanpa warna neon.

---

## 1. Target Struktur Folder (`v1.0.0` Focused)
```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/app_theme.dart          # Matte minimalist theme + shared geometry tokens
│   ├── state/app_providers.dart      # Riverpod state providers
│   └── widgets/studio_components.dart # MinimalHeader, SurfaceCard, InsetBox, MinimalKeyButton, Camelot Picker
└── features/
    └── harmonic_lab/
        ├── domain/camelot_math.dart  # Mapping Camelot <-> Key, harmonic matches, semitone/cents
        ├── presentation/camelot_screen.dart
        ├── presentation/pitch_shift_screen.dart
        └── presentation/widgets/camelot_wheel_painter.dart
```

*(Catatan: Saat ini kode fitur `v1.1` seperti `inspector/`, `vault/`, `app_database.dart`, dan native decoder Kotlin/Swift masih tersimpan di repo dan **belum dihapus** agar bisa langsung dipakai saat `v1.1`.)*

---

## 2. CI/CD GitHub Actions (2 Workflow Terpisah)
1. **`.github/workflows/release-android.yml`** (`Release Android (APK)`)
   - Runner: `ubuntu-latest`, Temurin JDK `17`, Flutter `3.38.10`.
   - Trigger: push tag `v*` / `android-v*`, atau manual `workflow_dispatch` (input opsional `release_tag`).
   - Output: `DJNeed-android-arm64-v8a.apk`.
2. **`.github/workflows/release-ios.yml`** (`Release iOS (Unsigned IPA)`)
   - Runner: `macos-latest`, Flutter `3.38.10`, CocoaPods (`pod install --repo-update`), `--no-codesign`.
   - Trigger: push tag `v*` / `ios-v*`, atau manual `workflow_dispatch` (input opsional `release_tag`).
   - Output: `DJNeed-unsigned.ipa`.

---

## 3. Verifikasi Sebelum Selesai
- Jalankan `flutter analyze` dan pastikan **0 issues**.
- Jalankan `flutter test` dan pastikan `camelot_math_test.dart` (serta test fitur yang masih aktif di repo) lulus.
- Validasi sintaks YAML kedua workflow di `.github/workflows/`.
- Pastikan tidak ada `ffmpeg_kit_flutter`, tidak ada iOS App Extension, dan tidak ada permission `INTERNET` yang tidak diperlukan.

---

## Appendix — Blueprint Teknis `v1.1` (Disimpan untuk Tahap Berikutnya)

### A. Kontrak MethodChannel & EventChannel (`Inspect`)
- MethodChannel: `com.djneed.app/decoder`
- EventChannel: `com.djneed.app/decoder_progress`
- Methods:
  1. `analyzeFile`: Input `{ "path": String, "targetSampleRate": int (default 11025) }` → Output `{ "durationMs": int, "sampleRate": int, "onsetEnvelope": Float32List, "envelopeRateHz": double }`. Native (Kotlin `MediaExtractor`/`MediaCodec`, Swift sekuensial `AVAudioFile`/`AVAudioConverter` dari frame 0 + cleanup `tmp` di `defer`) menghitung *low-band onset envelope* (~100 Hz) per chunk 2–4 detik dan membuang raw PCM di native (RAM < ~5 MB).
  2. `cancelAnalysis`: Hentikan loop decoding dan bersihkan file sementara.
  3. `readMetadata`: Input `{ "path": String }` → Output `{ "title", "artist", "codec", "bitrateKbps", "sampleRate", "channels", "durationMs", "fileSizeBytes", "coverArtBytes" }`.
- Progress Event Payload: `{ "progress": double (0.0..1.0), "stage": "decoding" | "completed" | "cancelled" | "error" }`.

### B. Skema Database Lokal (`Drift / SQLite`, `schemaVersion: 2`)
1. **`analysis_cache`**:
   - `fileHash` (TEXT, PK — SHA-256 dari `fileSize + 64KB head + 64KB tail`)
   - `fileName` (TEXT), `durationMs` (INTEGER), `detectedBpm` (REAL), `confidence` (REAL), `bpmRange` (TEXT), `hasTempoDrift` (BOOL), `energyBarsJson` (TEXT), `analyzedAt` (INTEGER)
2. **`track_ideas`** (Quick Track & Idea List untuk Tab Vault):
   - `id` (TEXT, PK / UUID)
   - `title` (TEXT, wajib)
   - `artist` (TEXT, default `''`)
   - `tag` (TEXT, default `'Idea'` — `Idea` | `Opener` | `Peak` | `Sample` | `Mashup`)
   - `bpm` (REAL, nullable)
   - `camelotKey` (TEXT, nullable)
   - `notes` (TEXT, default `''`)
   - `isDone` (BOOL, default `false`)
   - `createdAt` (INTEGER)
