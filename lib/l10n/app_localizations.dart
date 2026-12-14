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

  /// No description provided for @letterBadge.
  ///
  /// In id, this message translates to:
  /// **'100% Gratis • Format Surat Resmi'**
  String get letterBadge;

  /// No description provided for @letterHeroTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat Surat Resmi Tanpa Pusing Format & Bahasa Hukum'**
  String get letterHeroTitle;

  /// No description provided for @letterHeroBody.
  ///
  /// In id, this message translates to:
  /// **'Cukup isi formulir singkat 4 pertanyaan, surat langsung jadi dan siap dicetak.'**
  String get letterHeroBody;

  /// No description provided for @letterBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Informasi Bantuan Hukum'**
  String get letterBannerTitle;

  /// No description provided for @letterBannerBody.
  ///
  /// In id, this message translates to:
  /// **'Posbakum dapat menjadi tempat untuk menanyakan pilihan bantuan hukum. Syarat dan layanan dapat berbeda di tiap daerah.'**
  String get letterBannerBody;

  /// No description provided for @letterChooseType.
  ///
  /// In id, this message translates to:
  /// **'Pilih Jenis Surat'**
  String get letterChooseType;

  /// No description provided for @letterSwipe.
  ///
  /// In id, this message translates to:
  /// **'Geser pilihan'**
  String get letterSwipe;

  /// No description provided for @letterTypePosbakum.
  ///
  /// In id, this message translates to:
  /// **'Permohonan Pengacara Gratis (Posbakum)'**
  String get letterTypePosbakum;

  /// No description provided for @letterTypePosbakumSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Format resmi Pengadilan Negeri / LBH'**
  String get letterTypePosbakumSubtitle;

  /// No description provided for @letterTypePosbakumDescription.
  ///
  /// In id, this message translates to:
  /// **'Digunakan saat menghadapi panggilan polisi, gugatan sidang, atau sengketa dan tidak memiliki biaya pengacara.'**
  String get letterTypePosbakumDescription;

  /// No description provided for @letterTypeSalary.
  ///
  /// In id, this message translates to:
  /// **'Pengaduan Pemotongan Gaji / PHK'**
  String get letterTypeSalary;

  /// No description provided for @letterTypeSalarySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tujuan Pimpinan Perusahaan & Disnaker'**
  String get letterTypeSalarySubtitle;

  /// No description provided for @letterTypeSalaryDescription.
  ///
  /// In id, this message translates to:
  /// **'Untuk menyampaikan masalah pemotongan gaji atau PHK kepada pihak terkait.'**
  String get letterTypeSalaryDescription;

  /// No description provided for @letterTypeLoan.
  ///
  /// In id, this message translates to:
  /// **'Penolakan Penagihan Ilegal Pinjol'**
  String get letterTypeLoan;

  /// No description provided for @letterTypeLoanSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Merujuk UU PDP & Aturan Resmi POJK'**
  String get letterTypeLoanSubtitle;

  /// No description provided for @letterTypeLoanDescription.
  ///
  /// In id, this message translates to:
  /// **'Untuk mencatat keberatan atas cara penagihan. Isi template ini masih berupa draf.'**
  String get letterTypeLoanDescription;

  /// No description provided for @letterTypeFamily.
  ///
  /// In id, this message translates to:
  /// **'Surat Kuasa Dokumen Keluarga'**
  String get letterTypeFamily;

  /// No description provided for @letterTypeFamilySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Format bermeterai untuk urusan sipil'**
  String get letterTypeFamilySubtitle;

  /// No description provided for @letterTypeFamilyDescription.
  ///
  /// In id, this message translates to:
  /// **'Untuk memberi kuasa pengurusan dokumen keluarga kepada orang yang Anda percaya.'**
  String get letterTypeFamilyDescription;

  /// No description provided for @letterTypeBipartite.
  ///
  /// In id, this message translates to:
  /// **'Surat Undangan Perundingan (Bipartit)'**
  String get letterTypeBipartite;

  /// No description provided for @letterTypeBipartiteSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ajak pihak terkait berunding lebih dulu'**
  String get letterTypeBipartiteSubtitle;

  /// No description provided for @letterTypeBipartiteDescription.
  ///
  /// In id, this message translates to:
  /// **'Gunakan sebagai langkah pertama untuk mengajak pihak lain berunding secara damai sebelum menempuh jalur lain, misalnya perusahaan, pemilik tanah, atau pihak yang berselisih dengan Anda. Cocok saat masalahnya masih bisa dibicarakan.'**
  String get letterTypeBipartiteDescription;

  /// No description provided for @letterStep1Title.
  ///
  /// In id, this message translates to:
  /// **'Data Diri & Cerita Masalah'**
  String get letterStep1Title;

  /// No description provided for @letterStep1Help.
  ///
  /// In id, this message translates to:
  /// **'Jangan panik, ceritakan dengan tenang agar kami bisa membantu Anda!'**
  String get letterStep1Help;

  /// No description provided for @letterName.
  ///
  /// In id, this message translates to:
  /// **'Nama Lengkap (Sesuai KTP)'**
  String get letterName;

  /// No description provided for @letterPhone.
  ///
  /// In id, this message translates to:
  /// **'Nomor WhatsApp / HP yang Aktif'**
  String get letterPhone;

  /// No description provided for @letterStory.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan Masalah Anda Secara Singkat'**
  String get letterStory;

  /// No description provided for @letterNameExample.
  ///
  /// In id, this message translates to:
  /// **'Siti Rahmawati'**
  String get letterNameExample;

  /// No description provided for @letterPhoneExample.
  ///
  /// In id, this message translates to:
  /// **'085712349876'**
  String get letterPhoneExample;

  /// No description provided for @letterStoryExample.
  ///
  /// In id, this message translates to:
  /// **'Saya pedagang kaki lima di pasar kemis. Kemarin barang dagangan disita tanpa surat tugas resmi dan diminta tebusan 2 juta rupiah oleh oknum. Saya butuh bantuan'**
  String get letterStoryExample;

  /// No description provided for @letterSktmQuestion.
  ///
  /// In id, this message translates to:
  /// **'Apakah Anda memiliki SKTM dari Kelurahan?'**
  String get letterSktmQuestion;

  /// No description provided for @letterSktmHelper.
  ///
  /// In id, this message translates to:
  /// **'SKTM dapat diminta sebagai salah satu dokumen pendukung. Persyaratan dapat berbeda di tiap Posbakum.'**
  String get letterSktmHelper;

  /// No description provided for @letterSktmYes.
  ///
  /// In id, this message translates to:
  /// **'Sudah Punya SKTM'**
  String get letterSktmYes;

  /// No description provided for @letterSktmNo.
  ///
  /// In id, this message translates to:
  /// **'Belum Punya / Baru Mau Buat'**
  String get letterSktmNo;

  /// No description provided for @letterSktmHelp.
  ///
  /// In id, this message translates to:
  /// **'Bantu Saya Buat Surat Pengantar RT/RW'**
  String get letterSktmHelp;

  /// No description provided for @letterGuideTitle.
  ///
  /// In id, this message translates to:
  /// **'Panduan Mengurus SKTM di Kelurahan'**
  String get letterGuideTitle;

  /// No description provided for @letterGuideDisclaimer.
  ///
  /// In id, this message translates to:
  /// **'Persyaratan dan biaya dapat berbeda di tiap daerah. Tanyakan kembali ke kelurahan setempat.'**
  String get letterGuideDisclaimer;

  /// No description provided for @letterGuide1Title.
  ///
  /// In id, this message translates to:
  /// **'Surat Pengantar RT & RW'**
  String get letterGuide1Title;

  /// No description provided for @letterGuide1Body.
  ///
  /// In id, this message translates to:
  /// **'Tanyakan kepada RT/RW dokumen pendukung dan surat pengantar yang perlu disiapkan.'**
  String get letterGuide1Body;

  /// No description provided for @letterGuide2Title.
  ///
  /// In id, this message translates to:
  /// **'Bawa ke Kantor Kelurahan'**
  String get letterGuide2Title;

  /// No description provided for @letterGuide2Body.
  ///
  /// In id, this message translates to:
  /// **'Tanyakan kepada kelurahan setempat tentang alur pengajuan SKTM dan dokumen yang dibutuhkan.'**
  String get letterGuide2Body;

  /// No description provided for @letterGuide3Title.
  ///
  /// In id, this message translates to:
  /// **'Lampirkan Bersama Surat Ini'**
  String get letterGuide3Title;

  /// No description provided for @letterGuide3Body.
  ///
  /// In id, this message translates to:
  /// **'Tanyakan kepada Posbakum setempat cara menyerahkan permohonan dan syarat pendampingan.'**
  String get letterGuide3Body;

  /// No description provided for @letterPreviewTitle.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau Draf Surat Otomatis'**
  String get letterPreviewTitle;

  /// No description provided for @letterDraftWarning.
  ///
  /// In id, this message translates to:
  /// **'DRAF — Contoh ini belum ditinjau praktisi hukum dan tidak menjamin diterima oleh instansi tujuan.'**
  String get letterDraftWarning;

  /// No description provided for @letterDraftFooter.
  ///
  /// In id, this message translates to:
  /// **'Draf — rujukan hukum belum diverifikasi'**
  String get letterDraftFooter;

  /// No description provided for @letterPreviewDocumentTitle.
  ///
  /// In id, this message translates to:
  /// **'SURAT PERMOHONAN BANTUAN HUKUM CUMA-CUMA'**
  String get letterPreviewDocumentTitle;

  /// No description provided for @letterDateCity.
  ///
  /// In id, this message translates to:
  /// **'Jakarta'**
  String get letterDateCity;

  /// No description provided for @letterRecipient.
  ///
  /// In id, this message translates to:
  /// **'Kepada Yth.\nKetua Pos Bantuan Hukum (Posbakum)\nPengadilan Negeri Setempat'**
  String get letterRecipient;

  /// No description provided for @letterOpening.
  ///
  /// In id, this message translates to:
  /// **'Saya yang bertanda tangan di bawah ini:'**
  String get letterOpening;

  /// No description provided for @letterStatusEconomy.
  ///
  /// In id, this message translates to:
  /// **'Berpenghasilan Tidak Tetap (Melampirkan SKTM)'**
  String get letterStatusEconomy;

  /// No description provided for @letterRequest.
  ///
  /// In id, this message translates to:
  /// **'Dengan ini memohon penunjukan advokat pendampingan secara cuma-cuma demi terwujudnya keadilan yang seadil-adilnya…'**
  String get letterRequest;

  /// No description provided for @letterNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get letterNameLabel;

  /// No description provided for @letterPhoneLabel.
  ///
  /// In id, this message translates to:
  /// **'No. HP'**
  String get letterPhoneLabel;

  /// No description provided for @letterEconomyLabel.
  ///
  /// In id, this message translates to:
  /// **'Status Ekonomi'**
  String get letterEconomyLabel;

  /// No description provided for @letterSignatureBadge.
  ///
  /// In id, this message translates to:
  /// **'Tinggal Tanda Tangan'**
  String get letterSignatureBadge;

  /// No description provided for @letterContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan & Lihat Surat Siap Unduh →'**
  String get letterContinue;

  /// No description provided for @letterHelpLink.
  ///
  /// In id, this message translates to:
  /// **'Butuh Bantuan Mengisi? Hubungi Pendamping LBH'**
  String get letterHelpLink;

  /// No description provided for @letterStep2Title.
  ///
  /// In id, this message translates to:
  /// **'Detail Tambahan'**
  String get letterStep2Title;

  /// No description provided for @letterStep2Help.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi informasi surat dan kota penulisan.'**
  String get letterStep2Help;

  /// No description provided for @letterCity.
  ///
  /// In id, this message translates to:
  /// **'Kota Surat'**
  String get letterCity;

  /// No description provided for @letterCompany.
  ///
  /// In id, this message translates to:
  /// **'Nama Perusahaan'**
  String get letterCompany;

  /// No description provided for @letterPosition.
  ///
  /// In id, this message translates to:
  /// **'Jabatan Anda'**
  String get letterPosition;

  /// No description provided for @letterDuration.
  ///
  /// In id, this message translates to:
  /// **'Lama Bekerja'**
  String get letterDuration;

  /// No description provided for @letterIncidentType.
  ///
  /// In id, this message translates to:
  /// **'Jenis Masalah'**
  String get letterIncidentType;

  /// No description provided for @letterIncidentDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Kejadian'**
  String get letterIncidentDate;

  /// No description provided for @letterCollector.
  ///
  /// In id, this message translates to:
  /// **'Nama Aplikasi / Penagih'**
  String get letterCollector;

  /// No description provided for @letterCollectionDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Penagihan'**
  String get letterCollectionDate;

  /// No description provided for @letterThreatType.
  ///
  /// In id, this message translates to:
  /// **'Bentuk Penagihan yang Dipermasalahkan'**
  String get letterThreatType;

  /// No description provided for @letterGrantor.
  ///
  /// In id, this message translates to:
  /// **'Nama Pemberi Kuasa'**
  String get letterGrantor;

  /// No description provided for @letterGrantee.
  ///
  /// In id, this message translates to:
  /// **'Nama Penerima Kuasa'**
  String get letterGrantee;

  /// No description provided for @letterPurpose.
  ///
  /// In id, this message translates to:
  /// **'Urusan yang Dikuasakan'**
  String get letterPurpose;

  /// No description provided for @letterRelationship.
  ///
  /// In id, this message translates to:
  /// **'Hubungan Keluarga'**
  String get letterRelationship;

  /// No description provided for @letterLeader.
  ///
  /// In id, this message translates to:
  /// **'Nama Pimpinan Perusahaan'**
  String get letterLeader;

  /// No description provided for @letterMeetingDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal dan Waktu Usulan'**
  String get letterMeetingDate;

  /// No description provided for @letterMeetingPlace.
  ///
  /// In id, this message translates to:
  /// **'Tempat Usulan'**
  String get letterMeetingPlace;

  /// No description provided for @letterStep3Title.
  ///
  /// In id, this message translates to:
  /// **'Periksa & Edit Surat'**
  String get letterStep3Title;

  /// No description provided for @letterStep3Help.
  ///
  /// In id, this message translates to:
  /// **'Baca kembali draf dan sesuaikan bagian yang perlu diperbaiki.'**
  String get letterStep3Help;

  /// No description provided for @letterStep4Title.
  ///
  /// In id, this message translates to:
  /// **'Unduh & Cetak'**
  String get letterStep4Title;

  /// No description provided for @letterStep4Help.
  ///
  /// In id, this message translates to:
  /// **'Simpan atau cetak draf Anda. Periksa kembali sebelum digunakan.'**
  String get letterStep4Help;

  /// No description provided for @letterEditDraft.
  ///
  /// In id, this message translates to:
  /// **'Edit isi surat'**
  String get letterEditDraft;

  /// No description provided for @letterDownloadPdf.
  ///
  /// In id, this message translates to:
  /// **'Unduh PDF'**
  String get letterDownloadPdf;

  /// No description provided for @letterPrint.
  ///
  /// In id, this message translates to:
  /// **'Cetak'**
  String get letterPrint;

  /// Label for sharing a PDF copy.
  String get letterSharePdf;

  /// No description provided for @letterBack.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get letterBack;

  /// No description provided for @letterNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get letterNext;

  /// No description provided for @letterValidation.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi nama (minimal 3 huruf), nomor HP, dan cerita masalah.'**
  String get letterValidation;

  /// No description provided for @letterPhoneValidation.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nomor HP 9–14 angka, diawali 08 atau +62.'**
  String get letterPhoneValidation;

  /// No description provided for @letterSaved.
  ///
  /// In id, this message translates to:
  /// **'Draf tersimpan di perangkat ini.'**
  String get letterSaved;

  /// No description provided for @letterPdfError.
  ///
  /// In id, this message translates to:
  /// **'PDF belum dapat dibuat. Coba lagi.'**
  String get letterPdfError;

  /// No description provided for @letterPdfOutputError.
  ///
  /// In id, this message translates to:
  /// **'PDF belum berhasil diunduh. Draf Anda tetap tersimpan.'**
  String get letterPdfOutputError;

  String get letterDownloadCancelled;

  String get letterSavedDownloads;

  String get letterSavedSelectedLocation;

  String get letterShareOpened;

  String get letterShareError;

  /// No description provided for @letterPrintError.
  ///
  /// In id, this message translates to:
  /// **'Surat belum berhasil dicetak. Draf Anda tetap tersimpan.'**
  String get letterPrintError;

  /// No description provided for @letterPrintCancelled.
  ///
  /// In id, this message translates to:
  /// **'Pencetakan dibatalkan. Draf Anda tetap tersimpan.'**
  String get letterPrintCancelled;

  /// No description provided for @letterDownloadSuccess.
  ///
  /// In id, this message translates to:
  /// **'Surat berhasil diunduh'**
  String get letterDownloadSuccess;

  /// No description provided for @letterPrintSuccess.
  ///
  /// In id, this message translates to:
  /// **'Surat dikirim ke printer'**
  String get letterPrintSuccess;

  /// No description provided for @letterFinish.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get letterFinish;

  /// No description provided for @letterCreateAgain.
  ///
  /// In id, this message translates to:
  /// **'Buat Surat Lagi'**
  String get letterCreateAgain;

  /// No description provided for @letterDraftStatus.
  ///
  /// In id, this message translates to:
  /// **'Draf untuk tinjauan — belum untuk penggunaan resmi.'**
  String get letterDraftStatus;

  /// No description provided for @letterDisclaimer.
  ///
  /// In id, this message translates to:
  /// **'Draf ini dibuat otomatis berdasarkan data yang Anda isi. Periksa kembali isinya sebelum digunakan; sesuaikan bila perlu dengan bantuan LBH/Posbakum.'**
  String get letterDisclaimer;

  /// No description provided for @letterSaving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan…'**
  String get letterSaving;

  /// No description provided for @letterHelpUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Informasi kontak pendamping belum tersedia.'**
  String get letterHelpUnavailable;

  /// No description provided for @letterDraftLoadError.
  ///
  /// In id, this message translates to:
  /// **'Draf belum dapat dimuat. Perubahan baru tetap bisa Anda isi.'**
  String get letterDraftLoadError;

  /// No description provided for @letterSaveError.
  ///
  /// In id, this message translates to:
  /// **'Draf belum berhasil disimpan. Coba lagi.'**
  String get letterSaveError;

  /// No description provided for @letterAuthorityLimits.
  ///
  /// In id, this message translates to:
  /// **'Rincian dan batas kuasa'**
  String get letterAuthorityLimits;

  /// No description provided for @letterAuthorityLimitsHelp.
  ///
  /// In id, this message translates to:
  /// **'Tuliskan apa yang boleh dan tidak boleh dilakukan penerima kuasa.'**
  String get letterAuthorityLimitsHelp;

  /// No description provided for @letterAuthorityLimitsReminder.
  ///
  /// In id, this message translates to:
  /// **'Beberapa urusan bisa mensyaratkan bentuk kuasa tertentu. Tanyakan ke instansi tujuan.'**
  String get letterAuthorityLimitsReminder;

  /// No description provided for @letterAuthorityLimitsValidation.
  ///
  /// In id, this message translates to:
  /// **'Isi rincian dan batas kuasa sebelum melanjutkan.'**
  String get letterAuthorityLimitsValidation;

  /// No description provided for @letterRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get letterRetry;

  /// No description provided for @startupLoadError.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi belum dapat memuat sesi akun. Periksa koneksi atau coba lagi.'**
  String get startupLoadError;

  /// No description provided for @authNetworkError.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi. Periksa internet Anda lalu coba lagi.'**
  String get authNetworkError;

  /// No description provided for @authTimeoutError.
  ///
  /// In id, this message translates to:
  /// **'Layanan belum merespons. Coba lagi sebentar.'**
  String get authTimeoutError;

  /// No description provided for @authServerError.
  ///
  /// In id, this message translates to:
  /// **'Layanan akun sedang bermasalah. Coba lagi nanti.'**
  String get authServerError;

  /// No description provided for @authCredentialsError.
  ///
  /// In id, this message translates to:
  /// **'Email atau kata sandi lama salah.'**
  String get authCredentialsError;

  /// No description provided for @authInvalidCredentialsError.
  ///
  /// In id, this message translates to:
  /// **'Email atau kata sandi salah.'**
  String get authInvalidCredentialsError;

  /// No description provided for @authEmailExistsError.
  ///
  /// In id, this message translates to:
  /// **'Email ini sudah terdaftar. Silakan masuk.'**
  String get authEmailExistsError;

  /// No description provided for @authEmailConfirmationError.
  ///
  /// In id, this message translates to:
  /// **'Akun belum dapat masuk. Pastikan konfirmasi email dimatikan untuk demo.'**
  String get authEmailConfirmationError;

  /// No description provided for @authWeakPasswordError.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi terlalu mudah ditebak. Gunakan minimal 8 karakter.'**
  String get authWeakPasswordError;

  /// No description provided for @authProviderError.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google belum tersedia. Coba lagi nanti.'**
  String get authProviderError;

  /// No description provided for @authUnknownError.
  ///
  /// In id, this message translates to:
  /// **'Akun belum dapat diproses. Periksa data Anda lalu coba lagi.'**
  String get authUnknownError;

  /// No description provided for @authProfileUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Informasi akun tidak tersedia.'**
  String get authProfileUnavailable;

  /// No description provided for @authSignOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get authSignOut;

  /// No description provided for @profileAboutTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang Pranata'**
  String get profileAboutTitle;

  /// No description provided for @profileAboutDisclaimer.
  ///
  /// In id, this message translates to:
  /// **'Pranata membantu Anda memahami masalah hukum secara awal dengan bahasa sederhana. Aplikasi ini tidak menggantikan advokat atau profesional hukum. Untuk proses di pengadilan, sebaiknya Anda didampingi advokat dari LBH terakreditasi atau Pos Bantuan Hukum (Posbakum).'**
  String get profileAboutDisclaimer;

  /// No description provided for @profilePrivacyTitle.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get profilePrivacyTitle;

  /// No description provided for @profilePrivacySummary.
  ///
  /// In id, this message translates to:
  /// **'Nama dan email digunakan untuk akun. Kata sandi ditangani Supabase Auth. Draf surat tersimpan secara lokal di perangkat ini.'**
  String get profilePrivacySummary;

  /// No description provided for @profileDeleteUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun & semua data (belum tersedia)'**
  String get profileDeleteUnavailable;

  /// No description provided for @chatPersonaName.
  ///
  /// In id, this message translates to:
  /// **'Sahabat Keadilan'**
  String get chatPersonaName;

  /// No description provided for @chatPersonaStatus.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Santun & Awam'**
  String get chatPersonaStatus;

  /// No description provided for @chatPersonaDescription.
  ///
  /// In id, this message translates to:
  /// **'Pendamping hukum pribadi. Bebas istilah rumit, langsung solusi.'**
  String get chatPersonaDescription;

  /// No description provided for @chatToday.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get chatToday;

  /// No description provided for @chatQuestionLabel.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan Anda'**
  String get chatQuestionLabel;

  /// No description provided for @chatAnswerLabel.
  ///
  /// In id, this message translates to:
  /// **'Jawaban Sahabat Keadilan'**
  String get chatAnswerLabel;

  /// No description provided for @chatReadStatus.
  ///
  /// In id, this message translates to:
  /// **'Terbaca'**
  String get chatReadStatus;

  /// No description provided for @chatCalculatedStatus.
  ///
  /// In id, this message translates to:
  /// **'Dihitung otomatis'**
  String get chatCalculatedStatus;

  /// No description provided for @chatWelcome.
  ///
  /// In id, this message translates to:
  /// **'Jangan panik ya, Anda tidak sendirian. Mari kita amankan hak Anda langkah demi langkah secara sederhana:'**
  String get chatWelcome;

  /// No description provided for @chatOfferHeading.
  ///
  /// In id, this message translates to:
  /// **'Bantuan Langsung Tanpa Ribet'**
  String get chatOfferHeading;

  /// No description provided for @chatOfferDescription.
  ///
  /// In id, this message translates to:
  /// **'Kami bisa buatkan contoh surat undangan Bipartit dengan informasi yang Anda ceritakan:'**
  String get chatOfferDescription;

  /// No description provided for @chatFeedbackQuestion.
  ///
  /// In id, this message translates to:
  /// **'Apakah penjelasan ini jelas?'**
  String get chatFeedbackQuestion;

  /// No description provided for @chatFeedbackHelpful.
  ///
  /// In id, this message translates to:
  /// **'Penjelasan ini membantu'**
  String get chatFeedbackHelpful;

  /// No description provided for @chatFeedbackNotHelpful.
  ///
  /// In id, this message translates to:
  /// **'Penjelasan ini belum membantu'**
  String get chatFeedbackNotHelpful;

  /// No description provided for @chatFollowUpsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tanyakan lebih lanjut kepada Sahabat Keadilan:'**
  String get chatFollowUpsTitle;

  /// No description provided for @chatInputPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Tanyakan masalah Anda disini'**
  String get chatInputPlaceholder;

  /// No description provided for @chatSend.
  ///
  /// In id, this message translates to:
  /// **'Kirim pertanyaan'**
  String get chatSend;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Ada hal hukum yang ingin Anda tanyakan?'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyDescription.
  ///
  /// In id, this message translates to:
  /// **'Ceritakan dengan singkat. Hindari mengirim nomor identitas atau informasi pribadi yang tidak diperlukan.'**
  String get chatEmptyDescription;

  /// No description provided for @chatExampleOne.
  ///
  /// In id, this message translates to:
  /// **'Saya diminta berhenti bekerja. Apa langkah awal yang aman?'**
  String get chatExampleOne;

  /// No description provided for @chatExampleTwo.
  ///
  /// In id, this message translates to:
  /// **'Penagih menghubungi orang lain. Apa yang sebaiknya saya lakukan?'**
  String get chatExampleTwo;

  /// No description provided for @chatExampleThree.
  ///
  /// In id, this message translates to:
  /// **'Apa yang perlu saya periksa sebelum menandatangani perjanjian?'**
  String get chatExampleThree;

  /// No description provided for @chatTyping.
  ///
  /// In id, this message translates to:
  /// **'Sahabat Keadilan sedang menyiapkan jawaban…'**
  String get chatTyping;

  /// No description provided for @chatLoadingHistory.
  ///
  /// In id, this message translates to:
  /// **'Memuat riwayat percakapan…'**
  String get chatLoadingHistory;

  /// No description provided for @chatSessionFallback.
  ///
  /// In id, this message translates to:
  /// **'Sesi Konsultasi'**
  String get chatSessionFallback;

  /// No description provided for @chatLowConfidence.
  ///
  /// In id, this message translates to:
  /// **'Jawaban ini kurang pasti. Sebaiknya tanyakan kembali kepada LBH atau Posbakum.'**
  String get chatLowConfidence;

  /// No description provided for @chatOutOfScope.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan ini berada di luar topik layanan Tanya AI.'**
  String get chatOutOfScope;

  /// No description provided for @chatFailureNetwork.
  ///
  /// In id, this message translates to:
  /// **'Koneksi terputus. Periksa internet Anda lalu coba lagi.'**
  String get chatFailureNetwork;

  /// No description provided for @chatFailureTimeout.
  ///
  /// In id, this message translates to:
  /// **'Jawaban belum diterima karena proses terlalu lama. Coba lagi.'**
  String get chatFailureTimeout;

  /// No description provided for @chatFailureServer.
  ///
  /// In id, this message translates to:
  /// **'Jawaban belum dapat dimuat. Coba lagi sebentar.'**
  String get chatFailureServer;

  /// No description provided for @chatFailureQuotaUser.
  ///
  /// In id, this message translates to:
  /// **'Batas penggunaan harian Anda sudah tercapai. Silakan coba lagi besok.'**
  String get chatFailureQuotaUser;

  /// No description provided for @chatFailureQuotaGlobal.
  ///
  /// In id, this message translates to:
  /// **'Layanan sedang ramai. Silakan coba lagi nanti.'**
  String get chatFailureQuotaGlobal;

  /// No description provided for @chatFailureBadOutput.
  ///
  /// In id, this message translates to:
  /// **'Jawaban belum dapat diproses dengan baik. Silakan coba lagi.'**
  String get chatFailureBadOutput;

  /// No description provided for @chatRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get chatRetry;

  /// No description provided for @chatDocumentContextFallback.
  ///
  /// In id, this message translates to:
  /// **'Dokumen yang diperiksa'**
  String get chatDocumentContextFallback;

  /// No description provided for @chatRemoveDocumentContext.
  ///
  /// In id, this message translates to:
  /// **'Lepas konteks dokumen'**
  String get chatRemoveDocumentContext;

  /// No description provided for @chatNewDocumentConversation.
  ///
  /// In id, this message translates to:
  /// **'Percakapan baru'**
  String get chatNewDocumentConversation;

  /// No description provided for @chatDocumentQuestionRisk.
  ///
  /// In id, this message translates to:
  /// **'Apa risiko terbesar di surat ini?'**
  String get chatDocumentQuestionRisk;

  /// No description provided for @chatDocumentQuestionAction.
  ///
  /// In id, this message translates to:
  /// **'Apa yang sebaiknya saya lakukan?'**
  String get chatDocumentQuestionAction;

  /// No description provided for @chatDocumentQuestionExplain.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan bagian yang perlu diperhatikan'**
  String get chatDocumentQuestionExplain;

  /// No description provided for @chatHistoryFailure.
  ///
  /// In id, this message translates to:
  /// **'Riwayat percakapan belum dapat dimuat.'**
  String get chatHistoryFailure;

  /// No description provided for @chatTransparencyLead.
  ///
  /// In id, this message translates to:
  /// **'Catatan Transparansi: Jawaban AI disederhanakan dari undang-undang resmi Indonesia'**
  String get chatTransparencyLead;

  /// No description provided for @chatTransparencyTail.
  ///
  /// In id, this message translates to:
  /// **'untuk panduan awal warga. Bukan pengganti penetapan hakim pengadilan.'**
  String get chatTransparencyTail;

  /// No description provided for @letterDiscussionPoints.
  ///
  /// In id, this message translates to:
  /// **'Pokok bahasan perundingan'**
  String get letterDiscussionPoints;

  /// No description provided for @letterDiscussionPointsHelp.
  ///
  /// In id, this message translates to:
  /// **'Tuliskan hal yang ingin dibahas dalam pertemuan.'**
  String get letterDiscussionPointsHelp;

  /// No description provided for @letterDesiredOutcome.
  ///
  /// In id, this message translates to:
  /// **'Hasil yang diharapkan'**
  String get letterDesiredOutcome;

  /// No description provided for @letterDesiredOutcomeHelp.
  ///
  /// In id, this message translates to:
  /// **'Tuliskan penyelesaian yang ingin Anda ajukan atau sepakati.'**
  String get letterDesiredOutcomeHelp;

  /// No description provided for @letterInvitedPartyName.
  ///
  /// In id, this message translates to:
  /// **'Nama pihak yang diundang'**
  String get letterInvitedPartyName;

  /// No description provided for @letterInvitedPartyRole.
  ///
  /// In id, this message translates to:
  /// **'Jabatan atau hubungan dengan pembuat surat (opsional)'**
  String get letterInvitedPartyRole;

  /// No description provided for @letterInvitedPartyRoleHelp.
  ///
  /// In id, this message translates to:
  /// **'Contoh: pimpinan perusahaan, pemilik tanah, atau pihak terkait lainnya.'**
  String get letterInvitedPartyRoleHelp;

  /// No description provided for @letterInvitedPartyRequired.
  ///
  /// In id, this message translates to:
  /// **'Isi nama pihak yang ingin Anda ajak berunding.'**
  String get letterInvitedPartyRequired;

  /// No description provided for @scanBadge.
  ///
  /// In id, this message translates to:
  /// **'Pemeriksa Dokumen Terbuka'**
  String get scanBadge;

  /// No description provided for @scanTitle.
  ///
  /// In id, this message translates to:
  /// **'Pindai & Cek Surat Berbahaya'**
  String get scanTitle;

  /// No description provided for @scanSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Periksa kontrak kerja, surat utang pinjol, atau somasi. Kenali jebakan bahasa hukum rumit secara instan.'**
  String get scanSubtitle;

  /// No description provided for @scanUploadTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto atau Masukkan Surat Anda'**
  String get scanUploadTitle;

  /// No description provided for @scanUploadHelp.
  ///
  /// In id, this message translates to:
  /// **'Pastikan tulisan di lembaran surat terlihat terang, tidak buram, dan mudah terbaca.'**
  String get scanUploadHelp;

  /// No description provided for @scanCameraButton.
  ///
  /// In id, this message translates to:
  /// **'Ambil Foto Surat dengan Ponsel'**
  String get scanCameraButton;

  /// No description provided for @scanPickFileButton.
  ///
  /// In id, this message translates to:
  /// **'Pilih dari Galeri atau File PDF'**
  String get scanPickFileButton;

  /// No description provided for @scanPrivacyNotice.
  ///
  /// In id, this message translates to:
  /// **'Dokumen dikirim ke Google Gemini melalui Pranata untuk dianalisis. Ketentuan layanan gratis Google dapat mengatur penggunaan konten. Tutup data pribadi yang tidak diperlukan sebelum mengunggah.'**
  String get scanPrivacyNotice;

  /// No description provided for @scanConsentTitle.
  ///
  /// In id, this message translates to:
  /// **'Sebelum memeriksa dokumen'**
  String get scanConsentTitle;

  /// No description provided for @scanConsentAction.
  ///
  /// In id, this message translates to:
  /// **'Saya mengerti, lanjutkan'**
  String get scanConsentAction;

  /// No description provided for @scanConsentCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get scanConsentCancel;

  /// No description provided for @scanPermissionCameraTitle.
  ///
  /// In id, this message translates to:
  /// **'Akses kamera'**
  String get scanPermissionCameraTitle;

  /// No description provided for @scanPermissionCameraHelp.
  ///
  /// In id, this message translates to:
  /// **'Kamera hanya dibuka setelah Anda memilih Ambil Foto. Foto sementara dipakai untuk pemeriksaan dan tidak disimpan di riwayat.'**
  String get scanPermissionCameraHelp;

  /// No description provided for @scanPermissionMediaTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih dokumen'**
  String get scanPermissionMediaTitle;

  /// No description provided for @scanPermissionMediaHelp.
  ///
  /// In id, this message translates to:
  /// **'Pranata akan membuka pemilih sistem agar Anda memilih sendiri foto atau PDF. Berkas asli tidak disimpan di riwayat.'**
  String get scanPermissionMediaHelp;

  /// No description provided for @scanPermissionContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get scanPermissionContinue;

  /// No description provided for @scanPermissionDenied.
  ///
  /// In id, this message translates to:
  /// **'Akses tidak diberikan. Anda dapat memilih berkas lewat File Saya atau mencoba lagi melalui pengaturan perangkat.'**
  String get scanPermissionDenied;

  /// No description provided for @scanPickerTitle.
  ///
  /// In id, this message translates to:
  /// **'Ambil Foto dari'**
  String get scanPickerTitle;

  /// No description provided for @scanGallery.
  ///
  /// In id, this message translates to:
  /// **'Galeri'**
  String get scanGallery;

  /// No description provided for @scanDrive.
  ///
  /// In id, this message translates to:
  /// **'Google Drive'**
  String get scanDrive;

  /// No description provided for @scanFiles.
  ///
  /// In id, this message translates to:
  /// **'File Saya'**
  String get scanFiles;

  /// No description provided for @scanRecentTitle.
  ///
  /// In id, this message translates to:
  /// **'Dokumen Terakhir Diperiksa'**
  String get scanRecentTitle;

  /// No description provided for @scanEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada dokumen diperiksa'**
  String get scanEmptyTitle;

  /// No description provided for @scanEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Ambil foto atau pilih PDF untuk melihat ringkasan hal yang perlu Anda periksa.'**
  String get scanEmptyBody;

  /// No description provided for @scanLoadingHistory.
  ///
  /// In id, this message translates to:
  /// **'Memuat riwayat dokumen…'**
  String get scanLoadingHistory;

  /// No description provided for @scanHistoryError.
  ///
  /// In id, this message translates to:
  /// **'Riwayat dokumen belum dapat dimuat.'**
  String get scanHistoryError;

  /// No description provided for @scanRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get scanRetry;

  /// No description provided for @scanAnalyzing.
  ///
  /// In id, this message translates to:
  /// **'Sedang memeriksa dokumen…'**
  String get scanAnalyzing;

  /// No description provided for @scanPreparing.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan berkas dengan aman…'**
  String get scanPreparing;

  /// No description provided for @scanJustNow.
  ///
  /// In id, this message translates to:
  /// **'Baru saja'**
  String get scanJustNow;

  /// No description provided for @scanMinutesAgo.
  ///
  /// In id, this message translates to:
  /// **'{count} menit yang lalu'**
  String scanMinutesAgo(int count);

  /// No description provided for @scanHoursAgo.
  ///
  /// In id, this message translates to:
  /// **'{count} jam yang lalu'**
  String scanHoursAgo(int count);

  /// No description provided for @scanDaysAgo.
  ///
  /// In id, this message translates to:
  /// **'{count} hari yang lalu'**
  String scanDaysAgo(int count);

  /// No description provided for @scanDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai Dianalisis'**
  String get scanDone;

  /// No description provided for @scanCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get scanCategory;

  /// No description provided for @scanIndicators.
  ///
  /// In id, this message translates to:
  /// **'Lampu Indikator Keamanan Dokumen'**
  String get scanIndicators;

  /// No description provided for @scanDangerCount.
  ///
  /// In id, this message translates to:
  /// **'{count} Titik Berbahaya'**
  String scanDangerCount(int count);

  /// No description provided for @scanDanger.
  ///
  /// In id, this message translates to:
  /// **'Berbahaya'**
  String get scanDanger;

  /// No description provided for @scanWarning.
  ///
  /// In id, this message translates to:
  /// **'Perlu diperiksa'**
  String get scanWarning;

  /// No description provided for @scanSafe.
  ///
  /// In id, this message translates to:
  /// **'Tertulis dalam dokumen'**
  String get scanSafe;

  /// No description provided for @scanNoFindings.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada temuan yang dapat ditampilkan. Periksa kembali isi dokumen secara langsung.'**
  String get scanNoFindings;

  /// No description provided for @scanThreeThings.
  ///
  /// In id, this message translates to:
  /// **'3 Hal Pokok yang Wajib Anda Tahu'**
  String get scanThreeThings;

  /// No description provided for @scanEverydayLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Sehari-hari'**
  String get scanEverydayLanguage;

  /// No description provided for @scanRecommendations.
  ///
  /// In id, this message translates to:
  /// **'Rekomendasi Tindakan Kami'**
  String get scanRecommendations;

  /// No description provided for @scanAskAssistant.
  ///
  /// In id, this message translates to:
  /// **'Tanya Asisten AI Mengenai Surat Ini'**
  String get scanAskAssistant;

  /// No description provided for @scanDisclaimer.
  ///
  /// In id, this message translates to:
  /// **'Informasi ini adalah panduan dan pemahaman awal, bukan nasihat hukum profesional. Hasil AI bisa keliru — mohon periksa kembali melalui sumber resmi atau advokat/LBH.'**
  String get scanDisclaimer;

  /// No description provided for @scanNotDocumentTitle.
  ///
  /// In id, this message translates to:
  /// **'Berkas ini tampaknya bukan dokumen hukum'**
  String get scanNotDocumentTitle;

  /// No description provided for @scanNotDocumentBody.
  ///
  /// In id, this message translates to:
  /// **'Pemeriksaan surat dirancang untuk dokumen hukum atau perjanjian. Pilih berkas lain bila perlu.'**
  String get scanNotDocumentBody;

  /// No description provided for @scanUnreadableTitle.
  ///
  /// In id, this message translates to:
  /// **'Sebagian tulisan sulit dibaca'**
  String get scanUnreadableTitle;

  /// No description provided for @scanUnreadableBody.
  ///
  /// In id, this message translates to:
  /// **'Foto mungkin buram atau kurang terang. Jangan mengandalkan bagian yang tidak terbaca; ambil foto yang lebih jelas lalu periksa lagi.'**
  String get scanUnreadableBody;

  /// No description provided for @scanNetworkError.
  ///
  /// In id, this message translates to:
  /// **'Koneksi terputus. Periksa internet Anda lalu coba lagi.'**
  String get scanNetworkError;

  /// No description provided for @scanTimeoutError.
  ///
  /// In id, this message translates to:
  /// **'Pemeriksaan terlalu lama. Coba lagi dengan dokumen yang lebih kecil atau jelas.'**
  String get scanTimeoutError;

  /// No description provided for @scanQuotaUserError.
  ///
  /// In id, this message translates to:
  /// **'Batas pemeriksaan harian Anda sudah tercapai. Silakan coba lagi besok.'**
  String get scanQuotaUserError;

  /// No description provided for @scanQuotaGlobalError.
  ///
  /// In id, this message translates to:
  /// **'Layanan sedang ramai. Silakan coba lagi nanti.'**
  String get scanQuotaGlobalError;

  /// No description provided for @scanTooLargeError.
  ///
  /// In id, this message translates to:
  /// **'Berkas terlalu besar. Pilih PDF di bawah 4 MB atau foto yang lebih kecil.'**
  String get scanTooLargeError;

  /// No description provided for @scanUnsupportedError.
  ///
  /// In id, this message translates to:
  /// **'Jenis berkas tidak didukung. Pilih foto JPG/PNG atau PDF.'**
  String get scanUnsupportedError;

  /// No description provided for @scanServerError.
  ///
  /// In id, this message translates to:
  /// **'Dokumen belum dapat diperiksa. Coba lagi sebentar.'**
  String get scanServerError;

  /// No description provided for @scanCameraError.
  ///
  /// In id, this message translates to:
  /// **'Kamera belum dapat dibuka. Periksa izin kamera lalu coba lagi.'**
  String get scanCameraError;

  /// No description provided for @scanReferralTitle.
  ///
  /// In id, this message translates to:
  /// **'Pertimbangkan pendampingan'**
  String get scanReferralTitle;

  /// No description provided for @scanReferralBody.
  ///
  /// In id, this message translates to:
  /// **'Tanyakan kepada LBH atau Posbakum bila risikonya besar atau Anda masih ragu.'**
  String get scanReferralBody;

  /// No description provided for @scanCancel.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get scanCancel;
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
