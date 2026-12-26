# Product Requirements Document (PRD)
## DJNeed — Focused Harmonic Utility (MVP v1.0.0)

| Atribut | Detail |
| :--- | :--- |
| **Nama Aplikasi** | DJNeed (`com.djneed.app`) |
| **Versi** | `v1.0.0` (Focused Harmonic MVP) |
| **Model Biaya** | Rp0 permanen (100% offline-first, tanpa backend, tanpa login, tanpa iklan) |
| **Platform** | Android (`arm64-v8a` APK) & iOS 15.0+ (Unsigned IPA untuk sideload) |
| **Tech Stack** | Flutter, Riverpod, `CustomPainter` |
| **CI/CD & Rilis** | GitHub Actions (2 workflow terpisah: `release-android.yml` & `release-ios.yml`) → GitHub Releases |
| **Estetika UI** | Dark matte minimalist, modern simple, rounded simetris, header *centered*, tanpa dot/LED, tanpa emot, tanpa warna neon |

---

## 1. Tujuan & Latar Belakang
Merampingkan **DJNeed `v1.0.0`** menjadi aplikasi utilitas harmonik satu layar yang **ringan, instan dibuka, fokus, dan bebas hambatan** untuk kebutuhan nyata DJ saat mixing maupun *prep*:
1. Pencarian pasangan nada harmonik instan melalui **Interactive Camelot Wheel**.
2. Perhitungan pergeseran nada terpendek (**semitone** & **cents**) melalui **Pitch-Shift Calculator**.
3. Fondasi kode bersih & 100% offline dengan pipeline rilis otomatis terpisah untuk Android APK dan iOS unsigned `.ipa`.

**Target Pengguna Sekunder (Reviewer Portofolio):** Rekruter dan engineer yang mengunduh APK atau Unsigned IPA langsung dari GitHub Releases untuk menguji kualitas arsitektur, responsivitas UI, dan kestabilan aplikasi tanpa perlu membuat akun.

---

## 2. Ruang Lingkup Fitur MVP v1.0.0 (2-Tab Focused Harmonic Utility)

Navigasi menggunakan *pill-highlight* bottom navbar simetris dengan 2 tab: **`Camelot`** dan **`Pitch`**.

### Tab 1 — Camelot (Interactive Camelot Wheel)
- Menampilkan roda 24 kunci (`1A–12A` minor ring dalam, `1B–12B` major ring luar) dalam 1 layar penuh tanpa scroll.
- Mengetuk segmen otomatis menyorot 4 pasangan harmonik aman: **Selected** (*Same Key*), **`+1 Energy`**, **`-1 Energy`**, dan **Relative Major/Minor**.
- Dilengkapi **4 tombol *quick-jump*** simetris (grid 2×2) di bawah roda untuk langsung melompat ke kunci terkait.
- Center hub menampilkan kode Camelot dan notasi standar kunci aktif.

### Tab 2 — Pitch (Pitch-Shift Calculator & Harmonic Targets)
- Pemilih **Track A Key** & **Track B Key** melalui *2-column 24-Key Camelot Grid Picker* (tanpa dropdown default).
- Tombol tukar cepat (**Swap `⇄`**) di antara Track A dan Track B.
- Menghitung jarak pergeseran nada terpendek dalam **semitone** (`-6` s.d. `+6`) dan **cents** (`× 100`), beserta status kompatibilitas (*Harmonic* / *Shift*).
- Panel **Harmonic Targets** menampilkan 4 target harmonik untuk Track A beserta jumlah semitone untuk memindahkan Track B ke tiap target (tap untuk langsung menerapkan).

---

## 3. Batasan Platform & Non-Fungsional
- **Offline-First & Rp0:** Semua fitur wajib berjalan tanpa koneksi internet, tanpa backend, tanpa API eksternal, dan tanpa permission `INTERNET` yang tidak diperlukan.
- **Responsivitas UI:** Target **60 fps** pada interaksi Camelot Wheel dan transisi picker.
- **Estetika Konsisten:** Seluruh gap, tinggi kontrol, dan radius sudut mengikuti token geometri terpusat (`4px` grid & *concentric rounding*).
- **iOS Sideload Rp0:** Jangan menambahkan *iOS App Extension* (Widget, Share Sheet, dll.) di v1.0.0 agar aman terhadap batas 10 App ID/7 hari dan 3 aplikasi aktif pada Apple ID gratis. Distribusi `.ipa` unsigned dapat dipasang via SideStore (LocalDevVPN), AltStore Classic, atau Sideloadly.
- **Deployment Target:** Android `minSdk 24` (`arm64-v8a`), iOS minimal `15.0`.

---

## 4. Strategi Build & Distribusi CI/CD (2 Opsi Terpisah)
- **Android:** `.github/workflows/release-android.yml` (`ubuntu-latest`, Temurin JDK 17, Flutter `3.38.10`) → menghasilkan **`DJNeed-android-arm64-v8a.apk`** (trigger `workflow_dispatch`, tag `v*`, atau `android-v*`).
- **iOS (Unsigned):** `.github/workflows/release-ios.yml` (`macos-latest`, Flutter `3.38.10`, CocoaPods, `--no-codesign`) → menghasilkan **`DJNeed-unsigned.ipa`** (trigger `workflow_dispatch`, tag `v*`, atau `ios-v*`).

---

## 5. Out of Scope (Ditunda ke v1.1 – v2.0)
- **v1.1:**
  - Tap Tempo & Delay/Reverb Calculator (`1/4`–`1/16`, dotted & triplet).
  - Tab **Inspect** (Metadata Reader, Quality Indicator, Full-Track Streaming BPM Analyzer native Kotlin/Swift + Dart `Isolate`, SQLite `analysis_cache`, `÷2`/`×2`).
  - Tab **Vault** (Quick Track & Idea List `track_ideas` + checklist + search/filter + JSON Backup/Restore + tombol *Save to Vault* dari Inspect).
- **v1.2:** Spectrogram / FFT penuh, Dynamic BPM, Live Mic BPM Detector, Master Tempo Off Simulator.
- **v1.3:** Interactive Waveform + Cue Points + Cue Sheet Export.
- **v2.0:** Real-Time Analyzer (RTA), dB Meter, dan A-B Loop Practice Player.

---

## 6. Acceptance Criteria v1.0.0
- [ ] Aplikasi berjalan 100% dalam mode pesawat (offline).
- [ ] Interactive Camelot Wheel responsif (60 fps) dan menyorot pasangan harmonik dengan wrap-around `12 ↔ 1` yang akurat.
- [ ] Pitch-Shift Calculator mengembalikan jarak semitone (`-6..+6`) & cents terpendek secara akurat untuk seluruh kombinasi kunci.
- [ ] Tampilan bersih, minimalis, simetris, header *centered*, tanpa dot/LED, tanpa emot, dan tanpa warna neon.
- [ ] Dua workflow GitHub Actions terpisah (`release-android.yml` & `release-ios.yml`) menghasilkan `DJNeed-android-arm64-v8a.apk` dan `DJNeed-unsigned.ipa`.
