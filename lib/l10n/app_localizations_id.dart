// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get commonNext => 'Selanjutnya';

  @override
  String get commonConfirm => 'Konfirmasi';

  @override
  String get navHome => 'Beranda';

  @override
  String get navCreateComic => 'Buat Komik';

  @override
  String get navTopUp => 'Top Up';

  @override
  String get navNotification => 'Notifikasi';

  @override
  String get navProfile => 'Profil';

  @override
  String get navReferral => 'Referral';

  @override
  String get commonNow => 'Sekarang';

  @override
  String get commonLanguage => 'Bahasa';

  @override
  String get commonLogout => 'Keluar';

  @override
  String get commonLogoutConfirmTitle => 'Keluar dari MamaStoria?';

  @override
  String get commonLogoutConfirmContent => 'Apakah anda yakin ingin keluar dari MamaStoria?';

  @override
  String get commonLogin => 'Masuk';

  @override
  String get commonSignup => 'Daftar';

  @override
  String get commonOr => 'Atau';

  @override
  String get commonMonth => 'Bulan';

  @override
  String commonWithGoogle(Object text) {
    return '$text dengan Google';
  }

  @override
  String commonWithApple(Object text) {
    return '$text dengan Apple';
  }

  @override
  String get commonForgotPassword => 'Lupa kata sandi?';

  @override
  String get commonVerify => 'Verifikasi';

  @override
  String get commonSending => 'Mengirim...';

  @override
  String commonSeconds(Object seconds) {
    return '$seconds Detik';
  }

  @override
  String get commonResend => 'Kirim Ulang';

  @override
  String get commonLater => 'Nanti';

  @override
  String get commonSendCode => 'Kirim Kode';

  @override
  String get commonCurrentlyPopular => 'Sedang Populer';

  @override
  String get commonRecentlyRead => 'Terakhir Dibaca';

  @override
  String get commonSeeAll => 'Lihat Semua';

  @override
  String get commonSeeMore => 'Lihat Selengkapnya';

  @override
  String get commonLoadMore => 'Muat Lebih Banyak';

  @override
  String get commonRetry => 'Coba Lagi';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonPrivacyPolicy => 'Kebijakan Privasi';

  @override
  String get commonDeleteAccount => 'Hapus Akun';

  @override
  String get commonDeleteAccountWarning =>
      'Apakah Anda yakin ingin menghapus akun? Tindakan ini tidak dapat dibatalkan.';

  @override
  String get accountDeletedTitle => 'Akun Dihapus';

  @override
  String get accountDeletedSubtitle =>
      'Akun Anda telah berhasil dihapus. Terima kasih telah menggunakan MamaStoria. Kami berharap dapat bertemu lagi!';

  @override
  String get accountDeletedBackToLogin => 'Kembali ke Login';

  @override
  String get accountDeletedRegister => 'Buat Akun Baru';

  @override
  String get commonUntitledComic => 'Komik tanpa judul';

  @override
  String commonReadedTimes(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dibaca $countString kali',
      zero: 'Belum dibaca',
    );
    return '$_temp0';
  }

  @override
  String get commonMonthShort => '/bulan';

  @override
  String get commonYouGet => 'Kamu Mendapatkan';

  @override
  String commonSubscribePlan(String name) {
    return 'Langganan $name';
  }

  @override
  String get errorGeneral => 'Terjadi Kesalahan, silahkan coba lagi';

  @override
  String get errorGeneralTitle => 'Terjadi Kesalahan';

  @override
  String get errorGeneralMessage => 'Ada kesalahan tak terduga.\nSilakan coba lagi.';

  @override
  String get formFullNameLabel => 'Nama Lengkap';

  @override
  String get formEmailLabel => 'Email';

  @override
  String get formReferralCodeLabel => 'Kode Referal';

  @override
  String get formPhoneNumberLabel => 'Nomor Telepon';

  @override
  String get formPasswordLabel => 'Kata Sandi';

  @override
  String get formPasswordHint => 'Masukan kata sandi (min. 8 karakter)';

  @override
  String get formConfirmPasswordHint => 'Ulangi kata sandi';

  @override
  String formInputHint(Object value) {
    return 'Masukan $value';
  }

  @override
  String get formConfirmPasswordErrorUnmatch =>
      'Konfirmasi kata sandi berbeda. Pastikan keduanya sama.';

  @override
  String get formTellIdeaHint => 'Ceritakan Apa Saja';

  @override
  String get homeSearchStory => 'Cari Cerita';

  @override
  String get homeGreeting => 'Mau baca cerita apa hari ini?';

  @override
  String homeGreetingUser(Object name) {
    return 'Halo, $name';
  }

  @override
  String get homeExplorePopular => 'Jelajahi Komik Populer';

  @override
  String get homeExploreByGenre => 'Jelajahi berdasarkan Genre';

  @override
  String get homeCreatorSearchHint => 'Cari kreator favoritmu';

  @override
  String get genreFamilyKids => 'Keluarga &\nAnak-anak';

  @override
  String get genreAdventureFantasy => 'Petualangan &\nFantasi';

  @override
  String get genreComedyLifestyle => 'Komedi &\nLifestyle';

  @override
  String get genreDramaInspiration => 'Drama &\nInspirasi';

  @override
  String get commonSearch => 'Cari';

  @override
  String get comicShareTitle => 'Bagikan komik';

  @override
  String get comicShareOther => 'Lainnya';

  @override
  String comicCommentsTitle(Object count) {
    return 'Komentar ($count)';
  }

  @override
  String get comicLoginPrompt => 'Login untuk melihat dan menambahkan komentar';

  @override
  String get comicSimilarComics => 'Komik Serupa';

  @override
  String get comicOpenApp => 'Buka Aplikasi';

  @override
  String get comicDownloadApp => 'Download App';

  @override
  String get comicCopyLinkSuccess => 'Link komik berhasil disalin';

  @override
  String comicOpenAppError(Object error) {
    return 'Gagal membuka aplikasi: $error';
  }

  @override
  String comicReadAtMamaStoria(Object title, Object url) {
    return 'Baca komik $title di Mama Storia! $url\n\nDownload sekarang!';
  }

  @override
  String get onboardingPage1Title => 'Jadikan Ceritamu menjadi Komik Digital';

  @override
  String get onboardingPage1Subtitle =>
      'MamaStoria, dimana cinta dan cerita Ibu menginspirasi dunia';

  @override
  String get onboardingPage2Title => 'Kreatif dan Menghasilkan';

  @override
  String get onboardingPage2Subtitle =>
      'Terbitkan komik Ibu di MamaStoria, temani anak membaca, dan dapatkan penghasilan.';

  @override
  String get onboardingPage3Title => 'Ajak Teman, Dapat Bonus!';

  @override
  String get onboardingPage3Subtitle =>
      'Bagikan MamaStoria ke temanmu. Setiap teman yang bergabung, kamu bisa dapatkan hadiah menarik';

  @override
  String get onboardingToLoginAction => 'Masuk ke MamaStoria';

  @override
  String get onboardingPostLoginCommissionTitle => '💰 Raih Cuan Tanpa Batas!';

  @override
  String get onboardingPostLoginCommissionSubtitle =>
      'Dapatkan penghasilan tambahan dengan cara mudah';

  @override
  String get onboardingPostLoginCommissionReferFriend => '🤝 Ajak Teman Daftar & Top Up';

  @override
  String get onboardingPostLoginCommissionReferFriendValue => 'Komisi 10 Token';

  @override
  String get onboardingPostLoginCommissionReadDownload => '⭐ Baca, Unduh, Cetak';

  @override
  String get onboardingPostLoginCommissionReadDownloadValue => 'Komisi 0.25 Token per Baca';

  @override
  String get onboardingPostLoginCommissionTrending => '🚀 Konten Masuk Trending';

  @override
  String get onboardingPostLoginCommissionTrendingValue => 'Bonus 5–50 Token';

  @override
  String get onboardingPostLoginCommissionDailyMission => '🎯 Misi Harian Kreator';

  @override
  String get onboardingPostLoginCommissionDailyMissionValue => 'Bonus 1–5 Token per Misi';

  @override
  String get onboardingPostLoginCommissionFastWithdrawal => '🏦 Penarikan Dana Cepat';

  @override
  String get onboardingPostLoginCommissionFastWithdrawalValue => 'Minimal 100 Token';

  @override
  String get onboardingPostLoginTokenUsageTitle => '📊 Ketentuan Penggunaan Token';

  @override
  String get onboardingPostLoginTokenUsageSubtitle => 'Biaya token untuk setiap aktivitas';

  @override
  String get onboardingPostLoginTokenUsageCreateComic => 'Buat Komik';

  @override
  String get onboardingPostLoginTokenUsageReadComic => 'Baca/Tonton Komik';

  @override
  String get onboardingPostLoginTokenUsageCreateVideo => 'Buat Video';

  @override
  String get onboardingPostLoginTokenUsageDownloadPdf => 'Unduh PDF';

  @override
  String get onboardingPostLoginTokenUsageDownloadMp4 => 'Unduh MP4';

  @override
  String get onboardingPostLoginTokenUsagePrintHd => 'Cetak HD';

  @override
  String get onboardingPostLoginTokenUsageRemoveWatermark => 'Logo Sponsor';

  @override
  String get onboardingPostLoginTokenUsagePrintSouvenir => 'Cetak Suvenir';

  @override
  String get onboardingPostLoginTokenUsageFooter =>
      'Token otomatis terpotong saat menggunakan fitur.';

  @override
  String get onboardingPostLoginTokenPackagesTitle => '🎯 Paket Token Tersedia';

  @override
  String get onboardingPostLoginTokenPackagesSubtitle => 'Pilih paket token untuk mulai berkarya';

  @override
  String get onboardingPostLoginTokenPackageBasicDesc => 'Cocok untuk pemula';

  @override
  String get onboardingPostLoginTokenPackageStandardDesc => 'Paling laris';

  @override
  String get onboardingPostLoginTokenPackagePremiumDesc => 'Hemat banyak';

  @override
  String get onboardingPostLoginTokenPackageBusinessDesc => 'Profesional';

  @override
  String get onboardingPostLoginTokenPackagePopular => '⭐ POPULER';

  @override
  String get onboardingPostLoginTokenPackagesFooter =>
      'Token dapat dibeli melalui menu Top Up setelah registrasi';

  @override
  String get onboardingPostLoginStartNow => 'Mulai Sekarang';

  @override
  String get loginTitle => 'Masuk ke MamaStoria';

  @override
  String get loginPrompt => 'Sudah bergabung? Yuk ';

  @override
  String get signupTitle => 'Daftar & Mulai Cerita di MamaStoria!';

  @override
  String get signupPhoneNumberHelper =>
      'Kami akan mengirim kode verifikasi ke nomor telepon anda untuk keamanan akun.';

  @override
  String get signupPrompt => 'Baru di Mama Story? Yuk ';

  @override
  String get verificationTitle => 'Masukan Kode Verifikasi';

  @override
  String get verificationOtpSent => 'Kami sudah mengirimkan kode OTP ke nomor';

  @override
  String get verificationEnterCode => 'Masukan kode tersebut untuk melanjutkan.';

  @override
  String get verificationOtpError => 'ups code yang anda masukan salah, silahkan coba lagi';

  @override
  String get verificationNotReceived => 'Tidak menerima kode?';

  @override
  String get forgotPasswordSubtitle =>
      'Masukan nomor telepon yang terdaftar di Mama Story. Kami akan mengirimkan kode untuk mengatur ulang kata sandi.';

  @override
  String get changePasswordTitle => 'Buat Kata Sandi baru';

  @override
  String get changePasswordSubtitle =>
      'Kata sandi barumu harus berbeda dari kata sandi yang sebelumnya.';

  @override
  String get changePasswordCta => 'Ganti Password';

  @override
  String get popupAccountNotVerifiedTitle => 'Akun Belum Terverifikasi';

  @override
  String get popupAccountNotVerifiedSubtext =>
      'Silakan verifikasi nomor teleponmu terlebih dahulu untuk bisa melanjutkan penggunaan Mama Story.';

  @override
  String get generateComicTitle => 'Buat draft cerita';

  @override
  String get generateComicSubtitle =>
      'Ceritakan Imajinasimu. Mama Storia akan mengubahnya menjadi komik yang seru dan penuh warna.';

  @override
  String get selectCharacterTitle => 'Pilih Karakter';

  @override
  String get selectCharacterSubtitle =>
      'Siapa tokoh utama di ceritamu? Pilih karakter yang akan menghidupkan kisah ini';

  @override
  String get selectStorySettingTitle => 'Pilih Latar Cerita yang Menarik';

  @override
  String get selectStorySettingSubtitle =>
      'Tentukan suasana ceritamu, taman, sekolah, hutan, atau dunia fantasi.';

  @override
  String get selectStorySettingCta => 'Lihat Hasil Karyamu';

  @override
  String get processingDraftTitle => 'Sedang Membuat Komikmu';

  @override
  String get processingDraftSubtext =>
      'AI kami sedang mengubah ceritamu menjadi komik yang menarik. Ini mungkin memakan waktu beberapa saat.';

  @override
  String get processingDraftOptionStay => 'Tunggu di Halaman Ini';

  @override
  String get processingDraftOptionLeave => 'Keluar dan Lanjutkan Nanti';

  @override
  String get processingDraftNote => 'Kamu akan menerima notifikasi begitu komikmu selesai dibuat.';

  @override
  String get downloadingComicTitle => 'Sedang Mengunduh Komikmu';

  @override
  String get downloadingComicSubtext =>
      'Tunggu sebentar, kami sedang menyiapkan komikmu untuk diunduh.';

  @override
  String get downloadCompleteTitle => 'Unduhan Berhasil';

  @override
  String get downloadCompleteSubtext => 'Download berhasil, file tersimpan di folder download';

  @override
  String get downloadCompleteCtaText => 'Buka File';

  @override
  String get bannerSubscriptionTitle => 'Akses semua komik mulai dari';

  @override
  String get referralTitle => 'Referral';

  @override
  String get referralSubtext => 'Bagikan kode ini ke temanmu dan dapatkan hadiahnya!';

  @override
  String get referralCopySuccess => 'Kode referral berhasil disalin!';

  @override
  String get referralCtaText => 'Salin Kode';

  @override
  String get notificationDownloadSubtext => 'Ketuk untuk melihat hasil unduhan';

  @override
  String formatCurrency(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.currency(
      locale: localeName,
      decimalDigits: 2,
    );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String formatCompact(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString';
  }

  @override
  String dateYMMMMd(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonIndonesian => 'Bahasa Indonesia';

  @override
  String get commonEnglish => 'Bahasa Inggris';

  @override
  String get commonSelectLanguage => 'Pilih Bahasa';

  @override
  String get commonUser => 'Pengguna';

  @override
  String get commonEdit => 'Ubah';

  @override
  String get commonRating => 'Rating';

  @override
  String get profileContactUs => 'Hubungi Kami';

  @override
  String get profileContactUsPrompt => 'Pilih cara hubungi kami:';

  @override
  String get profileEmailError => 'Email tidak dapat dibuka';

  @override
  String get profileWhatsappError => 'WhatsApp tidak dapat dibuka';

  @override
  String profileFollowersCount(int count) {
    return '$count Pengikut';
  }

  @override
  String profileFollowingCount(int count) {
    return '$count Mengikuti';
  }

  @override
  String get profileTokenBalance => 'Saldo Token';

  @override
  String profileTokenAmount(Object amount) {
    return '$amount Token';
  }

  @override
  String get profileTopUp => 'Top Up';

  @override
  String get profileCommunityInspirator => 'Inspirator Komunitas';

  @override
  String get profileMyComics => 'Komik Mu';

  @override
  String get profileTransactionHistory => 'Riwayat Transaksi';

  @override
  String get profileCommission => 'Komisi';

  @override
  String get profileWithdrawal => 'Penarikan Dana';

  @override
  String get profileFamilyMode => 'Mode Keluarga (Sosial)';

  @override
  String get profileFamilySettings => 'Pengaturan Keluarga';

  @override
  String get profileFamilySettingsDesc =>
      'Atur izin interaksi sosial (komentar & posting) untuk akun ini.';

  @override
  String get profileSocialFeatures => 'Fitur Sosial';

  @override
  String get profileSocialFeaturesEnabledDesc =>
      'Fitur Aktif: Pengguna dapat berkomentar dan berinteraksi. Pastikan dalam pengawasan orang tua.';

  @override
  String get profileSocialFeaturesDisabledDesc =>
      'Fitur Non-aktif: Pengguna tidak dapat mengirim komentar. Mode aman untuk anak.';

  @override
  String get profileSelfMadeComics => 'Komik Buatan Sendiri';

  @override
  String get profileSeeMyComics => 'Lihat Komik Mu';

  @override
  String get profileDeleteAccountRequestSent =>
      'Permintaan hapus akun terkirim. Admin akan memproses dalam 1x24 jam.';

  @override
  String get profileSocialFeaturesEnabled => 'Fitur sosial diaktifkan';

  @override
  String get profileSocialFeaturesDisabled => 'Fitur sosial dinonaktifkan';

  @override
  String get safetyParentalGateTitle => 'Verifikasi Orang Tua';

  @override
  String get safetyParentalGatePrompt => 'Untuk melanjutkan, silakan jawab pertanyaan berikut:';

  @override
  String safetyParentalGateQuestion(int a, int b) {
    return 'Berapa hasil dari $a x $b?';
  }

  @override
  String get safetyParentalGateInputHint => 'Jawaban';

  @override
  String get safetyParentalGateError => 'Jawaban salah. Coba lagi.';

  @override
  String get safetySafetyReminderTitle => 'Pengingat Keamanan Online';

  @override
  String get safetySafetyReminderHeadline => 'Tetap Aman Saat Berinteraksi!';

  @override
  String get safetySafetyReminderBullet1 =>
      'Jangan pernah membagikan informasi pribadi (nomor telepon, alamat, nama sekolah) kepada orang asing.';

  @override
  String get safetySafetyReminderBullet2 =>
      'Hati-hati berbicara dengan orang yang tidak kamu kenal.';

  @override
  String get safetySafetyReminderBullet3 =>
      'Laporkan perilaku yang tidak pantas atau mencurigakan.';

  @override
  String get safetySafetyReminderFooter =>
      'Dengan mengaktifkan fitur ini, Anda (Orang Tua/Wali) menyetujui untuk mengizinkan interaksi sosial di aplikasi ini.';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonUnderstandAndContinue => 'Saya Mengerti & Lanjutkan';

  @override
  String get commonLoading => 'Memuat...';

  @override
  String get commonProcessing => 'Menyiapkan...';

  @override
  String get commonPaymentProcessing => 'Memproses pembayaran...';

  @override
  String get commonPaymentSuccess => 'Pembayaran berhasil';

  @override
  String get commonPaymentFailed => 'Pembayaran gagal atau dibatalkan';

  @override
  String commonPaymentFailedWithError(String error) {
    return 'Pembayaran gagal: $error';
  }

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonDeleteConfirmTitle => 'Konfirmasi Penghapusan';

  @override
  String get commonDeleteConfirmContent =>
      'Apakah Anda yakin ingin menghapus ini? Tindakan ini tidak dapat dibatalkan.';

  @override
  String get commonLoadingData => 'Memuat data, mohon tunggu...';

  @override
  String get commonNoData => 'Belum ada data';

  @override
  String get commonNoNotification => 'Belum ada notifikasi';

  @override
  String get commonReadAll => 'Baca Semua';

  @override
  String get commonService => 'Layanan';

  @override
  String get commonMyComic => 'Komik Mu';

  @override
  String commonErrorLoading(String error) {
    return 'Gagal memuat data: $error';
  }

  @override
  String get commonDraftDeleted => 'Komik berhasil dihapus';

  @override
  String commonDraftDeleteFailed(String error) {
    return 'Gagal menghapus draft: $error';
  }

  @override
  String get commonEditDraft => 'Ubah Draft';

  @override
  String get commonGenerateComic => 'Generate Komik';

  @override
  String get commonGenerating => 'Sedang membuat...';

  @override
  String commonFailedGenerateDraft(String error) {
    return 'Gagal membuat draft: $error';
  }

  @override
  String get commonNoPanels => 'Tidak ada panel komik. Silakan buat cerita baru.';

  @override
  String commonFailedLoadPanels(String error) {
    return 'Gagal memuat panel: $error';
  }

  @override
  String get commonRefresh => 'Segarkan';

  @override
  String get commonBackToEditDraft => 'Kembali ke Edit Draft';

  @override
  String get commonDialog => 'Dialog';

  @override
  String get commonNarration => 'Narasi';

  @override
  String get commonDescription => 'Deskripsi';

  @override
  String get commonTokenInsufficient => 'Token tidak mencukupi, silakan Top Up.';

  @override
  String get commonVideoQueued => 'Video masuk antrian.';

  @override
  String get commonVideoPreparing => 'Menyiapkan video...';

  @override
  String get commonCreatingVideo => 'Membuat Video...';

  @override
  String get commonVideoFailed => 'Gagal bikin video.';

  @override
  String get commonWatch => 'Tonton ';

  @override
  String get commonRead => 'Baca ';

  @override
  String get commonProfileInfoUpdated => 'Informasi profil Anda berhasil diperbarui.';

  @override
  String get commonProfileInfo => 'Informasi Profil';

  @override
  String get commonResetCodeSent => 'Kode reset telah dikirim ke email Anda';

  @override
  String get commonSendResetCode => 'Kirim Kode Reset';

  @override
  String get commonVerificationCodeSent => 'Kode verifikasi telah dikirim ke email Anda';

  @override
  String get commonRegistrationSuccess => 'Registrasi berhasil';

  @override
  String commonRegistrationFailed(String error) {
    return 'Registrasi gagal: $error';
  }

  @override
  String get commonRegistrationSuccessLoginPending => 'Registrasi berhasil, silakan login.';

  @override
  String get commonPermissionDenied => 'Izin Ditolak';

  @override
  String get commonMicrophonePermission => 'Silahkan izinkan mikrofon secara manual di pengaturan';

  @override
  String get commonSettings => 'Pengaturan';

  @override
  String commonDraftStatusLoading(String error) {
    return 'Gagal memuat status komik: $error';
  }

  @override
  String get commonTheme => 'Tema';

  @override
  String get commonSortBy => 'Urutkan Berdasarkan';

  @override
  String get commonClear => 'Bersihkan';

  @override
  String get commonApply => 'Terapkan';

  @override
  String get commonDownloading => 'Mengunduh...';

  @override
  String get commonDownloadComplete => 'Unduhan berhasil';

  @override
  String commonDownloadFailed(String error) {
    return 'Gagal mengunduh: $error';
  }

  @override
  String get commonPaymentTokenFailed => 'Gagal memproses pembayaran Token.';

  @override
  String get commonExportComic => 'Export Komik';

  @override
  String get commonSelectFormat => 'Pilih Format';

  @override
  String get commonPublish => 'Publikasi';

  @override
  String get commonDeleteDraft => 'Hapus Draft?';

  @override
  String get commonDeleteDraftContent => 'Draft yang dihapus tidak dapat dikembalikan. Lanjutkan?';

  @override
  String get commonBackgroundSaved => 'Latar belakang berhasil disimpan';

  @override
  String commonBackgroundSaveFailed(String error) {
    return 'Gagal menyimpan latar belakang: $error';
  }

  @override
  String get commonSaveBackground => 'Simpan Latar Belakang';

  @override
  String get commonSelectBackgrounds => 'Latar Belakang (pilih beberapa)';

  @override
  String get commonEditDialog => 'Ubah Dialog';

  @override
  String get commonTypeDialogHere => 'Ketik atau ceritakan dialog disini';

  @override
  String get commonApplyChanges => 'Terapkan';

  @override
  String get commonMusic => 'Musik';

  @override
  String get commonCharacterSaved => 'Karakter berhasil disimpan';

  @override
  String commonCharacterSaveFailed(String error) {
    return 'Gagal menyimpan karakter: $error';
  }

  @override
  String get commonCharacter => 'Karakter';

  @override
  String get commonStoryIdeaMinLength => 'Ide cerita harus minimal 10 karakter';

  @override
  String commonComicGenerateFailed(String error) {
    return 'Gagal membuat komik: $error';
  }

  @override
  String get commonComicNotFound => 'Komik tidak ditemukan';

  @override
  String get commonShareComic => 'Bagikan komik';

  @override
  String get commonNoComics => 'Belum ada komik';

  @override
  String get commonFailedLoadComics => 'Gagal memuat komik';

  @override
  String get commonNetwork => 'Jaringan Anda';

  @override
  String get commonNoFollowers => 'Belum ada pengikut';

  @override
  String get commonNotFollowing => 'Belum mengikuti siapapun';

  @override
  String get commonStopFollowing => 'Berhenti Mengikuti';

  @override
  String commonStopFollowingConfirm(String name) {
    return 'Berhenti mengikuti pengguna ini?';
  }

  @override
  String get commonFollowMe => 'Ikuti Saya';

  @override
  String commonFailedLoadData(String error) {
    return 'Gagal memuat data: $error';
  }

  @override
  String get commonPerformance => 'Peforma';

  @override
  String get commonOneYear => '1 Tahun';

  @override
  String get commonOneMonth => '1 Bulan';

  @override
  String get commonOneWeek => '1 Minggu';

  @override
  String get commonWithdrawal => 'Penarikan';

  @override
  String get commonTransferBank => 'Transfer Bank';

  @override
  String get commonEWallet => 'E-Wallet';

  @override
  String get commonWithdrawalToken => 'Penarikan Token';

  @override
  String get commonConfirmWithdrawal => 'Konfirmasi Penarikan';

  @override
  String get commonWithdrawalSuccess => 'Berhasil!';

  @override
  String commonWithdrawalFailed(String error) {
    return 'Gagal melakukan penarikan: $error';
  }

  @override
  String get commonTopUpToken => 'Top Up Token';

  @override
  String get commonSelectPackage => 'Pilih Paket Langganan :';

  @override
  String get commonSynopsis => 'Sinopsis';

  @override
  String get commonComments => 'Komentar';

  @override
  String get commonContinue => 'Lanjut';

  @override
  String get commonFinish => 'Selesai';

  @override
  String get commonSkip => 'Lewati';

  @override
  String get commonSavingPreferences => 'Menyimpan preferensi...';

  @override
  String get commonOrderSent => 'Order berhasil dikirim!';

  @override
  String commonOrderFailed(String error) {
    return 'Gagal mengirim order: $error';
  }

  @override
  String get commonRequestOrder => 'Kirim Request';

  @override
  String get commonNotifications => 'Notifikasi';

  @override
  String get commonTopUp => 'Top Up';

  @override
  String get commonDataNotFound => 'Data tidak ditemukan';

  @override
  String get commonNoTransactionHistory => 'Belum ada riwayat transaksi';

  @override
  String get commonVideoNotAvailable => 'Video tidak tersedia untuk komik ini';

  @override
  String get commonStoragePermissionNeeded => 'Izin penyimpanan diperlukan untuk menyimpan.';

  @override
  String get commonVideoGenerationStarted =>
      'Video generation started! You will be notified when ready.';

  @override
  String commonFailedStartVideoGeneration(String error) {
    return 'Gagal memulai pembuatan video: $error';
  }

  @override
  String get commonNoPanelsToDownload => 'Tidak ada gambar untuk diunduh.';

  @override
  String commonSystemError(String error) {
    return 'Terjadi kesalahan sistem: $error';
  }

  @override
  String get commonComicPublished => 'Komik dipublikasikan';

  @override
  String get commonComicSetPrivate => 'Komik diprivate';

  @override
  String commonChangeStatusFailed(String error) {
    return 'Gagal mengubah status: $error';
  }

  @override
  String get commonImageNotGenerated => 'Gambar belum di-generate';

  @override
  String commonLoadComicStatusFailed(String error) {
    return 'Gagal memuat status komik: $error';
  }

  @override
  String get commonReportContent => 'Laporkan Konten';

  @override
  String get commonReportContentConfirm =>
      'Apakah konten ini mengandung unsur kekerasan, seksual, atau ujaran kebencian?';

  @override
  String get commonCancelReport => 'Batal';

  @override
  String get commonReport => 'Laporkan';

  @override
  String get commonReportReceived =>
      'Laporan diterima. Kami akan meninjau konten ini dalam 24 jam.';

  @override
  String get commonLinkCopied => 'Link komik berhasil disalin';

  @override
  String commonFailedOpenApp(String error) {
    return 'Gagal membuka aplikasi: $error';
  }

  @override
  String get commonYourNetwork => 'Jaringan Anda';

  @override
  String get commonDeleteDraftPanel => 'Draft yang dihapus tidak dapat dikembalikan. Lanjutkan?';

  @override
  String get commonFailedProcessPayment => 'Gagal memproses pembayaran Token.';

  @override
  String commonFailedDeleteDraft(String error) {
    return 'Gagal menghapus draft: $error';
  }

  @override
  String get commonMustLoginFirst => 'Anda harus login terlebih dahulu';

  @override
  String get signupWelcomeTitle => 'Bergabunglah dengan MamaStoria! 🎨';

  @override
  String get signupWelcomeSubtitle => 'Buat akun dan mulai membuat cerita komik Anda sendiri';

  @override
  String get signupBenefitUnlimitedComic => 'Buat komik tanpa batas';

  @override
  String get signupBenefitCommunity => 'Bergabung dengan komunitas kreator';

  @override
  String get signupBenefitFreeToken => 'Dapatkan token gratis untuk memulai';

  @override
  String commonRegistrationSuccessOtpFailed(String error) {
    return 'Registrasi berhasil, tapi gagal mengirim OTP: $error';
  }

  @override
  String commonRegistrationFailedWithMessage(String error) {
    return 'Registrasi gagal: $error';
  }

  @override
  String get formFullNameRequired => 'Nama lengkap wajib diisi';

  @override
  String get formFullNameMinLength => 'Nama minimal 3 karakter';

  @override
  String get formFullNameMaxLength => 'Nama maksimal 50 karakter';

  @override
  String get formFullNameInvalid => 'Nama hanya boleh mengandung huruf dan spasi';

  @override
  String get formEmailRequired => 'Email wajib diisi';

  @override
  String get formEmailInvalid => 'Format email tidak valid';

  @override
  String get formEmailMaxLength => 'Email maksimal 100 karakter';

  @override
  String get formPasswordRequired => 'Kata sandi wajib diisi';

  @override
  String get formPasswordMinLength => 'Kata sandi minimal 8 karakter';

  @override
  String get formPasswordMaxLength => 'Kata sandi maksimal 50 karakter';

  @override
  String get formPasswordRequiresLetter => 'Kata sandi harus mengandung minimal 1 huruf';

  @override
  String get formPasswordRequiresNumber => 'Kata sandi harus mengandung minimal 1 angka';

  @override
  String get formPasswordConfirmationRequired => 'Konfirmasi kata sandi wajib diisi';

  @override
  String get formPasswordConfirmationMinLength => 'Konfirmasi kata sandi minimal 8 karakter';

  @override
  String get formPasswordConfirmationMaxLength => 'Konfirmasi kata sandi maksimal 50 karakter';

  @override
  String get formPhoneNumberRequired => 'Nomor telepon wajib diisi';

  @override
  String get formPhoneNumberMinLength => 'Nomor telepon minimal 10 digit';

  @override
  String get formPhoneNumberMaxLength => 'Nomor telepon maksimal 15 digit';

  @override
  String get formPhoneNumberInvalid =>
      'Format nomor telepon tidak valid. Gunakan format 08xxx atau 628xxx';

  @override
  String get formReferralCodeMinLength => 'Kode referral minimal 4 karakter';

  @override
  String get formReferralCodeMaxLength => 'Kode referral maksimal 20 karakter';

  @override
  String get formReferralCodeInvalid => 'Kode referral hanya boleh mengandung huruf dan angka';

  @override
  String get hintEmailExample => 'Contoh: nama@email.com';

  @override
  String get hintPhoneExample => 'Contoh: 08123456789 atau 628123456789';

  @override
  String get errorTipTitle => 'Tips:';

  @override
  String get errorLoginInvalidTitle => 'Nomor telepon atau kata sandi yang Anda masukkan salah.';

  @override
  String get errorLoginTip1 => 'Pastikan nomor telepon dimulai dengan 08 atau 628';

  @override
  String get errorLoginTip2 => 'Periksa kembali kata sandi Anda';

  @override
  String get errorLoginTip3 => 'Gunakan \"Lupa Kata Sandi?\" jika Anda lupa';

  @override
  String get errorNetworkTitle => 'Koneksi internet bermasalah.';

  @override
  String get errorNetworkTip1 => 'Periksa koneksi internet Anda';

  @override
  String get errorNetworkTip2 => 'Coba lagi dalam beberapa saat';

  @override
  String get errorServerMessage =>
      'Server sedang mengalami gangguan.\n\nMohon tunggu beberapa saat dan coba lagi.';

  @override
  String get errorConnectionTimeout =>
      'Koneksi timeout.\n\nServer membutuhkan waktu terlalu lama untuk merespons.\nSilakan coba lagi.';

  @override
  String errorLoginGeneric(String error) {
    return 'Login gagal.\n\nTerjadi kesalahan yang tidak terduga.\nSilakan coba lagi atau hubungi tim support jika masalah berlanjut.\n\nDetail: $error';
  }

  @override
  String get errorCannotConnectServer =>
      'Tidak dapat terhubung ke server.\n\nSilakan:\n• Periksa koneksi internet Anda\n• Pastikan Anda terhubung ke WiFi atau data seluler\n• Coba lagi dalam beberapa saat';

  @override
  String get hintStoryIdea =>
      'Contoh: Seorang ibu dan anaknya menemukan rahasia kecil di dapur setiap malam...';

  @override
  String get hintStoryIdeaTip => '💡 Tidak perlu panjang, AI akan mengembangkannya';

  @override
  String get commonSelectStyle => 'Pilih gaya komik';

  @override
  String get commonSelectGenre => 'Nuansa cerita';

  @override
  String get commonCreateComicNow => 'Buat Komik Sekarang';

  @override
  String get commonTitle => 'Judul';

  @override
  String get hintComicTitle => 'Contoh: Petualangan di hutan ajaib';

  @override
  String get hintComicDescription => 'Cerita singkat untuk komikmu';

  @override
  String get generateComicAppBarTitle => 'Ceritakan Kisahmu Untuk Dunia';

  @override
  String get sectionDraftProcessing => 'Draft dalam Proses';

  @override
  String get sectionImageProcessing => 'Gambar dalam Proses';

  @override
  String get sectionVideoProcessing => 'Video dalam Proses';

  @override
  String get sectionPublishedComics => 'Komik Publish';

  @override
  String get sectionPrivateComics => 'Komik Pribadi';

  @override
  String get buttonNewComic => 'Komik Baru';

  @override
  String get buttonNewComicDesc => 'Tuangkan idemu menjadi cerita bergambar sekarang!';

  @override
  String get dialogDeleteDraftTitle => 'Hapus Draft?';

  @override
  String get dialogDeleteDraftContent => 'Draft yang dihapus tidak dapat dikembalikan. Lanjutkan?';

  @override
  String get onboardingEarnTitle => '💰 Raih Cuan Tanpa Batas!';

  @override
  String get onboardingEarnSubtitle => 'Dapatkan penghasilan tambahan dengan cara mudah';

  @override
  String get onboardingInviteFriends => '🤝 Ajak Teman Daftar & Top Up';

  @override
  String get onboardingInviteCommission => 'Komisi 10 Token';

  @override
  String get onboardingReadDownloadPrint => '⭐ Baca, Unduh, Cetak';

  @override
  String get onboardingReadCommission => 'Komisi 0.25 Token per Baca';

  @override
  String get onboardingTrendingContent => '🚀 Konten Masuk Trending';

  @override
  String get onboardingTrendingBonus => 'Bonus 5–50 Token';

  @override
  String get onboardingDailyMissions => '🎯 Misi Harian Kreator';

  @override
  String get onboardingMissionBonus => 'Bonus 1–5 Token per Misi';

  @override
  String get onboardingFastWithdrawal => '🏦 Penarikan Dana Cepat';

  @override
  String get onboardingMinWithdrawal => 'Minimal 100 Token';

  @override
  String get onboardingTokenPackagesTitle => '🎯 Paket Token Tersedia';

  @override
  String get onboardingTokenPackagesSubtitle => 'Pilih paket token untuk mulai berkarya';

  @override
  String get onboardingPackageBeginner => 'Cocok untuk pemula';

  @override
  String get onboardingPackageBestSeller => 'Paling laris';

  @override
  String get onboardingPackageSave => 'Hemat banyak';

  @override
  String get onboardingPackageProfessional => 'Profesional';

  @override
  String get onboardingStartNow => 'Mulai Sekarang';

  @override
  String get onboardingTokenInfo => 'Token dapat dibeli melalui menu Top Up setelah registrasi';

  @override
  String get onboardingPopular => 'POPULER';

  @override
  String get onboardingTokenUsageTitle => '📊 Ketentuan Penggunaan Token';

  @override
  String get onboardingTokenUsageSubtitle => 'Biaya token untuk setiap aktivitas';

  @override
  String get onboardingCreateComic => 'Buat Komik';

  @override
  String get onboardingReadWatch => 'Baca/Tonton Komik';

  @override
  String get onboardingCreateVideo => 'Buat Video';

  @override
  String get onboardingDownloadPdf => 'Unduh PDF';

  @override
  String get onboardingDownloadMp4 => 'Unduh MP4';

  @override
  String get onboardingPrintHd => 'Cetak HD';

  @override
  String get onboardingRemoveWatermark => 'Logo Sponsor';

  @override
  String get onboardingPrintSouvenir => 'Cetak Suvenir';

  @override
  String get onboardingAutoDeduct => 'Token otomatis terpotong saat menggunakan fitur.';

  @override
  String get commonError => 'Error: ';

  @override
  String get tourCreateComicTitle => 'Buat Komik';

  @override
  String get tourCreateComicDesc =>
      'Jadilah kreator cerita! Klik di sini untuk mulai membuat komikmu sendiri dengan bantuan AI yang canggih dan mudah digunakan.';

  @override
  String get tourTopUpTitle => 'Top Up';

  @override
  String get tourTopUpDesc =>
      'Dapatkan Koin MamaStoria untuk mengakses fitur premium, membuat komik tanpa batas, dan mendukung kreator favoritmu.';

  @override
  String get tourNotificationTitle => 'Notifikasi';

  @override
  String get tourNotificationDesc =>
      'Dapatkan info terbaru soal komik, komentar, dan info penting lainnya biar nggak ketinggalan.';

  @override
  String get tourProfileTitle => 'Profil';

  @override
  String get tourProfileDesc =>
      'Kelola akunmu, lihat riwayat transaksi, dan cek koleksi komikmu di sini.';

  @override
  String get tourReadyToCreateTitle => 'Siap Berkreasi?';

  @override
  String get tourReadyToCreateDesc =>
      'Kamu sudah menyelesaikan tur. Sekarang saatnya tuangkan imajinasimu menjadi karya komik yang luar biasa!';

  @override
  String get searchPlaceholderCreator => 'Cari kreator favoritmu';

  @override
  String get buttonSearch => 'Cari';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterTheme => 'Tema';

  @override
  String get filterSortBy => 'Urutkan Berdasarkan';

  @override
  String get filterClear => 'Bersihkan';

  @override
  String get filterApply => 'Terapkan';

  @override
  String get walletCurrentBalance => 'Saldo Token Saat Ini';

  @override
  String get topUpSelectPackage => 'Pilih paket jumlah token yang ingin dibeli.';

  @override
  String get topUpBestSeller => 'BEST SELLER';

  @override
  String get topUpBuyNow => 'Beli Sekarang';

  @override
  String get topUpSelectPackageBtn => 'Pilih Paket';

  @override
  String get paymentSuccessTitle => 'Pembayaran Berhasil!';

  @override
  String paymentSuccessMessage(Object amount) {
    return 'Yeay! Kamu baru saja menambah $amount token ke akunmu.';
  }

  @override
  String get paymentTotalBalanceNow => 'Total Saldo Sekarang';

  @override
  String get paymentStartCreating => 'Mulai Berkreasi';

  @override
  String paymentFailed(Object error) {
    return 'Gagal melakukan penarikan: $error';
  }

  @override
  String get paymentConfirmWithdrawal => 'Konfirmasi Penarikan';

  @override
  String get comicRead => 'Baca';

  @override
  String get comicWatch => 'Tonton';

  @override
  String get comicCreateVideo => 'Buat Video';

  @override
  String get comicPreparingVideo => 'Menyiapkan Video...';

  @override
  String get comicVideoQueued => 'Video masuk antrian.';

  @override
  String get comicVideoFailed => 'Gagal bikin video.';

  @override
  String get comicService => 'Layanan';

  @override
  String get comicYourComic => 'Komik Mu';

  @override
  String get comicLinkCopied => 'Link komik berhasil disalin';

  @override
  String get comicReportContent => 'Laporkan Konten';

  @override
  String get comicReportBody =>
      'Apakah Anda yakin ingin melaporkan komik ini? Tim kami akan meninjaunya.';

  @override
  String get comicReportSuccess => 'Laporan berhasil dikirim. Terima kasih!';

  @override
  String get comicSimilar => 'Komik Serupa';

  @override
  String comicShareText(Object title, Object url) {
    return 'Baca komik $title di Mama Storia! $url\n\nDownload sekarang!';
  }

  @override
  String get commissionTitle => 'Komisi';

  @override
  String get commissionAvailable => 'Komisi Tersedia (Token)';

  @override
  String get commissionFormula => 'Komisi = 0.25 × tarif layanan';

  @override
  String get commissionWithdraw => 'Cairkan';

  @override
  String get commissionHistory => 'Riwayat Komisi';

  @override
  String get commissionEmpty => 'Belum ada data komisi';

  @override
  String get commissionTotalLabel => 'Total';

  @override
  String get commissionDateLabel => 'Tanggal';

  @override
  String get commissionTokenLabel => 'token';

  @override
  String get commissionLoadError => 'Gagal memuat data komisi';

  @override
  String get commissionErrorSubtitle => 'Terjadi kesalahan saat mengambil data. Silakan coba lagi.';

  @override
  String commissionFromReadingTitle(Object title) {
    return 'Komisi dari pembacaan komik: $title';
  }

  @override
  String commissionComicReadDetail(Object title, Object token) {
    return 'Komik mu: $title dibaca/ditonton. Yeay dapat $token token';
  }

  @override
  String commissionGeneralReadDetail(Object token) {
    return 'Ada yang menonton/membaca komik mu, kamu mendapat komisi $token token';
  }

  @override
  String get withdrawTitle => 'Penarikan Token';

  @override
  String get withdrawForm => 'Formulir Penarikan Dana';

  @override
  String get withdrawFormSubtitle => 'Pastikan data diisi dengan benar';

  @override
  String get withdrawAmount => 'Jumlah Token yang Ditarik';

  @override
  String withdrawAmountHint(Object min, Object rupiah) {
    return 'Minimal $min token (≈ $rupiah)';
  }

  @override
  String get withdrawMethod => 'Metode Penarikan';

  @override
  String get withdrawBank => 'Transfer Bank';

  @override
  String get withdrawEWallet => 'E-Wallet';

  @override
  String get withdrawBankName => 'Nama Bank';

  @override
  String get withdrawAccountName => 'Nama Pemilik Rekening';

  @override
  String get withdrawAccountNumber => 'Nomor Rekening';

  @override
  String get withdrawEWalletProvider => 'Penyedia E-Wallet';

  @override
  String get withdrawEWalletAccountName => 'Nama Akun E-Wallet';

  @override
  String get withdrawEWalletNumber => 'Nomor E-Wallet';

  @override
  String get withdrawEmail => 'Email Aktif';

  @override
  String get withdrawWhatsApp => 'Nomor WhatsApp';

  @override
  String get withdrawNote => 'Catatan Tambahan (opsional)';

  @override
  String get withdrawAgreement =>
      'Saya menyatakan data yang saya isi benar dan dapat dipertanggungjawabkan';

  @override
  String get withdrawSendRequest => 'Kirim Permohonan Penarikan';

  @override
  String get withdrawSuccessTitle => 'Berhasil!';

  @override
  String get withdrawSuccessMessage =>
      'Permohonan penarikan Anda telah dikirim.\nSilahkan tunggu konfirmasi dari tim admin.';

  @override
  String get withdrawSelectBank => 'Pilih Bank';

  @override
  String get withdrawSelectEWallet => 'Pilih E-Wallet';

  @override
  String get withdrawHintName => 'Sesuai rekening';

  @override
  String get withdrawHintNumber => 'Contoh: 0123456789';

  @override
  String get withdrawHintPhone => 'Contoh: 08xxxxxxxxxx';

  @override
  String get withdrawHintEmail => 'email@example.com';

  @override
  String get withdrawDataUsageWarning =>
      'Data ini digunakan untuk verifikasi & konfirmasi penarikan.';

  @override
  String get referralCodeTitle => 'Kode Referral Anda';

  @override
  String get referralCodeCopied => 'Kode berhasil disalin';

  @override
  String get referralInvite =>
      'Ajak teman dan masukan kode refral kamu saat mereka daftar. Dapatkan 10 Token';

  @override
  String get referralEarningTitle => '💰 Raih Cuan Tanpa Batas';

  @override
  String get referralFriendsList => 'Daftar Teman';

  @override
  String get referralNoFriends => 'Belum ada teman yang bergabung';

  @override
  String get transactionTitle => 'Riwayat Transaksi';

  @override
  String get transactionTotalHistory => 'Total Riwayat';

  @override
  String get transactionTokenIn => 'Token Masuk';

  @override
  String get transactionTokenOut => 'Token Keluar';

  @override
  String get transactionEmpty => 'Belum ada riwayat transaksi';

  @override
  String get transactionDate => 'Tanggal';

  @override
  String get transactionType => 'Tipe';

  @override
  String get commonOkReady => 'Ok, siap';

  @override
  String get commonDone => 'Selesai';

  @override
  String get dateFilterLabel => 'Filter Tanggal';

  @override
  String get withdrawNoteHint => 'Tulis catatan tambahan jika ada...';

  @override
  String get referralInviteFriendsAction => 'Ajak teman register & Top Up';

  @override
  String get referralCommissionReward => 'Komisi 10 token';

  @override
  String get referralLoadError => 'Gagal memuat daftar referral';

  @override
  String get genreFamilyFiction => 'Fiksi Keluarga';

  @override
  String get genreSliceOfLife => 'Slice of Life';

  @override
  String get genreComedy => 'Komedi';

  @override
  String get genreAdventure => 'Petualangan';

  @override
  String get genreFable => 'Fabel';

  @override
  String get genreFantasy => 'Fantasi';

  @override
  String get genreMystery => 'Misteri Ringan';

  @override
  String get genreDrama => 'Drama Inspiratif';

  @override
  String get genreEducation => 'Edukasi';

  @override
  String get genreHistory => 'Sejarah & Legenda';

  @override
  String get genreCulinary => 'Kuliner';

  @override
  String get genreSuperhero => 'Superhero';

  @override
  String get draftLoadError => 'Gagal memuat draft';

  @override
  String get videoLoadError => 'Gagal memuat video';

  @override
  String get publishedLoadError => 'Gagal memuat komik publish';

  @override
  String get draftEmpty => 'Tidak ada draft tanpa gambar saat ini';

  @override
  String get imageEmpty => 'Tidak ada gambar dalam proses saat ini';

  @override
  String get videoEmpty => 'Tidak ada video dalam proses saat ini';

  @override
  String get publishedEmpty => 'Tidak ada komik publish saat ini';

  @override
  String get privateComicsEmpty => 'Belum ada komik pribadi';

  @override
  String insufficientCoinMessage(Object cost) {
    return 'Maaf, Koin Anda tidak mencukupi. Anda memerlukan minimal $cost Koin untuk membuat komik. Silakan top up terlebih dahulu.';
  }

  @override
  String get draftDeleteSuccess => 'Komik berhasil dihapus';

  @override
  String draftDeleteError(Object error) {
    return 'Gagal menghapus draft: $error';
  }

  @override
  String comicStatusLoadError(Object error) {
    return 'Gagal memuat status komik: $error';
  }

  @override
  String get statusPreparingScriptLabel => 'Menyiapkan naskah';

  @override
  String get statusPreparingScriptSubtitle => 'AI menulis cerita';

  @override
  String get statusWaitingQueueLabel => 'Menunggu antrian';

  @override
  String get statusWaitingQueueSubtitle => 'Segera diproses';

  @override
  String get statusScriptReadyLabel => 'Script siap';

  @override
  String get statusScriptReadySubtitle => 'Review naskah';

  @override
  String get statusComposingPanelLabel => 'Menyusun panel';

  @override
  String get statusComposingPanelSubtitle => 'Draft disiapkan';

  @override
  String get statusProcessFailedLabel => 'Proses gagal';

  @override
  String get statusProcessFailedSubtitle => 'Silakan coba lagi';

  @override
  String get statusDraftProcessingLabel => 'Proses draft';

  @override
  String get statusDraftProcessingSubtitle => 'Sedang diproses';

  @override
  String get statusIllustrationLabel => 'Ilustrasi';

  @override
  String get statusIllustrationSubtitle => 'AI menggambar panel';

  @override
  String get statusRenderingLabel => 'Rendering';

  @override
  String get statusRenderingSubtitle => 'Membuat ilustrasi';

  @override
  String get statusWaitingVideoLabel => 'Menunggu giliran';

  @override
  String get statusWaitingVideoSubtitle => 'Video segera dirender';

  @override
  String get statusVideoEditingLabel => 'Editing video';

  @override
  String get statusVideoEditingSubtitle => 'Render berjalan';

  @override
  String statusPagesCount(Object count) {
    return '$count halaman';
  }

  @override
  String statusPagesCountCheck(Object count) {
    return '$count halaman ✓';
  }

  @override
  String get statusComicReleased => 'Terbit';

  @override
  String get statusReadyToRead => 'Siap dibaca';

  @override
  String get categoryEmptyTitle => 'Belum ada komik';

  @override
  String categoryEmptySubtitle(Object category) {
    return 'Komik $category akan segera hadir';
  }

  @override
  String categoryCount(Object count) {
    return '$count Komik';
  }

  @override
  String get categorySortByPopularity => 'Diurutkan dari pembaca terbanyak';

  @override
  String get categoryLoadError => 'Gagal memuat komik';

  @override
  String get commonTryAgain => 'Coba Lagi';

  @override
  String get commonUntitled => 'Tanpa Judul';

  @override
  String get transactionLoadError => 'Gagal memuat riwayat transaksi';

  @override
  String get transactionErrorSubtitle =>
      'Terjadi kesalahan saat mengambil data. Silakan coba lagi.';

  @override
  String get transactionStatusSuccess => 'Berhasil';

  @override
  String get getPremiumTitle => 'Dapatkan akses Premium MamaStoria';

  @override
  String get getPremiumSubtitle =>
      'Berkarya lebih bebas, terbitkan komik, dan dapatkan peluang penghasilan lebih besar.';

  @override
  String get topUpSelectPackageTitle => 'Pilih Paket Langganan :';

  @override
  String get subscriptionBenefitFullAccess => 'Akses penuh ke semua fitur';

  @override
  String get subscriptionBenefitPriorityRender => 'Prioritas antrian untuk komikmu';

  @override
  String get subscriptionBenefitNoWatermark => 'Hapus watermark dari setiap unduhan';

  @override
  String get subscriptionBenefitSupportAuthor => 'Dukung kreator favoritmu secara langsung';

  @override
  String get subscriptionBenefitIncomeOpportunity => 'Buka peluang penghasilan lebih besar';

  @override
  String get subscriptionBenefitHighQuality => 'Unduh PDF dan Video kualitas tinggi';

  @override
  String get transactionStatusPending => 'Menunggu';

  @override
  String get transactionStatusFailed => 'Gagal';

  @override
  String get transactionStatusExpired => 'Kedaluwarsa';

  @override
  String get statusLabelPending => 'MENUNGGU';

  @override
  String get statusLabelProcessing => 'MEMPROSES';

  @override
  String get statusLabelGeneratingScript => 'MEMBUAT SCRIPT';

  @override
  String get statusLabelProcessingIdea => 'MEMPROSES IDE';

  @override
  String get statusLabelScriptReady => 'SCRIPT SIAP';

  @override
  String get statusLabelRendering => 'RENDERING';

  @override
  String get statusLabelCompleted => 'SELESAI';

  @override
  String get statusLabelFailed => 'GAGAL';

  @override
  String get statusLabelScriptFailed => 'SCRIPT GAGAL';

  @override
  String get statusLabelRenderFailed => 'RENDER GAGAL';

  @override
  String get statusLabelQueued => 'ANTRIAN';

  @override
  String get statusLabelIdle => 'DIAM';

  @override
  String get statusLabelPublished => 'TERBIT';

  @override
  String get statusLabelPartiallyFailed => 'GAGAL SEBAGIAN';

  @override
  String get statusLabelStoryGenerated => 'CERITA DIBUAT';

  @override
  String get statusLabelCancelled => 'DIBATALKAN';

  @override
  String get statusLabelUnknown => 'TIDAK DIKETAHUI';

  @override
  String get msgAiGeneratingStory => '🤖 AI sedang membuat cerita...';

  @override
  String get msgAiGeneratingComic => '🤖 AI sedang membuat komik (gambar)...';

  @override
  String get msgDontCloseApp => 'Jangan tutup aplikasi, proses berjalan di background';

  @override
  String get commonStorySummary => 'Ringkasan Cerita';

  @override
  String get commonEditStorySummaryDesc =>
      'Edit ringkasan cerita di bawah ini. Ringkasan akan digunakan sebagai sinopsis komik.';

  @override
  String get commonStorySummaryHint => 'Ringkasan cerita...';

  @override
  String get statusProcess => 'Status proses';

  @override
  String get msgStoryGeneratedSuccess => 'Cerita berhasil dibuat!';

  @override
  String get msgScriptGenerationFailed =>
      'Gagal membuat script: Topik ceritamu mengandung konten sensitif atau melanggar kebijakan.';

  @override
  String get msgNoPanelsYet => 'Belum ada panel';

  @override
  String get msgPanelsWillAppear => 'Panel akan muncul setelah AI selesai membuat script';

  @override
  String get msgAiGeneratingStoryWait =>
      'AI sedang membuat ide ceritamu, mohon tunggu sebentar butuh waktu 1-2 menit';

  @override
  String get msgComicGeneratingWait =>
      '⏳ Komik sedang dibuat... AI sedang membuat komik (gambar). Tunggu sebentar...';

  @override
  String msgFailedToSave(String error) {
    return 'Gagal menyimpan perubahan: $error';
  }

  @override
  String get videoGenerationStart => 'Memulai pembuatan video...';

  @override
  String get statusTextPending => '⏳ Menunggu...';

  @override
  String get statusTextProcessing => '⚙️ Memproses...';

  @override
  String get statusTextGeneratingScript => '✍️ Membuat script...';

  @override
  String get statusTextScriptReady => '✅ Script siap';

  @override
  String get statusTextRendering => '🎨 Rendering...';

  @override
  String get statusTextDraft => '📝 Draft';

  @override
  String get tooltipSelectDraft => 'Pilih Draft Outstanding';

  @override
  String commonComicNumber(int number) {
    return 'Komik #$number';
  }

  @override
  String get videoGenerationSuccess =>
      'Pembuatan video dimulai! Anda akan diberitahu jika sudah selesai.';

  @override
  String videoGenerationFailed(Object error) {
    return 'Gagal memulai pembuatan video: $error';
  }

  @override
  String get panelEmpty => 'Belum ada panel komik.';

  @override
  String panelLoadError(Object error) {
    return 'Gagal memuat panel: $error';
  }

  @override
  String get commonInsufficientToken => 'Token tidak mencukupi, silakan Top Up.';

  @override
  String commonProcessFailed(Object error) {
    return 'Gagal memproses: $error';
  }

  @override
  String get comicPublished => 'Komik dipublikasikan';

  @override
  String get comicPrivated => 'Komik diprivate';

  @override
  String statusChangeFailed(Object error) {
    return 'Gagal mengubah status: $error';
  }

  @override
  String get watchButtonLabel => 'Tonton ';

  @override
  String get videoProcessingMessage =>
      'Video sedang diproses... Kamu bisa menonton setelah selesai.';

  @override
  String get imageNotGenerated => 'Gambar belum di-generate';

  @override
  String get backToEditDraft => 'Kembali ke Edit Draft';

  @override
  String get actionPublish => 'Publish';

  @override
  String commonPanelNumber(int number) {
    return 'Panel $number';
  }

  @override
  String commonPageNumber(int number) {
    return 'Halaman $number';
  }

  @override
  String get commonDialogLabel => 'Dialog';

  @override
  String get commonCharacterLabel => 'Karakter';

  @override
  String get sortPageCount => 'Jumlah Halaman';

  @override
  String get sortPopularity => 'Popularitas';

  @override
  String get sortReviews => 'Ulasan';

  @override
  String get sortNewest => 'Terbaru';

  @override
  String get sortOldest => 'Terlama';

  @override
  String get editProfileTitle => 'Edit Profil';

  @override
  String get imagePickerError => 'Maaf, terjadi kesalahan saat memilih gambar. Silakan coba lagi.';

  @override
  String get profilePhotoUpdated => 'Foto profil berhasil diperbarui!';

  @override
  String get imageUploadError =>
      'Gagal mengunggah gambar. Pastikan koneksi internet Anda stabil dan coba lagi.';

  @override
  String get profileInfoUpdated => 'Informasi profil Anda berhasil diperbarui.';

  @override
  String get profileInfoTitle => 'Informasi Profil';

  @override
  String get commonFullName => 'Nama Lengkap';

  @override
  String get commonEnterFullName => 'Masukkan Nama Lengkap';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonEnterEmail => 'Masukkan Email';

  @override
  String get commonPhoneNumber => 'Nomor Telepon';

  @override
  String get publicComicShareTitle => 'Bagikan komik';

  @override
  String publicComicShareText(Object title, Object url) {
    return 'Baca komik $title di Mama Storia! $url\n\nDownload sekarang!';
  }

  @override
  String get publicComicLinkCopied => 'Link komik berhasil disalin';

  @override
  String publicComicOpenAppError(Object error) {
    return 'Gagal membuka aplikasi: $error';
  }

  @override
  String get publicComicCommentsTitle => 'Komentar';

  @override
  String get publicComicLoginPrompt => 'Login untuk melihat dan menambahkan komentar';

  @override
  String get publicComicLogin => 'Login';

  @override
  String get publicComicSimilarTitle => 'Komik Serupa';

  @override
  String get publicComicDownloadApp => 'Download App';

  @override
  String get publicComicOpenApp => 'Buka Aplikasi';

  @override
  String get shareWhatsApp => 'WhatsApp';

  @override
  String get shareFacebook => 'Facebook';

  @override
  String get shareX => 'X';

  @override
  String get shareInstagram => 'Instagram';

  @override
  String get shareTelegram => 'Telegram';

  @override
  String get shareLine => 'LINE';

  @override
  String get shareTikTok => 'TikTok';

  @override
  String get shareEmail => 'Email';

  @override
  String get shareCopyLink => 'Copy Link';

  @override
  String get shareOthers => 'Lainnya';

  @override
  String get comicCancel => 'Batal';

  @override
  String get notificationTitle => 'Notifikasi';

  @override
  String get notificationMarkAllRead => 'Baca Semua';

  @override
  String get notificationEmpty => 'Belum Ada Notifikasi';

  @override
  String get notificationEmptySubtitle =>
      'Saat ini belum ada aktivitas terbaru. Mulailah berinteraksi dengan membuat komik atau membaca karya kreator lain!';

  @override
  String editDraftTitle(Object id) {
    return 'Ubah Draft #$id';
  }

  @override
  String get editDraftRefresh => 'Segarkan';

  @override
  String get editDraftSummary => 'Ringkasan';

  @override
  String get editDraftPanels => 'Panel';

  @override
  String editDraftStatusLabel(Object status) {
    return 'Status proses: $status';
  }

  @override
  String get editDraftAiCreating => '🤖 AI sedang membuat cerita...';

  @override
  String get editDraftAiGenerating => '🤖 AI sedang membuat komik (gambar)...';

  @override
  String get editDraftDontClose => 'Jangan tutup aplikasi, proses berjalan di background';

  @override
  String get editDraftSummaryTitle => 'Ringkasan Cerita';

  @override
  String get editDraftSummarySubtitle =>
      'Edit ringkasan cerita di bawah ini. Ringkasan akan digunakan sebagai sinopsis komik.';

  @override
  String get editDraftSummaryHint => 'Ringkasan cerita...';

  @override
  String get editDraftNoPanels => 'Belum ada panel';

  @override
  String get editDraftPanelsWillAppear => 'Panel akan muncul setelah AI selesai membuat script';

  @override
  String get editDraftGenerating => 'Sedang membuat...';

  @override
  String get editDraftGenerateComic => 'Buat Komik';

  @override
  String get editDraftSelectOutstanding => 'Pilih Draft Outstanding';

  @override
  String editDraftComicNumber(Object id) {
    return 'Komik #$id';
  }

  @override
  String get editDraftLoadingMessage =>
      'AI sedang membuat ide ceritamu, mohon tunggu sebentar butuh waktu 1-2 menit';

  @override
  String get editDraftScriptFailed =>
      'Gagal membuat script: Topik ceritamu mengandung konten sensitif atau melanggar kebijakan.';

  @override
  String get editDraftStoryCreated => 'Cerita berhasil dibuat!';

  @override
  String get editDraftComicCreating =>
      '⏳ Komik sedang dibuat... AI sedang membuat komik (gambar). Tunggu sebentar...';

  @override
  String editDraftSaveFailed(Object error) {
    return 'Gagal menyimpan perubahan: $error';
  }

  @override
  String editDraftPanelLoadFailed(Object error) {
    return 'Gagal memuat panels: $error';
  }

  @override
  String get editDraftTryAgain => 'Coba Lagi';

  @override
  String get comicDetailTitle => 'Judul';

  @override
  String get comicDetailSynopsis => 'Sinopsis';

  @override
  String get comicDetailGenre => 'Genre';

  @override
  String get comicDetailRelease => 'Rilis';

  @override
  String get comicDetailCreator => 'Pembuat';

  @override
  String get comicDetailSeeMore => 'Lihat lebih banyak';

  @override
  String get comicDetailSeeLess => 'Lihat lebih sedikit';

  @override
  String get comicDetailAddComment => 'Tambahkan Komentar...';

  @override
  String get comicDetailNoComments => 'Belum ada komentar untuk komik ini';

  @override
  String get creditUsageTitle => 'Penggunaan Token';

  @override
  String get creditUsageSubtitle =>
      'Berikut adalah daftar penggunaan Token untuk referensi dan pemilihan fitur yang bisa kamu pilih:';

  @override
  String get creditCurrentBalance => 'Kredit Saat Ini';

  @override
  String get creditTopUp => 'Top Up';

  @override
  String get creditReadWatch => 'Membaca/Memutar komik';

  @override
  String get creditDownloadPdf => 'Download PDF komik';

  @override
  String get creditDownloadMp4 => 'Download MP4 komik';

  @override
  String get creditRemoveWatermark => 'Logo Sponsor (15 Token)';

  @override
  String get creditPrintHd => 'Print HD komik';

  @override
  String get creditPrintSouvenir => 'Print souvenir komik';

  @override
  String get creditBadgeActive => 'Active';

  @override
  String get creditInsufficientTopUp => 'Token tidak mencukupi, silakan Top Up.';

  @override
  String get creditComicNotFound => 'Data komik tidak ditemukan.';

  @override
  String get creditVideoNotAvailable => 'Video tidak tersedia untuk komik ini.';

  @override
  String creditStoragePermissionRequired(Object type) {
    return 'Izin penyimpanan diperlukan untuk menyimpan $type.';
  }

  @override
  String get creditDownloadSuccess => 'Download berhasil! File tersimpan di folder Download';

  @override
  String creditProcessingError(Object error) {
    return 'Gagal memproses: $error';
  }

  @override
  String get creditSessionExpired => 'Sesi anda telah berakhir. Silakan login kembali.';

  @override
  String get creditWatermarkRemoved => 'Watermark berhasil dihapus!';

  @override
  String get creditPanelDataFailed => 'Gagal mengambil data panel komik.';

  @override
  String get creditNoImagesToDownload => 'Tidak ada gambar untuk diunduh.';

  @override
  String get creditDownloadingVideo => 'Mengunduh video melalui server...';

  @override
  String creditDownloadingProgress(Object percent) {
    return 'Mengunduh: $percent%';
  }

  @override
  String get creditProcessingTransaction => 'Memproses transaksi...';

  @override
  String get creditStartingPdfGeneration => 'Memulai penyusunan PDF...';

  @override
  String get creditProcessing => 'Memproses...';

  @override
  String creditSystemError(Object error) {
    return 'Terjadi kesalahan sistem: $error';
  }

  @override
  String notifCommentTitle(String userName, String comicTitle) {
    return '$userName mengomentari comic $comicTitle';
  }

  @override
  String get notifLikeFirstTitle => 'Pecah telor, ada yang menyukai comic mu';

  @override
  String notifLikeFirstMessage(String comicTitle) {
    return 'Hebat, $comicTitle disukai 1 orang';
  }

  @override
  String notifLikeMilestoneTitle(Object comicTitle) {
    return 'Keren, comic $comicTitle banyak penggemarnya';
  }

  @override
  String notifLikeMilestoneMessage(String comicTitle, int count) {
    return 'Hebat, $comicTitle di sukai $count orang';
  }

  @override
  String get notifShareTitle => 'Keren, ada yang membagikan comic mu';

  @override
  String notifShareMessage(String userName, String comicTitle) {
    return '$userName membagikan comic $comicTitle';
  }

  @override
  String get notifCommissionTitle => 'Komisi Masuk';

  @override
  String get notifCommissionDownloadMessage =>
      'Seseorang mendownload video komikmu. Yeay dapat komisi!';

  @override
  String get notifCommissionPrintMessage => 'Seseorang mencetak komik HD dari karyamu. Selamat!';

  @override
  String get notifCommissionReadMessage => 'Seseorang membaca/memutar komikmu (via Layanan). Yeay!';

  @override
  String get notifCommissionDownloadPdfMessage => 'Seseorang mendownload PDF komikmu. Hore!';

  @override
  String get notifTopupSuccessTitle => 'Topup Berhasil! 🎉';

  @override
  String notifTopupSuccessMessage(String credits) {
    return 'Pembelian Basic sebesar $credits credits berhasil.';
  }

  @override
  String get notifComicFinishedTitle => 'Komik Selesai';

  @override
  String notifComicFinishedMessage(String comicTitle) {
    return 'Komik \'$comicTitle\' sudah selesai, yuk lihat komik buatanmu!';
  }

  @override
  String notifRequestComicTitle(String comicTitle) {
    return 'ada yang request komik \'$comicTitle\'';
  }

  @override
  String notifRequestComicMessage(
    String comicTitle,
    String userName,
    String phone,
    String address,
    String note,
  ) {
    return 'Judul: $comicTitle\nNama: $userName\nNo Tlp: $phone\nAlamat: $address\nCatatan: $note';
  }

  @override
  String notifSouvenirTitle(String token) {
    return 'Yeay dapat $token token';
  }

  @override
  String get notifSouvenirMessage => 'Seseorang memesan komik sovenir dari ceritamu 🎁';

  @override
  String get notifWithdrawalTitle => 'Pengajuan Pencairan Token';

  @override
  String notifWithdrawalMessage(String token, String rupiah) {
    return 'Pengajuan pencairan token anda sebesar $token token ($rupiah) sedang diproses.';
  }

  @override
  String get notifFriendJoinedTitle => 'Teman Bergabung';

  @override
  String notifFriendJoinedMessage(String userName) {
    return 'Teman Anda $userName berhasil bergabung menggunakan kode referral Anda!';
  }

  @override
  String notifReadCommissionMessage(String token, String comicTitle) {
    return 'Yeay! Kamu dapat $token token karena komikmu $comicTitle dibaca/ditonton.';
  }

  @override
  String get notifWithdrawalProcessingMessage =>
      'Pengajuan pencairan token sedang dalam proses dan akan diproses kurang lebih 24 jam. Jika ada kendala jangan ragu hubungi team support kami.';

  @override
  String get notifTopupSuccessAltTitle => 'Top Up berhasil, lanjut buat kariya terbaikmu';

  @override
  String notifTopupSuccessAltMessage(String token) {
    return 'Hore, kamu berhasil Top Up $token token, selanjutnya kamu bisa berkariya sepuasmu';
  }

  @override
  String get loadingHdMessage1 =>
      'Sedang dalam proses, tunggu 10-15 menit untuk membuat hasil gambar lebih halus...';

  @override
  String get loadingHdMessage2 =>
      'Sedang dalam proses, jika anda keluar token tetap hangus dan akan gagal cetak pdf HD..';

  @override
  String get loadingHdMessage3 =>
      'Kami sedang meningkatkan resolusi gambar agar hasil cetak maksimal...';

  @override
  String get loadingHdMessage4 =>
      'Mohon bersabar, kualitas HD membutuhkan waktu pemrosesan ekstra...';

  @override
  String get loadingHdMessage5 =>
      'Proses ini memastikan setiap detail komik terlihat tajam saat dicetak...';

  @override
  String get loadingHdMessage6 =>
      'Sedikit lagi! Kami sedang menata halaman dan mengompresi dokumen...';

  @override
  String get loadingHdMessage7 =>
      'Terima kasih telah menunggu, menyusun banyak gambar kualitas tinggi memang membutuhkan waktu...';

  @override
  String get loadingHdMessage8 =>
      'Jangan tutup aplikasi ya, PDF sedang dirakit agar siap dibaca offline...';

  @override
  String get loadingHdMessage9 =>
      'Hampir selesai! Sedang menyiapkan dialog penyimpanan untuk anda...';

  @override
  String get loadingStandardMessage1 => 'Sedang dalam proses, tunggu 2-3 menit...';

  @override
  String get loadingStandardMessage2 => 'Mohon bersabar, sedang mengunduh gambar...';

  @override
  String get loadingStandardMessage3 => 'Sedang menyusun halaman PDF...';

  @override
  String get loadingStandardMessage4 => 'Terima kasih telah menunggu...';

  @override
  String get loadingStandardMessage5 => 'Hampir selesai! Sedang menyiapkan dokumen...';

  @override
  String get storyContentWarning =>
      'Pastikan cerita Anda tidak mengandung unsur Seksual, Kekerasan Ekstrim, atau Ujaran Kebencian. AI akan otomatis menolak ceritamu.';

  @override
  String get profilePremiumActive => 'Premium Aktif';

  @override
  String get profilePremiumInactive => 'Premium Tidak Aktif';

  @override
  String get profileWatermarkRemovalsLeft => 'penghapusan watermark tersisa';

  @override
  String get profileNoWatermarkRemovals => 'Tidak ada penghapusan watermark yang tersisa';

  @override
  String get profileUpgradePremium => 'Upgrade ke Premium';

  @override
  String get profileRenewPremium => 'Perpanjang Premium';

  @override
  String get profileSponsorWatermark => 'Watermark Sponsor';

  @override
  String get profileRemoveSponsorWatermark => 'Hapus Watermark';

  @override
  String get adminAddSponsor => 'Tambah Sponsor';

  @override
  String get adminManageSponsors => 'Kelola Sponsor';

  @override
  String get adminSponsorName => 'Nama Sponsor';

  @override
  String get adminSponsorUrl => 'URL Sponsor';

  @override
  String get adminUploadLogo => 'Upload Logo';

  @override
  String get adminSponsorActive => 'Aktif';

  @override
  String get adminSponsorDeactivate => 'Nonaktifkan';

  @override
  String get profilePremiumBenefits => 'Manfaat Premium';

  @override
  String get profileWatermarkRemoval10Times => 'Hapus watermark hingga 10 kali per bulan';

  @override
  String get profilePremiumNoExpiry => 'Langganan premium tidak pernah kedaluwarsa';

  @override
  String get profileSelectPaymentMethod => 'Pilih Metode Pembayaran';

  @override
  String get profileMultiplePaymentOptions => 'Beberapa opsi pembayaran tersedia';

  @override
  String get profileManualTransfer => 'Transfer Bank Manual';

  @override
  String get profileContactAdmin => 'Hubungi admin untuk detail';

  @override
  String get profilePremiumActivated => 'Premium Diaktifkan!';

  @override
  String get profilePremiumActivatedDesc =>
      'Langganan premium Anda sekarang aktif. Nikmati semua manfaat premium!';

  @override
  String get commonOK => 'OK';

  @override
  String notifReferralCommissionTitle(String token) {
    return 'Hore dapat komisi $token token dari teman referral mu';
  }

  @override
  String notifReferralCommissionMessage(String friendName, String token) {
    return 'Teman mu $friendName melakukan Top Up pertamakalinya. Yeay dapat $token token';
  }

  @override
  String commissionReferralDescription(String token) {
    return 'Kamu dapat komisi $token token dari teman referral mu';
  }
}
