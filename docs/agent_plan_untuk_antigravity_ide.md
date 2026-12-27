# Agent Execution Plan (Antigravity IDE)
## Project: DJNeed — Camelot, BPM & Offline Library (`v1.1.0`)

Dokumen ini adalah instruksi kerja terstruktur untuk **AI Agent di Antigravity IDE**. **`v1.0.0`** (`Camelot` + `Library`) sudah dirilis di GitHub. Scope aktif **`v1.1.0`** adalah **3 tab fokus (`Camelot`, `BPM`, & `Library`)**. Blueprint teknis untuk **`Inspect`**, **Pitch-Shift Key Calculator**, dan **Delay Matrix** tetap disimpan di bagian **Appendix (`v1.2`)**.

---

## 0. Hard Constraints (Wajib Dipatuhi)
1. **Rp0 & 100% Offline-First:** Jangan tambahkan Firebase, Supabase, analytics berbayar, atau API eksternal apa pun. Jangan tambahkan permission `INTERNET` di `android/app/src/main/AndroidManifest.xml`.
2. **Dilarang Memakai `ffmpeg_kit_flutter`:** Gunakan native decoder via `MethodChannel` saat mengaktifkan fitur `Inspect` di `v1.2`.
3. **iOS Sideload Safe:** Set iOS deployment target ke `15.0` (termasuk `ios/Podfile` dan `AppFrameworkInfo.plist`). **Jangan** tambahkan iOS App Extension (Widget, Share Extension, dll.).
4. **Minimalist UI & Symmetrical Spacing:** Matte charcoal, rounded simetris (`sectionGap`/`elementGap`/`gridGap`: `12px`, `pagePadding`: `16px`, `radiusCard`: `20px`, `radiusControl`: `12px`, `radiusInnerPill`: `8px`), header *centered*, navbar *pill highlight*, tanpa dot/LED/emot/neon. Selalu beri `padding: EdgeInsets.zero` pada nested `GridView`/`ListView`.

---

## 1. Struktur Aktif (`v1.1.0` — 3 Tab)
```text
lib/
├── main.dart
├── app.dart                                         # 3-tab Pill Navbar: Camelot | BPM | Library
├── core/
│   ├── theme/app_theme.dart                         # Matte minimalist theme + geometry tokens
│   ├── database/app_database.dart                   # Drift SQLite v2 (track_ideas, analysis_cache)
│   ├── state/app_providers.dart                     # Riverpod providers
│   └── widgets/studio_components.dart               # MinimalHeader, SurfaceCard, InsetBox, PillSegmentedControl, Camelot Picker
└── features/
    ├── harmonic_lab/
    │   ├── domain/camelot_math.dart                 # 24 keys, Open Key, scale notes, Safe & Pro moves
    │   ├── presentation/camelot_screen.dart         # Camelot Wheel + Safe/Pro + Add song shortcut
    │   └── presentation/widgets/camelot_wheel_painter.dart
    ├── bpm_calculator/
    │   ├── domain/bpm_math.dart                     # Half/Double, 3/4 & 4/3 bridges, Pitch Fader %
    │   └── presentation/bpm_screen.dart             # Tap Tempo + Bridges + Pitch Fader % + Add song shortcut
    └── vault/
        ├── data/vault_repository.dart               # CRUD, checklist toggle, search/filter
        ├── domain/json_backup_service.dart          # Export/Import JSON v2
        └── presentation/vault_screen.dart           # Library UI + showTrackIdeaEditor()
```

*(Catatan: Modul `features/inspector/` serta native decoder Kotlin/Swift tetap disimpan utuh di repo untuk diaktifkan kembali pada `v1.2`.)*

---

## 2. Skema Database Lokal (`Drift / SQLite`, `schemaVersion: 2`)
1. **`track_ideas`** (aktif di Tab **`Library`**):
   - `id` (TEXT, PK / UUID)
   - `title` (TEXT, wajib)
   - `artist` (TEXT, default `''`)
   - `tag` (TEXT, default `'Idea'` — `Idea` | `Opener` | `Peak` | `Sample` | `Mashup`)
   - `bpm` (REAL, nullable)
   - `camelotKey` (TEXT, nullable)
   - `notes` (TEXT, default `''`)
   - `isDone` (BOOL, default `false`)
   - `createdAt` (INTEGER)
2. **`analysis_cache`** (siap pakai untuk `v1.2 Inspect`):
   - `fileHash` (TEXT, PK), `fileName` (TEXT), `durationMs` (INTEGER), `detectedBpm` (REAL), `confidence` (REAL), `bpmRange` (TEXT), `hasTempoDrift` (BOOL), `energyBarsJson` (TEXT), `analyzedAt` (INTEGER)

---

## 3. CI/CD GitHub Actions (2 Workflow Terpisah)
1. **`.github/workflows/release-android.yml`** (`Release Android (APK)`)
   - Runner: `ubuntu-latest`, Temurin JDK `17`, Flutter `3.38.10`.
   - Trigger: tag `v*` / `android-v*`, atau manual `workflow_dispatch` (opsional `release_tag`).
   - Output: `DJNeed-android-arm64-v8a.apk`.
2. **`.github/workflows/release-ios.yml`** (`Release iOS (Unsigned IPA)`)
   - Runner: `macos-latest`, Flutter `3.38.10`, CocoaPods (`pod install --repo-update`), `--no-codesign`.
   - Trigger: tag `v*` / `ios-v*`, atau manual `workflow_dispatch` (opsional `release_tag`).
   - Output: `DJNeed-unsigned.ipa`.

---

## 4. Verifikasi Sebelum Selesai
- `flutter analyze` → **0 issues**.
- `flutter test` → seluruh test (`camelot_math_test.dart`, `bpm_math_test.dart`, `json_backup_service_test.dart`, `bpm_isolate_test.dart`, `widget_test.dart`) lulus.
- Validasi YAML kedua workflow di `.github/workflows/`.
- Pastikan tidak ada `ffmpeg_kit_flutter`, tidak ada iOS App Extension, dan tidak ada permission `INTERNET` yang tidak diperlukan.

---

## Appendix — Blueprint `v1.2` (`Inspect`, Pitch-Shift Key, Delay Matrix)
- MethodChannel: `com.djneed.app/decoder` (`analyzeFile`, `cancelAnalysis`, `readMetadata`)
- EventChannel: `com.djneed.app/decoder_progress` (`{ progress, stage }`)
- Native (Kotlin `MediaExtractor`/`MediaCodec`, Swift sekuensial `AVAudioFile`/`AVAudioConverter` dari frame 0 + cleanup `tmp` di `defer`) menghitung *low-band onset envelope* (~100 Hz) per chunk 2–4 detik dan membuang raw PCM di native (RAM < ~5 MB).
