# Roadmap Pengembangan
## DJNeed — Harmonic & Audio Utility

Strategi rilis menggunakan pendekatan bertahap: fokus pada **DJNeed `v1.0.0`** yang ramping, bersih, dan instan dipakai (**Camelot Wheel & Pitch-Shift Calculator**), lalu tambahkan modul tempo, inspeksi audio full-track, dan daftar ide lagu secara inkremental mulai `v1.1`.

---

## Milestone 1 — v1.0.0 (Focused Harmonic MVP)
**Target Utama:** Rilis utilitas harmonik satu layar yang ringan, minimalis, dan siap pakai (Android `.apk` + iOS `.ipa` *unsigned*).

### Fase 1: Fondasi & Desain Minimalis
- [x] Inisialisasi proyek Flutter **DJNeed** (package `djneed`, app ID `com.djneed.app`).
- [x] Terapkan sistem desain matte charcoal minimalis, *rounded* simetris (`4px` grid & *concentric rounding*), header *centered*, tanpa dot/LED/emot/neon.
- [x] Konfigurasi 2 workflow GitHub Actions terpisah: `release-android.yml` (`DJNeed-android-arm64-v8a.apk`) dan `release-ios.yml` (`DJNeed-unsigned.ipa`, iOS 15.0+, tanpa App Extension).

### Fase 2: Camelot Wheel & Pitch-Shift Calculator
- [x] Implementasi model teori musik 24 kunci (`camelot_math.dart`: Camelot ↔ Standard Key, wrap-around `12 ↔ 1`, jarak semitone/cents terpendek) + unit test.
- [x] Bangun **Interactive Camelot Wheel** (`CustomPainter`, target 60 fps) + 4 tombol *quick-jump* harmonik di Tab **`Camelot`** (`camelot_screen.dart`).
- [x] Bangun **Pitch-Shift Calculator** (Track A ↔ Track B + tombol swap + *2-column Camelot Grid Picker* + *Harmonic Targets*) di Tab **`Pitch`** (`pitch_shift_screen.dart`).

### Fase 3: Perampingan UI & Finalisasi Rilis v1.0.0
- [ ] Uji menyeluruh di perangkat Android & iPhone (sideload via SideStore/AltStore/Sideloadly).
- [ ] Opsional: sembunyikan/pangkas modul non-v1.0.0 saat siap tag rilis `v1.0.0` (saat ini kode `Inspect`, `Vault`, dan `Tap Tempo` tetap disimpan sebagai fondasi `v1.1`).
- [ ] Lengkapi demo singkat di `README.md` dan terbitkan tag `v1.0.0`.

---

## Milestone 2 — v1.1 (Tempo, Full-Track Inspect & Quick Vault)
- [ ] **Tap Tempo & Delay/Reverb Matrix:** Ketuk tempo manual + tabel durasi `1/4`, `1/8`, `1/8D`, `1/16`, `1/4T` dalam `ms`.
- [ ] **Tab Inspect (Audio File & Full-Track BPM Analyzer):**
  - Kontrak `MethodChannel` (`com.djneed.app/decoder`) + `EventChannel` (`com.djneed.app/decoder_progress`).
  - Decoder native streaming chunking **Android (Kotlin `MediaExtractor` + `MediaCodec`)** dan sekuensial **iOS (Swift `AVAudioFile` + `AVAudioConverter` + `defer` cleanup)** yang menghitung *low-band onset envelope* (~100 Hz) lalu membuang raw PCM di native.
  - Engine BPM *autocorrelation* di Dart `Isolate` (BPM Range `68–135`, `88–175`, `100–200`, `Auto`), *confidence score*, deteksi *tempo drift*, grafik mini energi ketukan, koreksi `÷2`/`×2`, dan **Send to Lab**.
  - Local hash caching (`fileSize + 64KB head + 64KB tail`) di tabel Drift `analysis_cache`.
- [ ] **Tab Vault (Quick Track & Idea List):**
  - Tabel Drift `track_ideas` (1 field wajib: judul; opsional: artist, tag `Idea`/`Opener`/`Peak`/`Sample`/`Mashup`, BPM, key Camelot, notes, checklist `isDone`).
  - Search & filter simetris (`All`/`Todo`/`Done` + `Tag`), Backup/Restore `.json`, dan shortcut **Save to Vault** dari Tab Inspect.

---

## Milestone 3 — v1.2 (Deep Inspection & Live Input)
- [ ] **Spectrogram / FFT Inspector:** Visualisasi spektrum frekuensi lokal untuk mendeteksi *frequency cut-off* (file *upscale*).
- [ ] **Mode Dynamic BPM:** *Sliding window* (12–15 detik) untuk melacak pergeseran tempo pada lagu *live* atau *disco/funk*.
- [ ] **Live Mic BPM Detector:** Deteksi tempo dari speaker luar menggunakan aliran mikrofon.
- [ ] **Master Tempo Off Simulator:** Kalkulator pergeseran nada otomatis saat BPM digeser pada *deck*.

---

## Milestone 4 — v1.3 (Struktur Lagu & Cue Points)
- [ ] **Interactive Waveform:** Render gelombang penuh dari hasil ekstraksi chunk.
- [ ] **Tap-to-Mark Cue Points:** Penanda warna untuk Intro, Verse, Build-up, Drop, dan Bridge.
- [ ] **Cue Sheet Export:** Ekspor peta waktu (*timestamp*) ke teks atau JSON.

---

## Milestone 5 — v2.0 (Live Room & Practice Suite)
- [ ] **Real-Time Analyzer (RTA) & dB Meter:** Pengukur kebisingan dan distribusi frekuensi via mikrofon secara *real-time*.
- [ ] **A-B Loop Practice Player:** Pemutar audio dengan kontrol *time-stretch* dan *pitch* independen untuk latihan atau pencarian *sample*.
