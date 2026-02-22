# Mama Storia Comics v2 - Comprehensive Logic & Implementation Prompts

Dokumentasi ini berisi analisis mendalam mengenai Alur, UI, Logika, dan API, serta **Prompt Implementasi** yang dapat digunakan untuk membangun ulang atau mengembangkan versi baru dari aplikasi ini.

---

## 1. Authentication Module (Modul Autentikasi)

### 📌 Feature: Registration (Daftar)
**UI & Interaction:**
*   Form input: Nama Lengkap, Email, No HP, Password, Konfirmasi Password, Kode Referral (Opsional).
*   Validasi real-time/on-submit untuk format email dan password.
*   Tombol "Daftar" disable jika form tidak valid atau sedang loading.

**Business Logic:**
1.  **Referral Logic**: Jika user memasukkan kode referral, sistem harus memvalidasi kode tersebut vi API.
2.  **Post-Registration**:
    *   Jika sukses, otomatis login (dapatkan token).
    *   Cek konfigurasi `kredit_referral` dari server. Jika aktif, trigger notifikasi bahwa user mendapatkan bonus kredit.
    *   Kirim notifikasi ke pemilik kode referral (jika ada).
3.  **Error Handling**: Tampilkan pesan spesifik jika Email/No HP sudah terdaftar.

**API Specification:**
*   `POST /api/v1/auth/register`
*   **Payload**: `RegisterBody` (full_name, email, phone_number, password, password_confirmation, referral_code).

**🤖 Implementation Prompt:**
```markdown
Implementasi fitur Registrasi dengan spesifikasi berikut:
1.  Buat UI Form dengan field: Nama, Email, No HP, Password, Confirm Password, Referral Code.
2.  Gunakan `RegisterNotifier` (Riverpod) untuk state management.
3.  Panggil API `POST /api/v1/auth/register`.
4.  Setelah sukses 200 OK:
    -   Simpan token autentikasi.
    -   Cek apakah user berhak dapat bonus referral.
    -   Arahkan ke halaman Post-Login Onboarding.
5.  Handle error 422 (Validation) dengan menampilkan pesan di bawah field terkait.
```

---

### 📌 Feature: Login & Social Auth
**UI & Interaction:**
*   Login dengan No HP & Password.
*   Tombol "Masuk dengan Google".
*   "Lupa Password?" link.

**Business Logic:**
1.  **Fallback Login**: Jika login utama (`/auth/login`) gagal karena timeout atau error 500, sistem harus otomatis mencoba endpoint `/auth/dev-login`.
2.  **Google Login**:
    *   Dapatkan `id_token` dari Firebase Auth di client.
    *   Kirim `id_token` ke backend (`/auth/google/verify-token`) untuk ditukar dengan Session Token aplikasi.
    *   Update FCM Token setelah login berhasil (`/user/update-fcm-token`).

**🤖 Implementation Prompt:**
```markdown
Implementasi fitur Login dengan ketahanan (resilience):
1.  Buat `AuthNotifier` yang menangani state: unauthenticated, authenticating, authenticated.
2.  Alur Login Manual:
    -   Coba `POST /api/v1/auth/login`.
    -   Jika gagal (NetworkError/500), retry otomatis ke `POST /api/v1/auth/dev-login`.
3.  Alur Google Login:
    -   Integrasi Firebase Auth untuk get `idToken`.
    -   Panggil `POST /api/v1/auth/google/verify-token`.
4.  Setelah Auth Sukses:
    -   Simpan token di SecureStorage.
    -   Panggil `POST /api/v1/auth/user/update-fcm-token`.
    -   Navigasi ke Home.
```

---

## 2. Comic Generation Module (Modul Pembuatan Komik)

### 📌 Feature: Story Idea & Generation (Ide Cerita)
**UI & Interaction (`GenerateComicScreen`):**
*   Input teks area untuk ide cerita (Min 10 karakter).
*   **Voice Input**: Tombol rekam suara untuk input ide via suara (STT).
*   Pilihan Style Gambar (Pilih 1 dari list Master Data).
*   Pilihan Genre/Nuansa (Multi-select dari list Master Data).
*   Tombol "Buat Komik Sekarang".

**Business Logic & Validation:**
1.  **Credit Check**: Sebelum submit, cek saldo user.
    *   Ambil biaya dari `CreditService.getCreditRequirement('create_comic')`.
    *   Jika saldo < biaya, tampilkan Snackbar Error dan redirect ke TopUp Screen.
2.  **Submission**:
    *   Kirim data ke `POST /api/v1/comics/story-idea`.
    *   Dapat response `comic_id`.
    *   Potong kredit user secara lokal (optimistic update) dan panggil API `subtractCredit`.
    *   Redirect user ke `EditDraftTextScreen` dengan `comic_id`.

**🤖 Implementation Prompt:**
```markdown
Implementasi `GenerateComicScreen`:
1.  Load Master Data (Styles & Genres) saat init.
2.  Validasi Input: Ide min 10 char, Style harus dipilih, Nuansa min 1.
3.  Logic Tombol Generate:
    -   Cek `user.credit >= Cost` (default 15 token).
    -   Jika kurang -> Buka TopUp.
    -   Jika cukup -> Panggil `GenerateComicRepository.createIdea`.
    -   Sukses -> Kurangi kredit -> Navigasi ke Edit Draft.
```

### 📌 Feature: Draft Editing & Polling (Edit Draft)
**UI & Interaction (`EditDraftTextScreen`):**
*   **Tab 1: Summary**: Edit text area ringkasan cerita.
*   **Tab 2: Panels**: Grid list gambar panel komik.
*   **Status Indicators**: Banner di atas yang menunjukkan status AI (Processing, Rendering, Script Ready).
*   **Generate Button**: Tombol untuk memicu pembuatan gambar (Generate Panels).

**Complex Logic (Polling Mechanism):**
1.  **Status Monitoring**: Screen harus memantau status draft (`pending`, `processing`, `scriptReady`, `completed`).
2.  **Polling**:
    *   Gunakan `Timer.periodic` setiap 10 detik untuk fetch status terbaru via `GET /comics/{id}/draft/status`.
    *   Jika status = `scriptReady` atau jumlah panel == 18, hentikan polling.
    *   Jika status = `failed`, tampilkan error dan stop polling.
3.  **Blocking UI**: Tampilkan Loading Dialog modal jika status masih `processing` atau `generatingScript`, agar user tidak mengedit saat AI bekerja.
4.  **Edit Summary**: User bisa edit text summary. Jika user menekan tombol Generate, sistem harus menyimpan (`PUT /summary`) perubahan summary terlebih dahulu sebelum trigger generate gambar.

**🤖 Implementation Prompt:**
```markdown
Implementasi `EditDraftTextScreen` dengan Logic Polling:
1.  Gunakan `comicDraftProvider` (Riverpod FutureProvider) untuk fetch data draft.
2.  Buat `Timer` untuk auto-refresh provider setiap 10 detik jika status draft != COMPLETED/SCRIPT_READY.
3.  Logic Tombol Generate:
    -   Cek status draft. Jika sedang processing, disable tombol.
    -   Save Summary: `PUT /api/v1/comics/{id}/summary`.
    -   Trigger Generate: `POST /api/v1/comics/{id}/generate`.
    -   Tampilkan "Please Wait" dialog.
4.  UI Feedback:
    -   Jika status == `script_failed`: Show Error Snackbar "Konten Sensitif".
    -   Jika status == `rendering`: Show Banner "AI sedang menggambar...".
```

---

## 3. Comic Detail & Interaction Module (Modul Detail & Interaksi Komik)

### 📌 Feature: Comic Detail (Detail Komik)
**UI & Interaction (`ComicDetailScreen`):**
*   **Header**: Menampilkan cover komik dengan efek blur background, Judul, tombol Like, dan tombol Share.
*   **Action Buttons**: 
    1.  **Tonton/Buat Video**: Jika video sudah tersedia, tombol "Tonton" aktif. Jika belum, muncul "Buat Video" (Biaya: 5 token).
    2.  **Baca**: Tombol utama untuk masuk ke mode baca panel (Biaya: sesuai config `read`).
    3.  **Layanan**: Modal popup untuk opsi tambahan (Print, Download PDF, atau Souvenir).
    4.  **Ikuti Saya / Komik Mu**: Tombol follow creator (jika orang lain) atau shortcut ke "Komik Mu" (jika owner).
*   **Content**: Informasi detail (Judul, Sinopsis "Lihat Selengkapnya", Genre, Rilis, Pembuat).
*   **Stats Display**: Baris statistik real-time (Views, Likes, Comments, Shares).
*   **Interaction**: Komponen komentar (list & input) serta list "Komik Serupa".

**Business Logic:**
1.  **Access Control & Payment**: 
    *   Pembuat komik (Owner) bebas membaca/menonton tanpa potong kredit.
    *   User lain harus memiliki saldo >= biaya yang ditentukan.
    *   Gunakan `authNotifier.updateCredit` untuk pengurangan saldo yang aman.
2.  **Commission & Milestone Logic**: 
    *   Setiap kali user membayar untuk "Baca/Tonton", sistem secara otomatis membuat entri komisi (`create commission`) sebesar `0.25 x biaya` untuk kreator.
    *   Trigger notifikasi ke kreator saat komisi masuk atau saat mencapai milestone view (pembaca ke-1, ke-10, dst).
3.  **Video Generation Polling**: 
    *   Jika video diminta (`Buat Video`), panggil API generate video dan jalankan polling status setiap 15 detik.
    *   Gunakan `Timer.periodic` dan invalidate detail provider untuk update status tombol secara real-time.
4.  **Engagement Tracking**: 
    *   Update view count via `POST /comics/{id}/track-read` saat komik dibuka.
    *   Update share count via `POST /comics/{id}/share` saat modal share digunakan.

**🤖 Implementation Prompt:**
```markdown
Implementasi `ComicDetailScreen`:
1.  Gunakan `comicDetailProvider(id)` untuk state utama.
2.  Logic Tombol Baca/Tonton:
    - Cek kepemilikan (isCreator).
    - Jika bukan creator, cek saldo -> deduct credit via API.
    - Sisi Backend (Background): Trigger `CommissionRepository.create` dan `NotificationRepository.create`.
3.  Implementasi `Video Polling`: Jalankan timer 15s jika video status masih `pending` atau baru saja ditrigger.
4.  Share Sheet: Integrasi `share_plus` dan panggil `trackShare` API setelah berhasil.
5.  Social: Gunakan `isFollowingProvider` untuk status tombol "Ikuti Saya".
```

---

## 4. Subscription & Payment Module

### 📌 Feature: Purchase & History
**UI & Interaction (`GetPremiumScreen`, `SubscriptionPlanCard`):**
*   Carousel kartu pilihan paket langganan.
*   Detail fitur per paket (ceklist).
*   Tombol "Langganan".

**Business Logic:**
1.  **Fetch Packages**: Load data paket dari `GET /subscriptions/packages`.
2.  **Purchase Flow**:
    *   User pilih paket -> Panggil `POST /subscriptions/purchase`.
    *   Backend return `payment_url` (Midtrans/Xendit) dan `invoice_number`.
    *   Buka WebView atau External Browser ke `payment_url`.
3.  **Verification**:
    *   App melakukan polling ke `GET /subscriptions/payment-status/{invoice}` untuk cek apakah sudah dibayar.
    *   Jika PAID -> Update saldo user di UI -> Tampilkan Halaman Sukses.

**🤖 Implementation Prompt:**
```markdown
Implementasi Modul Subscription:
1.  Tampilkan daftar paket menggunakan `PageView` dengan efek scaling.
2.  Saat user memilih paket:
    -   Validasi metode pembayaran (jika ada pilihan).
    -   Request `Purchase` ke API.
    -   Launch URL pembayaran.
3.  Mekanisme Cek Pembayaran:
    -   Setelah kembali dari browser, trigger pengecekan status invoice.
    -   Jika sukses, refresh `ProfileProvider` untuk update tampilan Token/Saldo.
```

---

## 4. Onboarding & System Logic

### 📌 Feature: Post-Login Onboarding
**UI & Interaction (`PostLoginOnboardingScreen`):**
*   Muncul hanya **sekali** setelah user baru register/login pertama kali.
*   Slide 1: Benefit Komisi (Referral).
*   Slide 2: Penjelasan Biaya Token (Cost Table).
*   Slide 3: Pilihan Paket Token Populer.

**Business Logic:**
1.  **Flag Management**:
    *   Gunakan `SharedPreferences` atau API User Profile flag (`has_seen_onboarding`).
    *   Saat user klik "Mulai" atau "Lewati" di slide terakhir -> Set flag `true`.
    *   Selanjutnya user langsung masuk ke Home.
2.  **Dynamic Costs**:
    *   Harga token per aktivitas (Generate, Read, PDF) diambil dari `CreditService` (yang sebaiknya sync dengan `ConfigRepository` dari backend).

**🤖 Implementation Prompt:**
```markdown
Implementasi Post-Login Onboarding:
1.  Cek di `AuthNotifier`: Jika `user.isNew` atau `!prefs.hasSeenOnboarding`, arahkan ke `/post-login-onboarding` bukannya `/`.
2.  Tampilkan 3 slide page view.
3.  Pada slide terakhir:
    -   Tombol "Mulai" memanggil `authRepository.setOnboardingSeen()`.
    -   Navigasi replace ke `/`.
```

---

## 5. User Profile & Social Module (Modul Profil & Sosial)

### 📌 Feature: Profile Management (Kelola Profil)
**UI & Interaction (`ProfileScreen`, `EditProfileScreen`):**
*   **Header**: Menampilkan foto profil (lingkaran), Nama Lengkap, dan statistik Follower/Following.
*   **Initial Fallback**: Jika foto kosong, tampilkan inisial nama dengan background warna cerah.
*   **Stats Cards**: 
    1.  **Saldo Token**: Menampilkan sisa token dengan tombol cepat "Top Up".
    2.  **Community Rating**: Menampilkan rating bintang (e.g., 4.5) dan badge gelar (e.g., "Inspirator Komunitas").
*   **My Comics Preview**: Horizontal grid menampilkan 5 komik terbaru buatan sendiri sebagai shortcut.
*   **Menu Options**: Navigasi ke Riwayat Transaksi, Komisi, Penarikan, Referral, dan Kebijakan Privasi.

**Business Logic:**
1.  **Watermark Control**: User dapat mengaktifkan/menonaktifkan watermark pada komik yang mereka buat (tersimpan di database user).
2.  **Account Management**: Tombol "Hapus Akun" dengan konfirmasi modal. Jika dipicu, status akun menjadi pending deletion (1x24 jam).

**🤖 Implementation Prompt:**
```markdown
Implementasi `ProfileScreen`:
1.  Gunakan `profileProvider` untuk fetch data user secara reaktif.
2.  Buat Komponen Header: Tampilkan avatar menggunakan `NetworkImage` atau inisial.
3.  Implementasi `_MyComicsPreview`: Panggil `comicsProvider` difilter berdasarkan `userId`.
4.  Menu List: Gunakan `ListTile` atau custom card untuk opsi menu lainnya.
5.  Logic Edit: Navigasi ke `EditProfileScreen` dan invalidate provider setelah kembali.
```

---

### 📌 Feature: Notifications (Notifikasi)
**UI & Interaction (`NotificationScreen`):**
*   List notifikasi vertikal dengan pagination (Infinite Scroll).
*   **Status Indicator**: Dot merah atau background berbeda untuk notifikasi yang belum dibaca.
*   **Actions**: Tombol "Baca Semua" di bagian header.
*   **Empty State**: Ilustrasi "Belum Ada Notifikasi" jika list kosong.

**Business Logic:**
1.  **Real-time Badge**: App bar di Home menampilkan badge angka unread count.
2.  **Read Mechanism**: 
    *   Klik item -> Tandai satu notifikasi sebagai telah dibaca (`/mark-as-read/{id}`).
    *   Klik "Baca Semua" -> Trigger API `/mark-all-as-read`.
3.  **Categories**: Menangani kategori notifikasi seperti: Reward, Like, Komentar Baru, dan Info Sistem.

**🤖 Implementation Prompt:**
```markdown
Implementasi Fitur Notifikasi:
1.  Gunakan `paginatedNotificationProvider` untuk menangani infinite scrolling.
2.  Implementasi `ScrollController` untuk mentrigger `loadNextPage()` saat user mencapai batas bawah.
3.  Logic Mark as Read: Terapkan optimistic update pada UI saat item diklik, sebelum API sukses.
4.  Gunakan `RefreshIndicator` untuk fitur pull-to-refresh.
```

---

### 📌 Feature: Commission & Withdrawal (Komisi & Penarikan)
**UI & Interaction (`CommissionScreen`, `WithdrawalScreen`):**
*   **Balance Card**: Menampilkan saldo komisi yang bisa dicairkan (dalam Token atau Rupiah).
*   **History Filter**: Pilihan tanggal (Start & End Date) untuk melihat riwayat komisi dari aktivitas tertentu.
*   **Commission Type**: Menampilkan icon berbeda untuk tiap sumber (Contoh: Menulis Cerita, Like dari user lain, Bonus Referral).
*   **Withdrawal Form**: Input jumlah penarikan, Nama Bank, Nomor Rekening, dan Nama Pemilik.

**Business Logic:**
1.  **Earning Formula**: Komisi default adalah `0.25 x harga layanan` yang dibayar oleh customer.
2.  **Withdrawal Validation**:
    *   Minimal penarikan diatur oleh server (e.g., 50.000).
    *   User harus mengisi data bank dengan lengkap.
    *   Proses penarikan akan mengurangi saldo komisi secara real-time (Lock balance).

**🤖 Implementation Prompt:**
```markdown
Implementasi Modul Komisi & Penarikan:
1.  `CommissionScreen`: Tampilkan riwayat menggunakan `ListView.builder` dengan data dari `commissionListProvider`.
2.  Implementasi Filter Tanggal: Gunakan `showDateRangePicker` dan refresh provider dengan query params baru.
3.  `WithdrawalScreen`: 
    - Validasi form input (Nomor rekening harus angka).
    - Beri feedback sukses berupa instruksi estimasi waktu pencairan (e.g. 1-3 hari kerja).
```

---

## 🚦 General App Flow Summary (Ringkasan Alur)

1.  **Splash** -> Cek Token Local.
    *   Ada Token -> Cek Validitas -> **Home**.
    *   Tidak Ada -> **Login/Register**.
2.  **Register** -> **Post-Login Onboarding** -> **Home**.
3.  **Home** -> Klik "Buat Baru" -> **Generate Comic (Idea)** -> **Edit Draft** -> **Generate Panels** -> **Publish**.
4.  **Top Up** -> Pilih Paket -> Bayar -> **Saldo Bertambah**.
5.  **Notifikasi** -> Klik Inbox -> Cek info terbaru -> **Dashboard Inbox**.
6.  **Profil** -> Cek Saldo/Komisi -> Klik Komisi -> **Penarikan Dana** (jika saldo cukup).

Gunakan dokumen ini sebagai acuan logika bisnis dan state management saat mengembangkan ulang masing-masing modul.
