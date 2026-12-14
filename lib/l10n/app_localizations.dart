import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Bu dilin kendi dilindeki adı; dil menüsünde görünür.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get languageName;

  /// No description provided for @languageSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem dili'**
  String get languageSystem;

  /// İlk açılış ekranı; language, sistem diline göre seçilecek dilin adıdır.
  ///
  /// In tr, this message translates to:
  /// **'Sistem dili ({language})'**
  String languageSystemResolved(String language);

  /// No description provided for @languageMenuTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get languageMenuTooltip;

  /// No description provided for @languageSetupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dilini seç'**
  String get languageSetupTitle;

  /// No description provided for @languageSetupMessage.
  ///
  /// In tr, this message translates to:
  /// **'Arayüz dilini daha sonra kilit ekranından ya da sol menüdeki Görünüm menüsünden değiştirebilirsin.'**
  String get languageSetupMessage;

  /// No description provided for @commonContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get commonContinue;

  /// No description provided for @commonCreate.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get commonCreate;

  /// No description provided for @commonSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get commonSave;

  /// No description provided for @commonBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri dön'**
  String get commonBack;

  /// No description provided for @lockPasswordDueNotice.
  ///
  /// In tr, this message translates to:
  /// **'Ana parolanı unutmaman için ayda bir kez soruluyor.'**
  String get lockPasswordDueNotice;

  /// No description provided for @lockPinTooManyError.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla yanlış PIN denemesi. Güvenlik için hızlı kilit açma kapatıldı; ana parolanla aç.'**
  String get lockPinTooManyError;

  /// Yanlış PIN; count kalan deneme sayısıdır (1-4).
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{PIN yanlış. {count} deneme hakkın kaldı.}}'**
  String lockPinWrongError(int count);

  /// Beklenmeyen hata; error teknik mesajdır, çevrilmez.
  ///
  /// In tr, this message translates to:
  /// **'Kilit açılamadı: {error}'**
  String lockUnlockFailedError(String error);

  /// İşletim sisteminin parmak izi penceresinde görünür.
  ///
  /// In tr, this message translates to:
  /// **'Müsvedde\'yi açmak için kimliğini doğrula'**
  String get lockBiometricReason;

  /// No description provided for @lockPasswordWrongError.
  ///
  /// In tr, this message translates to:
  /// **'Parola yanlış.'**
  String get lockPasswordWrongError;

  /// No description provided for @lockRecoveryKeyInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'Kurtarma anahtarı geçersiz.'**
  String get lockRecoveryKeyInvalidError;

  /// No description provided for @lockResetFailedError.
  ///
  /// In tr, this message translates to:
  /// **'Parola sıfırlanamadı: {error}'**
  String lockResetFailedError(String error);

  /// No description provided for @lockUpdateReadyButton.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm hazır: {version}'**
  String lockUpdateReadyButton(String version);

  /// No description provided for @lockPinMessage.
  ///
  /// In tr, this message translates to:
  /// **'PIN kodunu gir.'**
  String get lockPinMessage;

  /// No description provided for @lockPinUnlockButton.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get lockPinUnlockButton;

  /// No description provided for @lockBiometricButton.
  ///
  /// In tr, this message translates to:
  /// **'Parmak iziyle aç'**
  String get lockBiometricButton;

  /// No description provided for @lockUsePasswordButton.
  ///
  /// In tr, this message translates to:
  /// **'Ana parolayla aç'**
  String get lockUsePasswordButton;

  /// No description provided for @lockResetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Parolanı sıfırla'**
  String get lockResetTitle;

  /// No description provided for @lockResetMessage.
  ///
  /// In tr, this message translates to:
  /// **'Kurtarma anahtarını ve yeni ana parolanı gir. Notların silinmez, yalnızca parola değişir.'**
  String get lockResetMessage;

  /// No description provided for @lockRecoveryKeyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kurtarma anahtarı'**
  String get lockRecoveryKeyLabel;

  /// No description provided for @lockNewPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ana parola'**
  String get lockNewPasswordLabel;

  /// No description provided for @lockConfirmPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni parolayı tekrar yaz'**
  String get lockConfirmPasswordLabel;

  /// No description provided for @lockSaveNewPasswordButton.
  ///
  /// In tr, this message translates to:
  /// **'Yeni parolayı kaydet'**
  String get lockSaveNewPasswordButton;

  /// No description provided for @lockPasswordMessage.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için ana parolanı gir.'**
  String get lockPasswordMessage;

  /// No description provided for @lockPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ana parola'**
  String get lockPasswordLabel;

  /// No description provided for @lockPasswordUnlockButton.
  ///
  /// In tr, this message translates to:
  /// **'Kilidi aç'**
  String get lockPasswordUnlockButton;

  /// No description provided for @lockUsePinButton.
  ///
  /// In tr, this message translates to:
  /// **'PIN ile aç'**
  String get lockUsePinButton;

  /// No description provided for @lockForgotPasswordButton.
  ///
  /// In tr, this message translates to:
  /// **'Parolamı unuttum'**
  String get lockForgotPasswordButton;

  /// No description provided for @sidebarLockTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kilitle (Ctrl+L)'**
  String get sidebarLockTooltip;

  /// No description provided for @sidebarAllNotes.
  ///
  /// In tr, this message translates to:
  /// **'Tüm notlar'**
  String get sidebarAllNotes;

  /// No description provided for @sidebarSnippets.
  ///
  /// In tr, this message translates to:
  /// **'Kısa notlar'**
  String get sidebarSnippets;

  /// No description provided for @sidebarFolders.
  ///
  /// In tr, this message translates to:
  /// **'Klasörler'**
  String get sidebarFolders;

  /// No description provided for @sidebarNewFolderTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yeni klasör'**
  String get sidebarNewFolderTooltip;

  /// No description provided for @sidebarFoldersEmptyHint.
  ///
  /// In tr, this message translates to:
  /// **'Notlarını projelere ayırmak için klasör oluştur.'**
  String get sidebarFoldersEmptyHint;

  /// No description provided for @sidebarTags.
  ///
  /// In tr, this message translates to:
  /// **'Etiketler'**
  String get sidebarTags;

  /// No description provided for @sidebarNewTagTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yeni etiket'**
  String get sidebarNewTagTooltip;

  /// No description provided for @sidebarTagsEmptyHint.
  ///
  /// In tr, this message translates to:
  /// **'Etiketler klasörden bağımsız olarak notları gruplar.'**
  String get sidebarTagsEmptyHint;

  /// No description provided for @sidebarArchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv'**
  String get sidebarArchive;

  /// No description provided for @sidebarTrash.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusu'**
  String get sidebarTrash;

  /// No description provided for @sidebarImport.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktar'**
  String get sidebarImport;

  /// No description provided for @sidebarSecurity.
  ///
  /// In tr, this message translates to:
  /// **'Kilit ve güvenlik'**
  String get sidebarSecurity;

  /// No description provided for @sidebarSync.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon'**
  String get sidebarSync;

  /// No description provided for @sidebarSyncProblem.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon: sorun var'**
  String get sidebarSyncProblem;

  /// No description provided for @sidebarBackup.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme'**
  String get sidebarBackup;

  /// No description provided for @sidebarBackupNeedsSetup.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme: ayar gerekli'**
  String get sidebarBackupNeedsSetup;

  /// No description provided for @sidebarNewVersion.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm: {version}'**
  String sidebarNewVersion(String version);

  /// No description provided for @sidebarAbout.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get sidebarAbout;

  /// No description provided for @sidebarSectionExpandTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bölümü aç'**
  String get sidebarSectionExpandTooltip;

  /// No description provided for @sidebarSectionCollapseTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bölümü daralt'**
  String get sidebarSectionCollapseTooltip;

  /// No description provided for @sidebarMoreActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Diğer işlemler'**
  String get sidebarMoreActionsTooltip;

  /// No description provided for @sidebarMenuRename.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden adlandır'**
  String get sidebarMenuRename;

  /// No description provided for @sidebarMenuColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get sidebarMenuColor;

  /// No description provided for @sidebarMenuDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get sidebarMenuDelete;

  /// No description provided for @sidebarFolderAddSubfolder.
  ///
  /// In tr, this message translates to:
  /// **'Alt klasör ekle'**
  String get sidebarFolderAddSubfolder;

  /// No description provided for @sidebarFolderMoveToRoot.
  ///
  /// In tr, this message translates to:
  /// **'Köke taşı'**
  String get sidebarFolderMoveToRoot;

  /// No description provided for @sidebarNewFolderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni klasör'**
  String get sidebarNewFolderTitle;

  /// No description provided for @sidebarNewSubfolderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni alt klasör'**
  String get sidebarNewSubfolderTitle;

  /// No description provided for @sidebarFolderNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Klasör adı'**
  String get sidebarFolderNameLabel;

  /// No description provided for @sidebarRenameFolderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Klasörü yeniden adlandır'**
  String get sidebarRenameFolderTitle;

  /// No description provided for @sidebarFolderColorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Klasör rengi'**
  String get sidebarFolderColorTitle;

  /// No description provided for @sidebarFolderDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Klasör silinsin mi?'**
  String get sidebarFolderDeleteTitle;

  /// No description provided for @sidebarFolderDeleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'“{name}”, alt klasörleri ve içindeki notlar çöp kutusuna taşınacak. Çöp kutusundan geri yükleyebilirsin.'**
  String sidebarFolderDeleteMessage(String name);

  /// No description provided for @sidebarMoveToTrashButton.
  ///
  /// In tr, this message translates to:
  /// **'Çöpe taşı'**
  String get sidebarMoveToTrashButton;

  /// No description provided for @sidebarNewTagTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni etiket'**
  String get sidebarNewTagTitle;

  /// No description provided for @sidebarTagNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Etiket adı'**
  String get sidebarTagNameLabel;

  /// No description provided for @sidebarRenameTagTitle.
  ///
  /// In tr, this message translates to:
  /// **'Etiketi yeniden adlandır'**
  String get sidebarRenameTagTitle;

  /// No description provided for @sidebarTagColorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Etiket rengi'**
  String get sidebarTagColorTitle;

  /// No description provided for @sidebarTagDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Etiket silinsin mi?'**
  String get sidebarTagDeleteTitle;

  /// No description provided for @sidebarTagDeleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'“{name}” etiketi tüm notlardan kaldırılacak. Notların kendisi silinmez.'**
  String sidebarTagDeleteMessage(String name);

  /// No description provided for @sidebarTagDeleteButton.
  ///
  /// In tr, this message translates to:
  /// **'Etiketi sil'**
  String get sidebarTagDeleteButton;

  /// No description provided for @sidebarAppearanceTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm ve dil'**
  String get sidebarAppearanceTooltip;

  /// No description provided for @sidebarThemeSection.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get sidebarThemeSection;

  /// No description provided for @sidebarLanguageSection.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get sidebarLanguageSection;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem ayarını izle'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @commonCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get commonDelete;

  /// No description provided for @commonRestore.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükle'**
  String get commonRestore;

  /// No description provided for @commonUndo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get commonUndo;

  /// No description provided for @commonMoreActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Diğer işlemler'**
  String get commonMoreActionsTooltip;

  /// No description provided for @colorNone.
  ///
  /// In tr, this message translates to:
  /// **'Renksiz'**
  String get colorNone;

  /// No description provided for @viewFolderFallback.
  ///
  /// In tr, this message translates to:
  /// **'Klasör'**
  String get viewFolderFallback;

  /// No description provided for @viewTagFallback.
  ///
  /// In tr, this message translates to:
  /// **'Etiket'**
  String get viewTagFallback;

  /// No description provided for @noteUntitled.
  ///
  /// In tr, this message translates to:
  /// **'Başlıksız'**
  String get noteUntitled;

  /// No description provided for @noteListMenuTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Klasörler ve etiketler'**
  String get noteListMenuTooltip;

  /// No description provided for @noteListNewSnippetTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kısa not (Ctrl+Shift+N)'**
  String get noteListNewSnippetTooltip;

  /// No description provided for @noteListNewNoteTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yeni not (Ctrl+N)'**
  String get noteListNewNoteTooltip;

  /// No description provided for @noteListSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get noteListSearchHint;

  /// No description provided for @noteListClearSearchTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get noteListClearSearchTooltip;

  /// No description provided for @noteListLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Notlar yüklenemedi: {error}'**
  String noteListLoadError(String error);

  /// No description provided for @noteListSortTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sırala: {sort}'**
  String noteListSortTooltip(String sort);

  /// No description provided for @noteSortUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Değiştirme tarihi'**
  String get noteSortUpdated;

  /// No description provided for @noteSortCreated.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturma tarihi'**
  String get noteSortCreated;

  /// No description provided for @noteSortTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get noteSortTitle;

  /// No description provided for @noteSortSize.
  ///
  /// In tr, this message translates to:
  /// **'Boyut'**
  String get noteSortSize;

  /// No description provided for @noteSortColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get noteSortColor;

  /// No description provided for @noteSortTag.
  ///
  /// In tr, this message translates to:
  /// **'Etiket'**
  String get noteSortTag;

  /// No description provided for @noteSortRelevance.
  ///
  /// In tr, this message translates to:
  /// **'En iyi eşleşme'**
  String get noteSortRelevance;

  /// No description provided for @noteSortNewestFirst.
  ///
  /// In tr, this message translates to:
  /// **'En yeni önce'**
  String get noteSortNewestFirst;

  /// No description provided for @noteSortOldestFirst.
  ///
  /// In tr, this message translates to:
  /// **'En eski önce'**
  String get noteSortOldestFirst;

  /// No description provided for @noteSortLargestFirst.
  ///
  /// In tr, this message translates to:
  /// **'En büyük önce'**
  String get noteSortLargestFirst;

  /// No description provided for @noteSortSmallestFirst.
  ///
  /// In tr, this message translates to:
  /// **'En küçük önce'**
  String get noteSortSmallestFirst;

  /// No description provided for @noteListEmptySnippet.
  ///
  /// In tr, this message translates to:
  /// **'Boş kısa not'**
  String get noteListEmptySnippet;

  /// No description provided for @noteListSnippetDragLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kısa not'**
  String get noteListSnippetDragLabel;

  /// No description provided for @noteListChecklistProgress.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} tamamlandı'**
  String noteListChecklistProgress(int done, int total);

  /// No description provided for @noteListNoResults.
  ///
  /// In tr, this message translates to:
  /// **'“{query}” için sonuç yok.'**
  String noteListNoResults(String query);

  /// No description provided for @noteListEmptyAll.
  ///
  /// In tr, this message translates to:
  /// **'Henüz not yok. Ctrl+N ile ilk notunu oluştur.'**
  String get noteListEmptyAll;

  /// No description provided for @noteListEmptySnippets.
  ///
  /// In tr, this message translates to:
  /// **'Kısa not yok. Hap bilgileri burada kart olarak tutabilirsin.'**
  String get noteListEmptySnippets;

  /// No description provided for @noteListEmptyFolder.
  ///
  /// In tr, this message translates to:
  /// **'Bu klasörde not yok.'**
  String get noteListEmptyFolder;

  /// No description provided for @noteListEmptyTag.
  ///
  /// In tr, this message translates to:
  /// **'Bu etikete sahip not yok.'**
  String get noteListEmptyTag;

  /// No description provided for @noteListEmptyArchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv boş.'**
  String get noteListEmptyArchive;

  /// No description provided for @noteListEmptyTrash.
  ///
  /// In tr, this message translates to:
  /// **'Çöp kutusu boş.'**
  String get noteListEmptyTrash;

  /// No description provided for @noteActionPin.
  ///
  /// In tr, this message translates to:
  /// **'Sabitle'**
  String get noteActionPin;

  /// No description provided for @noteActionUnpin.
  ///
  /// In tr, this message translates to:
  /// **'Sabitlemeyi kaldır'**
  String get noteActionUnpin;

  /// No description provided for @noteActionToFullNote.
  ///
  /// In tr, this message translates to:
  /// **'Tam nota çevir'**
  String get noteActionToFullNote;

  /// No description provided for @noteActionToSnippet.
  ///
  /// In tr, this message translates to:
  /// **'Kısa nota çevir'**
  String get noteActionToSnippet;

  /// No description provided for @noteActionMoveMenu.
  ///
  /// In tr, this message translates to:
  /// **'Klasöre taşı…'**
  String get noteActionMoveMenu;

  /// No description provided for @noteActionTagsMenu.
  ///
  /// In tr, this message translates to:
  /// **'Etiketler…'**
  String get noteActionTagsMenu;

  /// No description provided for @noteActionColorMenu.
  ///
  /// In tr, this message translates to:
  /// **'Renk…'**
  String get noteActionColorMenu;

  /// No description provided for @noteActionArchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşivle'**
  String get noteActionArchive;

  /// No description provided for @noteActionUnarchive.
  ///
  /// In tr, this message translates to:
  /// **'Arşivden çıkar'**
  String get noteActionUnarchive;

  /// No description provided for @noteActionTrash.
  ///
  /// In tr, this message translates to:
  /// **'Çöpe at'**
  String get noteActionTrash;

  /// No description provided for @noteColorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Not rengi'**
  String get noteColorTitle;

  /// No description provided for @noteTrashedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Not çöp kutusuna taşındı.'**
  String get noteTrashedSnack;

  /// No description provided for @noteMoveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Klasöre taşı'**
  String get noteMoveTitle;

  /// No description provided for @noteMoveNoFolder.
  ///
  /// In tr, this message translates to:
  /// **'Klasörsüz'**
  String get noteMoveNoFolder;

  /// No description provided for @noteTagsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Etiketler'**
  String get noteTagsTitle;

  /// No description provided for @noteTagsNewLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni etiket'**
  String get noteTagsNewLabel;

  /// No description provided for @noteTagsAddTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Etiket ekle'**
  String get noteTagsAddTooltip;

  /// No description provided for @noteTagsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz etiket yok. Yukarıdan ekleyebilirsin.'**
  String get noteTagsEmpty;

  /// No description provided for @editorFindRegexError.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz düzenli ifade: {error}'**
  String editorFindRegexError(String error);

  /// No description provided for @editorReplaceAllDone.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} değişiklik yapıldı. Geri almak için notta Ctrl+Z.}}'**
  String editorReplaceAllDone(int count);

  /// No description provided for @editorFindMatchCaseTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Büyük/küçük harf ve Türkçe karakter duyarlı'**
  String get editorFindMatchCaseTooltip;

  /// No description provided for @editorFindWholeWordTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca tam kelime'**
  String get editorFindWholeWordTooltip;

  /// No description provided for @editorFindRegexTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Düzenli ifade'**
  String get editorFindRegexTooltip;

  /// No description provided for @editorFindNoResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç yok'**
  String get editorFindNoResults;

  /// No description provided for @editorFindHint.
  ///
  /// In tr, this message translates to:
  /// **'Notta ara'**
  String get editorFindHint;

  /// No description provided for @editorFindPreviousTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki (Shift+Enter)'**
  String get editorFindPreviousTooltip;

  /// No description provided for @editorFindNextTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki (Enter)'**
  String get editorFindNextTooltip;

  /// No description provided for @editorReplaceToggleTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir (Ctrl+H)'**
  String get editorReplaceToggleTooltip;

  /// No description provided for @editorFindCloseTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kapat (Esc)'**
  String get editorFindCloseTooltip;

  /// No description provided for @editorReplaceHint.
  ///
  /// In tr, this message translates to:
  /// **'Yerine'**
  String get editorReplaceHint;

  /// No description provided for @editorReplaceRegexHint.
  ///
  /// In tr, this message translates to:
  /// **'Yerine (\$1, \$2… gruplar)'**
  String get editorReplaceRegexHint;

  /// No description provided for @editorReplaceButton.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get editorReplaceButton;

  /// No description provided for @editorReplaceAllShortButton.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get editorReplaceAllShortButton;

  /// No description provided for @editorReplaceAllButton.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü değiştir'**
  String get editorReplaceAllButton;

  /// No description provided for @editorTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get editorTitleHint;

  /// No description provided for @editorTitleOptionalHint.
  ///
  /// In tr, this message translates to:
  /// **'Başlık (isteğe bağlı)'**
  String get editorTitleOptionalHint;

  /// No description provided for @editorBodyHint.
  ///
  /// In tr, this message translates to:
  /// **'Yazmaya başla…'**
  String get editorBodyHint;

  /// No description provided for @editorTocTitle.
  ///
  /// In tr, this message translates to:
  /// **'İçindekiler'**
  String get editorTocTitle;

  /// No description provided for @editorTocFoldAllTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü daralt'**
  String get editorTocFoldAllTooltip;

  /// No description provided for @editorTocUnfoldAllTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü genişlet'**
  String get editorTocUnfoldAllTooltip;

  /// No description provided for @editorTocEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu notta başlık yok. # ile başlayan satırlar burada listelenir.'**
  String get editorTocEmpty;

  /// No description provided for @editorTocUntitledSection.
  ///
  /// In tr, this message translates to:
  /// **'Başlıksız bölüm'**
  String get editorTocUntitledSection;

  /// No description provided for @editorTocUnfoldTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bölümü aç'**
  String get editorTocUnfoldTooltip;

  /// No description provided for @editorTocFoldTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bölümü daralt (Ctrl+.)'**
  String get editorTocFoldTooltip;

  /// No description provided for @editorToTextTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Metne çevir'**
  String get editorToTextTooltip;

  /// No description provided for @editorToChecklistTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Listeye çevir'**
  String get editorToChecklistTooltip;

  /// No description provided for @editorFindTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Notta ara (Ctrl+F)'**
  String get editorFindTooltip;

  /// No description provided for @editorTrashBanner.
  ///
  /// In tr, this message translates to:
  /// **'Bu not çöp kutusunda. Düzenlemek için geri yükle.'**
  String get editorTrashBanner;

  /// No description provided for @editorLastEdited.
  ///
  /// In tr, this message translates to:
  /// **'Son düzenleme {date}'**
  String editorLastEdited(String date);

  /// No description provided for @editorEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bir not seç ya da yeni bir not oluştur.'**
  String get editorEmptyMessage;

  /// No description provided for @editorNewNoteButton.
  ///
  /// In tr, this message translates to:
  /// **'Yeni not'**
  String get editorNewNoteButton;

  /// No description provided for @layoutOpenMenuTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Menüyü aç'**
  String get layoutOpenMenuTooltip;

  /// No description provided for @layoutFocusEnterTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Odak modu (F11)'**
  String get layoutFocusEnterTooltip;

  /// No description provided for @layoutFocusExitTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Odak modundan çık (F11)'**
  String get layoutFocusExitTooltip;

  /// No description provided for @layoutMenuTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get layoutMenuTooltip;

  /// No description provided for @layoutSidebar.
  ///
  /// In tr, this message translates to:
  /// **'Sol menü'**
  String get layoutSidebar;

  /// No description provided for @layoutNoteList.
  ///
  /// In tr, this message translates to:
  /// **'Not listesi'**
  String get layoutNoteList;

  /// No description provided for @layoutFocusMode.
  ///
  /// In tr, this message translates to:
  /// **'Odak modu (yalnızca editör)'**
  String get layoutFocusMode;

  /// No description provided for @layoutTextWidth.
  ///
  /// In tr, this message translates to:
  /// **'Metin genişliği'**
  String get layoutTextWidth;

  /// No description provided for @layoutFocusTextWidth.
  ///
  /// In tr, this message translates to:
  /// **'Odak modunda metin genişliği'**
  String get layoutFocusTextWidth;

  /// No description provided for @layoutResetWidths.
  ///
  /// In tr, this message translates to:
  /// **'Panel genişliklerini sıfırla'**
  String get layoutResetWidths;

  /// No description provided for @textWidthReadable.
  ///
  /// In tr, this message translates to:
  /// **'Okunaklı (760 px)'**
  String get textWidthReadable;

  /// No description provided for @textWidthWide.
  ///
  /// In tr, this message translates to:
  /// **'Geniş (alanın %92\'si, en fazla 1400 px)'**
  String get textWidthWide;

  /// No description provided for @textWidthFull.
  ///
  /// In tr, this message translates to:
  /// **'Tam genişlik'**
  String get textWidthFull;

  /// No description provided for @formatHeadingTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get formatHeadingTooltip;

  /// No description provided for @formatHeadingLevel.
  ///
  /// In tr, this message translates to:
  /// **'Başlık {level}'**
  String formatHeadingLevel(int level);

  /// No description provided for @formatNormalText.
  ///
  /// In tr, this message translates to:
  /// **'Normal metin'**
  String get formatNormalText;

  /// No description provided for @formatBoldTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kalın (Ctrl+B)'**
  String get formatBoldTooltip;

  /// No description provided for @formatItalicTooltip.
  ///
  /// In tr, this message translates to:
  /// **'İtalik (Ctrl+I)'**
  String get formatItalicTooltip;

  /// No description provided for @formatStrikeTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Üstü çizili'**
  String get formatStrikeTooltip;

  /// No description provided for @formatCodeTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kod'**
  String get formatCodeTooltip;

  /// No description provided for @formatBulletListTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Madde listesi'**
  String get formatBulletListTooltip;

  /// No description provided for @formatTaskListTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yapılacaklar (Ctrl+Enter)'**
  String get formatTaskListTooltip;

  /// No description provided for @formatNumberedListTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Numaralı liste'**
  String get formatNumberedListTooltip;

  /// No description provided for @formatTextColorTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yazı rengi'**
  String get formatTextColorTooltip;

  /// No description provided for @formatHighlightTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Vurgu rengi'**
  String get formatHighlightTooltip;

  /// No description provided for @checklistDeleteCheckedTitle.
  ///
  /// In tr, this message translates to:
  /// **'İşaretlenenleri sil'**
  String get checklistDeleteCheckedTitle;

  /// No description provided for @checklistDeleteCheckedMessage.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} işaretli madde silinecek. Gerekirse sürüm geçmişinden geri alabilirsin.}}'**
  String checklistDeleteCheckedMessage(int count);

  /// No description provided for @checklistItemHint.
  ///
  /// In tr, this message translates to:
  /// **'Liste öğesi'**
  String get checklistItemHint;

  /// No description provided for @checklistCheckedSection.
  ///
  /// In tr, this message translates to:
  /// **'İşaretlenenler ({count})'**
  String checklistCheckedSection(int count);

  /// No description provided for @checklistActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Liste işlemleri'**
  String get checklistActionsTooltip;

  /// No description provided for @checklistUncheckAll.
  ///
  /// In tr, this message translates to:
  /// **'Tüm işaretleri kaldır'**
  String get checklistUncheckAll;

  /// No description provided for @checklistDeleteItemTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Öğeyi sil'**
  String get checklistDeleteItemTooltip;

  /// No description provided for @colorRed.
  ///
  /// In tr, this message translates to:
  /// **'Kırmızı'**
  String get colorRed;

  /// No description provided for @colorOrange.
  ///
  /// In tr, this message translates to:
  /// **'Turuncu'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In tr, this message translates to:
  /// **'Sarı'**
  String get colorYellow;

  /// No description provided for @colorGreen.
  ///
  /// In tr, this message translates to:
  /// **'Yeşil'**
  String get colorGreen;

  /// No description provided for @colorTeal.
  ///
  /// In tr, this message translates to:
  /// **'Turkuaz'**
  String get colorTeal;

  /// No description provided for @colorBlue.
  ///
  /// In tr, this message translates to:
  /// **'Mavi'**
  String get colorBlue;

  /// No description provided for @colorPurple.
  ///
  /// In tr, this message translates to:
  /// **'Mor'**
  String get colorPurple;

  /// No description provided for @colorGray.
  ///
  /// In tr, this message translates to:
  /// **'Gri'**
  String get colorGray;

  /// No description provided for @commonClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get commonClose;

  /// No description provided for @commonCopy.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get commonCopy;

  /// No description provided for @lockShowPasswordTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Parolayı göster'**
  String get lockShowPasswordTooltip;

  /// No description provided for @lockHidePasswordTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Parolayı gizle'**
  String get lockHidePasswordTooltip;

  /// No description provided for @lockPasswordTooShortError.
  ///
  /// In tr, this message translates to:
  /// **'Parola en az {min} karakter olmalı.'**
  String lockPasswordTooShortError(int min);

  /// No description provided for @lockPasswordsMismatchError.
  ///
  /// In tr, this message translates to:
  /// **'Parolalar aynı değil.'**
  String get lockPasswordsMismatchError;

  /// No description provided for @quickPinNotSetUp.
  ///
  /// In tr, this message translates to:
  /// **'PIN kilidi kurulu değil; ana parolanla aç.'**
  String get quickPinNotSetUp;

  /// No description provided for @quickBiometricNotSetUp.
  ///
  /// In tr, this message translates to:
  /// **'Parmak iziyle açma kurulu değil.'**
  String get quickBiometricNotSetUp;

  /// No description provided for @quickPinRequired.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir PIN belirle.'**
  String get quickPinRequired;

  /// No description provided for @quickCorrupted.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki kilit bilgileri bozulmuş; ana parolanla aç.'**
  String get quickCorrupted;

  /// No description provided for @quickSecretMissing.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki anahtar bulunamadı; ana parolanla aç.'**
  String get quickSecretMissing;

  /// No description provided for @quickDeviceNotSetUp.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda kayıtlı anahtar yok; ana parolanla aç.'**
  String get quickDeviceNotSetUp;

  /// No description provided for @setupFailedError.
  ///
  /// In tr, this message translates to:
  /// **'Kurulum tamamlanamadı: {error}'**
  String setupFailedError(String error);

  /// No description provided for @setupWelcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Müsvedde\'ye hoş geldin'**
  String get setupWelcomeTitle;

  /// No description provided for @setupWelcomeMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda Müsvedde\'yi nasıl kullanmak istersin?'**
  String get setupWelcomeMessage;

  /// No description provided for @setupCreateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kasa oluştur'**
  String get setupCreateTitle;

  /// No description provided for @setupCreateText.
  ///
  /// In tr, this message translates to:
  /// **'Müsvedde\'yi ilk kez kullanıyorsan. Notların için yeni bir ana parola belirlersin.'**
  String get setupCreateText;

  /// No description provided for @setupJoinTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut senkronizasyona katıl'**
  String get setupJoinTitle;

  /// No description provided for @setupJoinText.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir cihazda zaten kullanıyorsan. Google hesabına bağlanır, o cihazdaki ana parolanla notlarını buraya getirirsin.'**
  String get setupJoinText;

  /// No description provided for @setupPasswordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ana parolanı belirle'**
  String get setupPasswordTitle;

  /// No description provided for @setupPasswordMessage.
  ///
  /// In tr, this message translates to:
  /// **'Notların bu parolayla şifrelenir. Bu cihazda açılışta sorulmaz; yeni bir cihaz bağlarken ve ayda bir hatırlatma olarak sorulur. Parolayı unutursan notlarına yalnızca bir sonraki adımda vereceğim kurtarma anahtarıyla ulaşabilirsin.'**
  String get setupPasswordMessage;

  /// No description provided for @setupConfirmPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Parolayı tekrar yaz'**
  String get setupConfirmPasswordLabel;

  /// No description provided for @setupPasswordButton.
  ///
  /// In tr, this message translates to:
  /// **'Parolayı belirle'**
  String get setupPasswordButton;

  /// No description provided for @setupRecoveryCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı. Kaydettikten sonra panoyu temizlemeyi unutma.'**
  String get setupRecoveryCopied;

  /// No description provided for @setupRecoveryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kurtarma anahtarın'**
  String get setupRecoveryTitle;

  /// No description provided for @setupRecoveryMessage.
  ///
  /// In tr, this message translates to:
  /// **'Parolanı unutursan notlarını bu anahtarla açarsın. Bir kâğıda yaz ya da parola yöneticine kaydet. Bu anahtar bir daha gösterilmeyecek.'**
  String get setupRecoveryMessage;

  /// No description provided for @setupRecoverySavedCheck.
  ///
  /// In tr, this message translates to:
  /// **'Kurtarma anahtarını güvenli bir yere kaydettim'**
  String get setupRecoverySavedCheck;

  /// No description provided for @joinGoogleNotConfigured.
  ///
  /// In tr, this message translates to:
  /// **'Google istemci bilgileri bu sürümde tanımlı değil.'**
  String get joinGoogleNotConfigured;

  /// No description provided for @joinNoSyncFound.
  ///
  /// In tr, this message translates to:
  /// **'Bu Google hesabında Müsvedde senkronizasyonu bulunamadı. Önce diğer cihazda Senkronizasyon penceresinden Google hesabını bağla ve bir kez eşitle; ya da burada yeni bir kasa oluştur.'**
  String get joinNoSyncFound;

  /// No description provided for @joinSignInTimeout.
  ///
  /// In tr, this message translates to:
  /// **'Giriş 5 dakika içinde tamamlanmadı. Tekrar dene.'**
  String get joinSignInTimeout;

  /// No description provided for @joinConnectFailed.
  ///
  /// In tr, this message translates to:
  /// **'Google hesabına bağlanılamadı: {error}'**
  String joinConnectFailed(String error);

  /// No description provided for @joinWrongPassword.
  ///
  /// In tr, this message translates to:
  /// **'Parola yanlış. Diğer cihazda kullandığın ana parolayı gir.'**
  String get joinWrongPassword;

  /// No description provided for @joinFailed.
  ///
  /// In tr, this message translates to:
  /// **'Katılım tamamlanamadı: {error}'**
  String joinFailed(String error);

  /// No description provided for @joinConnectedMessage.
  ///
  /// In tr, this message translates to:
  /// **'Google hesabı bağlandı ve senkronizasyon bulundu. Şimdi diğer cihazda kullandığın ana parolayı gir.'**
  String get joinConnectedMessage;

  /// No description provided for @joinIntroMessage.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir cihazda kullandığın Müsvedde\'nin notlarını bu cihaza getirir. Önce o cihazda bağladığın Google hesabıyla giriş yap.'**
  String get joinIntroMessage;

  /// No description provided for @joinConnectButton.
  ///
  /// In tr, this message translates to:
  /// **'Google hesabına bağlan'**
  String get joinConnectButton;

  /// No description provided for @joinBrowserOpened.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcıda Google giriş sayfası açıldı. Sayfa açılmadıysa bağlantıyı kopyalayıp tarayıcına yapıştır.'**
  String get joinBrowserOpened;

  /// No description provided for @joinCopyLinkButton.
  ///
  /// In tr, this message translates to:
  /// **'Giriş bağlantısını kopyala'**
  String get joinCopyLinkButton;

  /// No description provided for @joinButton.
  ///
  /// In tr, this message translates to:
  /// **'Katıl'**
  String get joinButton;

  /// No description provided for @securityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kilit ve güvenlik'**
  String get securityTitle;

  /// No description provided for @securityLockSection.
  ///
  /// In tr, this message translates to:
  /// **'Açılışta kilit'**
  String get securityLockSection;

  /// No description provided for @securityLockIntro.
  ///
  /// In tr, this message translates to:
  /// **'Ana parola bu cihazda açılışta sorulmaz; unutmaman için ayda bir kez sorulur. Yeni bir cihaz bağlarken de gerekir.'**
  String get securityLockIntro;

  /// No description provided for @securityModeNone.
  ///
  /// In tr, this message translates to:
  /// **'Kilit yok'**
  String get securityModeNone;

  /// No description provided for @securityModeNoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama doğrudan açılır. Bu cihazdaki kullanıcı hesabına ya da kilidi açık telefona erişen herkes notlarını görebilir. Drive\'daki veriler ve yedekler yine şifrelidir.'**
  String get securityModeNoneHint;

  /// No description provided for @securityModePin.
  ///
  /// In tr, this message translates to:
  /// **'PIN ya da parmak izi'**
  String get securityModePin;

  /// No description provided for @securityModePinHint.
  ///
  /// In tr, this message translates to:
  /// **'Açılışta PIN sorulur. PIN yalnızca bu cihazda geçerlidir; {max} yanlış denemede kapanır ve ana parola gerekir.'**
  String securityModePinHint(int max);

  /// No description provided for @securityPinMissing.
  ///
  /// In tr, this message translates to:
  /// **'PIN kapatıldı (çok fazla yanlış deneme ya da cihaz anahtarı silindi). Uygulama şimdilik ana parolayla açılıyor; yeniden PIN belirle ya da kilidi kapat.'**
  String get securityPinMissing;

  /// No description provided for @securitySetPin.
  ///
  /// In tr, this message translates to:
  /// **'PIN belirle'**
  String get securitySetPin;

  /// No description provided for @securityChangePin.
  ///
  /// In tr, this message translates to:
  /// **'PIN\'i değiştir'**
  String get securityChangePin;

  /// No description provided for @securityToNoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kilit kapatılsın mı?'**
  String get securityToNoneTitle;

  /// No description provided for @securityToNoneMessage.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama bundan sonra parola ya da PIN sormadan açılır.'**
  String get securityToNoneMessage;

  /// No description provided for @securityToNoneConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Kilidi kapat'**
  String get securityToNoneConfirm;

  /// No description provided for @securityBiometricHint.
  ///
  /// In tr, this message translates to:
  /// **'Parmak izi, PIN\'den daha kolay ama güvenliği telefonun kilidine dayanır.'**
  String get securityBiometricHint;

  /// No description provided for @securityBiometricReason.
  ///
  /// In tr, this message translates to:
  /// **'Parmak iziyle açmayı etkinleştir'**
  String get securityBiometricReason;

  /// No description provided for @securityAutoLockSection.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik kilitleme'**
  String get securityAutoLockSection;

  /// No description provided for @securityAutoLockHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama arka plana geçtikten (telefonda başka uygulamaya geçince, bilgisayarda simge durumuna küçültünce) ne kadar sonra kilitlensin?'**
  String get securityAutoLockHint;

  /// No description provided for @securityAutoLockNow.
  ///
  /// In tr, this message translates to:
  /// **'Hemen'**
  String get securityAutoLockNow;

  /// No description provided for @securityAutoLockNever.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir zaman'**
  String get securityAutoLockNever;

  /// No description provided for @securityAutoLockHour.
  ///
  /// In tr, this message translates to:
  /// **'1 saat sonra'**
  String get securityAutoLockHour;

  /// No description provided for @securityAutoLockMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} dakika sonra}}'**
  String securityAutoLockMinutes(int count);

  /// No description provided for @securityPinInvalid.
  ///
  /// In tr, this message translates to:
  /// **'PIN {min}-{max} rakamdan oluşmalı.'**
  String securityPinInvalid(int min, int max);

  /// No description provided for @securityPinMismatch.
  ///
  /// In tr, this message translates to:
  /// **'PIN\'ler aynı değil.'**
  String get securityPinMismatch;

  /// No description provided for @securityPinTooEasy.
  ///
  /// In tr, this message translates to:
  /// **'Bu PIN tahmin edilmesi çok kolay; başka bir PIN seç.'**
  String get securityPinTooEasy;

  /// No description provided for @securityPinLabel.
  ///
  /// In tr, this message translates to:
  /// **'PIN ({min}-{max} rakam)'**
  String securityPinLabel(int min, int max);

  /// No description provided for @securityPinConfirmLabel.
  ///
  /// In tr, this message translates to:
  /// **'PIN\'i tekrar yaz'**
  String get securityPinConfirmLabel;

  /// No description provided for @securityPinWithBiometric.
  ///
  /// In tr, this message translates to:
  /// **'Parmak iziyle de açılsın'**
  String get securityPinWithBiometric;

  /// No description provided for @commonOk.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get commonOk;

  /// No description provided for @commonLoading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor…'**
  String get commonLoading;

  /// No description provided for @countNotes.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} not}}'**
  String countNotes(int count);

  /// No description provided for @countTags.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} etiket}}'**
  String countTags(int count);

  /// No description provided for @countNewTags.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} yeni etiket}}'**
  String countNewTags(int count);

  /// No description provided for @countFolders.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} klasör}}'**
  String countFolders(int count);

  /// No description provided for @importTitle.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktar'**
  String get importTitle;

  /// No description provided for @importStandardNotesSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifresiz (\"Decrypted\") yedek: .zip ya da .txt'**
  String get importStandardNotesSubtitle;

  /// No description provided for @importTextFilesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Metin ve Markdown dosyaları'**
  String get importTextFilesTitle;

  /// No description provided for @importTextFilesSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'.md, .markdown ya da .txt; bir ya da birden çok dosya'**
  String get importTextFilesSubtitle;

  /// No description provided for @importFolderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Markdown klasörü'**
  String get importFolderTitle;

  /// No description provided for @importFolderSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Alt klasörler, klasör ağacı olarak aktarılır'**
  String get importFolderSubtitle;

  /// No description provided for @importComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get importComingSoon;

  /// No description provided for @importKeepSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Google Takeout: .zip ya da Keep klasöründeki .json dosyaları'**
  String get importKeepSubtitle;

  /// No description provided for @importSnFileType.
  ///
  /// In tr, this message translates to:
  /// **'Standard Notes yedeği'**
  String get importSnFileType;

  /// No description provided for @importTextFileType.
  ///
  /// In tr, this message translates to:
  /// **'Metin ve Markdown'**
  String get importTextFileType;

  /// No description provided for @importReadingBackup.
  ///
  /// In tr, this message translates to:
  /// **'Yedek okunuyor…'**
  String get importReadingBackup;

  /// No description provided for @importReadingKeep.
  ///
  /// In tr, this message translates to:
  /// **'Keep notları okunuyor…'**
  String get importReadingKeep;

  /// No description provided for @importReadingFiles.
  ///
  /// In tr, this message translates to:
  /// **'Dosyalar okunuyor…'**
  String get importReadingFiles;

  /// No description provided for @importReadingFolder.
  ///
  /// In tr, this message translates to:
  /// **'Klasör okunuyor…'**
  String get importReadingFolder;

  /// No description provided for @importChooseFolder.
  ///
  /// In tr, this message translates to:
  /// **'Bu klasörü seç'**
  String get importChooseFolder;

  /// No description provided for @importFailedTitle.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktarılamadı'**
  String get importFailedTitle;

  /// No description provided for @importZipUnreadable.
  ///
  /// In tr, this message translates to:
  /// **'ZIP dosyası okunamadı: {error}'**
  String importZipUnreadable(String error);

  /// No description provided for @importSnZipMissingBackup.
  ///
  /// In tr, this message translates to:
  /// **'ZIP içinde Standard Notes yedek dosyası bulunamadı.'**
  String get importSnZipMissingBackup;

  /// No description provided for @importSnNotBackup.
  ///
  /// In tr, this message translates to:
  /// **'Dosya bir Standard Notes yedeği gibi görünmüyor.'**
  String get importSnNotBackup;

  /// No description provided for @importSnEncrypted.
  ///
  /// In tr, this message translates to:
  /// **'Bu yedek şifreli. Standard Notes\'ta yedeği \"Decrypted\" seçeneğiyle yeniden dışa aktar.'**
  String get importSnEncrypted;

  /// No description provided for @importKeepNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Seçimde Google Keep notu bulunamadı. Google Takeout\'ta \"Keep\"i seçip dışa aktardığın .zip dosyasını ya da içindeki Keep klasöründeki .json dosyalarını seç.'**
  String get importKeepNotFound;

  /// No description provided for @importSnReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Standard Notes\'tan içe aktar'**
  String get importSnReviewTitle;

  /// No description provided for @importKeepReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Google Keep\'ten içe aktar'**
  String get importKeepReviewTitle;

  /// No description provided for @importFilesReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dosyalardan içe aktar'**
  String get importFilesReviewTitle;

  /// No description provided for @importFolderReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Klasörden içe aktar'**
  String get importFolderReviewTitle;

  /// No description provided for @importBackupSummary.
  ///
  /// In tr, this message translates to:
  /// **'Yedekte {notes} ve {tags} var.'**
  String importBackupSummary(String notes, String tags);

  /// No description provided for @importSelectionSummary.
  ///
  /// In tr, this message translates to:
  /// **'Seçimde {notes} var.'**
  String importSelectionSummary(String notes);

  /// No description provided for @importSelectionSummaryTags.
  ///
  /// In tr, this message translates to:
  /// **'Seçimde {notes} ve {tags} var.'**
  String importSelectionSummaryTags(String notes, String tags);

  /// No description provided for @importAllPresentBackup.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Yedekteki {count} notun hepsi zaten Müsvedde\'de bulunuyor.}}'**
  String importAllPresentBackup(int count);

  /// No description provided for @importAllPresentSelection.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Seçilen {count} notun hepsi zaten Müsvedde\'de bulunuyor.}}'**
  String importAllPresentSelection(int count);

  /// No description provided for @importSnPlacement.
  ///
  /// In tr, this message translates to:
  /// **'Notlar \"{folder}\" klasörüne konacak; sonra istediğin klasörlere taşıyabilirsin. Aynı adlı mevcut etiketlerle birleştirilir.'**
  String importSnPlacement(String folder);

  /// No description provided for @importKeepPlacement.
  ///
  /// In tr, this message translates to:
  /// **'Notlar kısa not olarak \"{folder}\" klasörüne konacak; sonra istediğin klasörlere taşıyabilirsin. Keep etiketleri aynı adlı mevcut etiketlerle birleştirilir.'**
  String importKeepPlacement(String folder);

  /// No description provided for @importFilesPlacement.
  ///
  /// In tr, this message translates to:
  /// **'Notlar \"{folder}\" klasörüne konacak; sonra istediğin klasörlere taşıyabilirsin.'**
  String importFilesPlacement(String folder);

  /// No description provided for @importFolderPlacement.
  ///
  /// In tr, this message translates to:
  /// **'Notlar kökte açılacak \"{folder}\" klasörüne, alt klasör yapısı korunarak konacak.'**
  String importFolderPlacement(String folder);

  /// No description provided for @importFrontMatterTags.
  ///
  /// In tr, this message translates to:
  /// **'Ön bilgideki etiketler aynı adlı mevcut etiketlerle birleştirilir.'**
  String get importFrontMatterTags;

  /// No description provided for @importSnTrashed.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Standard Notes\'un çöp kutusundaki {count} not aktarılmayacak.}}'**
  String importSnTrashed(int count);

  /// No description provided for @importKeepTrashed.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Keep\'in çöp kutusundaki {count} not aktarılmayacak.}}'**
  String importKeepTrashed(int count);

  /// No description provided for @importKeepAttachments.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} notun resim ya da ses ekleri alınmayacak; yalnızca metinleri aktarılacak.}}'**
  String importKeepAttachments(int count);

  /// No description provided for @importKeepEmpty.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Metni olmayan {count} not (yalnızca ek içeren) atlandı.}}'**
  String importKeepEmpty(int count);

  /// No description provided for @importKeepDuplicates.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} not seçimde birden fazla kez bulunduğu için bir kez alınacak.}}'**
  String importKeepDuplicates(int count);

  /// No description provided for @importUnreadableFiles.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} dosya okunamadığı için atlandı.}}'**
  String importUnreadableFiles(int count);

  /// No description provided for @importTextDuplicates.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Birebir aynı içerikli {count} dosya yalnızca bir kez alınacak.}}'**
  String importTextDuplicates(int count);

  /// No description provided for @importTextUnsupported.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} dosya desteklenmeyen türde olduğu için atlandı.}}'**
  String importTextUnsupported(int count);

  /// No description provided for @importTextTooLarge.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{5 MB\'tan büyük {count} dosya atlandı.}}'**
  String importTextTooLarge(int count);

  /// No description provided for @importTextUnreadable.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} dosya metin olarak okunamadığı için atlandı.}}'**
  String importTextUnreadable(int count);

  /// No description provided for @importNothingTitle.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktarılacak not yok'**
  String get importNothingTitle;

  /// No description provided for @importNothingMessage.
  ///
  /// In tr, this message translates to:
  /// **'Seçimde içe aktarılabilecek bir dosya bulunamadı.'**
  String get importNothingMessage;

  /// No description provided for @importNothingNewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eklenecek bir şey yok'**
  String get importNothingNewTitle;

  /// No description provided for @importWillAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eklenecek: {items}.'**
  String importWillAdd(String items);

  /// No description provided for @importAlreadyImported.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} not zaten içe aktarılmış; tekrar eklenmeyecek.}}'**
  String importAlreadyImported(int count);

  /// No description provided for @importButton.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktar'**
  String get importButton;

  /// No description provided for @importProgress.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktarılıyor…'**
  String get importProgress;

  /// No description provided for @importDone.
  ///
  /// In tr, this message translates to:
  /// **'{notes} ve {tags} içe aktarıldı.'**
  String importDone(String notes, String tags);

  /// No description provided for @importFilesFolderName.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktarılan dosyalar'**
  String get importFilesFolderName;

  /// No description provided for @importFolderFallbackName.
  ///
  /// In tr, this message translates to:
  /// **'Klasör'**
  String get importFolderFallbackName;

  /// No description provided for @backupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme'**
  String get backupTitle;

  /// No description provided for @backupUseFolder.
  ///
  /// In tr, this message translates to:
  /// **'Bu klasörü kullan'**
  String get backupUseFolder;

  /// No description provided for @backupDriveConnectFailed.
  ///
  /// In tr, this message translates to:
  /// **'Google Drive\'a bağlanılamadı.'**
  String get backupDriveConnectFailed;

  /// No description provided for @backupFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedek alınamadı.'**
  String get backupFailed;

  /// No description provided for @backupDoneDrive.
  ///
  /// In tr, this message translates to:
  /// **'Yedek Google Drive\'a (uygulama klasörü) alındı ve doğrulandı.'**
  String get backupDoneDrive;

  /// No description provided for @backupDone.
  ///
  /// In tr, this message translates to:
  /// **'Yedek alındı ve doğrulandı.'**
  String get backupDone;

  /// No description provided for @backupDoneFile.
  ///
  /// In tr, this message translates to:
  /// **'Yedek alındı ve doğrulandı: {file}'**
  String backupDoneFile(String file);

  /// No description provided for @backupPlaceDrive.
  ///
  /// In tr, this message translates to:
  /// **'Google Drive (uygulama klasörü)'**
  String get backupPlaceDrive;

  /// No description provided for @backupConnected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı'**
  String get backupConnected;

  /// No description provided for @backupAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap: {email}'**
  String backupAccount(String email);

  /// No description provided for @backupCheckingGoogle.
  ///
  /// In tr, this message translates to:
  /// **'Google bağlantısı denetleniyor…'**
  String get backupCheckingGoogle;

  /// No description provided for @backupNotConnected.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bağlı değil. Yedeklerken Google hesabını seçmen istenecek.'**
  String get backupNotConnected;

  /// No description provided for @backupConnectButton.
  ///
  /// In tr, this message translates to:
  /// **'Bağlan'**
  String get backupConnectButton;

  /// No description provided for @backupPlaceLocal.
  ///
  /// In tr, this message translates to:
  /// **'Bu bilgisayarda'**
  String get backupPlaceLocal;

  /// No description provided for @backupChangeFolder.
  ///
  /// In tr, this message translates to:
  /// **'Klasörü değiştir'**
  String get backupChangeFolder;

  /// No description provided for @backupOpenFolder.
  ///
  /// In tr, this message translates to:
  /// **'Klasörü aç'**
  String get backupOpenFolder;

  /// No description provided for @backupDestination.
  ///
  /// In tr, this message translates to:
  /// **'Yedeğin alınacağı yer'**
  String get backupDestination;

  /// No description provided for @backupRunning.
  ///
  /// In tr, this message translates to:
  /// **'Yedek alınıyor…'**
  String get backupRunning;

  /// No description provided for @backupNowButton.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi yedekle'**
  String get backupNowButton;

  /// No description provided for @backupPasswordFirstHint.
  ///
  /// In tr, this message translates to:
  /// **'İlk yedekte bir yedek parolası belirlemen istenecek.'**
  String get backupPasswordFirstHint;

  /// No description provided for @backupNo7zip.
  ///
  /// In tr, this message translates to:
  /// **'7-Zip bulunamadı. Yedek almak ve yedekleri açmak için 7-zip.org adresinden 7-Zip\'i kur.'**
  String get backupNo7zip;

  /// No description provided for @backupSearchAgain.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden ara'**
  String get backupSearchAgain;

  /// No description provided for @backupInfoDrive.
  ///
  /// In tr, this message translates to:
  /// **'Notlar AES-256 ile şifreli bir ZIP arşivi olarak Drive\'ın uygulamaya özel klasörüne kaydedilir. Bu klasör Drive\'da görünmez; yedekleri buradan ya da bilgisayardaki Müsvedde\'den geri yükleyebilirsin. İçinde notlar Markdown dosyaları olarak, klasör yapınla birlikte durur.'**
  String get backupInfoDrive;

  /// No description provided for @backupInfoLocal.
  ///
  /// In tr, this message translates to:
  /// **'Notlar şifreli bir 7-Zip arşivi olarak kaydedilir. Arşivi uygulama olmadan da 7-Zip ve yedek parolanla açabilirsin; içinde notlar Markdown dosyaları olarak, klasör yapınla birlikte durur.'**
  String get backupInfoLocal;

  /// No description provided for @backupPasswordSection.
  ///
  /// In tr, this message translates to:
  /// **'Yedek parolası'**
  String get backupPasswordSection;

  /// No description provided for @backupPasswordSetInfo.
  ///
  /// In tr, this message translates to:
  /// **'Belirlendi. Değiştirirsen yeni parola yalnızca bundan sonraki yedeklerde geçerli olur; eski yedekler eski parolayla açılır.'**
  String get backupPasswordSetInfo;

  /// No description provided for @backupPasswordUnsetPhone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz belirlenmedi. Bilgisayardaki Müsvedde\'de kullandığın yedek parolasını girersen iki cihazın yedekleri aynı parolayla açılır.'**
  String get backupPasswordUnsetPhone;

  /// No description provided for @backupPasswordUnsetLocal.
  ///
  /// In tr, this message translates to:
  /// **'Henüz belirlenmedi. Arşivleri 7-Zip ile açarken bu parolayı gireceksin.'**
  String get backupPasswordUnsetLocal;

  /// No description provided for @backupChangePassword.
  ///
  /// In tr, this message translates to:
  /// **'Parolayı değiştir'**
  String get backupChangePassword;

  /// No description provided for @backupSetPassword.
  ///
  /// In tr, this message translates to:
  /// **'Parola belirle'**
  String get backupSetPassword;

  /// No description provided for @backupAutoTitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik yedekle'**
  String get backupAutoTitle;

  /// No description provided for @backupAutoHint.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikten 2 dakika sonra (PIN kilidi açıksa kilitlerken de). Son 24 saatin tüm yedekleri ve 30 güne kadar her günün son yedeği saklanır; daha eskiler silinir.'**
  String get backupAutoHint;

  /// No description provided for @backupRestoreSection.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme'**
  String get backupRestoreSection;

  /// No description provided for @backupRestoreHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir yedekteki notlardan uygulamada bulunmayanları geri getirir. Mevcut notların üzerine yazılmaz.'**
  String get backupRestoreHint;

  /// No description provided for @backupRestoreDrive.
  ///
  /// In tr, this message translates to:
  /// **'Drive\'daki yedekten…'**
  String get backupRestoreDrive;

  /// No description provided for @backupRestoreFile.
  ///
  /// In tr, this message translates to:
  /// **'Dosyadan…'**
  String get backupRestoreFile;

  /// No description provided for @backupRestoreBackup.
  ///
  /// In tr, this message translates to:
  /// **'Yedekten geri yükle…'**
  String get backupRestoreBackup;

  /// No description provided for @backupLast.
  ///
  /// In tr, this message translates to:
  /// **'Son yedek: {when}'**
  String backupLast(String when);

  /// No description provided for @backupLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konum: {place}'**
  String backupLocation(String place);

  /// No description provided for @backupNone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yedek alınmadı.'**
  String get backupNone;

  /// No description provided for @backupChangePasswordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek parolasını değiştir'**
  String get backupChangePasswordTitle;

  /// No description provided for @backupPasswordWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bu parolayı unutursan yedekleri açamazsın. Ana parolandan farklı bir parola seçmen önerilir.'**
  String get backupPasswordWarning;

  /// No description provided for @backup7zOnPhone.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir .7z yedeği (masaüstünde alınmış). Telefonda yalnızca .zip yedekleri açılır.'**
  String get backup7zOnPhone;

  /// No description provided for @backup7zipMissingRestore.
  ///
  /// In tr, this message translates to:
  /// **'7-Zip bulunamadı. Yedeği açmak için 7-zip.org adresinden kur.'**
  String get backup7zipMissingRestore;

  /// No description provided for @backupWrongPasswordOrCorrupt.
  ///
  /// In tr, this message translates to:
  /// **'Yedek açılamadı. Parola yanlış ya da dosya bozuk olabilir.'**
  String get backupWrongPasswordOrCorrupt;

  /// No description provided for @backupDriveNotConnected.
  ///
  /// In tr, this message translates to:
  /// **'Google Drive bağlı değil.'**
  String get backupDriveNotConnected;

  /// No description provided for @backup7zipMissingBackup.
  ///
  /// In tr, this message translates to:
  /// **'7-Zip bulunamadı. 7-zip.org adresinden kurduktan sonra tekrar dene.'**
  String get backup7zipMissingBackup;

  /// No description provided for @backupNoPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yedek parolası belirlenmemiş.'**
  String get backupNoPassword;

  /// No description provided for @backupDriveNotConnectedHint.
  ///
  /// In tr, this message translates to:
  /// **'Google Drive bağlı değil. Önce senkronizasyon ayarlarından bağlan.'**
  String get backupDriveNotConnectedHint;

  /// No description provided for @backupFailedWith.
  ///
  /// In tr, this message translates to:
  /// **'Yedek alınamadı: {error}'**
  String backupFailedWith(String error);

  /// No description provided for @restoreFileType.
  ///
  /// In tr, this message translates to:
  /// **'Müsvedde yedekleri'**
  String get restoreFileType;

  /// No description provided for @restoreChoose.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get restoreChoose;

  /// No description provided for @restoreLoadingDrive.
  ///
  /// In tr, this message translates to:
  /// **'Drive\'daki yedekler alınıyor…'**
  String get restoreLoadingDrive;

  /// No description provided for @restoreListFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedekler alınamadı'**
  String get restoreListFailed;

  /// No description provided for @restoreNoBackupsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek yok'**
  String get restoreNoBackupsTitle;

  /// No description provided for @restoreNoBackupsMessage.
  ///
  /// In tr, this message translates to:
  /// **'Drive\'da henüz bir yedek bulunmuyor.'**
  String get restoreNoBackupsMessage;

  /// No description provided for @restoreDriveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Drive\'daki yedekler'**
  String get restoreDriveTitle;

  /// No description provided for @restoreOpening.
  ///
  /// In tr, this message translates to:
  /// **'Yedek açılıyor…'**
  String get restoreOpening;

  /// No description provided for @restoreOpenFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedek açılamadı'**
  String get restoreOpenFailed;

  /// No description provided for @restoreWrongPassword.
  ///
  /// In tr, this message translates to:
  /// **'Bu parola yedeği açmadı.'**
  String get restoreWrongPassword;

  /// No description provided for @restoreInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz yedek'**
  String get restoreInvalid;

  /// No description provided for @restoreTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekten geri yükle'**
  String get restoreTitle;

  /// No description provided for @restoreDate.
  ///
  /// In tr, this message translates to:
  /// **'Yedek tarihi: {date}'**
  String restoreDate(String date);

  /// No description provided for @restoreContains.
  ///
  /// In tr, this message translates to:
  /// **'Yedekte {notes}, {folders}, {tags} var.'**
  String restoreContains(String notes, String folders, String tags);

  /// No description provided for @restoreWillAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eklenecek: {notes}, {folders}, {tags}.'**
  String restoreWillAdd(String notes, String folders, String tags);

  /// No description provided for @restoreSkipped.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Uygulamada zaten bulunan {count} not olduğu gibi kalacak; hiçbir notun üzerine yazılmaz. Çöp kutusundaki notlar da \"bulunan\" sayılır; onları çöp kutusundan geri alabilirsin.}}'**
  String restoreSkipped(int count);

  /// No description provided for @restoreProgress.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleniyor…'**
  String get restoreProgress;

  /// No description provided for @restoreDone.
  ///
  /// In tr, this message translates to:
  /// **'{notes}, {folders} ve {tags} geri yüklendi.'**
  String restoreDone(String notes, String folders, String tags);

  /// No description provided for @restorePasswordPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı yedek parolası bu dosyayı açmadı. Yedek, parolayı değiştirmeden önce alınmış olabilir. Bu yedeğin parolasını gir.'**
  String get restorePasswordPrompt;

  /// No description provided for @restoreOpenButton.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get restoreOpenButton;

  /// No description provided for @syncTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon'**
  String get syncTitle;

  /// No description provided for @syncPushed.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} değişiklik gönderildi}}'**
  String syncPushed(int count);

  /// No description provided for @syncPulled.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} değişiklik alındı}}'**
  String syncPulled(int count);

  /// No description provided for @syncConflicts.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} çakışan kopya oluşturuldu}}'**
  String syncConflicts(int count);

  /// No description provided for @syncUpToDate.
  ///
  /// In tr, this message translates to:
  /// **'Her şey güncel.'**
  String get syncUpToDate;

  /// No description provided for @syncDisconnectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kaldırılsın mı?'**
  String get syncDisconnectTitle;

  /// No description provided for @syncDisconnectMessage.
  ///
  /// In tr, this message translates to:
  /// **'Müsvedde\'nin Google hesabına erişim izni geri alınır. Drive\'daki şifreli senkronizasyon dosyaları silinmez; tekrar bağlandığında kaldığın yerden devam edilir.'**
  String get syncDisconnectMessage;

  /// No description provided for @syncDisconnectButton.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı kaldır'**
  String get syncDisconnectButton;

  /// No description provided for @syncIntro.
  ///
  /// In tr, this message translates to:
  /// **'Notların cihazlar arasında Google Drive üzerinden eşitlenir. Drive\'a gönderilen her şey bu cihazda önceden şifrelenir; Google içeriği okuyamaz. Uygulama, Drive\'ında yalnızca kendine ait gizli bir klasörü görür.'**
  String get syncIntro;

  /// No description provided for @syncConnectedAs.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı: {email}'**
  String syncConnectedAs(String email);

  /// No description provided for @syncNotConnected.
  ///
  /// In tr, this message translates to:
  /// **'Google hesabı bağlı değil.'**
  String get syncNotConnected;

  /// No description provided for @syncBrowserOpened.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcıda Google giriş sayfası açıldı. Girişi orada tamamla. Sayfa açılmadıysa bağlantıyı kopyalayıp tarayıcına yapıştır.'**
  String get syncBrowserOpened;

  /// No description provided for @syncSection.
  ///
  /// In tr, this message translates to:
  /// **'Eşitleme'**
  String get syncSection;

  /// No description provided for @syncRunning.
  ///
  /// In tr, this message translates to:
  /// **'Eşitleniyor…'**
  String get syncRunning;

  /// No description provided for @syncNever.
  ///
  /// In tr, this message translates to:
  /// **'Henüz eşitlenmedi.'**
  String get syncNever;

  /// No description provided for @syncLast.
  ///
  /// In tr, this message translates to:
  /// **'Son eşitleme: {date}. {report}'**
  String syncLast(String date, String report);

  /// No description provided for @syncAutoTitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik eşitle'**
  String get syncAutoTitle;

  /// No description provided for @syncAutoHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama açılırken ve dakikada bir; PIN kilidi açıksa kilitlerken de.'**
  String get syncAutoHint;

  /// No description provided for @syncNowButton.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi eşitle'**
  String get syncNowButton;

  /// No description provided for @syncTestButton.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı test et'**
  String get syncTestButton;

  /// No description provided for @syncConnectButton.
  ///
  /// In tr, this message translates to:
  /// **'Google hesabını bağla'**
  String get syncConnectButton;

  /// No description provided for @syncFailed.
  ///
  /// In tr, this message translates to:
  /// **'Eşitleme yapılamadı: {error}'**
  String syncFailed(String error);

  /// No description provided for @syncVaultMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Drive\'daki senkronizasyon başka bir kasaya ait. Bu cihaz, senkronizasyona katılmadan ayrıca kurulmuş. Hiçbir veri gönderilmedi.'**
  String get syncVaultMismatch;

  /// No description provided for @syncBadSegment.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon paketi açılamadı ({segment}): bozuk ya da başka bir kasaya ait.'**
  String syncBadSegment(String segment);

  /// No description provided for @syncMisplacedSegment.
  ///
  /// In tr, this message translates to:
  /// **'Senkronizasyon paketi beklenen yerde değil ({segment}).'**
  String syncMisplacedSegment(String segment);

  /// No description provided for @googleSessionLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı Google oturumu açılamadı: {error}'**
  String googleSessionLoadFailed(String error);

  /// No description provided for @googleTestOk.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı çalışıyor: yazma, okuma ve silme {ms} ms sürdü. Uygulama klasöründe şu an {count} dosya var.'**
  String googleTestOk(int ms, int count);

  /// No description provided for @googleTestFailed.
  ///
  /// In tr, this message translates to:
  /// **'Drive testi başarısız: {error}'**
  String googleTestFailed(String error);

  /// No description provided for @googleDetail.
  ///
  /// In tr, this message translates to:
  /// **' Ayrıntı: {detail}'**
  String googleDetail(String detail);

  /// No description provided for @googleSignInCanceled.
  ///
  /// In tr, this message translates to:
  /// **'Google girişi iptal edildi.{detail}'**
  String googleSignInCanceled(String detail);

  /// No description provided for @googleSignInFailed.
  ///
  /// In tr, this message translates to:
  /// **'Google girişi tamamlanamadı ({code}).{detail}'**
  String googleSignInFailed(String code, String detail);

  /// No description provided for @googleApiError.
  ///
  /// In tr, this message translates to:
  /// **'Google yanıtı {status}: {message}'**
  String googleApiError(String status, String message);

  /// No description provided for @googleAccessDenied.
  ///
  /// In tr, this message translates to:
  /// **'Erişim reddedildi ({message}).'**
  String googleAccessDenied(String message);

  /// No description provided for @googleConsentIncomplete.
  ///
  /// In tr, this message translates to:
  /// **'Google girişi tamamlanmadı ({message}).'**
  String googleConsentIncomplete(String message);

  /// No description provided for @googleRefreshFailed.
  ///
  /// In tr, this message translates to:
  /// **'Google oturumu yenilenemedi; bağlantıyı kaldırıp yeniden bağlan ({message}).'**
  String googleRefreshFailed(String message);

  /// No description provided for @networkProxyHost.
  ///
  /// In tr, this message translates to:
  /// **'Proxy sunucusunun adı çözümlenemedi.'**
  String get networkProxyHost;

  /// No description provided for @networkHostUnresolved.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu adı çözümlenemedi.'**
  String get networkHostUnresolved;

  /// No description provided for @networkConnectFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı.'**
  String get networkConnectFailed;

  /// No description provided for @networkNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu dosyayı bulamadı ya da erişimi reddetti.'**
  String get networkNotFound;

  /// No description provided for @networkTimeout.
  ///
  /// In tr, this message translates to:
  /// **'Zaman aşımı.'**
  String get networkTimeout;

  /// No description provided for @networkTls.
  ///
  /// In tr, this message translates to:
  /// **'Güvenli bağlantı kurulamadı.'**
  String get networkTls;

  /// No description provided for @networkInterrupted.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı yarıda kesildi.'**
  String get networkInterrupted;

  /// No description provided for @networkCert.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu sertifikası doğrulanamadı.'**
  String get networkCert;

  /// No description provided for @networkCurlCode.
  ///
  /// In tr, this message translates to:
  /// **'İndirme başarısız (curl kodu {code}).'**
  String networkCurlCode(int code);

  /// No description provided for @networkCertInspection.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu sertifikası doğrulanamadı. Kurum ağındaki SSL denetimi buna yol açıyor olabilir. ({error})'**
  String networkCertInspection(String error);

  /// No description provided for @networkProxyAuth.
  ///
  /// In tr, this message translates to:
  /// **'Proxy kimlik doğrulaması istiyor (HTTP 407).'**
  String get networkProxyAuth;

  /// No description provided for @networkUnexpected.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu beklenmeyen yanıt verdi ({message}).'**
  String networkUnexpected(String message);

  /// No description provided for @networkSocket.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı. Proxy ayarı okunamamış ya da adrese erişim engelli olabilir. ({detail})'**
  String networkSocket(String detail);

  /// No description provided for @networkSlow.
  ///
  /// In tr, this message translates to:
  /// **'Zaman aşımı; bağlantı çok yavaş ya da engelli.'**
  String get networkSlow;

  /// No description provided for @networkBadVersionInfo.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm bilgisi okunamadı ({message}).'**
  String networkBadVersionInfo(String message);

  /// No description provided for @proxyManual.
  ///
  /// In tr, this message translates to:
  /// **'Proxy (elle ayarlı): {value}'**
  String proxyManual(String value);

  /// No description provided for @proxyPac.
  ///
  /// In tr, this message translates to:
  /// **'Windows otomatik proxy betiği (PAC) kullanıyor: {url}. Uygulama bu betiği okuyamıyor; doğrudan bağlanmaya çalışıyor.'**
  String proxyPac(String url);

  /// No description provided for @proxyNone.
  ///
  /// In tr, this message translates to:
  /// **'Proxy kullanılmıyor (doğrudan bağlantı)'**
  String get proxyNone;

  /// No description provided for @proxyUsing.
  ///
  /// In tr, this message translates to:
  /// **'Proxy: {value}'**
  String proxyUsing(String value);

  /// No description provided for @updatePhoneInfo.
  ///
  /// In tr, this message translates to:
  /// **'Telefonda güncellemeler Google Play üzerinden otomatik olarak gelir.'**
  String get updatePhoneInfo;

  /// No description provided for @updateUnsupported.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme denetimi bu platformda henüz yok.'**
  String get updateUnsupported;

  /// No description provided for @updateChecking.
  ///
  /// In tr, this message translates to:
  /// **'Denetleniyor…'**
  String get updateChecking;

  /// No description provided for @updateDownloading.
  ///
  /// In tr, this message translates to:
  /// **'İndiriliyor… %{percent}'**
  String updateDownloading(int percent);

  /// No description provided for @updateInstallInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kurulum başlamadan önce notların kaydedilir, yedek alınır ve uygulama kapatılır. Kurulum bitince Müsvedde yeniden açılır.'**
  String get updateInstallInfo;

  /// No description provided for @updateUpToDate.
  ///
  /// In tr, this message translates to:
  /// **'En güncel sürümü kullanıyorsun.'**
  String get updateUpToDate;

  /// No description provided for @updateDevBuild.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirme sürümü'**
  String get updateDevBuild;

  /// No description provided for @updateVersion.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String updateVersion(String version);

  /// No description provided for @aboutDescription.
  ///
  /// In tr, this message translates to:
  /// **'Şifreli, kişisel not uygulaması. Notların yalnızca senin cihazlarında ve senin anahtarınla açılır.'**
  String get aboutDescription;

  /// No description provided for @proxyMenuButton.
  ///
  /// In tr, this message translates to:
  /// **'Proxy ayarı…'**
  String get proxyMenuButton;

  /// No description provided for @proxyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Proxy ayarı'**
  String get proxyTitle;

  /// No description provided for @proxyHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama Windows\'un proxy ayarını otomatik bulamıyorsa adresi buraya yaz. Boş bırakırsan otomatik algılanır.'**
  String get proxyHint;

  /// No description provided for @proxyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Proxy sunucusu'**
  String get proxyLabel;

  /// No description provided for @proxySaveAndCheck.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve denetle'**
  String get proxySaveAndCheck;

  /// No description provided for @updateCheckButton.
  ///
  /// In tr, this message translates to:
  /// **'Güncellemeleri denetle'**
  String get updateCheckButton;

  /// No description provided for @updateInstallButton.
  ///
  /// In tr, this message translates to:
  /// **'İndir ve kur'**
  String get updateInstallButton;

  /// No description provided for @updateKeyMissing.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme anahtarı henüz tanımlanmadı.'**
  String get updateKeyMissing;

  /// No description provided for @updateInfoFailed.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme bilgisi alınamadı: {error}'**
  String updateInfoFailed(String error);

  /// No description provided for @updateSignatureInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme bilgisinin imzası doğrulanamadı; güncelleme yapılmadı.'**
  String get updateSignatureInvalid;

  /// No description provided for @updateWrongRepo.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme adresi beklenen depoya ait değil.'**
  String get updateWrongRepo;

  /// No description provided for @updateSizeMismatch.
  ///
  /// In tr, this message translates to:
  /// **'İndirilen dosyanın boyutu beklenenden farklı; silindi.'**
  String get updateSizeMismatch;

  /// No description provided for @updateHashMismatch.
  ///
  /// In tr, this message translates to:
  /// **'İndirilen dosya doğrulanamadı (özet uyuşmuyor); silindi.'**
  String get updateHashMismatch;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme indirilemedi: {error}'**
  String updateDownloadFailed(String error);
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
