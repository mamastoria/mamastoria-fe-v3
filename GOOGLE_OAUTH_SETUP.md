# Google OAuth Implementation - MamaStoria Flutter App

## Overview

Aplikasi ini menggunakan **Google OAuth** untuk registrasi dan login pengguna menggunakan metode **Client-side Token Verification** yang direkomendasikan untuk mobile apps.

## Arsitektur

```
User clicks "Sign in with Google"
    ↓
Flutter app: Google Sign-In SDK
    ↓
Get ID Token from Google
    ↓
Send ID Token to Backend API
    ↓
Backend: Verify token with Google
    ↓
Backend: Create/Login user
    ↓
Backend: Return JWT tokens
    ↓
Flutter app: Save tokens & navigate
```

## Setup yang Sudah Dilakukan

### 1. Dependencies ✅

- `google_sign_in: ^6.2.1` sudah terinstall di `pubspec.yaml`

### 2. Environment Variables ✅

- File `.env` sudah dikonfigurasi dengan client ID yang benar
- File `lib/core/constants/environtments.dart` sudah menggunakan environment variables
- Script `scripts/build_apk.dart` sudah dibuat untuk build APK dengan environment variables

### 2. Repository ✅

File: `lib/repositories/auth_repository.dart`

```dart
@FormUrlEncoded()
@POST('/v1/auth/google/verify-token')
Future<BaseResponse<Auth>> verifyGoogleToken(@Field("id_token") String token);
```

### 3. Provider ✅

File: `lib/providers/authentication/auth_provider.dart`

```dart
Future<void> loginWithGoogle() => googleMutation.run(ref, (tsx) async {
  final signIn = await ref.read(googleSignInProvider.future);
  final account = await signIn.signIn();

  if (account == null) return; // User cancelled

  final authentication = await account.authentication;
  final idToken = authentication.idToken;

  if (idToken == null) throw ErrorDescription('Id Token not found');

  final repo = ref.read(authRepositoryProvider);
  final authResponse = await repo.verifyGoogleToken(idToken);
  final auth = authResponse.data;

  await updateFcmToken(auth);
  await TokenStorage.setAuth(auth);
  state = AsyncValue.data(auth);
});
```

### 4. UI Widget ✅

File: `lib/widgets/atoms/google_button.dart`

- Google button sudah terintegrasi dengan auth provider
- Menampilkan loading state saat proses login

## Konfigurasi yang Diperlukan

### 1. Google Services Configuration (KRITIS UNTUK APK) ⚠️

#### Download google-services.json

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project **mamastoria101**
3. Klik ikon gear → **Project settings**
4. Tab **General** → scroll ke **Your apps**
5. Klik **Android app** dengan package name `com.mamastoria.app`
6. Klik **Download google-services.json**
7. Copy file tersebut ke `android/app/google-services.json`

#### Register SHA-1 Fingerprint

1. Di Firebase Console yang sama, pada Android app
2. Klik **Add fingerprint**
3. Untuk debug build, dapatkan SHA-1 dengan:
   ```bash
   cd android
   ./gradlew signingReport
   ```
4. Copy SHA-1 dari variant `debug` dan `release`
5. Paste ke Firebase Console

### 2. Environment Variables

Update file `.env` dengan nilai yang benar:

```env
API_BASE_URL=https://be-mobile-mamastoria-v1-825058605387.asia-southeast2.run.app

# Google OAuth - Android
GOOGLE_CLIENT_ID=825058605387-c9mh8d7pvo12mhqmqt8soeuk2b0fc4aq.apps.googleusercontent.com

# Google OAuth - Web (jika diperlukan untuk web platform)
GOOGLE_WEB_CLIENT_ID=your-web-client-id.apps.googleusercontent.com

# Google OAuth - Server (untuk backend verification)
GOOGLE_SERVER_CLIENT_ID=your-server-client-id.apps.googleusercontent.com
```

### 2. Google Cloud Console Setup

#### Untuk Android:

1. Buka [Google Cloud Console](https://console.cloud.google.com/)
2. Pilih project: **mamastoria101**
3. Navigate to: **APIs & Services** → **Credentials**
4. Pastikan OAuth 2.0 Client ID untuk Android sudah dibuat dengan:
   - Package name: `com.example.mama_story_flutter` (sesuaikan dengan package name Anda)
   - SHA-1 certificate fingerprint (untuk debug dan release)

#### Untuk iOS:

1. Buat OAuth 2.0 Client ID untuk iOS
2. Bundle ID: sesuaikan dengan iOS bundle identifier Anda
3. Update `ios/Runner/Info.plist` dengan URL scheme

#### Untuk Web:

1. Buat OAuth 2.0 Client ID untuk Web application
2. Authorized JavaScript origins: `http://localhost:5000` (untuk development)
3. Authorized redirect URIs: `http://localhost:5000`

### 3. Android Configuration

File: `android/app/build.gradle`
Pastikan package name sesuai:

```gradle
defaultConfig {
    applicationId "com.example.mama_story_flutter"
    ...
}
```

### 4. iOS Configuration (jika diperlukan)

File: `ios/Runner/Info.plist`
Tambahkan:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>com.googleusercontent.apps.YOUR-CLIENT-ID</string>
        </array>
    </dict>
</array>
```

## API Endpoint

### Verify Google ID Token

**Endpoint:** `POST /v1/auth/google/verify-token`

**Request:**

```json
{
  "id_token": "eyJhbGciOiJSUzI1NiIsImtpZCI6..."
}
```

**Response:**

```json
{
  "ok": true,
  "message": "Google login successful",
  "data": {
    "user": {
      "id_users": 1,
      "full_name": "John Doe",
      "email": "john@example.com",
      "phone_number": "google_1234567890",
      "is_verified": true,
      "login_method": "google",
      "external_id": "1234567890",
      "kredit": 0,
      ...
    },
    "access_token": "eyJ...",
    "refresh_token": "eyJ..."
  }
}
```

## User Flow

### New User (First Time Google Login)

1. User klik tombol "Sign in with Google"
2. Google Sign-In dialog muncul
3. User memilih akun Google
4. User memberikan permission
5. App mendapatkan ID token dari Google
6. App mengirim ID token ke backend `/v1/auth/google/verify-token`
7. Backend memverifikasi token dengan Google
8. Backend membuat user baru dengan:
   - `full_name` dari Google
   - `email` dari Google
   - `external_id` = Google user ID
   - `login_method` = "google"
   - `is_verified` = true
   - `phone_number` = placeholder (bisa diupdate nanti)
9. Backend mengembalikan JWT tokens
10. App menyimpan tokens dan user data
11. User diarahkan ke home screen

### Existing User (Return Login)

1. User klik tombol "Sign in with Google"
2. Google Sign-In dialog muncul (atau auto-login jika sudah login sebelumnya)
3. App mendapatkan ID token
4. App mengirim ID token ke backend
5. Backend menemukan user berdasarkan `external_id`
6. Backend mengembalikan JWT tokens
7. User langsung masuk ke home screen

## Testing

### 1. Testing di Development

```bash
# Run app untuk web
flutter run -d chrome --web-port=5000

# Atau untuk Android (development)
flutter run -d android
```

### 2. Testing APK Build

```bash
# Build APK dengan environment variables
dart scripts/build_apk.dart

# Atau manual dengan dart-define
flutter build apk --release \
  --dart-define=GOOGLE_CLIENT_ID=825058605387-c9mh8d7pvo12mhqmqt8soeuk2b0fc4aq.apps.googleusercontent.com \
  --dart-define=GOOGLE_WEB_CLIENT_ID=825058605387-c9mh8d7pvo12mhqmqt8soeuk2b0fc4aq.apps.googleusercontent.com \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=825058605387-c9mh8d7pvo12mhqmqt8soeuk2b0fc4aq.apps.googleusercontent.com \
  --dart-define=FIREBASE_WEB_API_KEY=AIzaSyA7wbE5q9St-AuqgtsRjvNCIlxJiAHgsX8 \
  --dart-define=FIREBASE_ANDROID_API_KEY=AIzaSyA7UM5oIVWrVhiC7qcWzXEi0b54r_z_2A8
```

### 2. Manual Testing Steps

1. Buka aplikasi
2. Klik tombol "Sign in with Google" atau "Daftar dengan Google"
3. Pilih akun Google
4. Verifikasi bahwa:
   - Loading indicator muncul saat proses login
   - Setelah sukses, user diarahkan ke home screen
   - User data tersimpan (cek dengan logout dan login lagi)
   - Token tersimpan dengan benar

### 3. Debug Logging

Provider sudah dilengkapi dengan debug logging. Check console untuk:

```
DEBUG: AuthNotifier build() started
DEBUG: Token from storage: ...
DEBUG: Refreshing token...
DEBUG: Token refreshed successfully
```

### 4. Error Handling

Aplikasi sudah menangani error berikut:

- User membatalkan login (account == null)
- ID token tidak ditemukan
- Network error
- Backend verification error
- Invalid token

## Troubleshooting

### Error: "Invalid Google token"

- Pastikan `GOOGLE_CLIENT_ID` di `.env` sesuai dengan client ID di Google Cloud Console
- Pastikan ID token belum expired (valid 1 jam)
- Pastikan menggunakan client ID yang benar untuk platform (Android/iOS/Web)

### Error: "PlatformException(sign_in_failed)"

- Pastikan SHA-1 fingerprint sudah ditambahkan di Google Cloud Console
- Untuk debug build, dapatkan SHA-1 dengan:
  ```bash
  cd android
  ./gradlew signingReport
  ```

### Error: "DEVELOPER_ERROR"

- Package name di `build.gradle` tidak sesuai dengan yang di Google Cloud Console
- Client ID tidak sesuai dengan platform

### Google Sign-In tidak muncul

- Pastikan `google_sign_in` package sudah terinstall
- Run `flutter pub get`
- Rebuild app

### Token tidak tersimpan

- Check `TokenStorage` implementation
- Pastikan `shared_preferences` berfungsi dengan baik

## Security Notes

1. ✅ ID Token diverifikasi oleh backend dengan Google
2. ✅ Email dari Google sudah terverifikasi
3. ✅ User tidak perlu password untuk Google login
4. ✅ JWT tokens disimpan secara aman di local storage
5. ✅ Refresh token digunakan untuk perpanjangan session

## Next Steps

Setelah Google OAuth berfungsi:

1. ✅ User bisa register/login dengan Google
2. ✅ User data otomatis terisi dari Google
3. ✅ Profile picture otomatis dari Google
4. ⏳ User bisa update phone number jika diperlukan
5. ⏳ User bisa link multiple login methods (Google + phone/email)

## File Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── environtments.dart          # Environment variables
│   └── storages/
│       └── token_storage.dart          # Token persistence
├── models/
│   └── authentication/
│       └── auth.dart                   # Auth & User models
├── providers/
│   ├── authentication/
│   │   └── auth_provider.dart          # Auth state management
│   └── service/
│       └── google_sign_in_provider.dart # Google Sign-In instance
├── repositories/
│   └── auth_repository.dart            # API calls
└── widgets/
    ├── atoms/
    │   └── google_button.dart          # Google button UI
    └── molecules/
        └── auth_with_providers.dart    # Auth providers container
```

## References

- [Google Sign-In Flutter Plugin](https://pub.dev/packages/google_sign_in)
- [Google OAuth 2.0 Documentation](https://developers.google.com/identity/protocols/oauth2)
- [Google Cloud Console](https://console.cloud.google.com/)
