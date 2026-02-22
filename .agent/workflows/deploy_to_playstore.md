---
description: Deploy Application to Google Play Store
---

# Panduan Deploy ke Play Store

Berikut adalah langkah-langkah lengkap untuk mempublikasikan aplikasi MamaStoria ke Google Play Store.

## 1. Persiapan Akhir (PENTING!)

### A. Update `key.properties`

Pastikan Anda sudah mengedit file `android/key.properties` dan memasukkan password yang benar (yang Anda buat saat generate keystore).

```properties
storePassword=PASSWORD_ANDA_DISINI
keyPassword=PASSWORD_ANDA_DISINI
keyAlias=upload
storeFile=upload-keystore.jks
```

### B. Cek Versi Aplikasi

Buka file `pubspec.yaml` dan pastikan versinya sudah benar.
Setiap kali upload build baru ke Play Store, `build number` (angka di belakang `+`) **HARUS** dinaikkan.
Contoh:

```yaml
version: 1.0.0+1  # Untuk rilis pertama
version: 1.0.0+2  # Untuk rilis kedua (perbaikan bug, dll)
```

### C. Update Konfigurasi Google/Firebase

Jika menggunakan Google Sign-In:

1. Pastikan Anda sudah mendapatkan SHA-1 dari keystore upload (lihat panduan `create_keystore`).
2. Masukkan SHA-1 tersebut ke Firebase Console.
3. Download `google-services.json` terbaru dan letakkan di `android/app/`.

### D. App Icon (Opsional tapi Disarankan)

Jika icon aplikasi masih default (logo Flutter), Anda sebaiknya menggantinya. Gunakan package `flutter_launcher_icons` untuk mempermudah.

## 2. Build Release Bundle (AAB)

Jalankan perintah ini di terminal untuk membuat file `.aab` (Android App Bundle). Google merekomendasikan AAB daripada APK untuk upload ke Play Store.

```powershell
flutter build appbundle --release
```

Jika berhasil, file akan muncul di:
`build\app\outputs\bundle\release\app-release.aab`

## 3. Upload ke Google Play Console

1.  Buka [Google Play Console](https://play.google.com/console).
2.  **Buat Aplikasi Baru** (jika belum).
3.  Isi **Store Listing**:
    - Judul Aplikasi, Deskripsi Singkat, Deskripsi Lengkap.
    - Icon (512x512 PNG).
    - Feature Graphic (1024x500 PNG).
    - Screenshot HP (min 2), Tablet 7 inch, Tablet 10 inch.
4.  Isi **App Content** (Rating, Privacy Policy, Ads, dll).
5.  Masuk ke menu **Production** (atau **Testing** > **Internal testing** untuk tes dulu).
6.  Klik **Create new release**.
7.  Upload file `app-release.aab` yang tadi dibuat.
8.  Isi **Release Notes**.
9.  Klik **Next**, review warning/error, lalu **Start Rollout**.

## Tips Tambahan

- **Keystore Hilang?** Hati-hati! Jika `upload-keystore.jks` hilang, Anda tidak bisa mengupdate aplikasi dengan package name yang sama. Simpan file ini dan passwordnya di tempat aman (Google Drive/LastPass), tapi JANGAN di public repo git.
- **Play App Signing:** Google akan mengelola signing key production Anda. Keystore yang kita buat adalah "Upload Key".
