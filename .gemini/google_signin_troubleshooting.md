# Google Sign-In Troubleshooting - Mobile

## Masalah yang Diperbaiki

**Issue**: Ketika login Google di mobile, popup pemilihan email muncul, email sudah diklik, tapi popup hilang dan tidak terjadi apa-apa.

## Penyebab Umum

1. **Error tidak tertangkap** - Exception terjadi tapi tidak ditampilkan ke user
2. **Missing error handling** - Tidak ada feedback visual saat login gagal
3. **Silent failures** - Error terjadi di background tanpa log yang jelas

## Solusi yang Diimplementasikan

### 1. Enhanced Error Logging

**File**: `lib/providers/authentication/auth_provider.dart`

Menambahkan logging detail di setiap step proses Google Sign-In:

- 🔵 Info logs - menunjukkan progress normal
- 🟢 Success logs - menunjukkan step berhasil
- 🔴 Error logs - menunjukkan error dengan detail

```dart
debugPrint('🔵 Starting Google Sign-In...');
debugPrint('🔵 Calling signIn.signIn()...');
debugPrint('🟢 Account received: ${account.email}');
debugPrint('🔵 ID Token: ${idToken != null ? "✓" : "✗"}');
```

### 2. Comprehensive Error Handling

Menangkap berbagai jenis error:

- **DioException** - Error dari backend API
- **PlatformException** - Error dari Google Play Services
- **Network errors** - Masalah koneksi internet
- **Cancelled by user** - User membatalkan login

### 3. User-Friendly Error Messages

Error messages dalam Bahasa Indonesia yang mudah dipahami:

- "Email tidak terdaftar atau tidak diizinkan" (401)
- "Terjadi kesalahan di server. Silakan coba lagi" (500)
- "Tidak ada koneksi internet" (network error)
- "Gagal mengakses Google Sign-In. Pastikan Google Play Services terinstall" (PlatformException)

### 4. Visual Error Feedback

**File**: `lib/widgets/atoms/google_button.dart`

Mengubah dari `ConsumerWidget` ke `ConsumerStatefulWidget` untuk:

- Listen ke auth state changes
- Menampilkan SnackBar dengan error message
- Memberikan feedback visual ke user

## Cara Debugging

### 1. Cek Logs di Console

Jalankan app dengan:

```bash
flutter run
```

Perhatikan logs dengan emoji:

- 🔵 = Info/Progress
- 🟢 = Success
- 🔴 = Error

### 2. Common Error Scenarios

#### Error: "Login dibatalkan"

**Penyebab**: User menutup popup atau menekan back
**Solusi**: Normal behavior, tidak perlu action

#### Error: "Gagal mendapatkan token autentikasi dari Google"

**Penyebab**: Google tidak mengembalikan ID token atau access token
**Solusi**:

- Cek konfigurasi Google Sign-In di Firebase Console
- Pastikan SHA-1 fingerprint sudah terdaftar
- Regenerate `google-services.json`

#### Error: "Email tidak terdaftar atau tidak diizinkan"

**Penyebab**: Backend menolak email tersebut (401)
**Solusi**:

- Cek whitelist email di backend
- Pastikan user sudah terdaftar di sistem

#### Error: "Gagal mengakses Google Sign-In. Pastikan Google Play Services terinstall"

**Penyebab**: Google Play Services tidak terinstall atau outdated
**Solusi**:

- Update Google Play Services di device
- Test di device yang berbeda

### 3. Verifikasi Konfigurasi

#### Android Configuration

1. **SHA-1 Fingerprint** harus terdaftar di Firebase Console

   ```bash
   # Debug SHA-1
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

   # Release SHA-1
   keytool -list -v -keystore /path/to/your/keystore.jks -alias your-alias
   ```

2. **google-services.json** harus up-to-date

   - Download dari Firebase Console
   - Letakkan di `android/app/google-services.json`

3. **Package name** harus match
   - Firebase Console: `com.example.app`
   - `android/app/build.gradle.kts`: `applicationId = "com.example.app"`

#### Backend Configuration

Pastikan endpoint `/api/auth/google/callback` menerima:

```json
{
  "id_token": "eyJhbGciOiJSUzI1NiIsImtpZCI6..."
}
```

## Testing Checklist

- [ ] Logs muncul di console saat klik Google Sign-In
- [ ] Popup Google muncul dengan list email
- [ ] Setelah pilih email, loading indicator muncul di button
- [ ] Jika sukses, user dinavigasi ke home screen
- [ ] Jika error, SnackBar muncul dengan pesan error yang jelas
- [ ] Error message dalam Bahasa Indonesia
- [ ] Logs menunjukkan step mana yang gagal

## Next Steps Jika Masih Error

1. **Capture full logs** dari console
2. **Screenshot error message** yang muncul di SnackBar
3. **Test di multiple devices** untuk isolate issue
4. **Verify backend logs** untuk melihat apakah request sampai ke server
5. **Check network traffic** dengan tools seperti Charles Proxy

## Files Modified

1. `lib/providers/authentication/auth_provider.dart` - Enhanced error handling & logging
2. `lib/widgets/atoms/google_button.dart` - Added error display with SnackBar
