# CodeSnap 

CodeSnap adalah aplikasi Mobile berbasis **Flutter** untuk membuat (generate) dan memindai (scan) QR Code. Aplikasi ini terintegrasi dengan **Firebase** untuk sistem autentikasi pengguna dan penyimpanan riwayat aktivitas secara *real-time* dan berbasis cloud.

## Fitur Utama

* **User Authentication**: Sistem Login dan Register aman menggunakan Firebase Auth.
* **Generate QR Code**: Membuat QR Code dari teks atau link URL secara instan.
* **Scan QR Code**: Memindai QR Code menggunakan kamera HP dengan cepat.
* **Riwayat (History)**: Menyimpan semua aktivitas scan dan generate ke Firebase Firestore.
* **User-Based Data**: Riwayat bersifat privat (setiap user hanya bisa melihat datanya sendiri).
* **Modern UI**: Menggunakan Material 3 Design.

## Teknologi yang Digunakan

* **Framework**: [Flutter](https://flutter.dev/) (Dart)
* **Backend**: Firebase (Google)
    * Authentication (Email & Password)
    * Cloud Firestore (Database)
* **Packages Utama**:
    * `qr_flutter` (Untuk generate QR)
    * `mobile_scanner` (Untuk scan via kamera)
    * `firebase_auth` & `cloud_firestore`

## Cara Menjalankan Project (Installation)

Jika Anda ingin menjalankan project ini di komputer lokal (Local Machine):

1.  **Clone Repository**
    ```bash
    git clone [https://github.com/ZuyyinaAmalia/CodeSnap.git](https://github.com/ZuyyinaAmalia/CodeSnap.git)
    cd CodeSnap
    ```

2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```

3.  **Konfigurasi Firebase (Penting)**
    Karena file konfigurasi Firebase bersifat rahasia, file `google-services.json` tidak disertakan di repository ini.
    * Buat project di [Firebase Console](https://console.firebase.google.com/).
    * Unduh `google-services.json` milik Anda.
    * Letakkan file tersebut di folder: `android/app/google-services.json`.

4.  **Konfigurasi Database**
    * Pastikan Firestore Database sudah aktif.
    * Buat **Composite Index** di Firestore untuk collection `history` dengan field:
        * `userId` (Ascending)
        * `timestamp` (Descending)

5.  **Jalankan Aplikasi**
    Pastikan emulator menyala atau HP terhubung.
    ```bash
    flutter run
    ```

## Persyaratan Sistem

* Flutter SDK versi terbaru
* Android SDK (Min SDK Version: 21)
* Koneksi Internet (untuk akses Firebase)

