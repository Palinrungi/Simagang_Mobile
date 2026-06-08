# Simagang Mobile

**Simagang Mobile** adalah aplikasi pendamping berbasis seluler untuk **Sistem Informasi Magang Kementerian Komunikasi dan Digital (KOMDIGI)**. Aplikasi ini dirancang secara khusus untuk mempermudah peserta magang dalam mengelola kegiatan operasional harian mereka secara fleksibel langsung dari *smartphone*.

---

## Fitur Utama (Features)

Aplikasi ini memiliki beberapa fitur utama yang sudah terintegrasi atau disiapkan untuk terhubung dengan API Laravel:

1. **Autentikasi (Login/Logout)** 
   Menggunakan *Token-Based Authentication* (Sanctum) dengan desain UI yang modern.
2. **Absensi Harian (Check In / Check Out)** 
   Peserta magang dapat melakukan absensi masuk dan keluar yang dilengkapi dengan unggahan foto *selfie* langsung dari kamera perangkat. Saat *Check In*, pengguna dapat memilih status (Hadir, Izin, atau Sakit).
3. **Riwayat Absensi & Statistik** 
   Menampilkan rekapitulasi kehadiran (Total Hadir, Izin, Sakit, Persentase Disiplin) dan daftar lengkap histori absen.
4. **Catatan Harian (Logbook)** 
   Memudahkan peserta mencatat kegiatan magang harian dan memantaunya dalam bentuk daftar riwayat yang rapi. Tersedia sinkronisasi otomatis (*Draft* offline & sinkronisasi ke server).
5. **Mikro Skill (Tugas Tambahan)** 
   Peserta magang dapat melihat dan mengerjakan modul mikro skill atau tugas khusus yang diberikan oleh mentor, serta mengunggah bukti pengerjaannya.
6. **Sistem Notifikasi (FCM)** 
   Terhubung dengan Firebase Cloud Messaging untuk menerima *Push Notification* secara *real-time*.

---

## Spesifikasi Teknis & Tech Stack

*   **Framework Utama**: [Flutter](https://flutter.dev/) (SDK 3.x)
*   **Bahasa Pemrograman**: Dart
*   **Target Platform**: Android & iOS
*   **State Management**: `provider`
*   **Networking / HTTP Client**: `dio`
*   **Date & Time Formatting**: `intl`
*   **Akses Kamera/Galeri**: `image_picker`
*   **Local Storage**: `shared_preferences`
*   **Push Notifications**: `firebase_messaging` & `firebase_core`

---

## Persyaratan Sistem (Requirements)

Untuk dapat menjalankan dan mengembangkan *source code* ini, Anda membutuhkan:

*   **Flutter SDK**: Versi `3.19.0` atau yang lebih baru.
*   **Dart SDK**: Sesuai dengan bawaan Flutter SDK yang terinstal.
*   **Android Studio / VS Code**: Lengkap dengan *plugin* Flutter & Dart.
*   **Android Toolchain**: 
    *   Compile SDK Version: 34 (direkomendasikan)
    *   Min SDK Version: 21 (Android 5.0 Lollipop)
    *   Kotlin Version: 2.1.20 (telah dikonfigurasi di `settings.gradle.kts`)
*   **Koneksi Backend**: Aplikasi ini membutuhkan Backend Laravel (API) yang aktif. Pastikan server web sudah berjalan sebelum melakukan login tanpa mode *bypass*.

---

## Cara Menjalankan Project (Getting Started)

1. **Clone/Download Project**
   Buka folder project di VS Code atau Android Studio.
2. **Install Dependensi**
   Buka terminal di root folder project dan jalankan:
   ```bash
   flutter pub get
   ```
3. **Konfigurasi URL API (PENTING)**
   Buka file `lib/core/constants.dart`. Sesuaikan `baseUrl` dengan alamat server Web Backend Anda.
   *   Jika testing lokal dengan Laravel: `http://<IP-KOMPUTER-ANDA>:8000/api`
   *   Jika sudah di-*hosting*: `https://domain-anda.com/api`
4. **Jalankan Aplikasi**
   Pastikan emulator Android/iOS sudah menyala, atau sambungkan perangkat fisik melalui kabel/Wireless Debugging.
   ```bash
   flutter run
   ```

---

## Dokumentasi API
Untuk panduan spesifik mengenai *endpoint* API, cara integrasi, atau apa saja kode backend yang perlu disiapkan oleh tim Web, silakan baca dokumentasinya di file:
* **[api_development_guide.md](api_development_guide.md)**
* **[flutter_simagang_knowledge.md](flutter_simagang_knowledge.md)** (Berisi _source code_ lengkap Laravel siap pakai).

---
*Dibuat untuk mempermudah kegiatan magang di KOMDIGI.*
