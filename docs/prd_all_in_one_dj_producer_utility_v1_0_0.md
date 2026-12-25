# Product Requirements Document (PRD)
## DJNeed — All-in-One DJ & Producer Utility (MVP v1.0.0)

| Atribut | Detail |
| :--- | :--- |
| **Nama Aplikasi** | DJNeed (`com.djneed.app`) |
| **Versi** | `v1.0.0` (MVP Foundation) |
| **Model Biaya** | Rp0 permanen (100% offline-first, tanpa backend, tanpa login, tanpa iklan) |
| **Platform** | Android (`arm64-v8a` APK) & iOS 15.0+ (Unsigned IPA untuk sideload) |
| **Tech Stack** | Flutter, Riverpod, Drift (SQLite), Native `MethodChannel` (Kotlin & Swift), Dart `Isolate` |
| **CI/CD & Rilis** | GitHub Actions → GitHub Releases |
| **Estetika UI** | Dark-mode studio minimalist (kontras tinggi untuk ruang redup) |

---

## 1. Tujuan & Latar Belakang
Membangun aplikasi utilitas audio *single-user* sebagai proyek portofolio mobile engineering yang menonjolkan:
1. Pemrosesan sinyal digital (DSP) lokal untuk analisis BPM *full-track* hemat memori.
2. Integrasi native lintas platform tanpa dependensi *library* yang dihentikan (`ffmpeg_kit_flutter`).
3. Visualisasi interaktif (`CustomPainter`) untuk roda Camelot dan energi ketukan.
4. Pipeline rilis otomatis Android & iOS *unsigned* dengan biaya Rp0.

**Target Pengguna Sekunder (Reviewer Portofolio):** Rekruter dan engineer yang mengunduh APK atau Unsigned IPA langsung dari GitHub Releases untuk menguji kualitas arsitektur, responsivitas UI, dan stabilitas aplikasi tanpa perlu membuat akun.

---

## 2. Ruang Lingkup Fitur MVP v1.0.0

### Tab 1 — Lab (Harmonic & Tempo)
- **Interactive Camelot Wheel (`CustomPainter`):** Pilih satu *key* (notasi standar atau Camelot) → otomatis menyorot pasangan harmonik (*Same Key*, `+1/-1 Energy Shift`, *Relative Major/Minor*).
- **Pitch-Shift Calculator:** Input *Key* Track A & Track B → hitung jarak geser nada terpendek dalam **semitone** dan **cents**.
- **Tap Tempo & Delay/Reverb Calculator:** Input tempo manual via ketukan → hitung durasi `1/4`, `1/8`, `1/8D`, `1/16`, `1/4T` dalam milidetik (ms).

### Tab 2 — Inspect (Audio File & Full-Track BPM Analyzer)
- **Local File Metadata Reader:** Membaca file `.mp3`, `.wav`, `.flac`, `.m4a` (codec, bitrate, sample rate, channel, durasi, ukuran file, ID3 tags, dan *cover art*).
- **Quality Indicator:** Label cepat status kualitas (*Lossless*, *High 320 kbps*, atau *Compressed*).
- **Full-Track BPM Analyzer (Streaming On-Device DSP):**
  - Membaca 1 lagu penuh secara *chunk-by-chunk* (RAM konstan ~2–5 MB).
  - Pilihan **BPM Range**: `68–135`, `88–175`, `100–200`, `Auto`.
  - Progress bar persentase real-time dan tombol **Cancel**.
  - **Local Hash Cache** (ukuran file + 64 KB awal & akhir) di Drift/SQLite.
- **Kontrol Validasi:** Grafik mini energi ketukan, *confidence score*, deteksi *tempo drift*, tombol koreksi cepat `÷2` / `×2`, dan tombol **Send to Lab**.

### Tab 3 — Vault (Saved Pairs & Notes)
- **Mashup & Track Pair Saver:** Simpan kombinasi *Track A + Track B*, target BPM, *pitch shift*, dan catatan *timestamp* teks sederhana.
- **Search & Filter Lokal:** Cari berdasarkan judul, rentang BPM, atau *key*.
- **Backup & Restore JSON:** Ekspor dan impor data Vault ke file `.json` lokal.

---

## 3. Arsitektur Native Audio & DSP

Channel komunikasi Flutter ↔ Native:
- `MethodChannel`: `com.djneed.app/decoder`
- `EventChannel`: `com.djneed.app/decoder_progress`

| Lapisan | Android (Kotlin) | iOS (Swift) |
| :--- | :--- | :--- |
| **Streaming Decoder** | `MediaExtractor` + `MediaCodec` (chunk 2–4 detik) | `AVAudioFile` sekuensial dari frame 0 (tanpa *seek* pada FLAC/MP3) |
| **Downmix & Resample** | Konversi PCM ke mono 11.025 / 22.05 kHz | `AVAudioConverter` ke mono `Float32` 11.025 / 22.05 kHz |
| **Onset Envelope (Native)** | Hitung kurva energi frekuensi rendah (~100 titik/dtk) per chunk, buang raw PCM di native, kirim `Float32List` ringkas (~120 KB untuk lagu 5 menit) | Sama persis (identik dengan Android) |
| **Akses File** | SAF / `file_picker` stream | Salin sementara *security-scoped URL* ke `tmp`, hapus di blok `defer` |
| **DSP / BPM Engine** | Shared Dart `Isolate`: menerima `onsetEnvelope` dari native lalu menjalankan autocorrelation sesuai BPM Range, *confidence score*, *tempo drift*, dan grafik mini energi ketukan | Sama persis (shared logic di Dart) |

---

## 4. Batasan Platform & Non-Fungsional
- **Offline-First:** Semua fitur wajib berjalan tanpa koneksi internet.
- **Responsivitas UI:** Target **60 fps** pada Camelot Wheel dan progress bar; seluruh perhitungan DSP tidak boleh memblokir main UI thread.
- **iOS Sideload Rp0:** Jangan menambahkan *iOS App Extension* (Widget, Share Sheet, dll.) di v1.0.0 agar tidak menghabiskan batas 10 App ID/7 hari dan 3 aplikasi aktif pada Apple ID gratis. Distribusi `.ipa` unsigned dapat dipasang via SideStore (LocalDevVPN), AltStore Classic, atau Sideloadly.
- **Deployment Target:** Android minSdk 24 (`arm64-v8a`), iOS minimal `15.0`.
- **Memori:** Penggunaan RAM puncak audio **< ~5 MB** dengan membuang raw PCM di native per chunk setelah diringkas menjadi array float *onset envelope* (~120 KB untuk lagu 5 menit).

---

## 5. Out of Scope (Ditunda ke v1.1 – v2.0)
- Spectrogram / FFT penuh (ala Spek).
- Live Mic BPM Detector.
- Mode Dynamic BPM (grafik perubahan tempo per segmen).
- Interactive Waveform + Cue Points.
- Real-Time Analyzer (RTA), dB Meter, dan A-B Loop Practice Player.

---

## 6. Acceptance Criteria v1.0.0
- [ ] Semua 3 tab berfungsi penuh dalam mode pesawat.
- [ ] Analisis BPM *full-track* tidak menyebabkan *crash* OOM, menampilkan progres, dan bisa dibatalkan.
- [ ] File yang pernah dianalisis langsung terbuka instan dari cache SQLite.
- [ ] Backup & Restore JSON Vault menjaga integritas 100% field data.
- [ ] GitHub Actions menghasilkan `.apk` dan `.ipa` *unsigned* secara otomatis pada tag rilis `v1.0.0`.