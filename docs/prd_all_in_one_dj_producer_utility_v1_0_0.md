# Product Requirements Document (PRD)
## DJNeed — Camelot, BPM & Offline Library (`v1.1.0`)

| Atribut | Detail |
| :--- | :--- |
| **Nama Aplikasi** | DJNeed (`com.djneed.app`) |
| **Versi** | `v1.1.0` (`v1.0.0` Released on GitHub) |
| **Model Biaya** | Rp0 permanen (100% offline-first, tanpa backend, tanpa login, tanpa iklan) |
| **Platform** | Android (`arm64-v8a` APK) & iOS 15.0+ (Unsigned IPA untuk sideload) |
| **Tech Stack** | Flutter, Riverpod, Drift (SQLite), `CustomPainter`, `file_picker`, `share_plus` |
| **CI/CD & Rilis** | GitHub Actions (2 workflow terpisah: `release-android.yml` & `release-ios.yml`) → GitHub Releases |
| **Estetika UI** | Dark matte minimalist, modern simple, rounded simetris (`12px` unified gap), header *centered*, navbar *pill highlight*, tanpa dot/LED, tanpa emot, tanpa warna neon |

---

## 1. Tujuan & Latar Belakang
**DJNeed `v1.0.0` (Released)** menghadirkan **Camelot Wheel (`Safe`/`Pro`)** dan **Offline Song Library**. Pada **`v1.1.0`**, DJNeed menambahkan **BPM Calculator** sebagai alat ketiga yang paling sering dipakai DJ sehari-hari secara **100% offline**:
1. **Interactive Camelot Wheel (`Safe` & `Pro`)** *(v1.0.0)* untuk mencari lawan kunci yang pas beserta Traktor Open Key dan *scale notes*.
2. **BPM Calculator** *(baru di v1.1.0)* untuk menghitung *Half/Double-Time*, *3/4 & 4/3 transition bridge*, **Tap Tempo**, dan **Pitch Fader `%`**.
3. **Offline Song Library (`track_ideas`)** *(v1.0.0)* untuk mencatat cepat lagu-lagu yang sedang didengar tapi belum sempat dimasukkan ke aplikasi DJ (Rekordbox/Serato/Traktor/djay), lengkap dengan status `To Add` / `Added` dan Backup/Restore `.json`.

**Target Pengguna Sekunder (Reviewer Portofolio):** Rekruter dan engineer yang mengunduh APK atau Unsigned IPA langsung dari GitHub Releases untuk menguji kualitas arsitektur, responsivitas UI, dan kestabilan aplikasi tanpa perlu membuat akun.

---

## 2. Ruang Lingkup Fitur `v1.1.0` (3 Tab Fokus)

Navigasi menggunakan *pill-highlight* bottom navbar simetris dengan 3 tab: **`Camelot`**, **`BPM`**, dan **`Library`**.

### Tab 1 — Camelot (Interactive Camelot Wheel & Compatible Keys)
- Roda 24 kunci (`1A–12A` minor ring dalam, `1B–12B` major ring luar) dengan highlight visual real-time.
- Kotak info kunci menampilkan **Camelot + Standard Key**, **Traktor Open Key** (mis. `9A · Em → Open Key 2m`), dan **7 not tangga nada** (*scale notes*).
- Tombol cepat **`Add song to Library`** (ikon bookmark) langsung membuka form tambah lagu dengan **Key Camelot** sudah terisi otomatis.
- Panel **Compatible Keys** dengan switch **`Safe` | `Pro`**:
  - **`Safe`:** `Selected`, `+1 Energy`, `-1 Energy`, `Relative Major/Minor`.
  - **`Pro`:** `+2 Boost` (*Peak-hour lift*), `+1 Semitone` (*Dramatic lift*), `Parallel Major/Minor` (*Same root bass*), dan `Mood Shift` (*Emotional blend*).
- Ketuk tile mana pun untuk langsung melompat ke kunci tersebut.

### Tab 2 — BPM (BPM Calculator & Tempo Bridges)
- **Input BPM Cepat:** Ketik angka manual (tap readout untuk edit), tombol nudge `-1` / `+1`, dan **Tap Tempo** ringan (rata-rata interval, auto-reset setelah 2,5 detik idle).
- **Half / Double & Transition Bridges:** Menampilkan hasil real-time untuk **`÷2` (Half-Time)**, **`×2` (Double-Time)**, **`3/4` (`×0.75`)**, dan **`4/3` (`×1.333`)**. Mengetuk salah satu tile langsung menerapkan nilai tersebut sebagai BPM aktif.
- **Pitch Fader `%` Calculator:** Bandingkan **Track A BPM → Track B BPM** untuk menghitung persentase geser pitch fader (`((B - A) / A) × 100%`) beserta indikator range aman (`±6%`, `±8%`, `±10%`, atau `Wide`).
- **Shortcut ke Library:** Tombol ikon bookmark 1 tap membuka form **Add Song** dengan nilai BPM aktif sudah terisi otomatis.

### Tab 3 — Library (Offline Song Queue)
- **Catat Cepat:** Hanya **1 field wajib (`Song Title`)**; **Artist**, **Tag** (`Idea`, `Opener`, `Peak`, `Sample`, `Mashup`), **Key Camelot**, **BPM**, dan **Notes** semuanya opsional.
- **Checklist Status (`To Add` / `Added`):** Tandai lagu yang sudah masuk ke app DJ (otomatis dicoret & pindah ke bawah).
- **Search & Filter Simetris:** Pencarian judul, artis, catatan, tag, atau key; filter status (`All` | `To Add` | `Added`) + filter `Tag`.
- **Backup & Restore `.json`:** Export & Import daftar Library ke file `.json` lokal agar aman saat ganti HP atau reinstall.

---

## 3. Skema Database Lokal (Drift / SQLite, `schemaVersion: 2`)
- **`track_ideas`**: `id` (PK / UUID), `title`, `artist`, `tag`, `bpm` (nullable), `camelotKey` (nullable), `notes`, `isDone`, `createdAt`.
- *(Tabel `analysis_cache` juga dipertahankan di schema untuk pengembangan Tab Inspect di `v1.2`.)*

---

## 4. Batasan Platform & Non-Fungsional
- **Offline-First & Rp0:** Semua fitur wajib berjalan tanpa koneksi internet, tanpa backend, tanpa API eksternal, dan tanpa permission `INTERNET` yang tidak diperlukan.
- **Responsivitas UI:** Target **60 fps** pada interaksi Camelot Wheel, switch `Safe`/`Pro`, dan perpindahan tab.
- **Estetika Konsisten:** Seluruh gap diseragamkan **`12px`**, `pagePadding: 16px`, `radiusCard: 20px`, `radiusControl: 12px`, `radiusInnerPill: 8px`, tanpa padding `MediaQuery` bocor pada nested `GridView`/`ListView`.
- **iOS Sideload Rp0:** Deployment target `15.0` tanpa *iOS App Extension* (aman untuk Apple ID gratis via SideStore/AltStore Classic/Sideloadly).
- **Deployment Target Android:** `minSdk 24` (`arm64-v8a`).

---

## 5. Strategi Build & Distribusi CI/CD (2 Opsi Terpisah)
- **Android:** `.github/workflows/release-android.yml` (`ubuntu-latest`, Temurin JDK 17, Flutter `3.38.10`) → **`DJNeed-android-arm64-v8a.apk`** (trigger `workflow_dispatch`, tag `v*`, atau `android-v*`).
- **iOS (Unsigned):** `.github/workflows/release-ios.yml` (`macos-latest`, Flutter `3.38.10`, CocoaPods, `--no-codesign`) → **`DJNeed-unsigned.ipa`** (trigger `workflow_dispatch`, tag `v*`, atau `ios-v*`).

---

## 6. Out of Scope (Ditunda ke v1.2 – v2.0)
- **v1.2:** Pitch-Shift Key Calculator, Delay/Reverb Matrix (`1/4`–`1/16`, dotted & triplet), dan Tab **Inspect** (Metadata Reader, Quality Indicator, Full-Track Streaming BPM Analyzer native Kotlin/Swift + Dart `Isolate` + `analysis_cache`).
- **v1.3:** Spectrogram / FFT penuh, Dynamic BPM, Live Mic BPM Detector, Master Tempo Off Simulator.
- **v1.4:** Interactive Waveform + Cue Points + Cue Sheet Export.
- **v2.0:** Real-Time Analyzer (RTA), dB Meter, dan A-B Loop Practice Player.

---

## 7. Acceptance Criteria v1.1.0
- [x] `v1.0.0` (`Camelot` + `Library`) dirilis di GitHub.
- [ ] Seluruh fitur berjalan 100% dalam mode pesawat (offline).
- [ ] Camelot Wheel akurat di mode `Safe` & `Pro` (termasuk wrap-around `12 ↔ 1`, `Open Key`, dan 7 *scale notes*).
- [ ] BPM Calculator akurat menghitung `÷2` (Half-Time), `×2` (Double-Time), `3/4`, `4/3`, Tap Tempo, dan Pitch Fader `%`.
- [ ] Shortcut *Add song to Library* dari tab Camelot & BPM menyimpan lagu dengan Key/BPM terisi otomatis.
- [ ] Library mendukung CRUD, checklist `To Add` / `Added`, search & filter simetris, serta Backup/Restore JSON utuh.
- [ ] Dua workflow GitHub Actions terpisah menghasilkan `DJNeed-android-arm64-v8a.apk` dan `DJNeed-unsigned.ipa`.
