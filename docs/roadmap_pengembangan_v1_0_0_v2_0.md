# Roadmap Pengembangan
## DJNeed — All-in-One DJ & Producer Utility

Strategi rilis menggunakan pendekatan bertahap: selesaikan fondasi modular **100% offline & Rp0** di `v1.0.0`, lalu tambahkan modul DSP lanjutan secara inkremental tanpa merombak arsitektur inti.

---

## Milestone 1 — v1.0.0 (MVP Foundation)
**Target Utama:** Rilis portofolio siap pakai (Android `.apk` + iOS `.ipa` *unsigned*).

### Fase 1: Setup & Fondasi Arsitektur
- [ ] Inisialisasi proyek Flutter **DJNeed** (package `djneed`, app ID `com.djneed.app`) dengan pola *feature-first* (`core/`, `features/harmonic_lab/`, `features/inspector/`, `features/vault/`).
- [ ] Konfigurasi tema *dark-mode studio minimalist* dan navigasi 3 tab.
- [ ] Setup `Riverpod`, `Drift` (SQLite), dan dependensi inti (`flutter_riverpod`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `file_picker`, `share_plus`, `crypto`, `uuid`, `drift_dev`, `build_runner`).
- [ ] Setup GitHub Actions workflow (`release.yml`) untuk auto-build Android `arm64-v8a` APK dan iOS 15.0+ `DJNeed-unsigned.ipa` (difinalisasi di Step 7 `agent_plan_untuk_antigravity_ide.md` setelah build/test inti lulus).

### Fase 2: Tab Lab (Harmonic & Tempo)
- [ ] Implementasi model teori musik (notasi standar ↔ Camelot Wheel & perhitungan jarak semitone/cents).
- [ ] Bangun widget interaktif **Camelot Wheel** dengan `CustomPainter`.
- [ ] Bangun **Pitch-Shift Calculator** (Track A vs Track B).
- [ ] Bangun **Tap Tempo** + tabel kalkulator *delay/reverb* (`1/4` hingga `1/16`, dotted & triplet).

### Fase 3: Tab Inspect & Full-Track BPM Engine
- [ ] Buat kontrak `MethodChannel` (`com.djneed.app/decoder`) + `EventChannel` (`com.djneed.app/decoder_progress`) untuk streaming progres dan pembatalan.
- [ ] Implementasi decoder streaming chunking **Android (Kotlin `MediaExtractor` + `MediaCodec`)** yang menghitung low-band *onset envelope* (~100 Hz) per chunk dan membuang raw PCM di native.
- [ ] Implementasi decoder streaming sekuensial **iOS (Swift `AVAudioFile` + `AVAudioConverter`)** yang menghitung low-band *onset envelope* (~100 Hz) per chunk dan membuang raw PCM di native.
- [ ] Implementasi algoritma *autocorrelation* pada `onsetEnvelope` dengan **BPM Range**, *confidence score*, deteksi *tempo drift*, dan ringkasan *energy bars* di Dart `Isolate`.
- [ ] Tambahkan *local hash caching* (ukuran file + 64 KB awal/akhir) ke tabel Drift `analysis_cache`.
- [ ] Bangun UI hasil inspeksi (metadata, status kualitas, grafik mini energi ketukan, *confidence score*, peringatan *tempo drift*, tombol `÷2`/`×2`, dan **Send to Lab**).

### Fase 4: Tab Vault & Finalisasi Rilis
- [ ] Bangun CRUD pasangan lagu (*mashup pair* termasuk `targetBpm`), catatan transisi, dan *search/filter*.
- [ ] Implementasi Ekspor & Impor backup `.json` yang menjaga 100% integritas field.
- [ ] Uji menyeluruh di perangkat Android & iPhone (sideload via SideStore/AltStore).
- [ ] Rekam video/GIF demo 45–60 detik, lengkapi `README.md`, dan terbitkan tag `v1.0.0`.

---

## Milestone 2 — v1.1 (Deep Inspection & Live Input)
- [ ] **Spectrogram / FFT Inspector:** Visualisasi spektrum frekuensi lokal untuk mendeteksi *frequency cut-off* (file *upscale*).
- [ ] **Mode Dynamic BPM:** *Sliding window* (12–15 detik) untuk melacak pergeseran tempo pada lagu *live* atau *disco/funk*.
- [ ] **Live Mic BPM Detector:** Deteksi tempo dari speaker luar menggunakan aliran mikrofon.
- [ ] **Master Tempo Off Simulator:** Kalkulator pergeseran nada otomatis saat BPM digeser pada *deck*.

---

## Milestone 3 — v1.2 (Struktur Lagu & Cue Points)
- [ ] **Interactive Waveform:** Render gelombang penuh dari hasil ekstraksi chunk.
- [ ] **Tap-to-Mark Cue Points:** Penanda berwarna untuk Intro, Verse, Build-up, Drop, dan Bridge.
- [ ] **Cue Sheet Export:** Ekspor peta waktu (*timestamp*) ke teks atau JSON.

---

## Milestone 4 — v2.0 (Live Room & Practice Suite)
- [ ] **Real-Time Analyzer (RTA) & dB Meter:** Pengukur kebisingan dan distribusi frekuensi via mikrofon secara *real-time*.
- [ ] **A-B Loop Practice Player:** Pemutar audio dengan kontrol *time-stretch* dan *pitch* independen untuk latihan atau pencarian *sample*.