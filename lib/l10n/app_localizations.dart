import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('id')];

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCreateComic.
  ///
  /// In en, this message translates to:
  /// **'Create Comic'**
  String get navCreateComic;

  /// No description provided for @navTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get navTopUp;

  /// No description provided for @navNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get navNotification;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navReferral.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get navReferral;

  /// No description provided for @commonNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get commonNow;

  /// No description provided for @commonLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get commonLanguage;

  /// No description provided for @commonLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get commonLogout;

  /// No description provided for @commonLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout from MamaStoria?'**
  String get commonLogoutConfirmTitle;

  /// No description provided for @commonLogoutConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout from MamaStoria?'**
  String get commonLogoutConfirmContent;

  /// No description provided for @commonLogin.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get commonLogin;

  /// No description provided for @commonSignup.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get commonSignup;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get commonOr;

  /// No description provided for @commonMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get commonMonth;

  /// No description provided for @commonWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'{text} with Google'**
  String commonWithGoogle(Object text);

  /// No description provided for @commonWithApple.
  ///
  /// In en, this message translates to:
  /// **'{text} with Apple'**
  String commonWithApple(Object text);

  /// No description provided for @commonForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get commonForgotPassword;

  /// No description provided for @commonVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get commonVerify;

  /// No description provided for @commonSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get commonSending;

  /// No description provided for @commonSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} Seconds'**
  String commonSeconds(Object seconds);

  /// No description provided for @commonResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get commonResend;

  /// No description provided for @commonLater.
  ///
  /// In en, this message translates to:
  /// **'Nanti'**
  String get commonLater;

  /// No description provided for @commonSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get commonSendCode;

  /// No description provided for @commonCurrentlyPopular.
  ///
  /// In en, this message translates to:
  /// **'Currently Popular'**
  String get commonCurrentlyPopular;

  /// No description provided for @commonRecentlyRead.
  ///
  /// In en, this message translates to:
  /// **'Recently Read'**
  String get commonRecentlyRead;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get commonSeeAll;

  /// No description provided for @commonSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See More'**
  String get commonSeeMore;

  /// No description provided for @commonLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get commonLoadMore;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get commonPrivacyPolicy;

  /// No description provided for @commonDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get commonDeleteAccount;

  /// No description provided for @commonDeleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account? This action cannot be undone.'**
  String get commonDeleteAccountWarning;

  /// No description provided for @accountDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Deleted'**
  String get accountDeletedTitle;

  /// No description provided for @accountDeletedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your account has been successfully deleted. Thank you for using MamaStoria. We hope to see you again!'**
  String get accountDeletedSubtitle;

  /// No description provided for @accountDeletedBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get accountDeletedBackToLogin;

  /// No description provided for @accountDeletedRegister.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get accountDeletedRegister;

  /// No description provided for @commonUntitledComic.
  ///
  /// In en, this message translates to:
  /// **'Untitled Comic'**
  String get commonUntitledComic;

  /// No description provided for @commonReadedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, zero{No one has read this yet} one{Readed {count} time} other{Readed {count} times}}'**
  String commonReadedTimes(int count);

  /// No description provided for @commonMonthShort.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get commonMonthShort;

  /// No description provided for @commonYouGet.
  ///
  /// In en, this message translates to:
  /// **'You Get'**
  String get commonYouGet;

  /// No description provided for @commonSubscribePlan.
  ///
  /// In en, this message translates to:
  /// **'Subscribe {name}'**
  String commonSubscribePlan(String name);

  /// No description provided for @errorGeneral.
  ///
  /// In en, this message translates to:
  /// **'A problem occurred, please try again'**
  String get errorGeneral;

  /// No description provided for @errorGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneralTitle;

  /// No description provided for @errorGeneralMessage.
  ///
  /// In en, this message translates to:
  /// **'Un unexcpeted error occured.\nPlease try again'**
  String get errorGeneralMessage;

  /// No description provided for @formFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get formFullNameLabel;

  /// No description provided for @formEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get formEmailLabel;

  /// No description provided for @formReferralCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Referral Code'**
  String get formReferralCodeLabel;

  /// No description provided for @formPhoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get formPhoneNumberLabel;

  /// No description provided for @formPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get formPasswordLabel;

  /// No description provided for @formPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password (min. 8 characters)'**
  String get formPasswordHint;

  /// No description provided for @formConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get formConfirmPasswordHint;

  /// No description provided for @formInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter {value}'**
  String formInputHint(Object value);

  /// No description provided for @formConfirmPasswordErrorUnmatch.
  ///
  /// In en, this message translates to:
  /// **'Confirm password doesn’t match. Make sure both are the same.'**
  String get formConfirmPasswordErrorUnmatch;

  /// No description provided for @formTellIdeaHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us your story'**
  String get formTellIdeaHint;

  /// No description provided for @homeSearchStory.
  ///
  /// In en, this message translates to:
  /// **'Search Story'**
  String get homeSearchStory;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'What story do you want to read today?'**
  String get homeGreeting;

  /// No description provided for @homeGreetingUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreetingUser(Object name);

  /// No description provided for @homeExplorePopular.
  ///
  /// In en, this message translates to:
  /// **'Explore Popular Comics'**
  String get homeExplorePopular;

  /// No description provided for @homeExploreByGenre.
  ///
  /// In en, this message translates to:
  /// **'Explore by Genre'**
  String get homeExploreByGenre;

  /// No description provided for @homeCreatorSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your favorite creator'**
  String get homeCreatorSearchHint;

  /// No description provided for @genreFamilyKids.
  ///
  /// In en, this message translates to:
  /// **'Family &\nChildren'**
  String get genreFamilyKids;

  /// No description provided for @genreAdventureFantasy.
  ///
  /// In en, this message translates to:
  /// **'Adventure &\nFantasy'**
  String get genreAdventureFantasy;

  /// No description provided for @genreComedyLifestyle.
  ///
  /// In en, this message translates to:
  /// **'Comedy &\nLifestyle'**
  String get genreComedyLifestyle;

  /// No description provided for @genreDramaInspiration.
  ///
  /// In en, this message translates to:
  /// **'Drama &\nInspiration'**
  String get genreDramaInspiration;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @comicShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share comic'**
  String get comicShareTitle;

  /// No description provided for @comicShareOther.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get comicShareOther;

  /// No description provided for @comicCommentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments ({count})'**
  String comicCommentsTitle(Object count);

  /// No description provided for @comicLoginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Log in to see and add comments'**
  String get comicLoginPrompt;

  /// No description provided for @comicSimilarComics.
  ///
  /// In en, this message translates to:
  /// **'Similar Comics'**
  String get comicSimilarComics;

  /// No description provided for @comicOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open Application'**
  String get comicOpenApp;

  /// No description provided for @comicDownloadApp.
  ///
  /// In en, this message translates to:
  /// **'Download App'**
  String get comicDownloadApp;

  /// No description provided for @comicCopyLinkSuccess.
  ///
  /// In en, this message translates to:
  /// **'Comic link copied successfully'**
  String get comicCopyLinkSuccess;

  /// No description provided for @comicOpenAppError.
  ///
  /// In en, this message translates to:
  /// **'Failed to open app: {error}'**
  String comicOpenAppError(Object error);

  /// No description provided for @comicReadAtMamaStoria.
  ///
  /// In en, this message translates to:
  /// **'Read {title} comic at MamaStoria! {url}\n\nDownload now!'**
  String comicReadAtMamaStoria(Object title, Object url);

  /// No description provided for @onboardingPage1Title.
  ///
  /// In en, this message translates to:
  /// **'Turn Your Story into a Digital Comic'**
  String get onboardingPage1Title;

  /// No description provided for @onboardingPage1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'MamaStoria, where a mother’s love and stories inspire the world'**
  String get onboardingPage1Subtitle;

  /// No description provided for @onboardingPage2Title.
  ///
  /// In en, this message translates to:
  /// **'Creative and Profitable'**
  String get onboardingPage2Title;

  /// No description provided for @onboardingPage2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Publish your comic on MamaStoria, accompany kids in reading, and earn income.'**
  String get onboardingPage2Subtitle;

  /// No description provided for @onboardingPage3Title.
  ///
  /// In en, this message translates to:
  /// **'Invite Friends, Get Rewards!'**
  String get onboardingPage3Title;

  /// No description provided for @onboardingPage3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Share MamaStoria with your friends. For every friend who joins, you can get exciting rewards.'**
  String get onboardingPage3Subtitle;

  /// No description provided for @onboardingToLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Log in to MamaStoria'**
  String get onboardingToLoginAction;

  /// No description provided for @onboardingPostLoginCommissionTitle.
  ///
  /// In en, this message translates to:
  /// **'💰 Earn Unlimited Income!'**
  String get onboardingPostLoginCommissionTitle;

  /// No description provided for @onboardingPostLoginCommissionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get extra income in an easy way'**
  String get onboardingPostLoginCommissionSubtitle;

  /// No description provided for @onboardingPostLoginCommissionReferFriend.
  ///
  /// In en, this message translates to:
  /// **'🤝 Invite Friends to Register & Top Up'**
  String get onboardingPostLoginCommissionReferFriend;

  /// No description provided for @onboardingPostLoginCommissionReferFriendValue.
  ///
  /// In en, this message translates to:
  /// **'10 Token Commission'**
  String get onboardingPostLoginCommissionReferFriendValue;

  /// No description provided for @onboardingPostLoginCommissionReadDownload.
  ///
  /// In en, this message translates to:
  /// **'⭐ Read, Download, Print'**
  String get onboardingPostLoginCommissionReadDownload;

  /// No description provided for @onboardingPostLoginCommissionReadDownloadValue.
  ///
  /// In en, this message translates to:
  /// **'0.25 Token Commission per Read'**
  String get onboardingPostLoginCommissionReadDownloadValue;

  /// No description provided for @onboardingPostLoginCommissionTrending.
  ///
  /// In en, this message translates to:
  /// **'🚀 Content Enters Trending'**
  String get onboardingPostLoginCommissionTrending;

  /// No description provided for @onboardingPostLoginCommissionTrendingValue.
  ///
  /// In en, this message translates to:
  /// **'5–50 Token Bonus'**
  String get onboardingPostLoginCommissionTrendingValue;

  /// No description provided for @onboardingPostLoginCommissionDailyMission.
  ///
  /// In en, this message translates to:
  /// **'🎯 Creator Daily Missions'**
  String get onboardingPostLoginCommissionDailyMission;

  /// No description provided for @onboardingPostLoginCommissionDailyMissionValue.
  ///
  /// In en, this message translates to:
  /// **'1–5 Token Bonus per Mission'**
  String get onboardingPostLoginCommissionDailyMissionValue;

  /// No description provided for @onboardingPostLoginCommissionFastWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'🏦 Fast Fund Withdrawal'**
  String get onboardingPostLoginCommissionFastWithdrawal;

  /// No description provided for @onboardingPostLoginCommissionFastWithdrawalValue.
  ///
  /// In en, this message translates to:
  /// **'Minimum 100 Tokens'**
  String get onboardingPostLoginCommissionFastWithdrawalValue;

  /// No description provided for @onboardingPostLoginTokenUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'📊 Token Usage Terms'**
  String get onboardingPostLoginTokenUsageTitle;

  /// No description provided for @onboardingPostLoginTokenUsageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Token costs for each activity'**
  String get onboardingPostLoginTokenUsageSubtitle;

  /// No description provided for @onboardingPostLoginTokenUsageCreateComic.
  ///
  /// In en, this message translates to:
  /// **'Create Comic'**
  String get onboardingPostLoginTokenUsageCreateComic;

  /// No description provided for @onboardingPostLoginTokenUsageReadComic.
  ///
  /// In en, this message translates to:
  /// **'Read/Watch Comic'**
  String get onboardingPostLoginTokenUsageReadComic;

  /// No description provided for @onboardingPostLoginTokenUsageCreateVideo.
  ///
  /// In en, this message translates to:
  /// **'Create Video'**
  String get onboardingPostLoginTokenUsageCreateVideo;

  /// No description provided for @onboardingPostLoginTokenUsageDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get onboardingPostLoginTokenUsageDownloadPdf;

  /// No description provided for @onboardingPostLoginTokenUsageDownloadMp4.
  ///
  /// In en, this message translates to:
  /// **'Download MP4'**
  String get onboardingPostLoginTokenUsageDownloadMp4;

  /// No description provided for @onboardingPostLoginTokenUsagePrintHd.
  ///
  /// In en, this message translates to:
  /// **'Print HD'**
  String get onboardingPostLoginTokenUsagePrintHd;

  /// No description provided for @onboardingPostLoginTokenUsageRemoveWatermark.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Logo'**
  String get onboardingPostLoginTokenUsageRemoveWatermark;

  /// No description provided for @onboardingPostLoginTokenUsagePrintSouvenir.
  ///
  /// In en, this message translates to:
  /// **'Print Souvenir'**
  String get onboardingPostLoginTokenUsagePrintSouvenir;

  /// No description provided for @onboardingPostLoginTokenUsageFooter.
  ///
  /// In en, this message translates to:
  /// **'Tokens are automatically deducted when using features.'**
  String get onboardingPostLoginTokenUsageFooter;

  /// No description provided for @onboardingPostLoginTokenPackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'🎯 Token Packages Available'**
  String get onboardingPostLoginTokenPackagesTitle;

  /// No description provided for @onboardingPostLoginTokenPackagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a token package to start creating'**
  String get onboardingPostLoginTokenPackagesSubtitle;

  /// No description provided for @onboardingPostLoginTokenPackageBasicDesc.
  ///
  /// In en, this message translates to:
  /// **'Suitable for beginners'**
  String get onboardingPostLoginTokenPackageBasicDesc;

  /// No description provided for @onboardingPostLoginTokenPackageStandardDesc.
  ///
  /// In en, this message translates to:
  /// **'Best seller'**
  String get onboardingPostLoginTokenPackageStandardDesc;

  /// No description provided for @onboardingPostLoginTokenPackagePremiumDesc.
  ///
  /// In en, this message translates to:
  /// **'Save a lot'**
  String get onboardingPostLoginTokenPackagePremiumDesc;

  /// No description provided for @onboardingPostLoginTokenPackageBusinessDesc.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get onboardingPostLoginTokenPackageBusinessDesc;

  /// No description provided for @onboardingPostLoginTokenPackagePopular.
  ///
  /// In en, this message translates to:
  /// **'⭐ POPULAR'**
  String get onboardingPostLoginTokenPackagePopular;

  /// No description provided for @onboardingPostLoginTokenPackagesFooter.
  ///
  /// In en, this message translates to:
  /// **'Tokens can be purchased via the Top Up menu after registration'**
  String get onboardingPostLoginTokenPackagesFooter;

  /// No description provided for @onboardingPostLoginStartNow.
  ///
  /// In en, this message translates to:
  /// **'Start Now'**
  String get onboardingPostLoginStartNow;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to MamaStoria'**
  String get loginTitle;

  /// No description provided for @loginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already joined? '**
  String get loginPrompt;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up & Start Your Story on MamaStoria!'**
  String get signupTitle;

  /// No description provided for @signupPhoneNumberHelper.
  ///
  /// In en, this message translates to:
  /// **'We will send a verification code to your phone number for your account security.'**
  String get signupPhoneNumberHelper;

  /// No description provided for @signupPrompt.
  ///
  /// In en, this message translates to:
  /// **'New to Mama Story? '**
  String get signupPrompt;

  /// No description provided for @verificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code'**
  String get verificationTitle;

  /// No description provided for @verificationOtpSent.
  ///
  /// In en, this message translates to:
  /// **'We have sent an OTP code to the number'**
  String get verificationOtpSent;

  /// No description provided for @verificationEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code to continue.'**
  String get verificationEnterCode;

  /// No description provided for @verificationOtpError.
  ///
  /// In en, this message translates to:
  /// **'ups the code you entered is incorrect, please try again'**
  String get verificationOtpError;

  /// No description provided for @verificationNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Didn’t receive the code? '**
  String get verificationNotReceived;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the phone number registered with Mama Story. We\'ll send you a code to reset your password.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create new password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your new password must be different from your previous password.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordCta.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordCta;

  /// No description provided for @popupAccountNotVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Not Verified'**
  String get popupAccountNotVerifiedTitle;

  /// No description provided for @popupAccountNotVerifiedSubtext.
  ///
  /// In en, this message translates to:
  /// **'Please verify your phone number first to continue using Mama Story.'**
  String get popupAccountNotVerifiedSubtext;

  /// No description provided for @generateComicTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell Us Your Idea'**
  String get generateComicTitle;

  /// No description provided for @generateComicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write or share your story idea. Mama Storia will turn it into a fun and colorful comic.'**
  String get generateComicSubtitle;

  /// No description provided for @selectCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Character'**
  String get selectCharacterTitle;

  /// No description provided for @selectCharacterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who is the main character in your story? Choose a character who will bring this story to life.'**
  String get selectCharacterSubtitle;

  /// No description provided for @selectStorySettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an interesting story setting'**
  String get selectStorySettingTitle;

  /// No description provided for @selectStorySettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Determine the setting of your story, a park, a school, a forest, or a fantasy world.'**
  String get selectStorySettingSubtitle;

  /// No description provided for @selectStorySettingCta.
  ///
  /// In en, this message translates to:
  /// **'Look what you have created'**
  String get selectStorySettingCta;

  /// No description provided for @processingDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Creating Your Comic ✨'**
  String get processingDraftTitle;

  /// No description provided for @processingDraftSubtext.
  ///
  /// In en, this message translates to:
  /// **'Our AI is turning your story into an amazing comic. This may take a little while.'**
  String get processingDraftSubtext;

  /// No description provided for @processingDraftOptionStay.
  ///
  /// In en, this message translates to:
  /// **'Stay on This Page'**
  String get processingDraftOptionStay;

  /// No description provided for @processingDraftOptionLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave and Come Back Later'**
  String get processingDraftOptionLeave;

  /// No description provided for @processingDraftNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get a notification once your comic is ready.'**
  String get processingDraftNote;

  /// No description provided for @downloadingComicTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading Your Comic 📚'**
  String get downloadingComicTitle;

  /// No description provided for @downloadingComicSubtext.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment, we’re preparing your comic for download.'**
  String get downloadingComicSubtext;

  /// No description provided for @downloadCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Successful'**
  String get downloadCompleteTitle;

  /// No description provided for @downloadCompleteSubtext.
  ///
  /// In en, this message translates to:
  /// **'Your comic has been saved to your device. You can open it anytime, even without an internet connection.'**
  String get downloadCompleteSubtext;

  /// No description provided for @downloadCompleteCtaText.
  ///
  /// In en, this message translates to:
  /// **'Open File'**
  String get downloadCompleteCtaText;

  /// No description provided for @bannerSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Access all comics starting from'**
  String get bannerSubscriptionTitle;

  /// No description provided for @referralTitle.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get referralTitle;

  /// No description provided for @referralSubtext.
  ///
  /// In en, this message translates to:
  /// **'Share this code with your friends and get rewards!'**
  String get referralSubtext;

  /// No description provided for @referralCopySuccess.
  ///
  /// In en, this message translates to:
  /// **'Referral code copied to clipboard!'**
  String get referralCopySuccess;

  /// No description provided for @referralCtaText.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get referralCtaText;

  /// No description provided for @notificationDownloadSubtext.
  ///
  /// In en, this message translates to:
  /// **'Tap to see'**
  String get notificationDownloadSubtext;

  /// A currency with a formatted int parameter
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String formatCurrency(int value);

  /// A message with a formatted int parameter
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String formatCompact(int count);

  /// No description provided for @dateYMMMMd.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String dateYMMMMd(DateTime date);

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get commonIndonesian;

  /// No description provided for @commonEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get commonEnglish;

  /// No description provided for @commonSelectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get commonSelectLanguage;

  /// No description provided for @commonUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get commonUser;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get commonRating;

  /// No description provided for @profileContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get profileContactUs;

  /// No description provided for @profileContactUsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose how to contact us:'**
  String get profileContactUsPrompt;

  /// No description provided for @profileEmailError.
  ///
  /// In en, this message translates to:
  /// **'Email could not be opened'**
  String get profileEmailError;

  /// No description provided for @profileWhatsappError.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp could not be opened'**
  String get profileWhatsappError;

  /// No description provided for @profileFollowersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Followers'**
  String profileFollowersCount(int count);

  /// No description provided for @profileFollowingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Following'**
  String profileFollowingCount(int count);

  /// No description provided for @profileTokenBalance.
  ///
  /// In en, this message translates to:
  /// **'Token Balance'**
  String get profileTokenBalance;

  /// No description provided for @profileTokenAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} Token'**
  String profileTokenAmount(Object amount);

  /// No description provided for @profileTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get profileTopUp;

  /// No description provided for @profileCommunityInspirator.
  ///
  /// In en, this message translates to:
  /// **'Community Inspirator'**
  String get profileCommunityInspirator;

  /// No description provided for @profileMyComics.
  ///
  /// In en, this message translates to:
  /// **'My Comics'**
  String get profileMyComics;

  /// No description provided for @profileTransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get profileTransactionHistory;

  /// No description provided for @profileCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get profileCommission;

  /// No description provided for @profileWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get profileWithdrawal;

  /// No description provided for @profileFamilyMode.
  ///
  /// In en, this message translates to:
  /// **'Family Mode (Social)'**
  String get profileFamilyMode;

  /// No description provided for @profileFamilySettings.
  ///
  /// In en, this message translates to:
  /// **'Family Settings'**
  String get profileFamilySettings;

  /// No description provided for @profileFamilySettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Set social interaction permissions (comments & posts) for this account.'**
  String get profileFamilySettingsDesc;

  /// No description provided for @profileSocialFeatures.
  ///
  /// In en, this message translates to:
  /// **'Social Features'**
  String get profileSocialFeatures;

  /// No description provided for @profileSocialFeaturesEnabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Enabled: Users can comment and interact. Ensure parental supervision.'**
  String get profileSocialFeaturesEnabledDesc;

  /// No description provided for @profileSocialFeaturesDisabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Disabled: Users cannot post comments. Safe mode for children.'**
  String get profileSocialFeaturesDisabledDesc;

  /// No description provided for @profileSelfMadeComics.
  ///
  /// In en, this message translates to:
  /// **'My Own Comics'**
  String get profileSelfMadeComics;

  /// No description provided for @profileSeeMyComics.
  ///
  /// In en, this message translates to:
  /// **'See My Comics'**
  String get profileSeeMyComics;

  /// No description provided for @profileDeleteAccountRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Account deletion request sent. Admin will process within 24 hours.'**
  String get profileDeleteAccountRequestSent;

  /// No description provided for @profileSocialFeaturesEnabled.
  ///
  /// In en, this message translates to:
  /// **'Social features enabled'**
  String get profileSocialFeaturesEnabled;

  /// No description provided for @profileSocialFeaturesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Social features disabled'**
  String get profileSocialFeaturesDisabled;

  /// No description provided for @safetyParentalGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Parental Verification'**
  String get safetyParentalGateTitle;

  /// No description provided for @safetyParentalGatePrompt.
  ///
  /// In en, this message translates to:
  /// **'To continue, please answer the following question:'**
  String get safetyParentalGatePrompt;

  /// No description provided for @safetyParentalGateQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is {a} x {b}?'**
  String safetyParentalGateQuestion(int a, int b);

  /// No description provided for @safetyParentalGateInputHint.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get safetyParentalGateInputHint;

  /// No description provided for @safetyParentalGateError.
  ///
  /// In en, this message translates to:
  /// **'Wrong answer. Try again.'**
  String get safetyParentalGateError;

  /// No description provided for @safetySafetyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Online Safety Reminder'**
  String get safetySafetyReminderTitle;

  /// No description provided for @safetySafetyReminderHeadline.
  ///
  /// In en, this message translates to:
  /// **'Stay Safe While Interacting!'**
  String get safetySafetyReminderHeadline;

  /// No description provided for @safetySafetyReminderBullet1.
  ///
  /// In en, this message translates to:
  /// **'Never share personal information (phone number, address, school name) with strangers.'**
  String get safetySafetyReminderBullet1;

  /// No description provided for @safetySafetyReminderBullet2.
  ///
  /// In en, this message translates to:
  /// **'Be careful talking to people you don\'t know.'**
  String get safetySafetyReminderBullet2;

  /// No description provided for @safetySafetyReminderBullet3.
  ///
  /// In en, this message translates to:
  /// **'Report inappropriate or suspicious behavior.'**
  String get safetySafetyReminderBullet3;

  /// No description provided for @safetySafetyReminderFooter.
  ///
  /// In en, this message translates to:
  /// **'By enabling this feature, you (Parent/Guardian) agree to allow social interaction in this app.'**
  String get safetySafetyReminderFooter;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonUnderstandAndContinue.
  ///
  /// In en, this message translates to:
  /// **'I Understand & Continue'**
  String get commonUnderstandAndContinue;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get commonProcessing;

  /// No description provided for @commonPaymentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing payment...'**
  String get commonPaymentProcessing;

  /// No description provided for @commonPaymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get commonPaymentSuccess;

  /// No description provided for @commonPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed or cancelled'**
  String get commonPaymentFailed;

  /// No description provided for @commonPaymentFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Payment failed: {error}'**
  String commonPaymentFailedWithError(String error);

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Confirmation'**
  String get commonDeleteConfirmTitle;

  /// No description provided for @commonDeleteConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this? This action cannot be undone.'**
  String get commonDeleteConfirmContent;

  /// No description provided for @commonLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Loading data, please wait...'**
  String get commonLoadingData;

  /// No description provided for @commonNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get commonNoData;

  /// No description provided for @commonNoNotification.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get commonNoNotification;

  /// No description provided for @commonReadAll.
  ///
  /// In en, this message translates to:
  /// **'Read All'**
  String get commonReadAll;

  /// No description provided for @commonService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get commonService;

  /// No description provided for @commonMyComic.
  ///
  /// In en, this message translates to:
  /// **'My Comic'**
  String get commonMyComic;

  /// No description provided for @commonErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data: {error}'**
  String commonErrorLoading(String error);

  /// No description provided for @commonDraftDeleted.
  ///
  /// In en, this message translates to:
  /// **'Comic successfully deleted'**
  String get commonDraftDeleted;

  /// No description provided for @commonDraftDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete draft: {error}'**
  String commonDraftDeleteFailed(String error);

  /// No description provided for @commonEditDraft.
  ///
  /// In en, this message translates to:
  /// **'Edit Draft'**
  String get commonEditDraft;

  /// No description provided for @commonGenerateComic.
  ///
  /// In en, this message translates to:
  /// **'Generate Comic'**
  String get commonGenerateComic;

  /// No description provided for @commonGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get commonGenerating;

  /// No description provided for @commonFailedGenerateDraft.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate draft: {error}'**
  String commonFailedGenerateDraft(String error);

  /// No description provided for @commonNoPanels.
  ///
  /// In en, this message translates to:
  /// **'No comic panels yet. Please create a new story.'**
  String get commonNoPanels;

  /// No description provided for @commonFailedLoadPanels.
  ///
  /// In en, this message translates to:
  /// **'Failed to load panels: {error}'**
  String commonFailedLoadPanels(String error);

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @commonBackToEditDraft.
  ///
  /// In en, this message translates to:
  /// **'Back to Edit Draft'**
  String get commonBackToEditDraft;

  /// No description provided for @commonDialog.
  ///
  /// In en, this message translates to:
  /// **'Dialog'**
  String get commonDialog;

  /// No description provided for @commonNarration.
  ///
  /// In en, this message translates to:
  /// **'Narration'**
  String get commonNarration;

  /// No description provided for @commonDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonTokenInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient tokens, please Top Up.'**
  String get commonTokenInsufficient;

  /// No description provided for @commonVideoQueued.
  ///
  /// In en, this message translates to:
  /// **'Video queued.'**
  String get commonVideoQueued;

  /// No description provided for @commonVideoPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing video...'**
  String get commonVideoPreparing;

  /// No description provided for @commonCreatingVideo.
  ///
  /// In en, this message translates to:
  /// **'Creating video...'**
  String get commonCreatingVideo;

  /// No description provided for @commonVideoFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create video.'**
  String get commonVideoFailed;

  /// No description provided for @commonWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch '**
  String get commonWatch;

  /// No description provided for @commonRead.
  ///
  /// In en, this message translates to:
  /// **'Read '**
  String get commonRead;

  /// No description provided for @commonProfileInfoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your profile information has been updated.'**
  String get commonProfileInfoUpdated;

  /// No description provided for @commonProfileInfo.
  ///
  /// In en, this message translates to:
  /// **'Profile Information'**
  String get commonProfileInfo;

  /// No description provided for @commonResetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Reset code has been sent to your email'**
  String get commonResetCodeSent;

  /// No description provided for @commonSendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get commonSendResetCode;

  /// No description provided for @commonVerificationCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Verification code has been sent to your email'**
  String get commonVerificationCodeSent;

  /// No description provided for @commonRegistrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get commonRegistrationSuccess;

  /// No description provided for @commonRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed: {error}'**
  String commonRegistrationFailed(String error);

  /// No description provided for @commonRegistrationSuccessLoginPending.
  ///
  /// In en, this message translates to:
  /// **'Registration successful, please login.'**
  String get commonRegistrationSuccessLoginPending;

  /// No description provided for @commonPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission Denied'**
  String get commonPermissionDenied;

  /// No description provided for @commonMicrophonePermission.
  ///
  /// In en, this message translates to:
  /// **'Please allow microphone access manually in settings'**
  String get commonMicrophonePermission;

  /// No description provided for @commonSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get commonSettings;

  /// No description provided for @commonDraftStatusLoading.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comic status: {error}'**
  String commonDraftStatusLoading(String error);

  /// No description provided for @commonTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get commonTheme;

  /// No description provided for @commonSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get commonSortBy;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @commonDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get commonDownloading;

  /// No description provided for @commonDownloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Download successful'**
  String get commonDownloadComplete;

  /// No description provided for @commonDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String commonDownloadFailed(String error);

  /// No description provided for @commonPaymentTokenFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to process Token payment.'**
  String get commonPaymentTokenFailed;

  /// No description provided for @commonExportComic.
  ///
  /// In en, this message translates to:
  /// **'Export Comic'**
  String get commonExportComic;

  /// No description provided for @commonSelectFormat.
  ///
  /// In en, this message translates to:
  /// **'Select Format'**
  String get commonSelectFormat;

  /// No description provided for @commonPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get commonPublish;

  /// No description provided for @commonDeleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Delete Draft?'**
  String get commonDeleteDraft;

  /// No description provided for @commonDeleteDraftContent.
  ///
  /// In en, this message translates to:
  /// **'Deleted drafts cannot be recovered. Continue?'**
  String get commonDeleteDraftContent;

  /// No description provided for @commonBackgroundSaved.
  ///
  /// In en, this message translates to:
  /// **'Background saved successfully'**
  String get commonBackgroundSaved;

  /// No description provided for @commonBackgroundSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save background: {error}'**
  String commonBackgroundSaveFailed(String error);

  /// No description provided for @commonSaveBackground.
  ///
  /// In en, this message translates to:
  /// **'Save Background'**
  String get commonSaveBackground;

  /// No description provided for @commonSelectBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Select Backgrounds'**
  String get commonSelectBackgrounds;

  /// No description provided for @commonEditDialog.
  ///
  /// In en, this message translates to:
  /// **'Edit Dialog'**
  String get commonEditDialog;

  /// No description provided for @commonTypeDialogHere.
  ///
  /// In en, this message translates to:
  /// **'Type or tell the dialog here'**
  String get commonTypeDialogHere;

  /// No description provided for @commonApplyChanges.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApplyChanges;

  /// No description provided for @commonMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get commonMusic;

  /// No description provided for @commonCharacterSaved.
  ///
  /// In en, this message translates to:
  /// **'Character saved successfully'**
  String get commonCharacterSaved;

  /// No description provided for @commonCharacterSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save character: {error}'**
  String commonCharacterSaveFailed(String error);

  /// No description provided for @commonCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get commonCharacter;

  /// No description provided for @commonStoryIdeaMinLength.
  ///
  /// In en, this message translates to:
  /// **'Story idea must be at least 10 characters'**
  String get commonStoryIdeaMinLength;

  /// No description provided for @commonComicGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create comic: {error}'**
  String commonComicGenerateFailed(String error);

  /// No description provided for @commonComicNotFound.
  ///
  /// In en, this message translates to:
  /// **'Comic not found'**
  String get commonComicNotFound;

  /// No description provided for @commonShareComic.
  ///
  /// In en, this message translates to:
  /// **'Share comic'**
  String get commonShareComic;

  /// No description provided for @commonNoComics.
  ///
  /// In en, this message translates to:
  /// **'No comics yet'**
  String get commonNoComics;

  /// No description provided for @commonFailedLoadComics.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comics'**
  String get commonFailedLoadComics;

  /// No description provided for @commonNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get commonNetwork;

  /// No description provided for @commonNoFollowers.
  ///
  /// In en, this message translates to:
  /// **'No followers yet'**
  String get commonNoFollowers;

  /// No description provided for @commonNotFollowing.
  ///
  /// In en, this message translates to:
  /// **'Not following anyone yet'**
  String get commonNotFollowing;

  /// No description provided for @commonStopFollowing.
  ///
  /// In en, this message translates to:
  /// **'Stop Following'**
  String get commonStopFollowing;

  /// No description provided for @commonStopFollowingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop following this user?'**
  String commonStopFollowingConfirm(String name);

  /// No description provided for @commonFollowMe.
  ///
  /// In en, this message translates to:
  /// **'Follow Me'**
  String get commonFollowMe;

  /// No description provided for @commonFailedLoadData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data: {error}'**
  String commonFailedLoadData(String error);

  /// No description provided for @commonPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get commonPerformance;

  /// No description provided for @commonOneYear.
  ///
  /// In en, this message translates to:
  /// **'1 Year'**
  String get commonOneYear;

  /// No description provided for @commonOneMonth.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get commonOneMonth;

  /// No description provided for @commonOneWeek.
  ///
  /// In en, this message translates to:
  /// **'1 Week'**
  String get commonOneWeek;

  /// No description provided for @commonWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get commonWithdrawal;

  /// No description provided for @commonTransferBank.
  ///
  /// In en, this message translates to:
  /// **'Transfer Bank'**
  String get commonTransferBank;

  /// No description provided for @commonEWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get commonEWallet;

  /// No description provided for @commonWithdrawalToken.
  ///
  /// In en, this message translates to:
  /// **'Token Withdrawal'**
  String get commonWithdrawalToken;

  /// No description provided for @commonConfirmWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Confirm Withdrawal'**
  String get commonConfirmWithdrawal;

  /// No description provided for @commonWithdrawalSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get commonWithdrawalSuccess;

  /// No description provided for @commonWithdrawalFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to withdraw: {error}'**
  String commonWithdrawalFailed(String error);

  /// No description provided for @commonTopUpToken.
  ///
  /// In en, this message translates to:
  /// **'Top Up Token'**
  String get commonTopUpToken;

  /// No description provided for @commonSelectPackage.
  ///
  /// In en, this message translates to:
  /// **'Select Subscription Package:'**
  String get commonSelectPackage;

  /// No description provided for @commonSynopsis.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String get commonSynopsis;

  /// No description provided for @commonComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commonComments;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get commonFinish;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonSavingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Saving preferences...'**
  String get commonSavingPreferences;

  /// No description provided for @commonOrderSent.
  ///
  /// In en, this message translates to:
  /// **'Order successfully sent!'**
  String get commonOrderSent;

  /// No description provided for @commonOrderFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send order: {error}'**
  String commonOrderFailed(String error);

  /// No description provided for @commonRequestOrder.
  ///
  /// In en, this message translates to:
  /// **'Request Order'**
  String get commonRequestOrder;

  /// No description provided for @commonNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get commonNotifications;

  /// No description provided for @commonTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get commonTopUp;

  /// No description provided for @commonDataNotFound.
  ///
  /// In en, this message translates to:
  /// **'Data not found'**
  String get commonDataNotFound;

  /// No description provided for @commonNoTransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'No transaction history yet'**
  String get commonNoTransactionHistory;

  /// No description provided for @commonVideoNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Video not available for this comic'**
  String get commonVideoNotAvailable;

  /// No description provided for @commonStoragePermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Storage permission is required to save.'**
  String get commonStoragePermissionNeeded;

  /// No description provided for @commonVideoGenerationStarted.
  ///
  /// In en, this message translates to:
  /// **'Video generation started!'**
  String get commonVideoGenerationStarted;

  /// No description provided for @commonFailedStartVideoGeneration.
  ///
  /// In en, this message translates to:
  /// **'Failed to start video generation: {error}'**
  String commonFailedStartVideoGeneration(String error);

  /// No description provided for @commonNoPanelsToDownload.
  ///
  /// In en, this message translates to:
  /// **'No images to download.'**
  String get commonNoPanelsToDownload;

  /// No description provided for @commonSystemError.
  ///
  /// In en, this message translates to:
  /// **'System error occurred: {error}'**
  String commonSystemError(String error);

  /// No description provided for @commonComicPublished.
  ///
  /// In en, this message translates to:
  /// **'Comic published'**
  String get commonComicPublished;

  /// No description provided for @commonComicSetPrivate.
  ///
  /// In en, this message translates to:
  /// **'Comic set to private'**
  String get commonComicSetPrivate;

  /// No description provided for @commonChangeStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change status: {error}'**
  String commonChangeStatusFailed(String error);

  /// No description provided for @commonImageNotGenerated.
  ///
  /// In en, this message translates to:
  /// **'Image not generated yet'**
  String get commonImageNotGenerated;

  /// No description provided for @commonLoadComicStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comic status: {error}'**
  String commonLoadComicStatusFailed(String error);

  /// No description provided for @commonReportContent.
  ///
  /// In en, this message translates to:
  /// **'Report Content'**
  String get commonReportContent;

  /// No description provided for @commonReportContentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Does this content contain violence, sexual elements, or hate speech?'**
  String get commonReportContentConfirm;

  /// No description provided for @commonCancelReport.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancelReport;

  /// No description provided for @commonReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get commonReport;

  /// No description provided for @commonReportReceived.
  ///
  /// In en, this message translates to:
  /// **'Report received. We will review this content within 24 hours.'**
  String get commonReportReceived;

  /// No description provided for @commonLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Comic link copied successfully'**
  String get commonLinkCopied;

  /// No description provided for @commonFailedOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Failed to open app: {error}'**
  String commonFailedOpenApp(String error);

  /// No description provided for @commonYourNetwork.
  ///
  /// In en, this message translates to:
  /// **'Your Network'**
  String get commonYourNetwork;

  /// No description provided for @commonDeleteDraftPanel.
  ///
  /// In en, this message translates to:
  /// **'Deleted draft cannot be recovered. Continue?'**
  String get commonDeleteDraftPanel;

  /// No description provided for @commonFailedProcessPayment.
  ///
  /// In en, this message translates to:
  /// **'Failed to process payment Token.'**
  String get commonFailedProcessPayment;

  /// No description provided for @commonFailedDeleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete draft: {error}'**
  String commonFailedDeleteDraft(String error);

  /// No description provided for @commonMustLoginFirst.
  ///
  /// In en, this message translates to:
  /// **'You must login first'**
  String get commonMustLoginFirst;

  /// No description provided for @signupWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Join MamaStoria! 🎨'**
  String get signupWelcomeTitle;

  /// No description provided for @signupWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account and start making your own comic stories'**
  String get signupWelcomeSubtitle;

  /// No description provided for @signupBenefitUnlimitedComic.
  ///
  /// In en, this message translates to:
  /// **'Create unlimited comics'**
  String get signupBenefitUnlimitedComic;

  /// No description provided for @signupBenefitCommunity.
  ///
  /// In en, this message translates to:
  /// **'Join the creator community'**
  String get signupBenefitCommunity;

  /// No description provided for @signupBenefitFreeToken.
  ///
  /// In en, this message translates to:
  /// **'Get free tokens to get started'**
  String get signupBenefitFreeToken;

  /// No description provided for @commonRegistrationSuccessOtpFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration successful, but failed to send OTP: {error}'**
  String commonRegistrationSuccessOtpFailed(String error);

  /// No description provided for @commonRegistrationFailedWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Registration failed: {error}'**
  String commonRegistrationFailedWithMessage(String error);

  /// No description provided for @formFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get formFullNameRequired;

  /// No description provided for @formFullNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get formFullNameMinLength;

  /// No description provided for @formFullNameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Name must not exceed 50 characters'**
  String get formFullNameMaxLength;

  /// No description provided for @formFullNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Name can only contain letters and spaces'**
  String get formFullNameInvalid;

  /// No description provided for @formEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get formEmailRequired;

  /// No description provided for @formEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get formEmailInvalid;

  /// No description provided for @formEmailMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Email must not exceed 100 characters'**
  String get formEmailMaxLength;

  /// No description provided for @formPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get formPasswordRequired;

  /// No description provided for @formPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get formPasswordMinLength;

  /// No description provided for @formPasswordMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Password must not exceed 50 characters'**
  String get formPasswordMaxLength;

  /// No description provided for @formPasswordRequiresLetter.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 letter'**
  String get formPasswordRequiresLetter;

  /// No description provided for @formPasswordRequiresNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least 1 number'**
  String get formPasswordRequiresNumber;

  /// No description provided for @formPasswordConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Password confirmation is required'**
  String get formPasswordConfirmationRequired;

  /// No description provided for @formPasswordConfirmationMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password confirmation must be at least 8 characters'**
  String get formPasswordConfirmationMinLength;

  /// No description provided for @formPasswordConfirmationMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Password confirmation must not exceed 50 characters'**
  String get formPasswordConfirmationMaxLength;

  /// No description provided for @formPhoneNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get formPhoneNumberRequired;

  /// No description provided for @formPhoneNumberMinLength.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at least 10 digits'**
  String get formPhoneNumberMinLength;

  /// No description provided for @formPhoneNumberMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Phone number must not exceed 15 digits'**
  String get formPhoneNumberMaxLength;

  /// No description provided for @formPhoneNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number format. Use format 08xxx or 628xxx'**
  String get formPhoneNumberInvalid;

  /// No description provided for @formReferralCodeMinLength.
  ///
  /// In en, this message translates to:
  /// **'Referral code must be at least 4 characters'**
  String get formReferralCodeMinLength;

  /// No description provided for @formReferralCodeMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Referral code must not exceed 20 characters'**
  String get formReferralCodeMaxLength;

  /// No description provided for @formReferralCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Referral code can only contain letters and numbers'**
  String get formReferralCodeInvalid;

  /// No description provided for @hintEmailExample.
  ///
  /// In en, this message translates to:
  /// **'Example: name@email.com'**
  String get hintEmailExample;

  /// No description provided for @hintPhoneExample.
  ///
  /// In en, this message translates to:
  /// **'Example: 08123456789 or 628123456789'**
  String get hintPhoneExample;

  /// No description provided for @errorTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips:'**
  String get errorTipTitle;

  /// No description provided for @errorLoginInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone number or password incorrect.'**
  String get errorLoginInvalidTitle;

  /// No description provided for @errorLoginTip1.
  ///
  /// In en, this message translates to:
  /// **'Make sure phone number starts with 08 or 628'**
  String get errorLoginTip1;

  /// No description provided for @errorLoginTip2.
  ///
  /// In en, this message translates to:
  /// **'Check your password again'**
  String get errorLoginTip2;

  /// No description provided for @errorLoginTip3.
  ///
  /// In en, this message translates to:
  /// **'Use \"Forgot Password?\" if you forgot'**
  String get errorLoginTip3;

  /// No description provided for @errorNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Problem.'**
  String get errorNetworkTitle;

  /// No description provided for @errorNetworkTip1.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection'**
  String get errorNetworkTip1;

  /// No description provided for @errorNetworkTip2.
  ///
  /// In en, this message translates to:
  /// **'Try again in a few moments'**
  String get errorNetworkTip2;

  /// No description provided for @errorServerMessage.
  ///
  /// In en, this message translates to:
  /// **'Server is having issues.\n\nPlease wait a moment and try again.'**
  String get errorServerMessage;

  /// No description provided for @errorConnectionTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timeout.\n\nServer took too long to respond.\nPlease try again.'**
  String get errorConnectionTimeout;

  /// No description provided for @errorLoginGeneric.
  ///
  /// In en, this message translates to:
  /// **'Login failed.\n\nAn unexpected error occurred.\nPlease try again or contact support if the problem persists.\n\nDetail: {error}'**
  String errorLoginGeneric(String error);

  /// No description provided for @errorCannotConnectServer.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to server.\n\nPlease:\n• Check your internet connection\n• Make sure you are connected to WiFi or mobile data\n• Try again in a few moments'**
  String get errorCannotConnectServer;

  /// No description provided for @hintStoryIdea.
  ///
  /// In en, this message translates to:
  /// **'Example: A mother and her child discover a little secret in the kitchen every night...'**
  String get hintStoryIdea;

  /// No description provided for @hintStoryIdeaTip.
  ///
  /// In en, this message translates to:
  /// **'💡 No need to be long, AI will expand it'**
  String get hintStoryIdeaTip;

  /// No description provided for @commonSelectStyle.
  ///
  /// In en, this message translates to:
  /// **'Select Comic Style'**
  String get commonSelectStyle;

  /// No description provided for @commonSelectGenre.
  ///
  /// In en, this message translates to:
  /// **'Story Nuance'**
  String get commonSelectGenre;

  /// No description provided for @commonCreateComicNow.
  ///
  /// In en, this message translates to:
  /// **'Create Comic Now'**
  String get commonCreateComicNow;

  /// No description provided for @commonTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get commonTitle;

  /// No description provided for @hintComicTitle.
  ///
  /// In en, this message translates to:
  /// **'Example: Adventure in the magic forest'**
  String get hintComicTitle;

  /// No description provided for @hintComicDescription.
  ///
  /// In en, this message translates to:
  /// **'Short story for your comic'**
  String get hintComicDescription;

  /// No description provided for @generateComicAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell Your Story to the World'**
  String get generateComicAppBarTitle;

  /// No description provided for @sectionDraftProcessing.
  ///
  /// In en, this message translates to:
  /// **'Draft Processing'**
  String get sectionDraftProcessing;

  /// No description provided for @sectionImageProcessing.
  ///
  /// In en, this message translates to:
  /// **'Image Processing'**
  String get sectionImageProcessing;

  /// No description provided for @sectionVideoProcessing.
  ///
  /// In en, this message translates to:
  /// **'Video Processing'**
  String get sectionVideoProcessing;

  /// No description provided for @sectionPublishedComics.
  ///
  /// In en, this message translates to:
  /// **'Published Comics'**
  String get sectionPublishedComics;

  /// No description provided for @sectionPrivateComics.
  ///
  /// In en, this message translates to:
  /// **'Private Comics'**
  String get sectionPrivateComics;

  /// No description provided for @buttonNewComic.
  ///
  /// In en, this message translates to:
  /// **'New Comic'**
  String get buttonNewComic;

  /// No description provided for @buttonNewComicDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn your idea into a picture story now!'**
  String get buttonNewComicDesc;

  /// No description provided for @dialogDeleteDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Draft?'**
  String get dialogDeleteDraftTitle;

  /// No description provided for @dialogDeleteDraftContent.
  ///
  /// In en, this message translates to:
  /// **'Deleted drafts cannot be recovered. Continue?'**
  String get dialogDeleteDraftContent;

  /// No description provided for @onboardingEarnTitle.
  ///
  /// In en, this message translates to:
  /// **'💰 Earn Unlimited Rewards!'**
  String get onboardingEarnTitle;

  /// No description provided for @onboardingEarnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get extra income easily'**
  String get onboardingEarnSubtitle;

  /// No description provided for @onboardingInviteFriends.
  ///
  /// In en, this message translates to:
  /// **'🤝 Invite Friends to Register & Top Up'**
  String get onboardingInviteFriends;

  /// No description provided for @onboardingInviteCommission.
  ///
  /// In en, this message translates to:
  /// **'10 Token Commission'**
  String get onboardingInviteCommission;

  /// No description provided for @onboardingReadDownloadPrint.
  ///
  /// In en, this message translates to:
  /// **'⭐ Read, Download, Print'**
  String get onboardingReadDownloadPrint;

  /// No description provided for @onboardingReadCommission.
  ///
  /// In en, this message translates to:
  /// **'0.25 Token Commission per Read'**
  String get onboardingReadCommission;

  /// No description provided for @onboardingTrendingContent.
  ///
  /// In en, this message translates to:
  /// **'🚀 Content Trends'**
  String get onboardingTrendingContent;

  /// No description provided for @onboardingTrendingBonus.
  ///
  /// In en, this message translates to:
  /// **'5–50 Token Bonus'**
  String get onboardingTrendingBonus;

  /// No description provided for @onboardingDailyMissions.
  ///
  /// In en, this message translates to:
  /// **'🎯 Creator Daily Missions'**
  String get onboardingDailyMissions;

  /// No description provided for @onboardingMissionBonus.
  ///
  /// In en, this message translates to:
  /// **'1–5 Token Bonus per Mission'**
  String get onboardingMissionBonus;

  /// No description provided for @onboardingFastWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'🏦 Fast Withdrawal'**
  String get onboardingFastWithdrawal;

  /// No description provided for @onboardingMinWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Minimum 100 Tokens'**
  String get onboardingMinWithdrawal;

  /// No description provided for @onboardingTokenPackagesTitle.
  ///
  /// In en, this message translates to:
  /// **'🎯 Available Token Packages'**
  String get onboardingTokenPackagesTitle;

  /// No description provided for @onboardingTokenPackagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a token package to start creating'**
  String get onboardingTokenPackagesSubtitle;

  /// No description provided for @onboardingPackageBeginner.
  ///
  /// In en, this message translates to:
  /// **'Suitable for beginners'**
  String get onboardingPackageBeginner;

  /// No description provided for @onboardingPackageBestSeller.
  ///
  /// In en, this message translates to:
  /// **'Best seller'**
  String get onboardingPackageBestSeller;

  /// No description provided for @onboardingPackageSave.
  ///
  /// In en, this message translates to:
  /// **'Save a lot'**
  String get onboardingPackageSave;

  /// No description provided for @onboardingPackageProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get onboardingPackageProfessional;

  /// No description provided for @onboardingStartNow.
  ///
  /// In en, this message translates to:
  /// **'Start Now'**
  String get onboardingStartNow;

  /// No description provided for @onboardingTokenInfo.
  ///
  /// In en, this message translates to:
  /// **'Tokens can be purchased via Top Up menu after registration'**
  String get onboardingTokenInfo;

  /// No description provided for @onboardingPopular.
  ///
  /// In en, this message translates to:
  /// **'POPULAR'**
  String get onboardingPopular;

  /// No description provided for @onboardingTokenUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'📊 Token Usage Terms'**
  String get onboardingTokenUsageTitle;

  /// No description provided for @onboardingTokenUsageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Token cost for each activity'**
  String get onboardingTokenUsageSubtitle;

  /// No description provided for @onboardingCreateComic.
  ///
  /// In en, this message translates to:
  /// **'Create Comic'**
  String get onboardingCreateComic;

  /// No description provided for @onboardingReadWatch.
  ///
  /// In en, this message translates to:
  /// **'Read/Watch Comic'**
  String get onboardingReadWatch;

  /// No description provided for @onboardingCreateVideo.
  ///
  /// In en, this message translates to:
  /// **'Create Video'**
  String get onboardingCreateVideo;

  /// No description provided for @onboardingDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get onboardingDownloadPdf;

  /// No description provided for @onboardingDownloadMp4.
  ///
  /// In en, this message translates to:
  /// **'Download MP4'**
  String get onboardingDownloadMp4;

  /// No description provided for @onboardingPrintHd.
  ///
  /// In en, this message translates to:
  /// **'Print HD'**
  String get onboardingPrintHd;

  /// No description provided for @onboardingRemoveWatermark.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Logo'**
  String get onboardingRemoveWatermark;

  /// No description provided for @onboardingPrintSouvenir.
  ///
  /// In en, this message translates to:
  /// **'Print Souvenir'**
  String get onboardingPrintSouvenir;

  /// No description provided for @onboardingAutoDeduct.
  ///
  /// In en, this message translates to:
  /// **'Tokens are automatically deducted when using features.'**
  String get onboardingAutoDeduct;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error: '**
  String get commonError;

  /// No description provided for @tourCreateComicTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Comic'**
  String get tourCreateComicTitle;

  /// No description provided for @tourCreateComicDesc.
  ///
  /// In en, this message translates to:
  /// **'Be a story creator! Click here to start creating your own comic with the help of advanced and easy-to-use AI.'**
  String get tourCreateComicDesc;

  /// No description provided for @tourTopUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get tourTopUpTitle;

  /// No description provided for @tourTopUpDesc.
  ///
  /// In en, this message translates to:
  /// **'Get MamaStoria Coins to access premium features, create unlimited comics, and support your favorite creators.'**
  String get tourTopUpDesc;

  /// No description provided for @tourNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tourNotificationTitle;

  /// No description provided for @tourNotificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Get the latest updates about your comics, comments, and other important information so you don\'t miss anything.'**
  String get tourNotificationDesc;

  /// No description provided for @tourProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tourProfileTitle;

  /// No description provided for @tourProfileDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage your account, view transaction history, and check your comic collection here.'**
  String get tourProfileDesc;

  /// No description provided for @tourReadyToCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to Create?'**
  String get tourReadyToCreateTitle;

  /// No description provided for @tourReadyToCreateDesc.
  ///
  /// In en, this message translates to:
  /// **'You have completed the tour. Now is the time to pour your imagination into amazing comic works!'**
  String get tourReadyToCreateDesc;

  /// No description provided for @searchPlaceholderCreator.
  ///
  /// In en, this message translates to:
  /// **'Search your favorite creator'**
  String get searchPlaceholderCreator;

  /// No description provided for @buttonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get buttonSearch;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTitle;

  /// No description provided for @filterTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get filterTheme;

  /// No description provided for @filterSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get filterSortBy;

  /// No description provided for @filterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filterClear;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get filterApply;

  /// No description provided for @walletCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Token Balance'**
  String get walletCurrentBalance;

  /// No description provided for @topUpSelectPackage.
  ///
  /// In en, this message translates to:
  /// **'Select a token package to purchase.'**
  String get topUpSelectPackage;

  /// No description provided for @topUpBestSeller.
  ///
  /// In en, this message translates to:
  /// **'BEST SELLER'**
  String get topUpBestSeller;

  /// No description provided for @topUpBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get topUpBuyNow;

  /// No description provided for @topUpSelectPackageBtn.
  ///
  /// In en, this message translates to:
  /// **'Select Package'**
  String get topUpSelectPackageBtn;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paymentSuccessTitle;

  /// No description provided for @paymentSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Yay! You just added {amount} tokens to your account.'**
  String paymentSuccessMessage(Object amount);

  /// No description provided for @paymentTotalBalanceNow.
  ///
  /// In en, this message translates to:
  /// **'Total Balance Now'**
  String get paymentTotalBalanceNow;

  /// No description provided for @paymentStartCreating.
  ///
  /// In en, this message translates to:
  /// **'Start Creating'**
  String get paymentStartCreating;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal failed: {error}'**
  String paymentFailed(Object error);

  /// No description provided for @paymentConfirmWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Confirm Withdrawal'**
  String get paymentConfirmWithdrawal;

  /// No description provided for @comicRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get comicRead;

  /// No description provided for @comicWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get comicWatch;

  /// No description provided for @comicCreateVideo.
  ///
  /// In en, this message translates to:
  /// **'Create Video'**
  String get comicCreateVideo;

  /// No description provided for @comicPreparingVideo.
  ///
  /// In en, this message translates to:
  /// **'Preparing Video...'**
  String get comicPreparingVideo;

  /// No description provided for @comicVideoQueued.
  ///
  /// In en, this message translates to:
  /// **'Video queued.'**
  String get comicVideoQueued;

  /// No description provided for @comicVideoFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create video.'**
  String get comicVideoFailed;

  /// No description provided for @comicService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get comicService;

  /// No description provided for @comicYourComic.
  ///
  /// In en, this message translates to:
  /// **'Your Comic'**
  String get comicYourComic;

  /// No description provided for @comicLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Comic link copied successfully'**
  String get comicLinkCopied;

  /// No description provided for @comicReportContent.
  ///
  /// In en, this message translates to:
  /// **'Report Content'**
  String get comicReportContent;

  /// No description provided for @comicReportBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to report this comic? Our team will review it.'**
  String get comicReportBody;

  /// No description provided for @comicReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report submitted successfully. Thank you!'**
  String get comicReportSuccess;

  /// No description provided for @comicSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar Comics'**
  String get comicSimilar;

  /// No description provided for @comicShareText.
  ///
  /// In en, this message translates to:
  /// **'Read comic {title} on Mama Storia! {url}\n\nDownload now!'**
  String comicShareText(Object title, Object url);

  /// No description provided for @commissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get commissionTitle;

  /// No description provided for @commissionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available Commission (Tokens)'**
  String get commissionAvailable;

  /// No description provided for @commissionFormula.
  ///
  /// In en, this message translates to:
  /// **'Commission = 0.25 × service rate'**
  String get commissionFormula;

  /// No description provided for @commissionWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get commissionWithdraw;

  /// No description provided for @commissionHistory.
  ///
  /// In en, this message translates to:
  /// **'Commission History'**
  String get commissionHistory;

  /// No description provided for @commissionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No commission data yet'**
  String get commissionEmpty;

  /// No description provided for @commissionTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commissionTotalLabel;

  /// No description provided for @commissionDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commissionDateLabel;

  /// No description provided for @commissionTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'token'**
  String get commissionTokenLabel;

  /// No description provided for @commissionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load commission data'**
  String get commissionLoadError;

  /// No description provided for @commissionErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while fetching data. Please try again.'**
  String get commissionErrorSubtitle;

  /// No description provided for @commissionFromReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission from comic reading: {title}'**
  String commissionFromReadingTitle(Object title);

  /// No description provided for @commissionComicReadDetail.
  ///
  /// In en, this message translates to:
  /// **'Your comic: {title} was read/watched. Yay you got {token} tokens'**
  String commissionComicReadDetail(Object title, Object token);

  /// No description provided for @commissionGeneralReadDetail.
  ///
  /// In en, this message translates to:
  /// **'Someone watched/read your comic, you got {token} token commission'**
  String commissionGeneralReadDetail(Object token);

  /// No description provided for @withdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Tokens'**
  String get withdrawTitle;

  /// No description provided for @withdrawForm.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal Form'**
  String get withdrawForm;

  /// No description provided for @withdrawFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ensure data is entered correctly'**
  String get withdrawFormSubtitle;

  /// No description provided for @withdrawAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount of Tokens to Withdraw'**
  String get withdrawAmount;

  /// No description provided for @withdrawAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Minimum {min} tokens (≈ {rupiah})'**
  String withdrawAmountHint(Object min, Object rupiah);

  /// No description provided for @withdrawMethod.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal Method'**
  String get withdrawMethod;

  /// No description provided for @withdrawBank.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get withdrawBank;

  /// No description provided for @withdrawEWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get withdrawEWallet;

  /// No description provided for @withdrawBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get withdrawBankName;

  /// No description provided for @withdrawAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account Holder Name'**
  String get withdrawAccountName;

  /// No description provided for @withdrawAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get withdrawAccountNumber;

  /// No description provided for @withdrawEWalletProvider.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet Provider'**
  String get withdrawEWalletProvider;

  /// No description provided for @withdrawEWalletAccountName.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet Account Name'**
  String get withdrawEWalletAccountName;

  /// No description provided for @withdrawEWalletNumber.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet Number'**
  String get withdrawEWalletNumber;

  /// No description provided for @withdrawEmail.
  ///
  /// In en, this message translates to:
  /// **'Active Email'**
  String get withdrawEmail;

  /// No description provided for @withdrawWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Number'**
  String get withdrawWhatsApp;

  /// No description provided for @withdrawNote.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes (optional)'**
  String get withdrawNote;

  /// No description provided for @withdrawAgreement.
  ///
  /// In en, this message translates to:
  /// **'I declare that the data I entered is correct and verifiable'**
  String get withdrawAgreement;

  /// No description provided for @withdrawSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Withdrawal Request'**
  String get withdrawSendRequest;

  /// No description provided for @withdrawSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get withdrawSuccessTitle;

  /// No description provided for @withdrawSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your withdrawal request has been sent.\nPlease wait for confirmation from the admin team.'**
  String get withdrawSuccessMessage;

  /// No description provided for @withdrawSelectBank.
  ///
  /// In en, this message translates to:
  /// **'Select Bank'**
  String get withdrawSelectBank;

  /// No description provided for @withdrawSelectEWallet.
  ///
  /// In en, this message translates to:
  /// **'Select E-Wallet'**
  String get withdrawSelectEWallet;

  /// No description provided for @withdrawHintName.
  ///
  /// In en, this message translates to:
  /// **'Name as in account'**
  String get withdrawHintName;

  /// No description provided for @withdrawHintNumber.
  ///
  /// In en, this message translates to:
  /// **'Example: 0123456789'**
  String get withdrawHintNumber;

  /// No description provided for @withdrawHintPhone.
  ///
  /// In en, this message translates to:
  /// **'Example: 08xxxxxxxxxx'**
  String get withdrawHintPhone;

  /// No description provided for @withdrawHintEmail.
  ///
  /// In en, this message translates to:
  /// **'email@example.com'**
  String get withdrawHintEmail;

  /// No description provided for @withdrawDataUsageWarning.
  ///
  /// In en, this message translates to:
  /// **'This data is used for verification & withdrawal confirmation.'**
  String get withdrawDataUsageWarning;

  /// No description provided for @referralCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Referral Code'**
  String get referralCodeTitle;

  /// No description provided for @referralCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied successfully'**
  String get referralCodeCopied;

  /// No description provided for @referralInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite friends and have them enter your referral code when they register. Get 10 Tokens'**
  String get referralInvite;

  /// No description provided for @referralEarningTitle.
  ///
  /// In en, this message translates to:
  /// **'💰 Earn Unlimited Rewards'**
  String get referralEarningTitle;

  /// No description provided for @referralFriendsList.
  ///
  /// In en, this message translates to:
  /// **'Friends List'**
  String get referralFriendsList;

  /// No description provided for @referralNoFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends have joined yet'**
  String get referralNoFriends;

  /// No description provided for @transactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get transactionTitle;

  /// No description provided for @transactionTotalHistory.
  ///
  /// In en, this message translates to:
  /// **'Total History'**
  String get transactionTotalHistory;

  /// No description provided for @transactionTokenIn.
  ///
  /// In en, this message translates to:
  /// **'Tokens In'**
  String get transactionTokenIn;

  /// No description provided for @transactionTokenOut.
  ///
  /// In en, this message translates to:
  /// **'Tokens Out'**
  String get transactionTokenOut;

  /// No description provided for @transactionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transaction history'**
  String get transactionEmpty;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionDate;

  /// No description provided for @transactionType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get transactionType;

  /// No description provided for @commonOkReady.
  ///
  /// In en, this message translates to:
  /// **'Ok, ready'**
  String get commonOkReady;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @dateFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter Date'**
  String get dateFilterLabel;

  /// No description provided for @withdrawNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write additional notes if any...'**
  String get withdrawNoteHint;

  /// No description provided for @referralInviteFriendsAction.
  ///
  /// In en, this message translates to:
  /// **'Invite friends register & Top Up'**
  String get referralInviteFriendsAction;

  /// No description provided for @referralCommissionReward.
  ///
  /// In en, this message translates to:
  /// **'Commission 10 token'**
  String get referralCommissionReward;

  /// No description provided for @referralLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load referral list'**
  String get referralLoadError;

  /// No description provided for @genreFamilyFiction.
  ///
  /// In en, this message translates to:
  /// **'Family Fiction'**
  String get genreFamilyFiction;

  /// No description provided for @genreSliceOfLife.
  ///
  /// In en, this message translates to:
  /// **'Slice of Life'**
  String get genreSliceOfLife;

  /// No description provided for @genreComedy.
  ///
  /// In en, this message translates to:
  /// **'Comedy'**
  String get genreComedy;

  /// No description provided for @genreAdventure.
  ///
  /// In en, this message translates to:
  /// **'Adventure'**
  String get genreAdventure;

  /// No description provided for @genreFable.
  ///
  /// In en, this message translates to:
  /// **'Fable'**
  String get genreFable;

  /// No description provided for @genreFantasy.
  ///
  /// In en, this message translates to:
  /// **'Fantasy'**
  String get genreFantasy;

  /// No description provided for @genreMystery.
  ///
  /// In en, this message translates to:
  /// **'Mystery'**
  String get genreMystery;

  /// No description provided for @genreDrama.
  ///
  /// In en, this message translates to:
  /// **'Drama & Inspiration'**
  String get genreDrama;

  /// No description provided for @genreEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get genreEducation;

  /// No description provided for @genreHistory.
  ///
  /// In en, this message translates to:
  /// **'History & Legend'**
  String get genreHistory;

  /// No description provided for @genreCulinary.
  ///
  /// In en, this message translates to:
  /// **'Culinary'**
  String get genreCulinary;

  /// No description provided for @genreSuperhero.
  ///
  /// In en, this message translates to:
  /// **'Superhero'**
  String get genreSuperhero;

  /// No description provided for @draftLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load drafts'**
  String get draftLoadError;

  /// No description provided for @videoLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load videos'**
  String get videoLoadError;

  /// No description provided for @publishedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load published comics'**
  String get publishedLoadError;

  /// No description provided for @draftEmpty.
  ///
  /// In en, this message translates to:
  /// **'No drafts without images at the moment'**
  String get draftEmpty;

  /// No description provided for @imageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No images in process at the moment'**
  String get imageEmpty;

  /// No description provided for @videoEmpty.
  ///
  /// In en, this message translates to:
  /// **'No videos in process at the moment'**
  String get videoEmpty;

  /// No description provided for @publishedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No published comics at the moment'**
  String get publishedEmpty;

  /// No description provided for @privateComicsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No private comics yet'**
  String get privateComicsEmpty;

  /// No description provided for @insufficientCoinMessage.
  ///
  /// In en, this message translates to:
  /// **'Sorry, your coins are insufficient. You need at least {cost} Coins to create a comic. Please top up first.'**
  String insufficientCoinMessage(Object cost);

  /// No description provided for @draftDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Comic successfully deleted'**
  String get draftDeleteSuccess;

  /// No description provided for @draftDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete draft: {error}'**
  String draftDeleteError(Object error);

  /// No description provided for @comicStatusLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comic status: {error}'**
  String comicStatusLoadError(Object error);

  /// No description provided for @statusPreparingScriptLabel.
  ///
  /// In en, this message translates to:
  /// **'Preparing Script'**
  String get statusPreparingScriptLabel;

  /// No description provided for @statusPreparingScriptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI is writing story'**
  String get statusPreparingScriptSubtitle;

  /// No description provided for @statusWaitingQueueLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting in Queue'**
  String get statusWaitingQueueLabel;

  /// No description provided for @statusWaitingQueueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Processing soon'**
  String get statusWaitingQueueSubtitle;

  /// No description provided for @statusScriptReadyLabel.
  ///
  /// In en, this message translates to:
  /// **'Script Ready'**
  String get statusScriptReadyLabel;

  /// No description provided for @statusScriptReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review script'**
  String get statusScriptReadySubtitle;

  /// No description provided for @statusComposingPanelLabel.
  ///
  /// In en, this message translates to:
  /// **'Composing Panels'**
  String get statusComposingPanelLabel;

  /// No description provided for @statusComposingPanelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Draft prepared'**
  String get statusComposingPanelSubtitle;

  /// No description provided for @statusProcessFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Process Failed'**
  String get statusProcessFailedLabel;

  /// No description provided for @statusProcessFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please try again'**
  String get statusProcessFailedSubtitle;

  /// No description provided for @statusDraftProcessingLabel.
  ///
  /// In en, this message translates to:
  /// **'Processing Draft'**
  String get statusDraftProcessingLabel;

  /// No description provided for @statusDraftProcessingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get statusDraftProcessingSubtitle;

  /// No description provided for @statusIllustrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Illustration'**
  String get statusIllustrationLabel;

  /// No description provided for @statusIllustrationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI drawing panels'**
  String get statusIllustrationSubtitle;

  /// No description provided for @statusRenderingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rendering'**
  String get statusRenderingLabel;

  /// No description provided for @statusRenderingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Creating illustration'**
  String get statusRenderingSubtitle;

  /// No description provided for @statusWaitingVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting Turn'**
  String get statusWaitingVideoLabel;

  /// No description provided for @statusWaitingVideoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Video soon rendered'**
  String get statusWaitingVideoSubtitle;

  /// No description provided for @statusVideoEditingLabel.
  ///
  /// In en, this message translates to:
  /// **'Video Editing'**
  String get statusVideoEditingLabel;

  /// No description provided for @statusVideoEditingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rendering in progress'**
  String get statusVideoEditingSubtitle;

  /// No description provided for @statusPagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pages'**
  String statusPagesCount(Object count);

  /// No description provided for @statusPagesCountCheck.
  ///
  /// In en, this message translates to:
  /// **'{count} pages ✓'**
  String statusPagesCountCheck(Object count);

  /// No description provided for @statusComicReleased.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get statusComicReleased;

  /// No description provided for @statusReadyToRead.
  ///
  /// In en, this message translates to:
  /// **'Ready to read'**
  String get statusReadyToRead;

  /// No description provided for @categoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No comics yet'**
  String get categoryEmptyTitle;

  /// No description provided for @categoryEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Comics of {category} type will be available soon'**
  String categoryEmptySubtitle(Object category);

  /// No description provided for @categoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Comics'**
  String categoryCount(Object count);

  /// No description provided for @categorySortByPopularity.
  ///
  /// In en, this message translates to:
  /// **'Sorted by popularity'**
  String get categorySortByPopularity;

  /// No description provided for @categoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comics'**
  String get categoryLoadError;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get commonTryAgain;

  /// No description provided for @commonUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get commonUntitled;

  /// No description provided for @transactionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load transaction history'**
  String get transactionLoadError;

  /// No description provided for @transactionErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while fetching data. Please try again.'**
  String get transactionErrorSubtitle;

  /// No description provided for @transactionStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get transactionStatusSuccess;

  /// No description provided for @getPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Get MamaStoria Premium Access'**
  String get getPremiumTitle;

  /// No description provided for @getPremiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create more freely, publish comics, and get greater income opportunities.'**
  String get getPremiumSubtitle;

  /// No description provided for @topUpSelectPackageTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Subscription Package :'**
  String get topUpSelectPackageTitle;

  /// No description provided for @subscriptionBenefitFullAccess.
  ///
  /// In en, this message translates to:
  /// **'Full access to all features'**
  String get subscriptionBenefitFullAccess;

  /// No description provided for @subscriptionBenefitPriorityRender.
  ///
  /// In en, this message translates to:
  /// **'Priority rendering for your comics'**
  String get subscriptionBenefitPriorityRender;

  /// No description provided for @subscriptionBenefitNoWatermark.
  ///
  /// In en, this message translates to:
  /// **'Remove watermarks from your downloads'**
  String get subscriptionBenefitNoWatermark;

  /// No description provided for @subscriptionBenefitSupportAuthor.
  ///
  /// In en, this message translates to:
  /// **'Directly support your favorite authors'**
  String get subscriptionBenefitSupportAuthor;

  /// No description provided for @subscriptionBenefitIncomeOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Open greater income opportunities'**
  String get subscriptionBenefitIncomeOpportunity;

  /// No description provided for @subscriptionBenefitHighQuality.
  ///
  /// In en, this message translates to:
  /// **'High quality PDF and Video downloads'**
  String get subscriptionBenefitHighQuality;

  /// No description provided for @transactionStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get transactionStatusPending;

  /// No description provided for @transactionStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get transactionStatusFailed;

  /// No description provided for @transactionStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get transactionStatusExpired;

  /// No description provided for @statusLabelPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get statusLabelPending;

  /// No description provided for @statusLabelProcessing.
  ///
  /// In en, this message translates to:
  /// **'PROCESSING'**
  String get statusLabelProcessing;

  /// No description provided for @statusLabelGeneratingScript.
  ///
  /// In en, this message translates to:
  /// **'GENERATING SCRIPT'**
  String get statusLabelGeneratingScript;

  /// No description provided for @statusLabelProcessingIdea.
  ///
  /// In en, this message translates to:
  /// **'PROCESSING IDEA'**
  String get statusLabelProcessingIdea;

  /// No description provided for @statusLabelScriptReady.
  ///
  /// In en, this message translates to:
  /// **'SCRIPT READY'**
  String get statusLabelScriptReady;

  /// No description provided for @statusLabelRendering.
  ///
  /// In en, this message translates to:
  /// **'RENDERING'**
  String get statusLabelRendering;

  /// No description provided for @statusLabelCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get statusLabelCompleted;

  /// No description provided for @statusLabelFailed.
  ///
  /// In en, this message translates to:
  /// **'FAILED'**
  String get statusLabelFailed;

  /// No description provided for @statusLabelScriptFailed.
  ///
  /// In en, this message translates to:
  /// **'SCRIPT FAILED'**
  String get statusLabelScriptFailed;

  /// No description provided for @statusLabelRenderFailed.
  ///
  /// In en, this message translates to:
  /// **'RENDER FAILED'**
  String get statusLabelRenderFailed;

  /// No description provided for @statusLabelQueued.
  ///
  /// In en, this message translates to:
  /// **'QUEUED'**
  String get statusLabelQueued;

  /// No description provided for @statusLabelIdle.
  ///
  /// In en, this message translates to:
  /// **'IDLE'**
  String get statusLabelIdle;

  /// No description provided for @statusLabelPublished.
  ///
  /// In en, this message translates to:
  /// **'PUBLISHED'**
  String get statusLabelPublished;

  /// No description provided for @statusLabelPartiallyFailed.
  ///
  /// In en, this message translates to:
  /// **'PARTIALLY FAILED'**
  String get statusLabelPartiallyFailed;

  /// No description provided for @statusLabelStoryGenerated.
  ///
  /// In en, this message translates to:
  /// **'STORY GENERATED'**
  String get statusLabelStoryGenerated;

  /// No description provided for @statusLabelCancelled.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get statusLabelCancelled;

  /// No description provided for @statusLabelUnknown.
  ///
  /// In en, this message translates to:
  /// **'UNKNOWN'**
  String get statusLabelUnknown;

  /// No description provided for @msgAiGeneratingStory.
  ///
  /// In en, this message translates to:
  /// **'🤖 AI is creating the story...'**
  String get msgAiGeneratingStory;

  /// No description provided for @msgAiGeneratingComic.
  ///
  /// In en, this message translates to:
  /// **'🤖 AI is creating the comic (images)...'**
  String get msgAiGeneratingComic;

  /// No description provided for @msgDontCloseApp.
  ///
  /// In en, this message translates to:
  /// **'Do not close the app, process running in background'**
  String get msgDontCloseApp;

  /// No description provided for @commonStorySummary.
  ///
  /// In en, this message translates to:
  /// **'Story Summary'**
  String get commonStorySummary;

  /// No description provided for @commonEditStorySummaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Edit the story summary below. The summary will be used as the comic synopsis.'**
  String get commonEditStorySummaryDesc;

  /// No description provided for @commonStorySummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Story summary...'**
  String get commonStorySummaryHint;

  /// No description provided for @statusProcess.
  ///
  /// In en, this message translates to:
  /// **'Process Status'**
  String get statusProcess;

  /// No description provided for @msgStoryGeneratedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Story successfully created!'**
  String get msgStoryGeneratedSuccess;

  /// No description provided for @msgScriptGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create script: Your story topic contains sensitive content or violates policy.'**
  String get msgScriptGenerationFailed;

  /// No description provided for @msgNoPanelsYet.
  ///
  /// In en, this message translates to:
  /// **'No panels yet'**
  String get msgNoPanelsYet;

  /// No description provided for @msgPanelsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Panels will appear after AI finishes creating the script'**
  String get msgPanelsWillAppear;

  /// No description provided for @msgAiGeneratingStoryWait.
  ///
  /// In en, this message translates to:
  /// **'AI is creating your story idea, please wait it takes 1-2 minutes'**
  String get msgAiGeneratingStoryWait;

  /// No description provided for @msgComicGeneratingWait.
  ///
  /// In en, this message translates to:
  /// **'⏳ Comic is being created... AI is creating comic (images). Please wait...'**
  String get msgComicGeneratingWait;

  /// No description provided for @msgFailedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save changes: {error}'**
  String msgFailedToSave(String error);

  /// No description provided for @videoGenerationStart.
  ///
  /// In en, this message translates to:
  /// **'Starting video generation...'**
  String get videoGenerationStart;

  /// No description provided for @statusTextPending.
  ///
  /// In en, this message translates to:
  /// **'⏳ Waiting...'**
  String get statusTextPending;

  /// No description provided for @statusTextProcessing.
  ///
  /// In en, this message translates to:
  /// **'⚙️ Processing...'**
  String get statusTextProcessing;

  /// No description provided for @statusTextGeneratingScript.
  ///
  /// In en, this message translates to:
  /// **'✍️ Creating script...'**
  String get statusTextGeneratingScript;

  /// No description provided for @statusTextScriptReady.
  ///
  /// In en, this message translates to:
  /// **'✅ Script ready'**
  String get statusTextScriptReady;

  /// No description provided for @statusTextRendering.
  ///
  /// In en, this message translates to:
  /// **'🎨 Rendering...'**
  String get statusTextRendering;

  /// No description provided for @statusTextDraft.
  ///
  /// In en, this message translates to:
  /// **'📝 Draft'**
  String get statusTextDraft;

  /// No description provided for @tooltipSelectDraft.
  ///
  /// In en, this message translates to:
  /// **'Select Outstanding Draft'**
  String get tooltipSelectDraft;

  /// No description provided for @commonComicNumber.
  ///
  /// In en, this message translates to:
  /// **'Comic #{number}'**
  String commonComicNumber(int number);

  /// No description provided for @videoGenerationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Video generation started! You will be notified when ready.'**
  String get videoGenerationSuccess;

  /// No description provided for @videoGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start video generation: {error}'**
  String videoGenerationFailed(Object error);

  /// No description provided for @panelEmpty.
  ///
  /// In en, this message translates to:
  /// **'No comic panels yet.'**
  String get panelEmpty;

  /// No description provided for @panelLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load panels: {error}'**
  String panelLoadError(Object error);

  /// No description provided for @commonInsufficientToken.
  ///
  /// In en, this message translates to:
  /// **'Insufficient tokens, please Top Up.'**
  String get commonInsufficientToken;

  /// No description provided for @commonProcessFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to process: {error}'**
  String commonProcessFailed(Object error);

  /// No description provided for @comicPublished.
  ///
  /// In en, this message translates to:
  /// **'Comic published'**
  String get comicPublished;

  /// No description provided for @comicPrivated.
  ///
  /// In en, this message translates to:
  /// **'Comic set to private'**
  String get comicPrivated;

  /// No description provided for @statusChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to change status: {error}'**
  String statusChangeFailed(Object error);

  /// No description provided for @watchButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Watch '**
  String get watchButtonLabel;

  /// No description provided for @videoProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'Video is processing... You can watch it once finished.'**
  String get videoProcessingMessage;

  /// No description provided for @imageNotGenerated.
  ///
  /// In en, this message translates to:
  /// **'Image not generated'**
  String get imageNotGenerated;

  /// No description provided for @backToEditDraft.
  ///
  /// In en, this message translates to:
  /// **'Back to Edit Draft'**
  String get backToEditDraft;

  /// No description provided for @actionPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get actionPublish;

  /// No description provided for @commonPanelNumber.
  ///
  /// In en, this message translates to:
  /// **'Panel {number}'**
  String commonPanelNumber(int number);

  /// No description provided for @commonPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String commonPageNumber(int number);

  /// No description provided for @commonDialogLabel.
  ///
  /// In en, this message translates to:
  /// **'Dialog'**
  String get commonDialogLabel;

  /// No description provided for @commonCharacterLabel.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get commonCharacterLabel;

  /// No description provided for @sortPageCount.
  ///
  /// In en, this message translates to:
  /// **'Page Count'**
  String get sortPageCount;

  /// No description provided for @sortPopularity.
  ///
  /// In en, this message translates to:
  /// **'Popularity'**
  String get sortPopularity;

  /// No description provided for @sortReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get sortReviews;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @imagePickerError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, an error occurred while picking the image. Please try again.'**
  String get imagePickerError;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated successfully!'**
  String get profilePhotoUpdated;

  /// No description provided for @imageUploadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload image. Please check your internet connection and try again.'**
  String get imageUploadError;

  /// No description provided for @profileInfoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile information updated successfully.'**
  String get profileInfoUpdated;

  /// No description provided for @profileInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Information'**
  String get profileInfoTitle;

  /// No description provided for @commonFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get commonFullName;

  /// No description provided for @commonEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter Full Name'**
  String get commonEnterFullName;

  /// No description provided for @commonEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// No description provided for @commonEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter Email'**
  String get commonEnterEmail;

  /// No description provided for @commonPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get commonPhoneNumber;

  /// No description provided for @publicComicShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share comic'**
  String get publicComicShareTitle;

  /// No description provided for @publicComicShareText.
  ///
  /// In en, this message translates to:
  /// **'Read comic {title} on Mama Storia! {url}\n\nDownload now!'**
  String publicComicShareText(Object title, Object url);

  /// No description provided for @publicComicLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Comic link copied successfully'**
  String get publicComicLinkCopied;

  /// No description provided for @publicComicOpenAppError.
  ///
  /// In en, this message translates to:
  /// **'Failed to open app: {error}'**
  String publicComicOpenAppError(Object error);

  /// No description provided for @publicComicCommentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get publicComicCommentsTitle;

  /// No description provided for @publicComicLoginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Login to view and add comments'**
  String get publicComicLoginPrompt;

  /// No description provided for @publicComicLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get publicComicLogin;

  /// No description provided for @publicComicSimilarTitle.
  ///
  /// In en, this message translates to:
  /// **'Similar Comics'**
  String get publicComicSimilarTitle;

  /// No description provided for @publicComicDownloadApp.
  ///
  /// In en, this message translates to:
  /// **'Download App'**
  String get publicComicDownloadApp;

  /// No description provided for @publicComicOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open App'**
  String get publicComicOpenApp;

  /// No description provided for @shareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get shareWhatsApp;

  /// No description provided for @shareFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get shareFacebook;

  /// No description provided for @shareX.
  ///
  /// In en, this message translates to:
  /// **'X'**
  String get shareX;

  /// No description provided for @shareInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get shareInstagram;

  /// No description provided for @shareTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get shareTelegram;

  /// No description provided for @shareLine.
  ///
  /// In en, this message translates to:
  /// **'LINE'**
  String get shareLine;

  /// No description provided for @shareTikTok.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get shareTikTok;

  /// No description provided for @shareEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get shareEmail;

  /// No description provided for @shareCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get shareCopyLink;

  /// No description provided for @shareOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get shareOthers;

  /// No description provided for @comicCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get comicCancel;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationTitle;

  /// No description provided for @notificationMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All as Read'**
  String get notificationMarkAllRead;

  /// No description provided for @notificationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Notifications Yet'**
  String get notificationEmpty;

  /// No description provided for @notificationEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'There\'s no recent activity yet. Start interacting by creating comics or reading other creators\' works!'**
  String get notificationEmptySubtitle;

  /// No description provided for @editDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Draft #{id}'**
  String editDraftTitle(Object id);

  /// No description provided for @editDraftRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get editDraftRefresh;

  /// No description provided for @editDraftSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get editDraftSummary;

  /// No description provided for @editDraftPanels.
  ///
  /// In en, this message translates to:
  /// **'Panels'**
  String get editDraftPanels;

  /// No description provided for @editDraftStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Process status: {status}'**
  String editDraftStatusLabel(Object status);

  /// No description provided for @editDraftAiCreating.
  ///
  /// In en, this message translates to:
  /// **'🤖 AI is creating the story...'**
  String get editDraftAiCreating;

  /// No description provided for @editDraftAiGenerating.
  ///
  /// In en, this message translates to:
  /// **'🤖 AI is creating the comic (images)...'**
  String get editDraftAiGenerating;

  /// No description provided for @editDraftDontClose.
  ///
  /// In en, this message translates to:
  /// **'Don\'t close the app, process is running in background'**
  String get editDraftDontClose;

  /// No description provided for @editDraftSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Story Summary'**
  String get editDraftSummaryTitle;

  /// No description provided for @editDraftSummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Edit the story summary below. The summary will be used as the comic synopsis.'**
  String get editDraftSummarySubtitle;

  /// No description provided for @editDraftSummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Story summary...'**
  String get editDraftSummaryHint;

  /// No description provided for @editDraftNoPanels.
  ///
  /// In en, this message translates to:
  /// **'No panels yet'**
  String get editDraftNoPanels;

  /// No description provided for @editDraftPanelsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Panels will appear after AI finishes creating the script'**
  String get editDraftPanelsWillAppear;

  /// No description provided for @editDraftGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get editDraftGenerating;

  /// No description provided for @editDraftGenerateComic.
  ///
  /// In en, this message translates to:
  /// **'Generate Comic'**
  String get editDraftGenerateComic;

  /// No description provided for @editDraftSelectOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Select Outstanding Draft'**
  String get editDraftSelectOutstanding;

  /// No description provided for @editDraftComicNumber.
  ///
  /// In en, this message translates to:
  /// **'Comic #{id}'**
  String editDraftComicNumber(Object id);

  /// No description provided for @editDraftLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'AI is creating your story idea, please wait a moment, it takes 1-2 minutes'**
  String get editDraftLoadingMessage;

  /// No description provided for @editDraftScriptFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create script: Your story topic contains sensitive content or violates policy.'**
  String get editDraftScriptFailed;

  /// No description provided for @editDraftStoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Story created successfully!'**
  String get editDraftStoryCreated;

  /// No description provided for @editDraftComicCreating.
  ///
  /// In en, this message translates to:
  /// **'⏳ Comic is being created... AI is creating the comic (images). Please wait...'**
  String get editDraftComicCreating;

  /// No description provided for @editDraftSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save changes: {error}'**
  String editDraftSaveFailed(Object error);

  /// No description provided for @editDraftPanelLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load panels: {error}'**
  String editDraftPanelLoadFailed(Object error);

  /// No description provided for @editDraftTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get editDraftTryAgain;

  /// No description provided for @comicDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get comicDetailTitle;

  /// No description provided for @comicDetailSynopsis.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String get comicDetailSynopsis;

  /// No description provided for @comicDetailGenre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get comicDetailGenre;

  /// No description provided for @comicDetailRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get comicDetailRelease;

  /// No description provided for @comicDetailCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get comicDetailCreator;

  /// No description provided for @comicDetailSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get comicDetailSeeMore;

  /// No description provided for @comicDetailSeeLess.
  ///
  /// In en, this message translates to:
  /// **'See less'**
  String get comicDetailSeeLess;

  /// No description provided for @comicDetailAddComment.
  ///
  /// In en, this message translates to:
  /// **'Add Comment...'**
  String get comicDetailAddComment;

  /// No description provided for @comicDetailNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet for this comic'**
  String get comicDetailNoComments;

  /// No description provided for @creditUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Token Usage'**
  String get creditUsageTitle;

  /// No description provided for @creditUsageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here is a list of Token usage for reference and feature selection that you can choose:'**
  String get creditUsageSubtitle;

  /// No description provided for @creditCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Credit'**
  String get creditCurrentBalance;

  /// No description provided for @creditTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get creditTopUp;

  /// No description provided for @creditReadWatch.
  ///
  /// In en, this message translates to:
  /// **'Read/Watch comic'**
  String get creditReadWatch;

  /// No description provided for @creditDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF comic'**
  String get creditDownloadPdf;

  /// No description provided for @creditDownloadMp4.
  ///
  /// In en, this message translates to:
  /// **'Download MP4 comic'**
  String get creditDownloadMp4;

  /// No description provided for @creditRemoveWatermark.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Logo (15 Token)'**
  String get creditRemoveWatermark;

  /// No description provided for @creditPrintHd.
  ///
  /// In en, this message translates to:
  /// **'Print HD comic'**
  String get creditPrintHd;

  /// No description provided for @creditPrintSouvenir.
  ///
  /// In en, this message translates to:
  /// **'Print souvenir comic'**
  String get creditPrintSouvenir;

  /// No description provided for @creditBadgeActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get creditBadgeActive;

  /// No description provided for @creditInsufficientTopUp.
  ///
  /// In en, this message translates to:
  /// **'Insufficient tokens, please Top Up.'**
  String get creditInsufficientTopUp;

  /// No description provided for @creditComicNotFound.
  ///
  /// In en, this message translates to:
  /// **'Comic data not found.'**
  String get creditComicNotFound;

  /// No description provided for @creditVideoNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Video not available for this comic.'**
  String get creditVideoNotAvailable;

  /// No description provided for @creditStoragePermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Storage permission is required to save {type}.'**
  String creditStoragePermissionRequired(Object type);

  /// No description provided for @creditDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Download successful! File saved in Download folder'**
  String get creditDownloadSuccess;

  /// No description provided for @creditProcessingError.
  ///
  /// In en, this message translates to:
  /// **'Processing failed: {error}'**
  String creditProcessingError(Object error);

  /// No description provided for @creditSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get creditSessionExpired;

  /// No description provided for @creditWatermarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Watermark removed successfully!'**
  String get creditWatermarkRemoved;

  /// No description provided for @creditPanelDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to retrieve comic panel data.'**
  String get creditPanelDataFailed;

  /// No description provided for @creditNoImagesToDownload.
  ///
  /// In en, this message translates to:
  /// **'No images to download.'**
  String get creditNoImagesToDownload;

  /// No description provided for @creditDownloadingVideo.
  ///
  /// In en, this message translates to:
  /// **'Downloading video via server...'**
  String get creditDownloadingVideo;

  /// No description provided for @creditDownloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading: {percent}%'**
  String creditDownloadingProgress(Object percent);

  /// No description provided for @creditProcessingTransaction.
  ///
  /// In en, this message translates to:
  /// **'Processing transaction...'**
  String get creditProcessingTransaction;

  /// No description provided for @creditStartingPdfGeneration.
  ///
  /// In en, this message translates to:
  /// **'Starting PDF generation...'**
  String get creditStartingPdfGeneration;

  /// No description provided for @creditProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get creditProcessing;

  /// No description provided for @creditSystemError.
  ///
  /// In en, this message translates to:
  /// **'System error occurred: {error}'**
  String creditSystemError(Object error);

  /// No description provided for @notifCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'{userName} commented on comic {comicTitle}'**
  String notifCommentTitle(String userName, String comicTitle);

  /// No description provided for @notifLikeFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'First like! Someone liked your comic'**
  String get notifLikeFirstTitle;

  /// No description provided for @notifLikeFirstMessage.
  ///
  /// In en, this message translates to:
  /// **'Great, {comicTitle} is liked by 1 person'**
  String notifLikeFirstMessage(String comicTitle);

  /// No description provided for @notifLikeMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Awesome, comic {comicTitle} has many fans'**
  String notifLikeMilestoneTitle(Object comicTitle);

  /// No description provided for @notifLikeMilestoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Great, {comicTitle} is liked by {count} people'**
  String notifLikeMilestoneMessage(String comicTitle, int count);

  /// No description provided for @notifShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Cool, someone shared your comic'**
  String get notifShareTitle;

  /// No description provided for @notifShareMessage.
  ///
  /// In en, this message translates to:
  /// **'{userName} shared comic {comicTitle}'**
  String notifShareMessage(String userName, String comicTitle);

  /// No description provided for @notifCommissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission Received'**
  String get notifCommissionTitle;

  /// No description provided for @notifCommissionDownloadMessage.
  ///
  /// In en, this message translates to:
  /// **'Someone downloaded your comic video. Yay you got commission!'**
  String get notifCommissionDownloadMessage;

  /// No description provided for @notifCommissionPrintMessage.
  ///
  /// In en, this message translates to:
  /// **'Someone printed HD comic from your work. Congratulations!'**
  String get notifCommissionPrintMessage;

  /// No description provided for @notifCommissionReadMessage.
  ///
  /// In en, this message translates to:
  /// **'Someone read/played your comic (via Service). Yay!'**
  String get notifCommissionReadMessage;

  /// No description provided for @notifCommissionDownloadPdfMessage.
  ///
  /// In en, this message translates to:
  /// **'Someone downloaded your comic PDF. Hooray!'**
  String get notifCommissionDownloadPdfMessage;

  /// No description provided for @notifTopupSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Topup Success! 🎉'**
  String get notifTopupSuccessTitle;

  /// No description provided for @notifTopupSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Basic purchase of {credits} credits was successful.'**
  String notifTopupSuccessMessage(String credits);

  /// No description provided for @notifComicFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Comic Finished'**
  String get notifComicFinishedTitle;

  /// No description provided for @notifComicFinishedMessage.
  ///
  /// In en, this message translates to:
  /// **'Comic \'{comicTitle}\' is finished, let\'s see your creation!'**
  String notifComicFinishedMessage(String comicTitle);

  /// No description provided for @notifRequestComicTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone requested comic \'{comicTitle}\''**
  String notifRequestComicTitle(String comicTitle);

  /// No description provided for @notifRequestComicMessage.
  ///
  /// In en, this message translates to:
  /// **'Title: {comicTitle}\nName: {userName}\nPhone: {phone}\nAddress: {address}\nNote: {note}'**
  String notifRequestComicMessage(
    String comicTitle,
    String userName,
    String phone,
    String address,
    String note,
  );

  /// No description provided for @notifSouvenirTitle.
  ///
  /// In en, this message translates to:
  /// **'Yay, you got {token} tokens'**
  String notifSouvenirTitle(String token);

  /// No description provided for @notifSouvenirMessage.
  ///
  /// In en, this message translates to:
  /// **'Someone ordered a souvenir comic from your story 🎁'**
  String get notifSouvenirMessage;

  /// No description provided for @notifWithdrawalTitle.
  ///
  /// In en, this message translates to:
  /// **'Token Withdrawal Request'**
  String get notifWithdrawalTitle;

  /// No description provided for @notifWithdrawalMessage.
  ///
  /// In en, this message translates to:
  /// **'Your token withdrawal request of {token} tokens (≈ {rupiah}) is being processed.'**
  String notifWithdrawalMessage(String token, String rupiah);

  /// No description provided for @notifFriendJoinedTitle.
  ///
  /// In en, this message translates to:
  /// **'Friend Joined'**
  String get notifFriendJoinedTitle;

  /// No description provided for @notifFriendJoinedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your friend {userName} successfully joined using your referral code!'**
  String notifFriendJoinedMessage(String userName);

  /// No description provided for @notifReadCommissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Yay! You got {token} token because your comic {comicTitle} was read/watched.'**
  String notifReadCommissionMessage(String token, String comicTitle);

  /// No description provided for @notifWithdrawalProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'Token withdrawal request is in progress and will be processed in approximately 24 hours. If there are any issues, do not hesitate to contact our support team.'**
  String get notifWithdrawalProcessingMessage;

  /// No description provided for @notifTopupSuccessAltTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Up successful, continue creating your best work'**
  String get notifTopupSuccessAltTitle;

  /// No description provided for @notifTopupSuccessAltMessage.
  ///
  /// In en, this message translates to:
  /// **'Hooray, you successfully Topped Up {token} tokens, now you can create as much as you want'**
  String notifTopupSuccessAltMessage(String token);

  /// No description provided for @loadingHdMessage1.
  ///
  /// In en, this message translates to:
  /// **'Processing, wait 10-15 minutes to make the image result smoother...'**
  String get loadingHdMessage1;

  /// No description provided for @loadingHdMessage2.
  ///
  /// In en, this message translates to:
  /// **'Processing, if you exit the token will still be lost and HD pdf printing will fail..'**
  String get loadingHdMessage2;

  /// No description provided for @loadingHdMessage3.
  ///
  /// In en, this message translates to:
  /// **'We are improving image resolution for maximum print results...'**
  String get loadingHdMessage3;

  /// No description provided for @loadingHdMessage4.
  ///
  /// In en, this message translates to:
  /// **'Please be patient, HD quality requires extra processing time...'**
  String get loadingHdMessage4;

  /// No description provided for @loadingHdMessage5.
  ///
  /// In en, this message translates to:
  /// **'This process ensures every comic detail looks sharp when printed...'**
  String get loadingHdMessage5;

  /// No description provided for @loadingHdMessage6.
  ///
  /// In en, this message translates to:
  /// **'Almost there! We are arranging pages and compressing documents...'**
  String get loadingHdMessage6;

  /// No description provided for @loadingHdMessage7.
  ///
  /// In en, this message translates to:
  /// **'Thank you for waiting, compiling many high-quality images takes time...'**
  String get loadingHdMessage7;

  /// No description provided for @loadingHdMessage8.
  ///
  /// In en, this message translates to:
  /// **'Don\'t close the app, PDF is being assembled for offline reading...'**
  String get loadingHdMessage8;

  /// No description provided for @loadingHdMessage9.
  ///
  /// In en, this message translates to:
  /// **'Almost done! Preparing save dialog for you...'**
  String get loadingHdMessage9;

  /// No description provided for @loadingStandardMessage1.
  ///
  /// In en, this message translates to:
  /// **'Processing, please wait 2-3 minutes...'**
  String get loadingStandardMessage1;

  /// No description provided for @loadingStandardMessage2.
  ///
  /// In en, this message translates to:
  /// **'Please be patient, downloading images...'**
  String get loadingStandardMessage2;

  /// No description provided for @loadingStandardMessage3.
  ///
  /// In en, this message translates to:
  /// **'Arranging PDF pages...'**
  String get loadingStandardMessage3;

  /// No description provided for @loadingStandardMessage4.
  ///
  /// In en, this message translates to:
  /// **'Thank you for waiting...'**
  String get loadingStandardMessage4;

  /// No description provided for @loadingStandardMessage5.
  ///
  /// In en, this message translates to:
  /// **'Almost done! Preparing document...'**
  String get loadingStandardMessage5;

  /// No description provided for @storyContentWarning.
  ///
  /// In en, this message translates to:
  /// **'Ensure your story involves no Sexual content, Extreme Violence, or Hate Speech. AI will automatically reject such stories.'**
  String get storyContentWarning;

  /// No description provided for @profilePremiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium Active'**
  String get profilePremiumActive;

  /// No description provided for @profilePremiumInactive.
  ///
  /// In en, this message translates to:
  /// **'Premium Inactive'**
  String get profilePremiumInactive;

  /// No description provided for @profileWatermarkRemovalsLeft.
  ///
  /// In en, this message translates to:
  /// **'watermark removals left'**
  String get profileWatermarkRemovalsLeft;

  /// No description provided for @profileNoWatermarkRemovals.
  ///
  /// In en, this message translates to:
  /// **'No watermark removals remaining'**
  String get profileNoWatermarkRemovals;

  /// No description provided for @profileUpgradePremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get profileUpgradePremium;

  /// No description provided for @profileRenewPremium.
  ///
  /// In en, this message translates to:
  /// **'Renew Premium'**
  String get profileRenewPremium;

  /// No description provided for @profileSponsorWatermark.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Watermark'**
  String get profileSponsorWatermark;

  /// No description provided for @profileRemoveSponsorWatermark.
  ///
  /// In en, this message translates to:
  /// **'Remove Watermark'**
  String get profileRemoveSponsorWatermark;

  /// No description provided for @adminAddSponsor.
  ///
  /// In en, this message translates to:
  /// **'Add Sponsor'**
  String get adminAddSponsor;

  /// No description provided for @adminManageSponsors.
  ///
  /// In en, this message translates to:
  /// **'Manage Sponsors'**
  String get adminManageSponsors;

  /// No description provided for @adminSponsorName.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Name'**
  String get adminSponsorName;

  /// No description provided for @adminSponsorUrl.
  ///
  /// In en, this message translates to:
  /// **'Sponsor URL'**
  String get adminSponsorUrl;

  /// No description provided for @adminUploadLogo.
  ///
  /// In en, this message translates to:
  /// **'Upload Logo'**
  String get adminUploadLogo;

  /// No description provided for @adminSponsorActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminSponsorActive;

  /// No description provided for @adminSponsorDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get adminSponsorDeactivate;

  /// No description provided for @profilePremiumBenefits.
  ///
  /// In en, this message translates to:
  /// **'Premium Benefits'**
  String get profilePremiumBenefits;

  /// No description provided for @profileWatermarkRemoval10Times.
  ///
  /// In en, this message translates to:
  /// **'Remove watermarks up to 10 times per month'**
  String get profileWatermarkRemoval10Times;

  /// No description provided for @profilePremiumNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'Premium subscription does not expire'**
  String get profilePremiumNoExpiry;

  /// No description provided for @profileSelectPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Select Payment Method'**
  String get profileSelectPaymentMethod;

  /// No description provided for @profileMultiplePaymentOptions.
  ///
  /// In en, this message translates to:
  /// **'Multiple payment options available'**
  String get profileMultiplePaymentOptions;

  /// No description provided for @profileManualTransfer.
  ///
  /// In en, this message translates to:
  /// **'Manual Bank Transfer'**
  String get profileManualTransfer;

  /// No description provided for @profileContactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Contact admin for details'**
  String get profileContactAdmin;

  /// No description provided for @profilePremiumActivated.
  ///
  /// In en, this message translates to:
  /// **'Premium Activated!'**
  String get profilePremiumActivated;

  /// No description provided for @profilePremiumActivatedDesc.
  ///
  /// In en, this message translates to:
  /// **'Your premium subscription is now active. Enjoy all premium benefits!'**
  String get profilePremiumActivatedDesc;

  /// No description provided for @commonOK.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOK;

  /// No description provided for @notifReferralCommissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Hooray, you got {token} token commission from your referral friend'**
  String notifReferralCommissionTitle(String token);

  /// No description provided for @notifReferralCommissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Your friend {friendName} made their first Top Up. Yay you got {token} token'**
  String notifReferralCommissionMessage(String friendName, String token);

  /// No description provided for @commissionReferralDescription.
  ///
  /// In en, this message translates to:
  /// **'You got {token} token commission from your referral friend'**
  String commissionReferralDescription(String token);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
