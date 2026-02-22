---
description: Deploy Application to Firebase Hosting (Web)
---

# Panduan Deploy ke Web (Firebase Hosting)

Berikut adalah langkah-langkah untuk mempublikasikan aplikasi MamaStoria ke Web menggunakan Firebase Hosting.

## 1. Build Versi Web

Jalankan perintah ini di terminal untuk membuat file produksi untuk web.

```powershell
flutter build web --release
```

Hasil build akan berada di folder `build/web/`.

## 2. Deploy ke Firebase

Karena proyek ini sudah dikonfigurasi dengan Firebase Hosting (dilihat dari adanya `firebase.json`), Anda bisa langsung mendeploy dengan perintah:

// turbo
```powershell
firebase deploy --only hosting
```

## 3. Verifikasi

Setelah berhasil, Firebase akan memberikan URL (Contoh: `https://mama-storia-comics.web.app`). Buka URL tersebut untuk memastikan aplikasi berjalan dengan baik.

## Tips Tambahan

- **PWA Support:** Flutter web secara default mendukung PWA. Pengguna bisa "menginstall" aplikasi ke desktop atau home screen mereka.
- **CORS Issues:** Jika aplikasi memanggil API dari domain lain, pastikan domain web Anda sudah masuk dalam daftar allowed CORS di server backend.
- **Renderer:** Jika Anda mengalami masalah dengan rendering font atau gambar, Anda bisa mencoba memaksa renderer tertentu:
  - `flutter build web --release --web-renderer canvaskit` (Lebih smooth, tapi download awal lebih besar)
  - `flutter build web --release --web-renderer html` (Lebih ringan, tapi mungkin ada keterbatasan visual)
