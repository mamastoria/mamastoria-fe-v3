---
description: Create Android Keystore for Release
---

# Cara Membuat Upload Keystore untuk Android

Untuk membuild aplikasi Android versi release (APK/AAB) dan agar fitur seperti Google Sign-In berfungsi di production, Anda memerlukan Keystore.

## 1. Generate Keystore File

Jalankan perintah berikut di terminal (Powershell/CMD):

**Windows:**

```powershell
keytool -genkey -v -keystore c:\Users\shwen\Documents\DATA TPA\New folder\FE-MamaStoriaComics_v2\android\app\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Mac/Linux:**

```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

> **Catatan:**
>
> - `upload-keystore.jks`: Nama file keystore.
> - `upload`: Nama alias untuk kunci tersebut.
> - Simpan password yang Anda buat! Anda akan membutuhkannya setiap kali build release.

## 2. Jawab Pertanyaan

Saat menjalankan perintah di atas, Anda akan diminta memasukkan password dan informasi identitas:

1.  **Password:** Masukkan password kuat (misal: `mamastoria123` - _Ganti dengan yang aman!_)
2.  **Re-enter Password:** Masukkan ulang password.
3.  **What is your first and last name?:** Nama Anda / Developer.
4.  **Organizational Unit:** misal `IT` atau `Mobile`.
5.  **Organization:** misal `MamaStoria`.
6.  **City/Locality:** Kota Anda.
7.  **State/Province:** Provinsi Anda.
8.  **Country Code:** `ID` (untuk Indonesia).
9.  **Konfirmasi:** Ketik `yes`.

## 3. Buat File `key.properties`

Buat file baru di `android/key.properties` (jangan masukkan ke git/repository publik!).

Isinya:

```properties
storePassword=<password_yang_anda_buat>
keyPassword=<password_yang_anda_buat>
keyAlias=upload
storeFile=upload-keystore.jks
```

## 4. Konfigurasi `build.gradle`

Buka `android/app/build.gradle` dan tambahkan konfigurasi signing sebelum blok `android`.

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    // ... config lainnya

    signingConfigs {
        release {
            keyAlias = keystoreProperties['keyAlias']
            keyPassword = keystoreProperties['keyPassword']
            storeFile = keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword = keystoreProperties['storePassword']
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.release
            // ... minify dll
        }
    }
}
```

## 5. Dapatkan SHA-1 Fingerprint (PENTING untuk Google Sign-In)

Setelah keystore dibuat, Anda perlu mendapatkan kode SHA-1 untuk dimasukkan ke Firebase Console.

Jalankan perintah ini:

```powershell
keytool -list -v -keystore c:\Users\shwen\Documents\DATA TPA\New folder\FE-MamaStoriaComics_v2\android\app\upload-keystore.jks -alias upload
```

Copy kode **SHA1** yang muncul dan masukkan ke Firebase Console -> Project Settings -> Add Fingerprint.
