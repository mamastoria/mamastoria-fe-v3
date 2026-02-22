# Push Notification untuk Download File

## Ringkasan

Telah ditambahkan push notification di status bar Android yang akan muncul setiap kali user berhasil mendownload file (PDF, MP4, PNG, JPG) ke folder Download.

## Perubahan yang Dilakukan

### 1. MainActivity.kt

**File**: `android/app/src/main/kotlin/com/mamastoria/app/MainActivity.kt`

#### Penambahan Import

- `android.app.NotificationChannel`
- `android.app.NotificationManager`
- `android.app.PendingIntent`
- `android.content.Intent`
- `android.net.Uri`
- `androidx.core.app.NotificationCompat`
- `androidx.core.app.NotificationManagerCompat`

#### Konstanta Baru

```kotlin
private val CHANNEL_ID = "download_channel"
private val NOTIFICATION_ID = 1001
```

#### Fungsi Baru

##### 1. `createNotificationChannel()`

- Membuat notification channel untuk Android 8.0+ (API 26+)
- Channel ID: `download_channel`
- Nama: "Download Notifications"
- Importance: DEFAULT

##### 2. `showDownloadNotification(fileName: String, filePath: String)`

- Menampilkan notification di status bar setelah file berhasil disimpan
- **Title**: "Download Selesai"
- **Content**: "{fileName} tersimpan di folder Download"
- **Icon**: Download done icon (bawaan Android)
- **Action**: Ketika di-tap, akan membuka folder Downloads
- **Auto-cancel**: Notification otomatis hilang setelah di-tap

#### Modifikasi Existing Code

Di method `saveFile`, setelah file berhasil disimpan:

```kotlin
val path = saveFileToDownloads(bytes, fileName, mimeType)
showDownloadNotification(fileName, path)  // ← Baris baru
result.success(path)
```

### 2. AndroidManifest.xml

**File**: `android/app/src/main/AndroidManifest.xml`

#### Permission Baru

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

Permission ini diperlukan untuk Android 13+ (API 33+) agar aplikasi bisa menampilkan notification.

## Cara Kerja

1. User mendownload file (PDF, MP4, PNG, JPG)
2. File disimpan ke folder Download menggunakan MediaStore API
3. Setelah berhasil disimpan, `showDownloadNotification()` dipanggil
4. Notification muncul di status bar dengan informasi:
   - Judul: "Download Selesai"
   - Pesan: "nama_file.ext tersimpan di folder Download"
5. User dapat tap notification untuk membuka folder Downloads
6. Notification otomatis hilang setelah di-tap

## Fitur Notification

✅ **Muncul di status bar** - User langsung tahu file sudah tersimpan
✅ **Informasi jelas** - Menampilkan nama file yang didownload
✅ **Actionable** - Tap untuk membuka folder Downloads
✅ **Auto-dismiss** - Hilang otomatis setelah di-tap
✅ **Compatible** - Support Android 8.0+ dengan notification channel
✅ **Branding** - Menampilkan logo aplikasi sebagai Large Icon

## Custom Logo

Untuk menampilkan logo aplikasi di notifikasi:
1. File logo disimpan di `android/app/src/main/res/drawable/ic_notification_logo.png`
2. Kode Native secara otomatis memuat logo ini dan menampilkannya sebagai `LargeIcon`
3. Jika logo tidak ditemukan, notifikasi tetap muncul tanpa Large Icon (fallback safe)

## Testing

Untuk menguji fitur ini:

1. Jalankan aplikasi di device Android
2. Download file (PDF, MP4, atau gambar)
3. Perhatikan notification yang muncul di status bar
4. Tap notification untuk membuka folder Downloads
5. Verifikasi file ada di folder Downloads

## Catatan

- Untuk Android 13+, user mungkin perlu memberikan permission POST_NOTIFICATIONS saat pertama kali
- Notification channel hanya dibuat sekali saat aplikasi pertama kali dijalankan
- Setiap download akan menampilkan notification baru (overwrite notification sebelumnya karena menggunakan NOTIFICATION_ID yang sama)
