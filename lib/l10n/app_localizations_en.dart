// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonNext => 'Next';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get navHome => 'Home';

  @override
  String get navCreateComic => 'Create Comic';

  @override
  String get navTopUp => 'Top Up';

  @override
  String get navNotification => 'Notification';

  @override
  String get navProfile => 'Profile';

  @override
  String get navReferral => 'Referral';

  @override
  String get commonNow => 'Now';

  @override
  String get commonLanguage => 'Language';

  @override
  String get commonLogout => 'Logout';

  @override
  String get commonLogoutConfirmTitle => 'Logout from MamaStoria?';

  @override
  String get commonLogoutConfirmContent => 'Are you sure you want to logout from MamaStoria?';

  @override
  String get commonLogin => 'Log In';

  @override
  String get commonSignup => 'Sign Up';

  @override
  String get commonOr => 'Or';

  @override
  String get commonMonth => 'Month';

  @override
  String commonWithGoogle(Object text) {
    return '$text with Google';
  }

  @override
  String commonWithApple(Object text) {
    return '$text with Apple';
  }

  @override
  String get commonForgotPassword => 'Forgot password?';

  @override
  String get commonVerify => 'Verify';

  @override
  String get commonSending => 'Sending...';

  @override
  String commonSeconds(Object seconds) {
    return '$seconds Seconds';
  }

  @override
  String get commonResend => 'Resend';

  @override
  String get commonLater => 'Nanti';

  @override
  String get commonSendCode => 'Send Code';

  @override
  String get commonCurrentlyPopular => 'Currently Popular';

  @override
  String get commonRecentlyRead => 'Recently Read';

  @override
  String get commonSeeAll => 'See All';

  @override
  String get commonSeeMore => 'See More';

  @override
  String get commonLoadMore => 'Load More';

  @override
  String get commonRetry => 'Try Again';

  @override
  String get commonBack => 'Back';

  @override
  String get commonPrivacyPolicy => 'Privacy Policy';

  @override
  String get commonDeleteAccount => 'Delete Account';

  @override
  String get commonDeleteAccountWarning =>
      'Are you sure you want to delete your account? This action cannot be undone.';

  @override
  String get accountDeletedTitle => 'Account Deleted';

  @override
  String get accountDeletedSubtitle =>
      'Your account has been successfully deleted. Thank you for using MamaStoria. We hope to see you again!';

  @override
  String get accountDeletedBackToLogin => 'Back to Login';

  @override
  String get accountDeletedRegister => 'Create New Account';

  @override
  String get commonUntitledComic => 'Untitled Comic';

  @override
  String commonReadedTimes(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Readed $countString times',
      one: 'Readed $countString time',
      zero: 'No one has read this yet',
    );
    return '$_temp0';
  }

  @override
  String get commonMonthShort => '/month';

  @override
  String get commonYouGet => 'You Get';

  @override
  String commonSubscribePlan(String name) {
    return 'Subscribe $name';
  }

  @override
  String get errorGeneral => 'A problem occurred, please try again';

  @override
  String get errorGeneralTitle => 'Something went wrong';

  @override
  String get errorGeneralMessage => 'Un unexcpeted error occured.\nPlease try again';

  @override
  String get formFullNameLabel => 'Full Name';

  @override
  String get formEmailLabel => 'Email';

  @override
  String get formReferralCodeLabel => 'Referral Code';

  @override
  String get formPhoneNumberLabel => 'Phone Number';

  @override
  String get formPasswordLabel => 'Password';

  @override
  String get formPasswordHint => 'Enter password (min. 8 characters)';

  @override
  String get formConfirmPasswordHint => 'Repeat password';

  @override
  String formInputHint(Object value) {
    return 'Enter $value';
  }

  @override
  String get formConfirmPasswordErrorUnmatch =>
      'Confirm password doesn’t match. Make sure both are the same.';

  @override
  String get formTellIdeaHint => 'Tell us your story';

  @override
  String get homeSearchStory => 'Search Story';

  @override
  String get homeGreeting => 'What story do you want to read today?';

  @override
  String homeGreetingUser(Object name) {
    return 'Hello, $name';
  }

  @override
  String get homeExplorePopular => 'Explore Popular Comics';

  @override
  String get homeExploreByGenre => 'Explore by Genre';

  @override
  String get homeCreatorSearchHint => 'Search your favorite creator';

  @override
  String get genreFamilyKids => 'Family &\nChildren';

  @override
  String get genreAdventureFantasy => 'Adventure &\nFantasy';

  @override
  String get genreComedyLifestyle => 'Comedy &\nLifestyle';

  @override
  String get genreDramaInspiration => 'Drama &\nInspiration';

  @override
  String get commonSearch => 'Search';

  @override
  String get comicShareTitle => 'Share comic';

  @override
  String get comicShareOther => 'Others';

  @override
  String comicCommentsTitle(Object count) {
    return 'Comments ($count)';
  }

  @override
  String get comicLoginPrompt => 'Log in to see and add comments';

  @override
  String get comicSimilarComics => 'Similar Comics';

  @override
  String get comicOpenApp => 'Open Application';

  @override
  String get comicDownloadApp => 'Download App';

  @override
  String get comicCopyLinkSuccess => 'Comic link copied successfully';

  @override
  String comicOpenAppError(Object error) {
    return 'Failed to open app: $error';
  }

  @override
  String comicReadAtMamaStoria(Object title, Object url) {
    return 'Read $title comic at MamaStoria! $url\n\nDownload now!';
  }

  @override
  String get onboardingPage1Title => 'Turn Your Story into a Digital Comic';

  @override
  String get onboardingPage1Subtitle =>
      'MamaStoria, where a mother’s love and stories inspire the world';

  @override
  String get onboardingPage2Title => 'Creative and Profitable';

  @override
  String get onboardingPage2Subtitle =>
      'Publish your comic on MamaStoria, accompany kids in reading, and earn income.';

  @override
  String get onboardingPage3Title => 'Invite Friends, Get Rewards!';

  @override
  String get onboardingPage3Subtitle =>
      'Share MamaStoria with your friends. For every friend who joins, you can get exciting rewards.';

  @override
  String get onboardingToLoginAction => 'Log in to MamaStoria';

  @override
  String get onboardingPostLoginCommissionTitle => '💰 Earn Unlimited Income!';

  @override
  String get onboardingPostLoginCommissionSubtitle => 'Get extra income in an easy way';

  @override
  String get onboardingPostLoginCommissionReferFriend => '🤝 Invite Friends to Register & Top Up';

  @override
  String get onboardingPostLoginCommissionReferFriendValue => '10 Token Commission';

  @override
  String get onboardingPostLoginCommissionReadDownload => '⭐ Read, Download, Print';

  @override
  String get onboardingPostLoginCommissionReadDownloadValue => '0.25 Token Commission per Read';

  @override
  String get onboardingPostLoginCommissionTrending => '🚀 Content Enters Trending';

  @override
  String get onboardingPostLoginCommissionTrendingValue => '5–50 Token Bonus';

  @override
  String get onboardingPostLoginCommissionDailyMission => '🎯 Creator Daily Missions';

  @override
  String get onboardingPostLoginCommissionDailyMissionValue => '1–5 Token Bonus per Mission';

  @override
  String get onboardingPostLoginCommissionFastWithdrawal => '🏦 Fast Fund Withdrawal';

  @override
  String get onboardingPostLoginCommissionFastWithdrawalValue => 'Minimum 100 Tokens';

  @override
  String get onboardingPostLoginTokenUsageTitle => '📊 Token Usage Terms';

  @override
  String get onboardingPostLoginTokenUsageSubtitle => 'Token costs for each activity';

  @override
  String get onboardingPostLoginTokenUsageCreateComic => 'Create Comic';

  @override
  String get onboardingPostLoginTokenUsageReadComic => 'Read/Watch Comic';

  @override
  String get onboardingPostLoginTokenUsageCreateVideo => 'Create Video';

  @override
  String get onboardingPostLoginTokenUsageDownloadPdf => 'Download PDF';

  @override
  String get onboardingPostLoginTokenUsageDownloadMp4 => 'Download MP4';

  @override
  String get onboardingPostLoginTokenUsagePrintHd => 'Print HD';

  @override
  String get onboardingPostLoginTokenUsageRemoveWatermark => 'Sponsor Logo';

  @override
  String get onboardingPostLoginTokenUsagePrintSouvenir => 'Print Souvenir';

  @override
  String get onboardingPostLoginTokenUsageFooter =>
      'Tokens are automatically deducted when using features.';

  @override
  String get onboardingPostLoginTokenPackagesTitle => '🎯 Token Packages Available';

  @override
  String get onboardingPostLoginTokenPackagesSubtitle => 'Choose a token package to start creating';

  @override
  String get onboardingPostLoginTokenPackageBasicDesc => 'Suitable for beginners';

  @override
  String get onboardingPostLoginTokenPackageStandardDesc => 'Best seller';

  @override
  String get onboardingPostLoginTokenPackagePremiumDesc => 'Save a lot';

  @override
  String get onboardingPostLoginTokenPackageBusinessDesc => 'Professional';

  @override
  String get onboardingPostLoginTokenPackagePopular => '⭐ POPULAR';

  @override
  String get onboardingPostLoginTokenPackagesFooter =>
      'Tokens can be purchased via the Top Up menu after registration';

  @override
  String get onboardingPostLoginStartNow => 'Start Now';

  @override
  String get loginTitle => 'Log in to MamaStoria';

  @override
  String get loginPrompt => 'Already joined? ';

  @override
  String get signupTitle => 'Sign Up & Start Your Story on MamaStoria!';

  @override
  String get signupPhoneNumberHelper =>
      'We will send a verification code to your phone number for your account security.';

  @override
  String get signupPrompt => 'New to Mama Story? ';

  @override
  String get verificationTitle => 'Enter Verification Code';

  @override
  String get verificationOtpSent => 'We have sent an OTP code to the number';

  @override
  String get verificationEnterCode => 'Enter the code to continue.';

  @override
  String get verificationOtpError => 'ups the code you entered is incorrect, please try again';

  @override
  String get verificationNotReceived => 'Didn’t receive the code? ';

  @override
  String get forgotPasswordSubtitle =>
      'Enter the phone number registered with Mama Story. We\'ll send you a code to reset your password.';

  @override
  String get changePasswordTitle => 'Create new password';

  @override
  String get changePasswordSubtitle =>
      'Your new password must be different from your previous password.';

  @override
  String get changePasswordCta => 'Change Password';

  @override
  String get popupAccountNotVerifiedTitle => 'Account Not Verified';

  @override
  String get popupAccountNotVerifiedSubtext =>
      'Please verify your phone number first to continue using Mama Story.';

  @override
  String get generateComicTitle => 'Tell Us Your Idea';

  @override
  String get generateComicSubtitle =>
      'Write or share your story idea. Mama Storia will turn it into a fun and colorful comic.';

  @override
  String get selectCharacterTitle => 'Select Character';

  @override
  String get selectCharacterSubtitle =>
      'Who is the main character in your story? Choose a character who will bring this story to life.';

  @override
  String get selectStorySettingTitle => 'Choose an interesting story setting';

  @override
  String get selectStorySettingSubtitle =>
      'Determine the setting of your story, a park, a school, a forest, or a fantasy world.';

  @override
  String get selectStorySettingCta => 'Look what you have created';

  @override
  String get processingDraftTitle => 'Creating Your Comic ✨';

  @override
  String get processingDraftSubtext =>
      'Our AI is turning your story into an amazing comic. This may take a little while.';

  @override
  String get processingDraftOptionStay => 'Stay on This Page';

  @override
  String get processingDraftOptionLeave => 'Leave and Come Back Later';

  @override
  String get processingDraftNote => 'You\'ll get a notification once your comic is ready.';

  @override
  String get downloadingComicTitle => 'Downloading Your Comic 📚';

  @override
  String get downloadingComicSubtext =>
      'Please wait a moment, we’re preparing your comic for download.';

  @override
  String get downloadCompleteTitle => 'Download Successful';

  @override
  String get downloadCompleteSubtext =>
      'Your comic has been saved to your device. You can open it anytime, even without an internet connection.';

  @override
  String get downloadCompleteCtaText => 'Open File';

  @override
  String get bannerSubscriptionTitle => 'Access all comics starting from';

  @override
  String get referralTitle => 'Referral';

  @override
  String get referralSubtext => 'Share this code with your friends and get rewards!';

  @override
  String get referralCopySuccess => 'Referral code copied to clipboard!';

  @override
  String get referralCtaText => 'Copy Code';

  @override
  String get notificationDownloadSubtext => 'Tap to see';

  @override
  String formatCurrency(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.compactCurrency(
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
  String get commonClose => 'Close';

  @override
  String get commonIndonesian => 'Indonesian';

  @override
  String get commonEnglish => 'English';

  @override
  String get commonSelectLanguage => 'Select Language';

  @override
  String get commonUser => 'User';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonRating => 'Rating';

  @override
  String get profileContactUs => 'Contact Us';

  @override
  String get profileContactUsPrompt => 'Choose how to contact us:';

  @override
  String get profileEmailError => 'Email could not be opened';

  @override
  String get profileWhatsappError => 'WhatsApp could not be opened';

  @override
  String profileFollowersCount(int count) {
    return '$count Followers';
  }

  @override
  String profileFollowingCount(int count) {
    return '$count Following';
  }

  @override
  String get profileTokenBalance => 'Token Balance';

  @override
  String profileTokenAmount(Object amount) {
    return '$amount Token';
  }

  @override
  String get profileTopUp => 'Top Up';

  @override
  String get profileCommunityInspirator => 'Community Inspirator';

  @override
  String get profileMyComics => 'My Comics';

  @override
  String get profileTransactionHistory => 'Transaction History';

  @override
  String get profileCommission => 'Commission';

  @override
  String get profileWithdrawal => 'Withdrawal';

  @override
  String get profileFamilyMode => 'Family Mode (Social)';

  @override
  String get profileFamilySettings => 'Family Settings';

  @override
  String get profileFamilySettingsDesc =>
      'Set social interaction permissions (comments & posts) for this account.';

  @override
  String get profileSocialFeatures => 'Social Features';

  @override
  String get profileSocialFeaturesEnabledDesc =>
      'Enabled: Users can comment and interact. Ensure parental supervision.';

  @override
  String get profileSocialFeaturesDisabledDesc =>
      'Disabled: Users cannot post comments. Safe mode for children.';

  @override
  String get profileSelfMadeComics => 'My Own Comics';

  @override
  String get profileSeeMyComics => 'See My Comics';

  @override
  String get profileDeleteAccountRequestSent =>
      'Account deletion request sent. Admin will process within 24 hours.';

  @override
  String get profileSocialFeaturesEnabled => 'Social features enabled';

  @override
  String get profileSocialFeaturesDisabled => 'Social features disabled';

  @override
  String get safetyParentalGateTitle => 'Parental Verification';

  @override
  String get safetyParentalGatePrompt => 'To continue, please answer the following question:';

  @override
  String safetyParentalGateQuestion(int a, int b) {
    return 'What is $a x $b?';
  }

  @override
  String get safetyParentalGateInputHint => 'Answer';

  @override
  String get safetyParentalGateError => 'Wrong answer. Try again.';

  @override
  String get safetySafetyReminderTitle => 'Online Safety Reminder';

  @override
  String get safetySafetyReminderHeadline => 'Stay Safe While Interacting!';

  @override
  String get safetySafetyReminderBullet1 =>
      'Never share personal information (phone number, address, school name) with strangers.';

  @override
  String get safetySafetyReminderBullet2 => 'Be careful talking to people you don\'t know.';

  @override
  String get safetySafetyReminderBullet3 => 'Report inappropriate or suspicious behavior.';

  @override
  String get safetySafetyReminderFooter =>
      'By enabling this feature, you (Parent/Guardian) agree to allow social interaction in this app.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonUnderstandAndContinue => 'I Understand & Continue';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonProcessing => 'Processing...';

  @override
  String get commonPaymentProcessing => 'Processing payment...';

  @override
  String get commonPaymentSuccess => 'Payment successful';

  @override
  String get commonPaymentFailed => 'Payment failed or cancelled';

  @override
  String commonPaymentFailedWithError(String error) {
    return 'Payment failed: $error';
  }

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDeleteConfirmTitle => 'Delete Confirmation';

  @override
  String get commonDeleteConfirmContent =>
      'Are you sure you want to delete this? This action cannot be undone.';

  @override
  String get commonLoadingData => 'Loading data, please wait...';

  @override
  String get commonNoData => 'No data yet';

  @override
  String get commonNoNotification => 'No notifications yet';

  @override
  String get commonReadAll => 'Read All';

  @override
  String get commonService => 'Service';

  @override
  String get commonMyComic => 'My Comic';

  @override
  String commonErrorLoading(String error) {
    return 'Failed to load data: $error';
  }

  @override
  String get commonDraftDeleted => 'Comic successfully deleted';

  @override
  String commonDraftDeleteFailed(String error) {
    return 'Failed to delete draft: $error';
  }

  @override
  String get commonEditDraft => 'Edit Draft';

  @override
  String get commonGenerateComic => 'Generate Comic';

  @override
  String get commonGenerating => 'Generating...';

  @override
  String commonFailedGenerateDraft(String error) {
    return 'Failed to generate draft: $error';
  }

  @override
  String get commonNoPanels => 'No comic panels yet. Please create a new story.';

  @override
  String commonFailedLoadPanels(String error) {
    return 'Failed to load panels: $error';
  }

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonBackToEditDraft => 'Back to Edit Draft';

  @override
  String get commonDialog => 'Dialog';

  @override
  String get commonNarration => 'Narration';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonTokenInsufficient => 'Insufficient tokens, please Top Up.';

  @override
  String get commonVideoQueued => 'Video queued.';

  @override
  String get commonVideoPreparing => 'Preparing video...';

  @override
  String get commonCreatingVideo => 'Creating video...';

  @override
  String get commonVideoFailed => 'Failed to create video.';

  @override
  String get commonWatch => 'Watch ';

  @override
  String get commonRead => 'Read ';

  @override
  String get commonProfileInfoUpdated => 'Your profile information has been updated.';

  @override
  String get commonProfileInfo => 'Profile Information';

  @override
  String get commonResetCodeSent => 'Reset code has been sent to your email';

  @override
  String get commonSendResetCode => 'Send Reset Code';

  @override
  String get commonVerificationCodeSent => 'Verification code has been sent to your email';

  @override
  String get commonRegistrationSuccess => 'Registration successful';

  @override
  String commonRegistrationFailed(String error) {
    return 'Registration failed: $error';
  }

  @override
  String get commonRegistrationSuccessLoginPending => 'Registration successful, please login.';

  @override
  String get commonPermissionDenied => 'Permission Denied';

  @override
  String get commonMicrophonePermission => 'Please allow microphone access manually in settings';

  @override
  String get commonSettings => 'Settings';

  @override
  String commonDraftStatusLoading(String error) {
    return 'Failed to load comic status: $error';
  }

  @override
  String get commonTheme => 'Theme';

  @override
  String get commonSortBy => 'Sort By';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonDownloading => 'Downloading...';

  @override
  String get commonDownloadComplete => 'Download successful';

  @override
  String commonDownloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get commonPaymentTokenFailed => 'Failed to process Token payment.';

  @override
  String get commonExportComic => 'Export Comic';

  @override
  String get commonSelectFormat => 'Select Format';

  @override
  String get commonPublish => 'Publish';

  @override
  String get commonDeleteDraft => 'Delete Draft?';

  @override
  String get commonDeleteDraftContent => 'Deleted drafts cannot be recovered. Continue?';

  @override
  String get commonBackgroundSaved => 'Background saved successfully';

  @override
  String commonBackgroundSaveFailed(String error) {
    return 'Failed to save background: $error';
  }

  @override
  String get commonSaveBackground => 'Save Background';

  @override
  String get commonSelectBackgrounds => 'Select Backgrounds';

  @override
  String get commonEditDialog => 'Edit Dialog';

  @override
  String get commonTypeDialogHere => 'Type or tell the dialog here';

  @override
  String get commonApplyChanges => 'Apply';

  @override
  String get commonMusic => 'Music';

  @override
  String get commonCharacterSaved => 'Character saved successfully';

  @override
  String commonCharacterSaveFailed(String error) {
    return 'Failed to save character: $error';
  }

  @override
  String get commonCharacter => 'Character';

  @override
  String get commonStoryIdeaMinLength => 'Story idea must be at least 10 characters';

  @override
  String commonComicGenerateFailed(String error) {
    return 'Failed to create comic: $error';
  }

  @override
  String get commonComicNotFound => 'Comic not found';

  @override
  String get commonShareComic => 'Share comic';

  @override
  String get commonNoComics => 'No comics yet';

  @override
  String get commonFailedLoadComics => 'Failed to load comics';

  @override
  String get commonNetwork => 'Network';

  @override
  String get commonNoFollowers => 'No followers yet';

  @override
  String get commonNotFollowing => 'Not following anyone yet';

  @override
  String get commonStopFollowing => 'Stop Following';

  @override
  String commonStopFollowingConfirm(String name) {
    return 'Stop following this user?';
  }

  @override
  String get commonFollowMe => 'Follow Me';

  @override
  String commonFailedLoadData(String error) {
    return 'Failed to load data: $error';
  }

  @override
  String get commonPerformance => 'Performance';

  @override
  String get commonOneYear => '1 Year';

  @override
  String get commonOneMonth => '1 Month';

  @override
  String get commonOneWeek => '1 Week';

  @override
  String get commonWithdrawal => 'Withdrawal';

  @override
  String get commonTransferBank => 'Transfer Bank';

  @override
  String get commonEWallet => 'E-Wallet';

  @override
  String get commonWithdrawalToken => 'Token Withdrawal';

  @override
  String get commonConfirmWithdrawal => 'Confirm Withdrawal';

  @override
  String get commonWithdrawalSuccess => 'Success!';

  @override
  String commonWithdrawalFailed(String error) {
    return 'Failed to withdraw: $error';
  }

  @override
  String get commonTopUpToken => 'Top Up Token';

  @override
  String get commonSelectPackage => 'Select Subscription Package:';

  @override
  String get commonSynopsis => 'Synopsis';

  @override
  String get commonComments => 'Comments';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonSavingPreferences => 'Saving preferences...';

  @override
  String get commonOrderSent => 'Order successfully sent!';

  @override
  String commonOrderFailed(String error) {
    return 'Failed to send order: $error';
  }

  @override
  String get commonRequestOrder => 'Request Order';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonTopUp => 'Top Up';

  @override
  String get commonDataNotFound => 'Data not found';

  @override
  String get commonNoTransactionHistory => 'No transaction history yet';

  @override
  String get commonVideoNotAvailable => 'Video not available for this comic';

  @override
  String get commonStoragePermissionNeeded => 'Storage permission is required to save.';

  @override
  String get commonVideoGenerationStarted => 'Video generation started!';

  @override
  String commonFailedStartVideoGeneration(String error) {
    return 'Failed to start video generation: $error';
  }

  @override
  String get commonNoPanelsToDownload => 'No images to download.';

  @override
  String commonSystemError(String error) {
    return 'System error occurred: $error';
  }

  @override
  String get commonComicPublished => 'Comic published';

  @override
  String get commonComicSetPrivate => 'Comic set to private';

  @override
  String commonChangeStatusFailed(String error) {
    return 'Failed to change status: $error';
  }

  @override
  String get commonImageNotGenerated => 'Image not generated yet';

  @override
  String commonLoadComicStatusFailed(String error) {
    return 'Failed to load comic status: $error';
  }

  @override
  String get commonReportContent => 'Report Content';

  @override
  String get commonReportContentConfirm =>
      'Does this content contain violence, sexual elements, or hate speech?';

  @override
  String get commonCancelReport => 'Cancel';

  @override
  String get commonReport => 'Report';

  @override
  String get commonReportReceived =>
      'Report received. We will review this content within 24 hours.';

  @override
  String get commonLinkCopied => 'Comic link copied successfully';

  @override
  String commonFailedOpenApp(String error) {
    return 'Failed to open app: $error';
  }

  @override
  String get commonYourNetwork => 'Your Network';

  @override
  String get commonDeleteDraftPanel => 'Deleted draft cannot be recovered. Continue?';

  @override
  String get commonFailedProcessPayment => 'Failed to process payment Token.';

  @override
  String commonFailedDeleteDraft(String error) {
    return 'Failed to delete draft: $error';
  }

  @override
  String get commonMustLoginFirst => 'You must login first';

  @override
  String get signupWelcomeTitle => 'Join MamaStoria! 🎨';

  @override
  String get signupWelcomeSubtitle => 'Create an account and start making your own comic stories';

  @override
  String get signupBenefitUnlimitedComic => 'Create unlimited comics';

  @override
  String get signupBenefitCommunity => 'Join the creator community';

  @override
  String get signupBenefitFreeToken => 'Get free tokens to get started';

  @override
  String commonRegistrationSuccessOtpFailed(String error) {
    return 'Registration successful, but failed to send OTP: $error';
  }

  @override
  String commonRegistrationFailedWithMessage(String error) {
    return 'Registration failed: $error';
  }

  @override
  String get formFullNameRequired => 'Full name is required';

  @override
  String get formFullNameMinLength => 'Name must be at least 3 characters';

  @override
  String get formFullNameMaxLength => 'Name must not exceed 50 characters';

  @override
  String get formFullNameInvalid => 'Name can only contain letters and spaces';

  @override
  String get formEmailRequired => 'Email is required';

  @override
  String get formEmailInvalid => 'Invalid email format';

  @override
  String get formEmailMaxLength => 'Email must not exceed 100 characters';

  @override
  String get formPasswordRequired => 'Password is required';

  @override
  String get formPasswordMinLength => 'Password must be at least 8 characters';

  @override
  String get formPasswordMaxLength => 'Password must not exceed 50 characters';

  @override
  String get formPasswordRequiresLetter => 'Password must contain at least 1 letter';

  @override
  String get formPasswordRequiresNumber => 'Password must contain at least 1 number';

  @override
  String get formPasswordConfirmationRequired => 'Password confirmation is required';

  @override
  String get formPasswordConfirmationMinLength =>
      'Password confirmation must be at least 8 characters';

  @override
  String get formPasswordConfirmationMaxLength =>
      'Password confirmation must not exceed 50 characters';

  @override
  String get formPhoneNumberRequired => 'Phone number is required';

  @override
  String get formPhoneNumberMinLength => 'Phone number must be at least 10 digits';

  @override
  String get formPhoneNumberMaxLength => 'Phone number must not exceed 15 digits';

  @override
  String get formPhoneNumberInvalid => 'Invalid phone number format. Use format 08xxx or 628xxx';

  @override
  String get formReferralCodeMinLength => 'Referral code must be at least 4 characters';

  @override
  String get formReferralCodeMaxLength => 'Referral code must not exceed 20 characters';

  @override
  String get formReferralCodeInvalid => 'Referral code can only contain letters and numbers';

  @override
  String get hintEmailExample => 'Example: name@email.com';

  @override
  String get hintPhoneExample => 'Example: 08123456789 or 628123456789';

  @override
  String get errorTipTitle => 'Tips:';

  @override
  String get errorLoginInvalidTitle => 'Phone number or password incorrect.';

  @override
  String get errorLoginTip1 => 'Make sure phone number starts with 08 or 628';

  @override
  String get errorLoginTip2 => 'Check your password again';

  @override
  String get errorLoginTip3 => 'Use \"Forgot Password?\" if you forgot';

  @override
  String get errorNetworkTitle => 'Connection Problem.';

  @override
  String get errorNetworkTip1 => 'Check your internet connection';

  @override
  String get errorNetworkTip2 => 'Try again in a few moments';

  @override
  String get errorServerMessage =>
      'Server is having issues.\n\nPlease wait a moment and try again.';

  @override
  String get errorConnectionTimeout =>
      'Connection timeout.\n\nServer took too long to respond.\nPlease try again.';

  @override
  String errorLoginGeneric(String error) {
    return 'Login failed.\n\nAn unexpected error occurred.\nPlease try again or contact support if the problem persists.\n\nDetail: $error';
  }

  @override
  String get errorCannotConnectServer =>
      'Cannot connect to server.\n\nPlease:\n• Check your internet connection\n• Make sure you are connected to WiFi or mobile data\n• Try again in a few moments';

  @override
  String get hintStoryIdea =>
      'Example: A mother and her child discover a little secret in the kitchen every night...';

  @override
  String get hintStoryIdeaTip => '💡 No need to be long, AI will expand it';

  @override
  String get commonSelectStyle => 'Select Comic Style';

  @override
  String get commonSelectGenre => 'Story Nuance';

  @override
  String get commonCreateComicNow => 'Create Comic Now';

  @override
  String get commonTitle => 'Title';

  @override
  String get hintComicTitle => 'Example: Adventure in the magic forest';

  @override
  String get hintComicDescription => 'Short story for your comic';

  @override
  String get generateComicAppBarTitle => 'Tell Your Story to the World';

  @override
  String get sectionDraftProcessing => 'Draft Processing';

  @override
  String get sectionImageProcessing => 'Image Processing';

  @override
  String get sectionVideoProcessing => 'Video Processing';

  @override
  String get sectionPublishedComics => 'Published Comics';

  @override
  String get sectionPrivateComics => 'Private Comics';

  @override
  String get buttonNewComic => 'New Comic';

  @override
  String get buttonNewComicDesc => 'Turn your idea into a picture story now!';

  @override
  String get dialogDeleteDraftTitle => 'Delete Draft?';

  @override
  String get dialogDeleteDraftContent => 'Deleted drafts cannot be recovered. Continue?';

  @override
  String get onboardingEarnTitle => '💰 Earn Unlimited Rewards!';

  @override
  String get onboardingEarnSubtitle => 'Get extra income easily';

  @override
  String get onboardingInviteFriends => '🤝 Invite Friends to Register & Top Up';

  @override
  String get onboardingInviteCommission => '10 Token Commission';

  @override
  String get onboardingReadDownloadPrint => '⭐ Read, Download, Print';

  @override
  String get onboardingReadCommission => '0.25 Token Commission per Read';

  @override
  String get onboardingTrendingContent => '🚀 Content Trends';

  @override
  String get onboardingTrendingBonus => '5–50 Token Bonus';

  @override
  String get onboardingDailyMissions => '🎯 Creator Daily Missions';

  @override
  String get onboardingMissionBonus => '1–5 Token Bonus per Mission';

  @override
  String get onboardingFastWithdrawal => '🏦 Fast Withdrawal';

  @override
  String get onboardingMinWithdrawal => 'Minimum 100 Tokens';

  @override
  String get onboardingTokenPackagesTitle => '🎯 Available Token Packages';

  @override
  String get onboardingTokenPackagesSubtitle => 'Choose a token package to start creating';

  @override
  String get onboardingPackageBeginner => 'Suitable for beginners';

  @override
  String get onboardingPackageBestSeller => 'Best seller';

  @override
  String get onboardingPackageSave => 'Save a lot';

  @override
  String get onboardingPackageProfessional => 'Professional';

  @override
  String get onboardingStartNow => 'Start Now';

  @override
  String get onboardingTokenInfo => 'Tokens can be purchased via Top Up menu after registration';

  @override
  String get onboardingPopular => 'POPULAR';

  @override
  String get onboardingTokenUsageTitle => '📊 Token Usage Terms';

  @override
  String get onboardingTokenUsageSubtitle => 'Token cost for each activity';

  @override
  String get onboardingCreateComic => 'Create Comic';

  @override
  String get onboardingReadWatch => 'Read/Watch Comic';

  @override
  String get onboardingCreateVideo => 'Create Video';

  @override
  String get onboardingDownloadPdf => 'Download PDF';

  @override
  String get onboardingDownloadMp4 => 'Download MP4';

  @override
  String get onboardingPrintHd => 'Print HD';

  @override
  String get onboardingRemoveWatermark => 'Sponsor Logo';

  @override
  String get onboardingPrintSouvenir => 'Print Souvenir';

  @override
  String get onboardingAutoDeduct => 'Tokens are automatically deducted when using features.';

  @override
  String get commonError => 'Error: ';

  @override
  String get tourCreateComicTitle => 'Create Comic';

  @override
  String get tourCreateComicDesc =>
      'Be a story creator! Click here to start creating your own comic with the help of advanced and easy-to-use AI.';

  @override
  String get tourTopUpTitle => 'Top Up';

  @override
  String get tourTopUpDesc =>
      'Get MamaStoria Coins to access premium features, create unlimited comics, and support your favorite creators.';

  @override
  String get tourNotificationTitle => 'Notifications';

  @override
  String get tourNotificationDesc =>
      'Get the latest updates about your comics, comments, and other important information so you don\'t miss anything.';

  @override
  String get tourProfileTitle => 'Profile';

  @override
  String get tourProfileDesc =>
      'Manage your account, view transaction history, and check your comic collection here.';

  @override
  String get tourReadyToCreateTitle => 'Ready to Create?';

  @override
  String get tourReadyToCreateDesc =>
      'You have completed the tour. Now is the time to pour your imagination into amazing comic works!';

  @override
  String get searchPlaceholderCreator => 'Search your favorite creator';

  @override
  String get buttonSearch => 'Search';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterTheme => 'Theme';

  @override
  String get filterSortBy => 'Sort By';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterApply => 'Apply';

  @override
  String get walletCurrentBalance => 'Current Token Balance';

  @override
  String get topUpSelectPackage => 'Select a token package to purchase.';

  @override
  String get topUpBestSeller => 'BEST SELLER';

  @override
  String get topUpBuyNow => 'Buy Now';

  @override
  String get topUpSelectPackageBtn => 'Select Package';

  @override
  String get paymentSuccessTitle => 'Payment Successful!';

  @override
  String paymentSuccessMessage(Object amount) {
    return 'Yay! You just added $amount tokens to your account.';
  }

  @override
  String get paymentTotalBalanceNow => 'Total Balance Now';

  @override
  String get paymentStartCreating => 'Start Creating';

  @override
  String paymentFailed(Object error) {
    return 'Withdrawal failed: $error';
  }

  @override
  String get paymentConfirmWithdrawal => 'Confirm Withdrawal';

  @override
  String get comicRead => 'Read';

  @override
  String get comicWatch => 'Watch';

  @override
  String get comicCreateVideo => 'Create Video';

  @override
  String get comicPreparingVideo => 'Preparing Video...';

  @override
  String get comicVideoQueued => 'Video queued.';

  @override
  String get comicVideoFailed => 'Failed to create video.';

  @override
  String get comicService => 'Service';

  @override
  String get comicYourComic => 'Your Comic';

  @override
  String get comicLinkCopied => 'Comic link copied successfully';

  @override
  String get comicReportContent => 'Report Content';

  @override
  String get comicReportBody =>
      'Are you sure you want to report this comic? Our team will review it.';

  @override
  String get comicReportSuccess => 'Report submitted successfully. Thank you!';

  @override
  String get comicSimilar => 'Similar Comics';

  @override
  String comicShareText(Object title, Object url) {
    return 'Read comic $title on Mama Storia! $url\n\nDownload now!';
  }

  @override
  String get commissionTitle => 'Commission';

  @override
  String get commissionAvailable => 'Available Commission (Tokens)';

  @override
  String get commissionFormula => 'Commission = 0.25 × service rate';

  @override
  String get commissionWithdraw => 'Withdraw';

  @override
  String get commissionHistory => 'Commission History';

  @override
  String get commissionEmpty => 'No commission data yet';

  @override
  String get commissionTotalLabel => 'Total';

  @override
  String get commissionDateLabel => 'Date';

  @override
  String get commissionTokenLabel => 'token';

  @override
  String get commissionLoadError => 'Failed to load commission data';

  @override
  String get commissionErrorSubtitle => 'An error occurred while fetching data. Please try again.';

  @override
  String commissionFromReadingTitle(Object title) {
    return 'Commission from comic reading: $title';
  }

  @override
  String commissionComicReadDetail(Object title, Object token) {
    return 'Your comic: $title was read/watched. Yay you got $token tokens';
  }

  @override
  String commissionGeneralReadDetail(Object token) {
    return 'Someone watched/read your comic, you got $token token commission';
  }

  @override
  String get withdrawTitle => 'Withdraw Tokens';

  @override
  String get withdrawForm => 'Withdrawal Form';

  @override
  String get withdrawFormSubtitle => 'Ensure data is entered correctly';

  @override
  String get withdrawAmount => 'Amount of Tokens to Withdraw';

  @override
  String withdrawAmountHint(Object min, Object rupiah) {
    return 'Minimum $min tokens (≈ $rupiah)';
  }

  @override
  String get withdrawMethod => 'Withdrawal Method';

  @override
  String get withdrawBank => 'Bank Transfer';

  @override
  String get withdrawEWallet => 'E-Wallet';

  @override
  String get withdrawBankName => 'Bank Name';

  @override
  String get withdrawAccountName => 'Account Holder Name';

  @override
  String get withdrawAccountNumber => 'Account Number';

  @override
  String get withdrawEWalletProvider => 'E-Wallet Provider';

  @override
  String get withdrawEWalletAccountName => 'E-Wallet Account Name';

  @override
  String get withdrawEWalletNumber => 'E-Wallet Number';

  @override
  String get withdrawEmail => 'Active Email';

  @override
  String get withdrawWhatsApp => 'WhatsApp Number';

  @override
  String get withdrawNote => 'Additional Notes (optional)';

  @override
  String get withdrawAgreement => 'I declare that the data I entered is correct and verifiable';

  @override
  String get withdrawSendRequest => 'Send Withdrawal Request';

  @override
  String get withdrawSuccessTitle => 'Success!';

  @override
  String get withdrawSuccessMessage =>
      'Your withdrawal request has been sent.\nPlease wait for confirmation from the admin team.';

  @override
  String get withdrawSelectBank => 'Select Bank';

  @override
  String get withdrawSelectEWallet => 'Select E-Wallet';

  @override
  String get withdrawHintName => 'Name as in account';

  @override
  String get withdrawHintNumber => 'Example: 0123456789';

  @override
  String get withdrawHintPhone => 'Example: 08xxxxxxxxxx';

  @override
  String get withdrawHintEmail => 'email@example.com';

  @override
  String get withdrawDataUsageWarning =>
      'This data is used for verification & withdrawal confirmation.';

  @override
  String get referralCodeTitle => 'Your Referral Code';

  @override
  String get referralCodeCopied => 'Code copied successfully';

  @override
  String get referralInvite =>
      'Invite friends and have them enter your referral code when they register. Get 10 Tokens';

  @override
  String get referralEarningTitle => '💰 Earn Unlimited Rewards';

  @override
  String get referralFriendsList => 'Friends List';

  @override
  String get referralNoFriends => 'No friends have joined yet';

  @override
  String get transactionTitle => 'Transaction History';

  @override
  String get transactionTotalHistory => 'Total History';

  @override
  String get transactionTokenIn => 'Tokens In';

  @override
  String get transactionTokenOut => 'Tokens Out';

  @override
  String get transactionEmpty => 'No transaction history';

  @override
  String get transactionDate => 'Date';

  @override
  String get transactionType => 'Type';

  @override
  String get commonOkReady => 'Ok, ready';

  @override
  String get commonDone => 'Done';

  @override
  String get dateFilterLabel => 'Filter Date';

  @override
  String get withdrawNoteHint => 'Write additional notes if any...';

  @override
  String get referralInviteFriendsAction => 'Invite friends register & Top Up';

  @override
  String get referralCommissionReward => 'Commission 10 token';

  @override
  String get referralLoadError => 'Failed to load referral list';

  @override
  String get genreFamilyFiction => 'Family Fiction';

  @override
  String get genreSliceOfLife => 'Slice of Life';

  @override
  String get genreComedy => 'Comedy';

  @override
  String get genreAdventure => 'Adventure';

  @override
  String get genreFable => 'Fable';

  @override
  String get genreFantasy => 'Fantasy';

  @override
  String get genreMystery => 'Mystery';

  @override
  String get genreDrama => 'Drama & Inspiration';

  @override
  String get genreEducation => 'Education';

  @override
  String get genreHistory => 'History & Legend';

  @override
  String get genreCulinary => 'Culinary';

  @override
  String get genreSuperhero => 'Superhero';

  @override
  String get draftLoadError => 'Failed to load drafts';

  @override
  String get videoLoadError => 'Failed to load videos';

  @override
  String get publishedLoadError => 'Failed to load published comics';

  @override
  String get draftEmpty => 'No drafts without images at the moment';

  @override
  String get imageEmpty => 'No images in process at the moment';

  @override
  String get videoEmpty => 'No videos in process at the moment';

  @override
  String get publishedEmpty => 'No published comics at the moment';

  @override
  String get privateComicsEmpty => 'No private comics yet';

  @override
  String insufficientCoinMessage(Object cost) {
    return 'Sorry, your coins are insufficient. You need at least $cost Coins to create a comic. Please top up first.';
  }

  @override
  String get draftDeleteSuccess => 'Comic successfully deleted';

  @override
  String draftDeleteError(Object error) {
    return 'Failed to delete draft: $error';
  }

  @override
  String comicStatusLoadError(Object error) {
    return 'Failed to load comic status: $error';
  }

  @override
  String get statusPreparingScriptLabel => 'Preparing Script';

  @override
  String get statusPreparingScriptSubtitle => 'AI is writing story';

  @override
  String get statusWaitingQueueLabel => 'Waiting in Queue';

  @override
  String get statusWaitingQueueSubtitle => 'Processing soon';

  @override
  String get statusScriptReadyLabel => 'Script Ready';

  @override
  String get statusScriptReadySubtitle => 'Review script';

  @override
  String get statusComposingPanelLabel => 'Composing Panels';

  @override
  String get statusComposingPanelSubtitle => 'Draft prepared';

  @override
  String get statusProcessFailedLabel => 'Process Failed';

  @override
  String get statusProcessFailedSubtitle => 'Please try again';

  @override
  String get statusDraftProcessingLabel => 'Processing Draft';

  @override
  String get statusDraftProcessingSubtitle => 'Processing';

  @override
  String get statusIllustrationLabel => 'Illustration';

  @override
  String get statusIllustrationSubtitle => 'AI drawing panels';

  @override
  String get statusRenderingLabel => 'Rendering';

  @override
  String get statusRenderingSubtitle => 'Creating illustration';

  @override
  String get statusWaitingVideoLabel => 'Waiting Turn';

  @override
  String get statusWaitingVideoSubtitle => 'Video soon rendered';

  @override
  String get statusVideoEditingLabel => 'Video Editing';

  @override
  String get statusVideoEditingSubtitle => 'Rendering in progress';

  @override
  String statusPagesCount(Object count) {
    return '$count pages';
  }

  @override
  String statusPagesCountCheck(Object count) {
    return '$count pages ✓';
  }

  @override
  String get statusComicReleased => 'Published';

  @override
  String get statusReadyToRead => 'Ready to read';

  @override
  String get categoryEmptyTitle => 'No comics yet';

  @override
  String categoryEmptySubtitle(Object category) {
    return 'Comics of $category type will be available soon';
  }

  @override
  String categoryCount(Object count) {
    return '$count Comics';
  }

  @override
  String get categorySortByPopularity => 'Sorted by popularity';

  @override
  String get categoryLoadError => 'Failed to load comics';

  @override
  String get commonTryAgain => 'Try Again';

  @override
  String get commonUntitled => 'Untitled';

  @override
  String get transactionLoadError => 'Failed to load transaction history';

  @override
  String get transactionErrorSubtitle => 'An error occurred while fetching data. Please try again.';

  @override
  String get transactionStatusSuccess => 'Success';

  @override
  String get getPremiumTitle => 'Get MamaStoria Premium Access';

  @override
  String get getPremiumSubtitle =>
      'Create more freely, publish comics, and get greater income opportunities.';

  @override
  String get topUpSelectPackageTitle => 'Select Subscription Package :';

  @override
  String get subscriptionBenefitFullAccess => 'Full access to all features';

  @override
  String get subscriptionBenefitPriorityRender => 'Priority rendering for your comics';

  @override
  String get subscriptionBenefitNoWatermark => 'Remove watermarks from your downloads';

  @override
  String get subscriptionBenefitSupportAuthor => 'Directly support your favorite authors';

  @override
  String get subscriptionBenefitIncomeOpportunity => 'Open greater income opportunities';

  @override
  String get subscriptionBenefitHighQuality => 'High quality PDF and Video downloads';

  @override
  String get transactionStatusPending => 'Pending';

  @override
  String get transactionStatusFailed => 'Failed';

  @override
  String get transactionStatusExpired => 'Expired';

  @override
  String get statusLabelPending => 'PENDING';

  @override
  String get statusLabelProcessing => 'PROCESSING';

  @override
  String get statusLabelGeneratingScript => 'GENERATING SCRIPT';

  @override
  String get statusLabelProcessingIdea => 'PROCESSING IDEA';

  @override
  String get statusLabelScriptReady => 'SCRIPT READY';

  @override
  String get statusLabelRendering => 'RENDERING';

  @override
  String get statusLabelCompleted => 'COMPLETED';

  @override
  String get statusLabelFailed => 'FAILED';

  @override
  String get statusLabelScriptFailed => 'SCRIPT FAILED';

  @override
  String get statusLabelRenderFailed => 'RENDER FAILED';

  @override
  String get statusLabelQueued => 'QUEUED';

  @override
  String get statusLabelIdle => 'IDLE';

  @override
  String get statusLabelPublished => 'PUBLISHED';

  @override
  String get statusLabelPartiallyFailed => 'PARTIALLY FAILED';

  @override
  String get statusLabelStoryGenerated => 'STORY GENERATED';

  @override
  String get statusLabelCancelled => 'CANCELLED';

  @override
  String get statusLabelUnknown => 'UNKNOWN';

  @override
  String get msgAiGeneratingStory => '🤖 AI is creating the story...';

  @override
  String get msgAiGeneratingComic => '🤖 AI is creating the comic (images)...';

  @override
  String get msgDontCloseApp => 'Do not close the app, process running in background';

  @override
  String get commonStorySummary => 'Story Summary';

  @override
  String get commonEditStorySummaryDesc =>
      'Edit the story summary below. The summary will be used as the comic synopsis.';

  @override
  String get commonStorySummaryHint => 'Story summary...';

  @override
  String get statusProcess => 'Process Status';

  @override
  String get msgStoryGeneratedSuccess => 'Story successfully created!';

  @override
  String get msgScriptGenerationFailed =>
      'Failed to create script: Your story topic contains sensitive content or violates policy.';

  @override
  String get msgNoPanelsYet => 'No panels yet';

  @override
  String get msgPanelsWillAppear => 'Panels will appear after AI finishes creating the script';

  @override
  String get msgAiGeneratingStoryWait =>
      'AI is creating your story idea, please wait it takes 1-2 minutes';

  @override
  String get msgComicGeneratingWait =>
      '⏳ Comic is being created... AI is creating comic (images). Please wait...';

  @override
  String msgFailedToSave(String error) {
    return 'Failed to save changes: $error';
  }

  @override
  String get videoGenerationStart => 'Starting video generation...';

  @override
  String get statusTextPending => '⏳ Waiting...';

  @override
  String get statusTextProcessing => '⚙️ Processing...';

  @override
  String get statusTextGeneratingScript => '✍️ Creating script...';

  @override
  String get statusTextScriptReady => '✅ Script ready';

  @override
  String get statusTextRendering => '🎨 Rendering...';

  @override
  String get statusTextDraft => '📝 Draft';

  @override
  String get tooltipSelectDraft => 'Select Outstanding Draft';

  @override
  String commonComicNumber(int number) {
    return 'Comic #$number';
  }

  @override
  String get videoGenerationSuccess => 'Video generation started! You will be notified when ready.';

  @override
  String videoGenerationFailed(Object error) {
    return 'Failed to start video generation: $error';
  }

  @override
  String get panelEmpty => 'No comic panels yet.';

  @override
  String panelLoadError(Object error) {
    return 'Failed to load panels: $error';
  }

  @override
  String get commonInsufficientToken => 'Insufficient tokens, please Top Up.';

  @override
  String commonProcessFailed(Object error) {
    return 'Failed to process: $error';
  }

  @override
  String get comicPublished => 'Comic published';

  @override
  String get comicPrivated => 'Comic set to private';

  @override
  String statusChangeFailed(Object error) {
    return 'Failed to change status: $error';
  }

  @override
  String get watchButtonLabel => 'Watch ';

  @override
  String get videoProcessingMessage => 'Video is processing... You can watch it once finished.';

  @override
  String get imageNotGenerated => 'Image not generated';

  @override
  String get backToEditDraft => 'Back to Edit Draft';

  @override
  String get actionPublish => 'Publish';

  @override
  String commonPanelNumber(int number) {
    return 'Panel $number';
  }

  @override
  String commonPageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get commonDialogLabel => 'Dialog';

  @override
  String get commonCharacterLabel => 'Character';

  @override
  String get sortPageCount => 'Page Count';

  @override
  String get sortPopularity => 'Popularity';

  @override
  String get sortReviews => 'Reviews';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get imagePickerError =>
      'Sorry, an error occurred while picking the image. Please try again.';

  @override
  String get profilePhotoUpdated => 'Profile photo updated successfully!';

  @override
  String get imageUploadError =>
      'Failed to upload image. Please check your internet connection and try again.';

  @override
  String get profileInfoUpdated => 'Profile information updated successfully.';

  @override
  String get profileInfoTitle => 'Profile Information';

  @override
  String get commonFullName => 'Full Name';

  @override
  String get commonEnterFullName => 'Enter Full Name';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonEnterEmail => 'Enter Email';

  @override
  String get commonPhoneNumber => 'Phone Number';

  @override
  String get publicComicShareTitle => 'Share comic';

  @override
  String publicComicShareText(Object title, Object url) {
    return 'Read comic $title on Mama Storia! $url\n\nDownload now!';
  }

  @override
  String get publicComicLinkCopied => 'Comic link copied successfully';

  @override
  String publicComicOpenAppError(Object error) {
    return 'Failed to open app: $error';
  }

  @override
  String get publicComicCommentsTitle => 'Comments';

  @override
  String get publicComicLoginPrompt => 'Login to view and add comments';

  @override
  String get publicComicLogin => 'Login';

  @override
  String get publicComicSimilarTitle => 'Similar Comics';

  @override
  String get publicComicDownloadApp => 'Download App';

  @override
  String get publicComicOpenApp => 'Open App';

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
  String get shareOthers => 'Others';

  @override
  String get comicCancel => 'Cancel';

  @override
  String get notificationTitle => 'Notifications';

  @override
  String get notificationMarkAllRead => 'Mark All as Read';

  @override
  String get notificationEmpty => 'No Notifications Yet';

  @override
  String get notificationEmptySubtitle =>
      'There\'s no recent activity yet. Start interacting by creating comics or reading other creators\' works!';

  @override
  String editDraftTitle(Object id) {
    return 'Edit Draft #$id';
  }

  @override
  String get editDraftRefresh => 'Refresh';

  @override
  String get editDraftSummary => 'Summary';

  @override
  String get editDraftPanels => 'Panels';

  @override
  String editDraftStatusLabel(Object status) {
    return 'Process status: $status';
  }

  @override
  String get editDraftAiCreating => '🤖 AI is creating the story...';

  @override
  String get editDraftAiGenerating => '🤖 AI is creating the comic (images)...';

  @override
  String get editDraftDontClose => 'Don\'t close the app, process is running in background';

  @override
  String get editDraftSummaryTitle => 'Story Summary';

  @override
  String get editDraftSummarySubtitle =>
      'Edit the story summary below. The summary will be used as the comic synopsis.';

  @override
  String get editDraftSummaryHint => 'Story summary...';

  @override
  String get editDraftNoPanels => 'No panels yet';

  @override
  String get editDraftPanelsWillAppear =>
      'Panels will appear after AI finishes creating the script';

  @override
  String get editDraftGenerating => 'Generating...';

  @override
  String get editDraftGenerateComic => 'Generate Comic';

  @override
  String get editDraftSelectOutstanding => 'Select Outstanding Draft';

  @override
  String editDraftComicNumber(Object id) {
    return 'Comic #$id';
  }

  @override
  String get editDraftLoadingMessage =>
      'AI is creating your story idea, please wait a moment, it takes 1-2 minutes';

  @override
  String get editDraftScriptFailed =>
      'Failed to create script: Your story topic contains sensitive content or violates policy.';

  @override
  String get editDraftStoryCreated => 'Story created successfully!';

  @override
  String get editDraftComicCreating =>
      '⏳ Comic is being created... AI is creating the comic (images). Please wait...';

  @override
  String editDraftSaveFailed(Object error) {
    return 'Failed to save changes: $error';
  }

  @override
  String editDraftPanelLoadFailed(Object error) {
    return 'Failed to load panels: $error';
  }

  @override
  String get editDraftTryAgain => 'Try Again';

  @override
  String get comicDetailTitle => 'Title';

  @override
  String get comicDetailSynopsis => 'Synopsis';

  @override
  String get comicDetailGenre => 'Genre';

  @override
  String get comicDetailRelease => 'Release';

  @override
  String get comicDetailCreator => 'Creator';

  @override
  String get comicDetailSeeMore => 'See more';

  @override
  String get comicDetailSeeLess => 'See less';

  @override
  String get comicDetailAddComment => 'Add Comment...';

  @override
  String get comicDetailNoComments => 'No comments yet for this comic';

  @override
  String get creditUsageTitle => 'Token Usage';

  @override
  String get creditUsageSubtitle =>
      'Here is a list of Token usage for reference and feature selection that you can choose:';

  @override
  String get creditCurrentBalance => 'Current Credit';

  @override
  String get creditTopUp => 'Top Up';

  @override
  String get creditReadWatch => 'Read/Watch comic';

  @override
  String get creditDownloadPdf => 'Download PDF comic';

  @override
  String get creditDownloadMp4 => 'Download MP4 comic';

  @override
  String get creditRemoveWatermark => 'Sponsor Logo (15 Token)';

  @override
  String get creditPrintHd => 'Print HD comic';

  @override
  String get creditPrintSouvenir => 'Print souvenir comic';

  @override
  String get creditBadgeActive => 'Active';

  @override
  String get creditInsufficientTopUp => 'Insufficient tokens, please Top Up.';

  @override
  String get creditComicNotFound => 'Comic data not found.';

  @override
  String get creditVideoNotAvailable => 'Video not available for this comic.';

  @override
  String creditStoragePermissionRequired(Object type) {
    return 'Storage permission is required to save $type.';
  }

  @override
  String get creditDownloadSuccess => 'Download successful! File saved in Download folder';

  @override
  String creditProcessingError(Object error) {
    return 'Processing failed: $error';
  }

  @override
  String get creditSessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get creditWatermarkRemoved => 'Watermark removed successfully!';

  @override
  String get creditPanelDataFailed => 'Failed to retrieve comic panel data.';

  @override
  String get creditNoImagesToDownload => 'No images to download.';

  @override
  String get creditDownloadingVideo => 'Downloading video via server...';

  @override
  String creditDownloadingProgress(Object percent) {
    return 'Downloading: $percent%';
  }

  @override
  String get creditProcessingTransaction => 'Processing transaction...';

  @override
  String get creditStartingPdfGeneration => 'Starting PDF generation...';

  @override
  String get creditProcessing => 'Processing...';

  @override
  String creditSystemError(Object error) {
    return 'System error occurred: $error';
  }

  @override
  String notifCommentTitle(String userName, String comicTitle) {
    return '$userName commented on comic $comicTitle';
  }

  @override
  String get notifLikeFirstTitle => 'First like! Someone liked your comic';

  @override
  String notifLikeFirstMessage(String comicTitle) {
    return 'Great, $comicTitle is liked by 1 person';
  }

  @override
  String notifLikeMilestoneTitle(Object comicTitle) {
    return 'Awesome, comic $comicTitle has many fans';
  }

  @override
  String notifLikeMilestoneMessage(String comicTitle, int count) {
    return 'Great, $comicTitle is liked by $count people';
  }

  @override
  String get notifShareTitle => 'Cool, someone shared your comic';

  @override
  String notifShareMessage(String userName, String comicTitle) {
    return '$userName shared comic $comicTitle';
  }

  @override
  String get notifCommissionTitle => 'Commission Received';

  @override
  String get notifCommissionDownloadMessage =>
      'Someone downloaded your comic video. Yay you got commission!';

  @override
  String get notifCommissionPrintMessage =>
      'Someone printed HD comic from your work. Congratulations!';

  @override
  String get notifCommissionReadMessage => 'Someone read/played your comic (via Service). Yay!';

  @override
  String get notifCommissionDownloadPdfMessage => 'Someone downloaded your comic PDF. Hooray!';

  @override
  String get notifTopupSuccessTitle => 'Topup Success! 🎉';

  @override
  String notifTopupSuccessMessage(String credits) {
    return 'Basic purchase of $credits credits was successful.';
  }

  @override
  String get notifComicFinishedTitle => 'Comic Finished';

  @override
  String notifComicFinishedMessage(String comicTitle) {
    return 'Comic \'$comicTitle\' is finished, let\'s see your creation!';
  }

  @override
  String notifRequestComicTitle(String comicTitle) {
    return 'Someone requested comic \'$comicTitle\'';
  }

  @override
  String notifRequestComicMessage(
    String comicTitle,
    String userName,
    String phone,
    String address,
    String note,
  ) {
    return 'Title: $comicTitle\nName: $userName\nPhone: $phone\nAddress: $address\nNote: $note';
  }

  @override
  String notifSouvenirTitle(String token) {
    return 'Yay, you got $token tokens';
  }

  @override
  String get notifSouvenirMessage => 'Someone ordered a souvenir comic from your story 🎁';

  @override
  String get notifWithdrawalTitle => 'Token Withdrawal Request';

  @override
  String notifWithdrawalMessage(String token, String rupiah) {
    return 'Your token withdrawal request of $token tokens (≈ $rupiah) is being processed.';
  }

  @override
  String get notifFriendJoinedTitle => 'Friend Joined';

  @override
  String notifFriendJoinedMessage(String userName) {
    return 'Your friend $userName successfully joined using your referral code!';
  }

  @override
  String notifReadCommissionMessage(String token, String comicTitle) {
    return 'Yay! You got $token token because your comic $comicTitle was read/watched.';
  }

  @override
  String get notifWithdrawalProcessingMessage =>
      'Token withdrawal request is in progress and will be processed in approximately 24 hours. If there are any issues, do not hesitate to contact our support team.';

  @override
  String get notifTopupSuccessAltTitle => 'Top Up successful, continue creating your best work';

  @override
  String notifTopupSuccessAltMessage(String token) {
    return 'Hooray, you successfully Topped Up $token tokens, now you can create as much as you want';
  }

  @override
  String get loadingHdMessage1 =>
      'Processing, wait 10-15 minutes to make the image result smoother...';

  @override
  String get loadingHdMessage2 =>
      'Processing, if you exit the token will still be lost and HD pdf printing will fail..';

  @override
  String get loadingHdMessage3 => 'We are improving image resolution for maximum print results...';

  @override
  String get loadingHdMessage4 => 'Please be patient, HD quality requires extra processing time...';

  @override
  String get loadingHdMessage5 =>
      'This process ensures every comic detail looks sharp when printed...';

  @override
  String get loadingHdMessage6 =>
      'Almost there! We are arranging pages and compressing documents...';

  @override
  String get loadingHdMessage7 =>
      'Thank you for waiting, compiling many high-quality images takes time...';

  @override
  String get loadingHdMessage8 =>
      'Don\'t close the app, PDF is being assembled for offline reading...';

  @override
  String get loadingHdMessage9 => 'Almost done! Preparing save dialog for you...';

  @override
  String get loadingStandardMessage1 => 'Processing, please wait 2-3 minutes...';

  @override
  String get loadingStandardMessage2 => 'Please be patient, downloading images...';

  @override
  String get loadingStandardMessage3 => 'Arranging PDF pages...';

  @override
  String get loadingStandardMessage4 => 'Thank you for waiting...';

  @override
  String get loadingStandardMessage5 => 'Almost done! Preparing document...';

  @override
  String get storyContentWarning =>
      'Ensure your story involves no Sexual content, Extreme Violence, or Hate Speech. AI will automatically reject such stories.';

  @override
  String get profilePremiumActive => 'Premium Active';

  @override
  String get profilePremiumInactive => 'Premium Inactive';

  @override
  String get profileWatermarkRemovalsLeft => 'watermark removals left';

  @override
  String get profileNoWatermarkRemovals => 'No watermark removals remaining';

  @override
  String get profileUpgradePremium => 'Upgrade to Premium';

  @override
  String get profileRenewPremium => 'Renew Premium';

  @override
  String get profileSponsorWatermark => 'Sponsor Watermark';

  @override
  String get profileRemoveSponsorWatermark => 'Remove Watermark';

  @override
  String get adminAddSponsor => 'Add Sponsor';

  @override
  String get adminManageSponsors => 'Manage Sponsors';

  @override
  String get adminSponsorName => 'Sponsor Name';

  @override
  String get adminSponsorUrl => 'Sponsor URL';

  @override
  String get adminUploadLogo => 'Upload Logo';

  @override
  String get adminSponsorActive => 'Active';

  @override
  String get adminSponsorDeactivate => 'Deactivate';

  @override
  String get profilePremiumBenefits => 'Premium Benefits';

  @override
  String get profileWatermarkRemoval10Times => 'Remove watermarks up to 10 times per month';

  @override
  String get profilePremiumNoExpiry => 'Premium subscription does not expire';

  @override
  String get profileSelectPaymentMethod => 'Select Payment Method';

  @override
  String get profileMultiplePaymentOptions => 'Multiple payment options available';

  @override
  String get profileManualTransfer => 'Manual Bank Transfer';

  @override
  String get profileContactAdmin => 'Contact admin for details';

  @override
  String get profilePremiumActivated => 'Premium Activated!';

  @override
  String get profilePremiumActivatedDesc =>
      'Your premium subscription is now active. Enjoy all premium benefits!';

  @override
  String get commonOK => 'OK';

  @override
  String notifReferralCommissionTitle(String token) {
    return 'Hooray, you got $token token commission from your referral friend';
  }

  @override
  String notifReferralCommissionMessage(String friendName, String token) {
    return 'Your friend $friendName made their first Top Up. Yay you got $token token';
  }

  @override
  String commissionReferralDescription(String token) {
    return 'You got $token token commission from your referral friend';
  }
}
