import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[Locale('id')];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'Pranata'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In id, this message translates to:
  /// **'Bantuan Hukum Terbuka & Ramah'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navChat.
  ///
  /// In id, this message translates to:
  /// **'Tanya AI'**
  String get navChat;

  /// No description provided for @navScan.
  ///
  /// In id, this message translates to:
  /// **'Cek Surat'**
  String get navScan;

  /// No description provided for @navLetters.
  ///
  /// In id, this message translates to:
  /// **'Buat Surat'**
  String get navLetters;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @homeHeroBadge.
  ///
  /// In id, this message translates to:
  /// **'Bantuan Hukum Terbuka & Ramah'**
  String get homeHeroBadge;

  /// No description provided for @homeHeroTitle.
  ///
  /// In id, this message translates to:
  /// **'Halo Warga, Apa yang Sedang Membebani Pikiran Anda?'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroDescription.
  ///
  /// In id, this message translates to:
  /// **'Semua orang berhak mengerti hukum tanpa rasa takut dan tanpa biaya mahal. Kami temani langkah Anda.'**
  String get homeHeroDescription;

  /// No description provided for @homeServicesTitle.
  ///
  /// In id, this message translates to:
  /// **'Layanan Bantuan Terbuka'**
  String get homeServicesTitle;

  /// No description provided for @homeLetterServiceTitle.
  ///
  /// In id, this message translates to:
  /// **'Bikin Surat Laporan'**
  String get homeLetterServiceTitle;

  /// No description provided for @homeLetterServiceDescription.
  ///
  /// In id, this message translates to:
  /// **'Format aduan resmi, panduan isi mudah'**
  String get homeLetterServiceDescription;

  /// No description provided for @homeScanServiceTitle.
  ///
  /// In id, this message translates to:
  /// **'Cek & Foto Surat'**
  String get homeScanServiceTitle;

  /// No description provided for @homeScanServiceDescription.
  ///
  /// In id, this message translates to:
  /// **'Analisis pasal & cek potensi jebakan'**
  String get homeScanServiceDescription;

  /// No description provided for @homeChatServiceTitle.
  ///
  /// In id, this message translates to:
  /// **'Tanya Hukum Santai'**
  String get homeChatServiceTitle;

  /// No description provided for @homeChatServiceDescription.
  ///
  /// In id, this message translates to:
  /// **'Ubah pasal rumit jadi obrolan santai & solusi cepat'**
  String get homeChatServiceDescription;

  /// No description provided for @homeStartAction.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get homeStartAction;

  /// No description provided for @homeCompanionLabel.
  ///
  /// In id, this message translates to:
  /// **'Pendampingan Warga'**
  String get homeCompanionLabel;

  /// No description provided for @homeCompanionTitle.
  ///
  /// In id, this message translates to:
  /// **'Hak Anda Sama di Hadapan Hukum'**
  String get homeCompanionTitle;

  /// No description provided for @homeCompanionDescription.
  ///
  /// In id, this message translates to:
  /// **'Jangan biarkan oknum menakut-nakuti Anda dengan ancaman pasal palsu.'**
  String get homeCompanionDescription;

  /// No description provided for @homeCasesTitle.
  ///
  /// In id, this message translates to:
  /// **'Masalah yang Sering Dialami'**
  String get homeCasesTitle;

  /// No description provided for @homeFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Masalah'**
  String get homeFilterAll;

  /// No description provided for @homeFilterDebt.
  ///
  /// In id, this message translates to:
  /// **'Pinjol & Utang'**
  String get homeFilterDebt;

  /// No description provided for @homeFilterWork.
  ///
  /// In id, this message translates to:
  /// **'Kerja & Gaji'**
  String get homeFilterWork;

  /// No description provided for @homeFilterLand.
  ///
  /// In id, this message translates to:
  /// **'Agraria & Waris'**
  String get homeFilterLand;

  /// No description provided for @homeFilterScam.
  ///
  /// In id, this message translates to:
  /// **'Penipuan Digital'**
  String get homeFilterScam;

  /// No description provided for @homeReadSolution.
  ///
  /// In id, this message translates to:
  /// **'Baca Solusi'**
  String get homeReadSolution;

  /// No description provided for @homeEmptyCases.
  ///
  /// In id, this message translates to:
  /// **'Belum ada masalah untuk kategori ini.'**
  String get homeEmptyCases;

  /// No description provided for @homeLoadError.
  ///
  /// In id, this message translates to:
  /// **'Konten belum dapat dimuat.'**
  String get homeLoadError;

  /// No description provided for @homeRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get homeRetry;

  /// No description provided for @homeNoteTitle.
  ///
  /// In id, this message translates to:
  /// **'Catatan Penuh Kebaikan dari Tim Keadilan Terbuka'**
  String get homeNoteTitle;

  /// No description provided for @homeNoteDescription.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi ini dibuat khusus untuk mempermudah pemahaman awal masalah hukum Anda secara mandiri. Kami meringankan beban pikiran Anda dengan pengetahuan dasar yang benar.'**
  String get homeNoteDescription;

  /// No description provided for @homeDisclaimer.
  ///
  /// In id, this message translates to:
  /// **'Untuk proses persidangan resmi di pengadilan, gunakan bantuan advokat resmi dari LBH terakreditasi.'**
  String get homeDisclaimer;

  /// No description provided for @placeholderDescription.
  ///
  /// In id, this message translates to:
  /// **'Fitur ini sedang disiapkan.'**
  String get placeholderDescription;

  /// No description provided for @caseDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Masalah'**
  String get caseDetailTitle;

  /// No description provided for @caseDetailAskAi.
  ///
  /// In id, this message translates to:
  /// **'Tanya AI soal ini'**
  String get caseDetailAskAi;

  /// No description provided for @caseDetailMakeLetter.
  ///
  /// In id, this message translates to:
  /// **'Buat surat terkait'**
  String get caseDetailMakeLetter;

  /// No description provided for @legalDisclaimerShort.
  ///
  /// In id, this message translates to:
  /// **'Informasi ini adalah panduan dan pemahaman awal, bukan nasihat hukum profesional. Hasil AI bisa keliru — mohon periksa kembali melalui sumber resmi atau advokat/LBH.'**
  String get legalDisclaimerShort;

  /// No description provided for @back.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get back;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In id, this message translates to:
  /// **'Selamat Datang di Pranata!'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In id, this message translates to:
  /// **'Anda kebingungan dengan cara kerja hukum di Indonesia? Ayo masuk aplikasi untuk memulai memahaminya!'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingHelpTitle.
  ///
  /// In id, this message translates to:
  /// **'Jangan pusing, ada kami!'**
  String get onboardingHelpTitle;

  /// No description provided for @onboardingHelpBody.
  ///
  /// In id, this message translates to:
  /// **'Kami bisa membantu Anda untuk membuat surat resmi serta menganalisis surat yang sudah ada!'**
  String get onboardingHelpBody;

  /// No description provided for @onboardingLawTitle.
  ///
  /// In id, this message translates to:
  /// **'Pahami hukum Indonesia'**
  String get onboardingLawTitle;

  /// No description provided for @onboardingLawBody.
  ///
  /// In id, this message translates to:
  /// **'Gunakan chatbot AI kami untuk memahami lebih lanjut mengenai hukum - hukum di Indonesia!'**
  String get onboardingLawBody;

  /// No description provided for @skip.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get next;

  /// No description provided for @createAccount.
  ///
  /// In id, this message translates to:
  /// **'Buat Akun'**
  String get createAccount;

  /// No description provided for @alreadyAccount.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun?'**
  String get alreadyAccount;

  /// No description provided for @loginLink.
  ///
  /// In id, this message translates to:
  /// **'Masuk Akun!'**
  String get loginLink;

  /// No description provided for @loginTitle.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun?\nAyo masuk ke aplikasi!'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun?\nAyo daftarkan sekarang!'**
  String get registerTitle;

  /// No description provided for @email.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @name.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get name;

  /// No description provided for @password.
  ///
  /// In id, this message translates to:
  /// **'Kata Sandi'**
  String get password;

  /// No description provided for @enterEmail.
  ///
  /// In id, this message translates to:
  /// **'Masukkan Email Anda'**
  String get enterEmail;

  /// No description provided for @enterName.
  ///
  /// In id, this message translates to:
  /// **'Masukkan Nama Anda'**
  String get enterName;

  /// No description provided for @enterPassword.
  ///
  /// In id, this message translates to:
  /// **'Masukkan Kata Sandi Anda'**
  String get enterPassword;

  /// No description provided for @rememberMe.
  ///
  /// In id, this message translates to:
  /// **'Ingat Saya'**
  String get rememberMe;

  /// No description provided for @changePassword.
  ///
  /// In id, this message translates to:
  /// **'Ganti Kata Sandi'**
  String get changePassword;

  /// No description provided for @login.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get login;

  /// No description provided for @or.
  ///
  /// In id, this message translates to:
  /// **'Atau'**
  String get or;

  /// No description provided for @noAccount.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun?'**
  String get noAccount;

  /// No description provided for @registerNow.
  ///
  /// In id, this message translates to:
  /// **'Daftar Sekarang!'**
  String get registerNow;

  /// No description provided for @changePasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Ganti Kata Sandi'**
  String get changePasswordTitle;

  /// No description provided for @oldPassword.
  ///
  /// In id, this message translates to:
  /// **'Kata Sandi Lama'**
  String get oldPassword;

  /// No description provided for @newPassword.
  ///
  /// In id, this message translates to:
  /// **'Kata Sandi Baru'**
  String get newPassword;

  /// No description provided for @repeatNewPassword.
  ///
  /// In id, this message translates to:
  /// **'Ulangi Kata Sandi Baru'**
  String get repeatNewPassword;

  /// No description provided for @enterOldPassword.
  ///
  /// In id, this message translates to:
  /// **'Masukkan Kata Sandi Lama Anda'**
  String get enterOldPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In id, this message translates to:
  /// **'Masukkan Kata Sandi Baru Anda'**
  String get enterNewPassword;

  /// No description provided for @saveNewPassword.
  ///
  /// In id, this message translates to:
  /// **'Simpan Kata Sandi Baru'**
  String get saveNewPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi berhasil diganti. Silakan masuk kembali.'**
  String get passwordChanged;

  /// No description provided for @invalidForm.
  ///
  /// In id, this message translates to:
  /// **'Periksa kembali data yang Anda masukkan.'**
  String get invalidForm;

  /// No description provided for @passwordMismatch.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi baru belum sama.'**
  String get passwordMismatch;

  /// No description provided for @passwordSame.
  ///
  /// In id, this message translates to:
  /// **'Gunakan kata sandi baru yang berbeda.'**
  String get passwordSame;

  /// No description provided for @authMockHint.
  ///
  /// In id, this message translates to:
  /// **'Mode demo: gunakan data apa saja yang valid.'**
  String get authMockHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
