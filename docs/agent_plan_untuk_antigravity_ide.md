# Agent Execution Plan (Antigravity IDE)
## Project: DJNeed — All-in-One DJ & Producer Utility (`v1.0.0`)

Dokumen ini adalah instruksi kerja terstruktur untuk **AI Agent di Antigravity IDE**. Jalankan setiap fase secara berurutan, verifikasi hasil setiap langkah sebelum pindah ke fase berikutnya, dan patuhi seluruh batasan arsitektur.

---

## 0. Hard Constraints (Wajib Dipatuhi)
1. **Rp0 & 100% Offline-First:** Jangan tambahkan Firebase, Supabase, analytics berbayar, atau API eksternal apa pun.
2. **Dilarang Memakai `ffmpeg_kit_flutter`:** Paket resmi sudah pensiun dan fork GPL membengkakkan ukuran app. Gunakan native decoder (`MediaExtractor`/`MediaCodec` di Android, `AVAudioFile`/`AVAudioConverter` di iOS) via `MethodChannel`.
3. **iOS Sideload Safe:** Set iOS deployment target ke `15.0`. **Jangan** tambahkan iOS App Extension (Widget, Share Extension, dll.).
4. **Sequential Read di iOS:** Jangan pernah melakukan *seek* (`framePosition`) ke tengah file saat membaca audio dengan `AVAudioFile` di iOS (sangat lambat pada FLAC/MP3). Selalu baca sekuensial dari frame 0.
5. **Memory Safe DSP:** Native decoder wajib memproses audio per chunk (2–4 detik), mengonversi ke mono 11.025/22.05 kHz, meringkas menjadi array *low-band onset envelope* (~100 Hz, ~120 KB untuk lagu 5 menit), lalu membuang raw PCM di native (RAM puncak audio < ~5 MB). Dart `Isolate` menerima `Float32List` ringkas tersebut untuk *autocorrelation* & analisis tempo agar main thread tetap **60 fps**.

---

## 1. Target Struktur Folder
```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/app_theme.dart          # Dark-mode studio minimalist
│   ├── database/app_database.dart    # Drift SQLite (analysis_cache, mashup_pairs)
│   └── utils/hash_utils.dart         # Fast hash: size + 64KB head + 64KB tail
└── features/
    ├── harmonic_lab/
    │   ├── domain/camelot_math.dart  # Mapping Camelot <-> Key, semitone/cents
    │   ├── presentation/lab_screen.dart
    │   └── presentation/widgets/camelot_wheel_painter.dart
    ├── inspector/
    │   ├── data/audio_decoder_channel.dart  # MethodChannel + EventChannel
    │   ├── domain/bpm_isolate.dart          # Onset envelope + autocorrelation
    │   └── presentation/inspect_screen.dart
    └── vault/
        ├── data/vault_repository.dart
        ├── domain/json_backup_service.dart
        └── presentation/vault_screen.dart
```

---

## 2. Kontrak MethodChannel & EventChannel

### Channel Names
- MethodChannel: `com.djneed.app/decoder`
- EventChannel: `com.djneed.app/decoder_progress`

### Methods
1. `analyzeFile`
   - **Input Map:** `{ "path": String, "targetSampleRate": int (default 11025) }`
   - **Output Map:** `{ "durationMs": int, "sampleRate": int, "onsetEnvelope": Float32List, "envelopeRateHz": double }`
   - Native menghitung `onsetEnvelope` (~100 Hz *low-band energy*) per chunk 2–4 detik dan membuang raw PCM sebelum mengembalikan hasil.
2. `cancelAnalysis`
   - Menghentikan loop decoding yang sedang berjalan dan membersihkan file sementara (`tmp` di iOS).
3. `readMetadata`
   - **Input Map:** `{ "path": String }`
   - **Output Map:** `{ "title": String?, "artist": String?, "codec": String, "bitrateKbps": int?, "sampleRate": int, "channels": int, "durationMs": int, "fileSizeBytes": int, "coverArtBytes": Uint8List? }`

### Progress Event Payload
- `{ "progress": double (0.0..1.0), "stage": "decoding" | "completed" | "cancelled" | "error" }`

---

## 3. Skema Database Lokal (Drift / SQLite)

1. **`analysis_cache`**
   - `fileHash` (TEXT, PRIMARY KEY) — hash cepat (ukuran + 64 KB awal & akhir)
   - `fileName` (TEXT)
   - `durationMs` (INTEGER)
   - `detectedBpm` (REAL)
   - `confidence` (REAL)
   - `bpmRange` (TEXT)
   - `hasTempoDrift` (INTEGER/BOOL)
   - `energyBarsJson` (TEXT) — array mini energi ketukan untuk grafik UI
   - `analyzedAt` (INTEGER)

2. **`mashup_pairs`**
   - `id` (TEXT, PRIMARY KEY / UUID)
   - `trackATitle` (TEXT)
   - `trackAKey` (TEXT)
   - `trackABpm` (REAL)
   - `trackBTitle` (TEXT)
   - `trackBKey` (TEXT)
   - `trackBBpm` (REAL)
   - `targetBpm` (REAL, nullable)
   - `pitchShiftSemitones` (REAL)
   - `pitchShiftCents` (REAL)
   - `notes` (TEXT)
   - `createdAt` (INTEGER)

---

## 4. Urutan Eksekusi Agent (Step-by-Step)

- **Step 1 — Scaffold & Theme:** Inisialisasi proyek (`flutter create --org com.djneed --project-name djneed .`), set Android `minSdk 24` & iOS `15.0` (tanpa App Extension), buat struktur folder, install dependencies runtime (`flutter_riverpod`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `file_picker`, `share_plus`, `crypto`, `uuid`) & dev (`drift_dev`, `build_runner`), dan bangun tema dark studio + 3-tab bottom navigation shell.
- **Step 2 — Lab Feature:** Implementasi `camelot_math.dart`, tulis unit test untuk jarak semitone/cents dan pasangan harmonik, lalu bangun `CamelotWheelPainter` + Tap Tempo & Delay Calc.
- **Step 3 — Drift DB & Vault Feature:** Bangun tabel `analysis_cache` dan `mashup_pairs` (termasuk `targetBpm`), generate Drift code (`dart run build_runner build`), buat CRUD repository, search/filter, service ekspor/impor JSON, dan unit test round-trip `json_backup_service.dart`.
- **Step 4 — Native Audio Decoder (Android + iOS):** Implementasi Kotlin `MediaExtractor`/`MediaCodec` dan Swift `AVAudioFile`/`AVAudioConverter` sesuai kontrak channel di atas dengan perhitungan *low-band onset envelope* (~100 Hz) yang identik per chunk dan pembuangan raw PCM di native. Pastikan Swift membersihkan file `tmp` di blok `defer`.
- **Step 5 — Dart Isolate BPM Engine:** Implementasi *autocorrelation* pada `onsetEnvelope` dengan dukungan parameter `bpmRange` (`68–135`, `88–175`, `100–200`, `Auto`), output *confidence score*, dan flag *tempo drift*. Tambahkan unit test dengan sinyal pulse sintetik (mis. 120 BPM & 128 BPM).
- **Step 6 — Inspect UI Wiring:** Hubungkan pemilih file, cache hash lookup, progress bar + cancel, grafik mini energi ketukan, tombol `÷2` / `×2`, dan aksi **Send to Lab**.
- **Step 7 — CI/CD GitHub Actions:** Buat `.github/workflows/release.yml` yang mem-build:
  - Android: `flutter build apk --release --split-per-abi`
  - iOS: `flutter build ios --release --no-codesign` → zip `Payload/Runner.app` menjadi `DJNeed-unsigned.ipa`
  - Upload kedua artefak ke GitHub Releases saat ada tag `v*`.

---

## 5. Verifikasi Sebelum Selesai
- Jalankan `flutter analyze` dan pastikan nol error/warning kritis.
- Jalankan `flutter test` untuk memastikan test `camelot_math.dart`, `bpm_isolate.dart`, dan `json_backup_service.dart` lulus.
- Pastikan tidak ada hardcoded API key atau permission internet yang tidak diperlukan.