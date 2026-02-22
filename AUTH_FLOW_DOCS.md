# Dokumentasi Lengkap Alur & API (Application Flow & API Documentation)

Dokumentasi ini mencakup seluruh fitur, endpoint API, parameter, dan alur logika pada aplikasi Mama Storia Comics.

---

## 1. Authentication (Autentikasi)

### Register (Pendaftaran)
`POST /api/v1/auth/register`
*   **Body**:
    *   `full_name`, `email`, `phone_number`
    *   `password`, `password_confirmation`
    *   `referral_code` (opsional)
*   **Alur (Flow)**:
    1.  User submit data.
    2.  Backend validasi data unik (email/phone).
    3.  **Bonus Kredit**: Sistem mengecek config `kredit_referral`. Jika aktif, user baru mendapat saldo tambahan.
    4.  **Referral Notif**: Jika menggunakan kode referral, pemilik kode mendapat notifikasi.

### Login
`POST /api/v1/auth/login`
*   **Body**: `phone_number`, `password`
*   **Fallback**: Jika endpoint utama gagal (timeout/500/401), app otomatis mencoba `POST /api/v1/auth/dev-login`.

### Google Login (Social Auth)
`POST /api/v1/auth/google/verify-token`
*   **Body**: `id_token` (dari Firebase).
*   **Alur**:
    1.  User login via Google di HP.
    2.  App kirim token ke Backend.
    3.  Backend memverifikasi dan mengembalikan Auth Token.
    4.  App mengirim FCM Token (`/user/update-fcm-token`) untuk push notification.

### Password
*   **Lupa Password**: `check-email` -> `send-reset-token` -> `verify-reset-token` -> `reset-password`.
*   **Ganti Password**: `POST /api/v1/password/change-password` (Butuh login).

---

## 2. User Profile (Profil & Saldo)

### Manage Profile
*   **Get Profile**: `GET /api/v1/profile`
    *   Response: Data user, saldo kredit, kuota, watermark.
*   **Update Info**: `POST /api/v1/profile/update-details`
*   **Update Foto**: `POST /api/v1/profile/update-photo` (Multipart/form-data).

### Credit System (Kredit Token)
Digunakan untuk manage saldo user (topup manual atau bonus).
*   **Add Credit**: `POST /api/v1/profile/kredit/add`
    *   Query: `user_id` | Body: `amount`, `description`.
*   **Subtract Credit**: `POST /api/v1/profile/kredit/subtract`

---

## 3. Comic Creation (Generasi Komik AI)

Fitur utama pembuatan komik menggunakan Gen-AI.

### A. Ide & Generasi
1.  **Story Idea**: `POST /api/v1/comics/story-idea`
    *   **Body**: `title`, `premise` (premis cerita), `genre`, `style_id`.
    *   **Output**: Draft ide cerita.
2.  **Generate**: `POST /api/v1/comics/{id}/generate`
    *   **Action**: Memproses ide menjadi panel-panel gambar dan dialog awal.

### B. Editing Draft
User dapat mengedit elemen komik sebelum publish.
*   **Text/Cerita**: `PUT /api/v1/comics/{id}/summary`
*   **Karakter**: `PUT /api/v1/comics/{id}/characters`
*   **Background**: `PUT /api/v1/comics/{id}/backgrounds`
*   **Single Panel**: `PUT /api/v1/{comic_id}/panels/{panel_id}` (Edit visual/dialog panel).
*   **Regenerate Panel**: `POST /api/v1/comics/{id}/regenerate-panel/{panel_id}` (Buat ulang gambar).

### C. Finalisasi
*   **Status Draft**: `GET /api/v1/comics/{id}/draft/status`.
*   **Publish**: `POST /api/v1/comics/{id}/publish`.
*   **Generate Video**: `POST /api/v1/comics/{id}/generate-video` (Ubah komik jadi video).

---

## 4. Comic Consumption (Baca & Interaksi)

*   **List Komik**: `GET /api/v1/comics` (Filter: Genre, Popular, New).
*   **Detail**: `GET /api/v1/comics/{id}`.
*   **Baca (Tracking)**: `POST /api/v1/comics/{id}/track-read` (Penting untuk analitik).
*   **Interaksi**:
    *   **Like**: `POST /api/v1/comics/{id}/likes`.
    *   **Komentar**: `GET` & `POST /api/v1/comics/{id}/comments`.
    *   **Share**: `POST /api/v1/comics/{id}/share`.

---

## 5. Subscription & Payment (Langganan)

Fitur pembelian paket token/langganan.

### Alur Pembelian
1.  **List Paket**: `GET /api/v1/subscriptions/packages`.
2.  **Purchase**: `POST /api/v1/subscriptions/purchase`.
    *   **Body**: `package_id`, `payment_method`.
    *   **Response**: `payment_url` (Link Midtrans/Xendit) & `invoice_number`.
3.  **Cek Status**: `GET /api/v1/subscriptions/payment-status/{invoiceNumber}`.
    *   App melakukan polling atau webhook update.

### Riwayat
*   **History**: `GET /api/v1/analytics/history`.
*   **My Subscription**: `GET /api/v1/me/subscription`.

---

## 6. Social Features (Fitur Sosial)

### Follow System
*   **Follow/Unfollow**: `POST/DELETE /api/v1/users/{userId}/follow`.
*   **List**: `followers` & `following`.

### Referral System
*   **Get Code**: `GET /api/v1/profile/referral-code`.
*   **Cek Parent**: `GET /api/v1/referrals/check-code` (Cek siapa yang mengundang).
*   **Check Bonus**: `GET /api/v1/subscriptions/referral/check-bonus` (Cek status komisi dari referral).

### Notifications
*   **Inbox**: `GET /api/v1/notifications`.
*   **Actions**: `mark-as-read` (bisa bulk ID atau all).
*   **Badge**: `unread-count`.

---

## 7. Creator Tools (Khusus Kreator)

### Commissions
*   **List**: `GET /api/v1/commissions`.
*   **Create**: `POST /api/v1/commissions` (Pencatatan komisi manual/sistem).

### Withdrawals (Penarikan Uang)
*   **List**: `GET /api/v1/withdrawals`.
*   **Request**: `POST /api/v1/withdrawals`.
    *   **Body**: `amount` (jumlah), `bank_name`, `account_number`, `account_holder`.

---

## 8. Utilities & System

### Master Data
Endpoint untuk dropdown/pilihan.
*   `GET /api/v1/{path}`.
    *   Path: `genres`, `bg` (Backgrounds), `styles`.

### Config
Mengambil konfigurasi dinamis server.
*   `GET /api/v1/config/{key}`.

### General
*   **Download**: `GET /api/v1/download/video` & `file` (Return bytes).
*   **Resend Email**: Menggunakan SDK `resend` internal app, bukan via API backend mama storia (langsung ke provider email).
