# Roadmap Pengembangan
## DJNeed — Camelot & Offline Library

Strategi rilis menggunakan pendekatan bertahap: fokus pada **DJNeed `v1.0.0`** yang ramping dan langsung kepakai sehari-hari (**Camelot Wheel `Safe`/`Pro` + Offline Song Library**), lalu tambahkan utilitas tempo dan inspeksi audio full-track mulai `v1.1`.

---

## Milestone 1 — v1.0.0 (Camelot & Offline Library MVP)
**Target Utama:** Rilis utilitas 2 tab yang ringan, minimalis, simetris, dan 100% offline (Android `.apk` + iOS `.ipa` *unsigned*).

### Fase 1: Fondasi, Desain Minimalis & CI/CD
- [x] Inisialisasi proyek Flutter **DJNeed** (package `djneed`, app ID `com.djneed.app`).
- [x] Sistem desain matte charcoal minimalis, rounded simetris (`12px` unified gap, `radiusCard: 20`, `radiusControl: 12`), header *centered*, navbar *pill highlight*, tanpa dot/LED/emot/neon.
- [x] 2 workflow GitHub Actions terpisah: `release-android.yml` (`DJNeed-android-arm64-v8a.apk`) dan `release-ios.yml` (`DJNeed-unsigned.ipa`, iOS 15.0+, tanpa App Extension).

### Fase 2: Tab `Camelot`
- [x] Teori musik 24 kunci (`camelot_math.dart`: Camelot ↔ Standard Key, Traktor **Open Key**, 7 *diatonic scale notes*, `Safe` & `Pro` moves) + unit test.
- [x] **Interactive Camelot Wheel** (`CustomPainter`, target 60 fps) dengan toggle mode **`Safe`** (`Selected`, `+1 Energy`, `-1 Energy`, `Relative`) & **`Pro`** (`+2 Boost`, `+1 Semitone`, `Parallel Major/Minor`, `Mood Shift`).
- [x] Shortcut 1 tap **`Add song to Library`** dengan Key Camelot otomatis terisi.

### Fase 3: Tab `Library` & Finalisasi Rilis
- [x] Database Drift SQLite (`track_ideas`, `schemaVersion: 2`), CRUD cepat (1 field wajib `Song Title`), checklist `To Add` / `Added`.
- [x] Search & filter simetris (`All` | `To Add` | `Added` + `Tag`).
- [x] Backup & Restore `.json` lokal + unit test round-trip.
- [ ] Uji menyeluruh di HP Android & iPhone (sideload via SideStore/AltStore/Sideloadly).
- [ ] Rekam demo singkat, lengkapi `README.md`, dan terbitkan tag `v1.0.0`.

---

## Milestone 2 — v1.1 (Tempo, Pitch & Full-Track Inspect)
- [ ] **Pitch-Shift Calculator:** Jarak geser semitone & cents terpendek antar Track A & Track B.
- [ ] **Tap Tempo & Delay/Reverb Matrix:** Ketuk tempo manual + tabel durasi `1/4`, `1/8`, `1/8D`, `1/16`, `1/4T` dalam `ms`.
- [ ] **Tab Inspect (Audio File & Full-Track BPM Analyzer):**
  - Kontrak `MethodChannel` (`com.djneed.app/decoder`) + `EventChannel` (`com.djneed.app/decoder_progress`).
  - Decoder native streaming chunking **Android (Kotlin `MediaExtractor` + `MediaCodec`)** dan sekuensial **iOS (Swift `AVAudioFile` + `AVAudioConverter` + `defer` cleanup)** yang menghitung *low-band onset envelope* (~100 Hz) lalu membuang raw PCM di native.
  - Engine BPM *autocorrelation* di Dart `Isolate` (`68–135`, `88–175`, `100–200`, `Auto`), *confidence score*, deteksi *tempo drift*, grafik mini energi ketukan, koreksi `÷2`/`×2`, dan `analysis_cache`.

---

## Milestone 3 — v1.2 (Deep Inspection & Live Input)
- [ ] **Spectrogram / FFT Inspector:** Visualisasi spektrum frekuensi lokal untuk mendeteksi *frequency cut-off* (file *upscale*).
- [ ] **Mode Dynamic BPM:** *Sliding window* (12–15 detik) untuk melacak pergeseran tempo pada lagu *live* atau *disco/funk*.
- [ ] **Live Mic BPM Detector:** Deteksi tempo dari speaker luar menggunakan aliran mikrofon.
- [ ] **Master Tempo Off Simulator:** Kalkulator pergeseran nada otomatis saat BPM digeser pada *deck*.

---

## Milestone 4 — v1.3 (Struktur Lagu & Cue Points)
- [ ] **Interactive Waveform:** Render gelombang penuh dari hasil ekstraksi chunk.
- [ ] **Tap-to-Mark Cue Points:** Penanda untuk Intro, Verse, Build-up, Drop, dan Bridge.
- [ ] **Cue Sheet Export:** Ekspor peta waktu (*timestamp*) ke teks atau JSON.

---

## Milestone 5 — v2.0 (Live Room & Practice Suite)
- [ ] **Real-Time Analyzer (RTA) & dB Meter:** Pengukur kebisingan dan distribusi frekuensi via mikrofon secara *real-time*.
- [ ] **A-B Loop Practice Player:** Pemutar audio dengan kontrol *time-stretch* dan *pitch* independen untuk latihan atau pencarian *sample*.
