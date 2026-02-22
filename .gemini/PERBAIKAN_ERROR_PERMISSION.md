# 🔧 PERBAIKAN ERROR: PathAccessException

## ❌ Error yang Muncul:

```
Terjadi kesalahan: PathAccessException: Cannot open file,
path = '/storage/emulated/0/Download/Misi Arka: Sang Penjaga Waktu.pdf'
(OS Error: Operation not permitted, errno = 1)
```

## 🔍 Penyebab Masalah:

1. **Permission tidak diminta dengan benar** untuk Android 10+ (API 29+)
2. **MANAGE_EXTERNAL_STORAGE permission** tidak ada di AndroidManifest.xml
3. **Scoped Storage** di Android 10+ memerlukan permission khusus untuk akses Downloads folder

---

## ✅ SOLUSI YANG DITERAPKAN:

### 1. Update `AndroidManifest.xml`

**File:** `android/app/src/main/AndroidManifest.xml`

**Perubahan:**

```xml
<!-- SEBELUM -->
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>

<!-- SESUDAH -->
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
    android:maxSdkVersion="29"/>
<!-- For Android 11+ (API 30+) to access all files -->
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"/>
```

**Penjelasan:**

- `maxSdkVersion="29"` pada WRITE_EXTERNAL_STORAGE karena Android 10+ menggunakan Scoped Storage
- `MANAGE_EXTERNAL_STORAGE` diperlukan untuk Android 11+ agar bisa akses Downloads folder

---

### 2. Update `video_save_mobile.dart`

**File:** `lib/core/service/video_save_mobile.dart`

**Perubahan Utama:**

- Tambahkan `import 'package:permission_handler/permission_handler.dart';`
- Request permission sebelum save file
- Fallback ke app directory jika permission ditolak

**Kode Baru:**

```dart
Future<void> _saveToDownloads(List<int> bytes, String fileName) async {
  if (Platform.isAndroid) {
    // Request storage permission
    PermissionStatus status = await Permission.storage.status;

    if (!status.isGranted) {
      status = await Permission.storage.request();
    }

    // For Android 11+, also request manageExternalStorage if storage is denied
    if (!status.isGranted) {
      if (await Permission.manageExternalStorage.isGranted) {
        status = PermissionStatus.granted;
      } else {
        final manageStatus = await Permission.manageExternalStorage.request();
        if (manageStatus.isGranted) {
          status = PermissionStatus.granted;
        }
      }
    }

    // If still no permission, save to app directory
    if (!status.isGranted) {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      throw Exception('Permission denied. File saved to app directory');
    }

    // Try to save to Downloads folder
    try {
      final downloadsDir = Directory('/storage/emulated/0/Download');
      final file = File('${downloadsDir.path}/$fileName');
      await file.writeAsBytes(bytes);

      // Notify MediaScanner
      await Process.run('am', [
        'broadcast', '-a', 'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
        '-d', 'file://${file.path}'
      ]);
    } catch (e) {
      // Fallback to app directory
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      throw Exception('Saved to app directory: ${directory.path}');
    }
  }
}
```

---

### 3. Update `credit_usage_modal.dart`

**File:** `lib/widgets/molecules/credit_usage_modal.dart`

**Perubahan:** Update permission request di 3 fungsi:

1. `_generateAndDownloadPdf()` - Download PDF
2. `_convertToHdAndDownload()` - Print HD
3. `_downloadMp4()` - Download MP4

**Kode Baru untuk Permission Request:**

```dart
// Request storage permission for mobile platforms
if (!kIsWeb) {
  PermissionStatus status;

  // Try storage permission first
  status = await Permission.storage.request();

  // For Android 11+ (API 30+), also request manageExternalStorage if storage is denied
  if (!status.isGranted) {
    // Check if manageExternalStorage is available and request it
    if (await Permission.manageExternalStorage.isGranted) {
      status = PermissionStatus.granted;
    } else {
      final manageStatus = await Permission.manageExternalStorage.request();
      if (manageStatus.isGranted) {
        status = PermissionStatus.granted;
      }
    }
  }

  // Also try photos/videos for Android 13+
  if (!status.isGranted) {
    status = await Permission.photos.request(); // untuk PDF
    // atau
    status = await Permission.videos.request(); // untuk MP4
  }

  if (!status.isGranted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Izin penyimpanan diperlukan untuk menyimpan file."),
        backgroundColor: AppColors.secondary,
      ),
    );
    return;
  }
}
```

---

## 📱 Cara Kerja Permission di Android:

### Android 9 dan dibawah (API 28-):

- Cukup request `WRITE_EXTERNAL_STORAGE`
- Langsung bisa akses `/storage/emulated/0/Download/`

### Android 10 (API 29):

- Mulai ada **Scoped Storage**
- Masih bisa pakai `WRITE_EXTERNAL_STORAGE` dengan `requestLegacyExternalStorage`
- Kita pakai `maxSdkVersion="29"` untuk kompatibilitas

### Android 11+ (API 30+):

- **Scoped Storage** wajib
- Perlu `MANAGE_EXTERNAL_STORAGE` untuk akses Downloads folder
- User akan diminta approve permission di Settings

### Android 13+ (API 33+):

- Perlu `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` untuk media files
- Kita request `Permission.photos` atau `Permission.videos`

---

## 🧪 TESTING:

### Test 1: Permission Dialog

1. Uninstall app (untuk reset permissions)
2. Install ulang
3. Coba download PDF
4. **VERIFIKASI:** Dialog permission muncul
5. **VERIFIKASI:** Klik "Allow" atau "Izinkan"

### Test 2: Download Berhasil

1. Setelah permission granted
2. Coba download PDF/Print HD/MP4
3. **VERIFIKASI:** Tidak ada error PathAccessException
4. **VERIFIKASI:** File tersimpan di `/storage/emulated/0/Download/`
5. **VERIFIKASI:** File terlihat di File Manager

### Test 3: Permission Ditolak

1. Coba download tanpa permission
2. **VERIFIKASI:** Muncul pesan "Izin penyimpanan diperlukan"
3. **VERIFIKASI:** File tidak didownload (atau fallback ke app directory)

---

## 🎯 HASIL YANG DIHARAPKAN:

### Skenario 1: Permission Granted

```
User klik Download → Permission dialog muncul → User klik Allow →
File tersimpan ke /storage/emulated/0/Download/ →
Notifikasi "Download berhasil!" → File terlihat di File Manager
```

### Skenario 2: Permission Denied

```
User klik Download → Permission dialog muncul → User klik Deny →
Notifikasi "Izin penyimpanan diperlukan untuk menyimpan file" →
Download dibatalkan
```

---

## 📋 CHECKLIST PERBAIKAN:

- [x] Tambah `MANAGE_EXTERNAL_STORAGE` permission di AndroidManifest.xml
- [x] Update `WRITE_EXTERNAL_STORAGE` dengan `maxSdkVersion="29"`
- [x] Tambah permission request di `video_save_mobile.dart`
- [x] Update permission request di `_generateAndDownloadPdf()`
- [x] Update permission request di `_convertToHdAndDownload()`
- [x] Update permission request di `_downloadMp4()`
- [x] Tambah fallback ke app directory jika permission ditolak
- [x] Tambah error handling yang lebih baik

---

## 🚀 LANGKAH SELANJUTNYA:

1. **Hot Restart** aplikasi (atau rebuild jika perlu)
2. **Uninstall** app lama (untuk reset permissions)
3. **Install** app baru
4. **Test** download PDF/Print HD/MP4
5. **Verifikasi** file tersimpan di Downloads folder

---

## ⚠️ CATATAN PENTING:

1. **MANAGE_EXTERNAL_STORAGE** adalah permission khusus yang memerlukan user approval di Settings
2. Untuk Android 11+, user akan diarahkan ke Settings untuk enable permission ini
3. Jika permission ditolak, file akan disimpan ke app directory sebagai fallback
4. Pastikan test di device dengan Android 10+ untuk memastikan permission bekerja

---

## 🔗 Referensi:

- [Android Storage Permissions](https://developer.android.com/training/data-storage)
- [Scoped Storage](https://developer.android.com/about/versions/11/privacy/storage)
- [MANAGE_EXTERNAL_STORAGE](https://developer.android.com/reference/android/Manifest.permission#MANAGE_EXTERNAL_STORAGE)
