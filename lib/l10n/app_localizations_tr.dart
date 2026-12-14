// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get languageName => 'Türkçe';

  @override
  String get languageSystem => 'Sistem dili';

  @override
  String languageSystemResolved(String language) {
    return 'Sistem dili ($language)';
  }

  @override
  String get languageMenuTooltip => 'Dil';

  @override
  String get languageSetupTitle => 'Dilini seç';

  @override
  String get languageSetupMessage =>
      'Arayüz dilini daha sonra kilit ekranından ya da sol menüdeki Görünüm menüsünden değiştirebilirsin.';

  @override
  String get commonContinue => 'Devam';

  @override
  String get commonCreate => 'Oluştur';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonBack => 'Geri dön';

  @override
  String get lockPasswordDueNotice =>
      'Ana parolanı unutmaman için ayda bir kez soruluyor.';

  @override
  String get lockPinTooManyError =>
      'Çok fazla yanlış PIN denemesi. Güvenlik için hızlı kilit açma kapatıldı; ana parolanla aç.';

  @override
  String lockPinWrongError(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PIN yanlış. $count deneme hakkın kaldı.',
    );
    return '$_temp0';
  }

  @override
  String lockUnlockFailedError(String error) {
    return 'Kilit açılamadı: $error';
  }

  @override
  String get lockBiometricReason => 'Müsvedde\'yi açmak için kimliğini doğrula';

  @override
  String get lockPasswordWrongError => 'Parola yanlış.';

  @override
  String get lockRecoveryKeyInvalidError => 'Kurtarma anahtarı geçersiz.';

  @override
  String lockResetFailedError(String error) {
    return 'Parola sıfırlanamadı: $error';
  }

  @override
  String lockUpdateReadyButton(String version) {
    return 'Yeni sürüm hazır: $version';
  }

  @override
  String get lockPinMessage => 'PIN kodunu gir.';

  @override
  String get lockPinUnlockButton => 'Aç';

  @override
  String get lockBiometricButton => 'Parmak iziyle aç';

  @override
  String get lockUsePasswordButton => 'Ana parolayla aç';

  @override
  String get lockResetTitle => 'Parolanı sıfırla';

  @override
  String get lockResetMessage =>
      'Kurtarma anahtarını ve yeni ana parolanı gir. Notların silinmez, yalnızca parola değişir.';

  @override
  String get lockRecoveryKeyLabel => 'Kurtarma anahtarı';

  @override
  String get lockNewPasswordLabel => 'Yeni ana parola';

  @override
  String get lockConfirmPasswordLabel => 'Yeni parolayı tekrar yaz';

  @override
  String get lockSaveNewPasswordButton => 'Yeni parolayı kaydet';

  @override
  String get lockPasswordMessage => 'Devam etmek için ana parolanı gir.';

  @override
  String get lockPasswordLabel => 'Ana parola';

  @override
  String get lockPasswordUnlockButton => 'Kilidi aç';

  @override
  String get lockUsePinButton => 'PIN ile aç';

  @override
  String get lockForgotPasswordButton => 'Parolamı unuttum';

  @override
  String get sidebarLockTooltip => 'Kilitle (Ctrl+L)';

  @override
  String get sidebarAllNotes => 'Tüm notlar';

  @override
  String get sidebarSnippets => 'Kısa notlar';

  @override
  String get sidebarFolders => 'Klasörler';

  @override
  String get sidebarNewFolderTooltip => 'Yeni klasör';

  @override
  String get sidebarFoldersEmptyHint =>
      'Notlarını projelere ayırmak için klasör oluştur.';

  @override
  String get sidebarTags => 'Etiketler';

  @override
  String get sidebarNewTagTooltip => 'Yeni etiket';

  @override
  String get sidebarTagsEmptyHint =>
      'Etiketler klasörden bağımsız olarak notları gruplar.';

  @override
  String get sidebarArchive => 'Arşiv';

  @override
  String get sidebarTrash => 'Çöp kutusu';

  @override
  String get sidebarImport => 'İçe aktar';

  @override
  String get sidebarSecurity => 'Kilit ve güvenlik';

  @override
  String get sidebarSync => 'Senkronizasyon';

  @override
  String get sidebarSyncProblem => 'Senkronizasyon: sorun var';

  @override
  String get sidebarBackup => 'Yedekleme';

  @override
  String get sidebarBackupNeedsSetup => 'Yedekleme: ayar gerekli';

  @override
  String sidebarNewVersion(String version) {
    return 'Yeni sürüm: $version';
  }

  @override
  String get sidebarAbout => 'Hakkında';

  @override
  String get sidebarSectionExpandTooltip => 'Bölümü aç';

  @override
  String get sidebarSectionCollapseTooltip => 'Bölümü daralt';

  @override
  String get sidebarMoreActionsTooltip => 'Diğer işlemler';

  @override
  String get sidebarMenuRename => 'Yeniden adlandır';

  @override
  String get sidebarMenuColor => 'Renk';

  @override
  String get sidebarMenuDelete => 'Sil';

  @override
  String get sidebarFolderAddSubfolder => 'Alt klasör ekle';

  @override
  String get sidebarFolderMoveToRoot => 'Köke taşı';

  @override
  String get sidebarNewFolderTitle => 'Yeni klasör';

  @override
  String get sidebarNewSubfolderTitle => 'Yeni alt klasör';

  @override
  String get sidebarFolderNameLabel => 'Klasör adı';

  @override
  String get sidebarRenameFolderTitle => 'Klasörü yeniden adlandır';

  @override
  String get sidebarFolderColorTitle => 'Klasör rengi';

  @override
  String get sidebarFolderDeleteTitle => 'Klasör silinsin mi?';

  @override
  String sidebarFolderDeleteMessage(String name) {
    return '“$name”, alt klasörleri ve içindeki notlar çöp kutusuna taşınacak. Çöp kutusundan geri yükleyebilirsin.';
  }

  @override
  String get sidebarMoveToTrashButton => 'Çöpe taşı';

  @override
  String get sidebarNewTagTitle => 'Yeni etiket';

  @override
  String get sidebarTagNameLabel => 'Etiket adı';

  @override
  String get sidebarRenameTagTitle => 'Etiketi yeniden adlandır';

  @override
  String get sidebarTagColorTitle => 'Etiket rengi';

  @override
  String get sidebarTagDeleteTitle => 'Etiket silinsin mi?';

  @override
  String sidebarTagDeleteMessage(String name) {
    return '“$name” etiketi tüm notlardan kaldırılacak. Notların kendisi silinmez.';
  }

  @override
  String get sidebarTagDeleteButton => 'Etiketi sil';

  @override
  String get sidebarAppearanceTooltip => 'Görünüm ve dil';

  @override
  String get sidebarThemeSection => 'Tema';

  @override
  String get sidebarLanguageSection => 'Dil';

  @override
  String get themeSystem => 'Sistem ayarını izle';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonRestore => 'Geri yükle';

  @override
  String get commonUndo => 'Geri al';

  @override
  String get commonMoreActionsTooltip => 'Diğer işlemler';

  @override
  String get colorNone => 'Renksiz';

  @override
  String get viewFolderFallback => 'Klasör';

  @override
  String get viewTagFallback => 'Etiket';

  @override
  String get noteUntitled => 'Başlıksız';

  @override
  String get noteListMenuTooltip => 'Klasörler ve etiketler';

  @override
  String get noteListNewSnippetTooltip => 'Yeni kısa not (Ctrl+Shift+N)';

  @override
  String get noteListNewNoteTooltip => 'Yeni not (Ctrl+N)';

  @override
  String get noteListSearchHint => 'Ara';

  @override
  String get noteListClearSearchTooltip => 'Aramayı temizle';

  @override
  String noteListLoadError(String error) {
    return 'Notlar yüklenemedi: $error';
  }

  @override
  String noteListSortTooltip(String sort) {
    return 'Sırala: $sort';
  }

  @override
  String get noteSortUpdated => 'Değiştirme tarihi';

  @override
  String get noteSortCreated => 'Oluşturma tarihi';

  @override
  String get noteSortTitle => 'Başlık';

  @override
  String get noteSortSize => 'Boyut';

  @override
  String get noteSortColor => 'Renk';

  @override
  String get noteSortTag => 'Etiket';

  @override
  String get noteSortRelevance => 'En iyi eşleşme';

  @override
  String get noteSortNewestFirst => 'En yeni önce';

  @override
  String get noteSortOldestFirst => 'En eski önce';

  @override
  String get noteSortLargestFirst => 'En büyük önce';

  @override
  String get noteSortSmallestFirst => 'En küçük önce';

  @override
  String get noteListEmptySnippet => 'Boş kısa not';

  @override
  String get noteListSnippetDragLabel => 'Kısa not';

  @override
  String noteListChecklistProgress(int done, int total) {
    return '$done/$total tamamlandı';
  }

  @override
  String noteListNoResults(String query) {
    return '“$query” için sonuç yok.';
  }

  @override
  String get noteListEmptyAll =>
      'Henüz not yok. Ctrl+N ile ilk notunu oluştur.';

  @override
  String get noteListEmptySnippets =>
      'Kısa not yok. Hap bilgileri burada kart olarak tutabilirsin.';

  @override
  String get noteListEmptyFolder => 'Bu klasörde not yok.';

  @override
  String get noteListEmptyTag => 'Bu etikete sahip not yok.';

  @override
  String get noteListEmptyArchive => 'Arşiv boş.';

  @override
  String get noteListEmptyTrash => 'Çöp kutusu boş.';

  @override
  String get noteActionPin => 'Sabitle';

  @override
  String get noteActionUnpin => 'Sabitlemeyi kaldır';

  @override
  String get noteActionToFullNote => 'Tam nota çevir';

  @override
  String get noteActionToSnippet => 'Kısa nota çevir';

  @override
  String get noteActionMoveMenu => 'Klasöre taşı…';

  @override
  String get noteActionTagsMenu => 'Etiketler…';

  @override
  String get noteActionColorMenu => 'Renk…';

  @override
  String get noteActionArchive => 'Arşivle';

  @override
  String get noteActionUnarchive => 'Arşivden çıkar';

  @override
  String get noteActionTrash => 'Çöpe at';

  @override
  String get noteColorTitle => 'Not rengi';

  @override
  String get noteTrashedSnack => 'Not çöp kutusuna taşındı.';

  @override
  String get noteMoveTitle => 'Klasöre taşı';

  @override
  String get noteMoveNoFolder => 'Klasörsüz';

  @override
  String get noteTagsTitle => 'Etiketler';

  @override
  String get noteTagsNewLabel => 'Yeni etiket';

  @override
  String get noteTagsAddTooltip => 'Etiket ekle';

  @override
  String get noteTagsEmpty => 'Henüz etiket yok. Yukarıdan ekleyebilirsin.';

  @override
  String editorFindRegexError(String error) {
    return 'Geçersiz düzenli ifade: $error';
  }

  @override
  String editorReplaceAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değişiklik yapıldı. Geri almak için notta Ctrl+Z.',
    );
    return '$_temp0';
  }

  @override
  String get editorFindMatchCaseTooltip =>
      'Büyük/küçük harf ve Türkçe karakter duyarlı';

  @override
  String get editorFindWholeWordTooltip => 'Yalnızca tam kelime';

  @override
  String get editorFindRegexTooltip => 'Düzenli ifade';

  @override
  String get editorFindNoResults => 'Sonuç yok';

  @override
  String get editorFindHint => 'Notta ara';

  @override
  String get editorFindPreviousTooltip => 'Önceki (Shift+Enter)';

  @override
  String get editorFindNextTooltip => 'Sonraki (Enter)';

  @override
  String get editorReplaceToggleTooltip => 'Değiştir (Ctrl+H)';

  @override
  String get editorFindCloseTooltip => 'Kapat (Esc)';

  @override
  String get editorReplaceHint => 'Yerine';

  @override
  String get editorReplaceRegexHint => 'Yerine (\$1, \$2… gruplar)';

  @override
  String get editorReplaceButton => 'Değiştir';

  @override
  String get editorReplaceAllShortButton => 'Tümü';

  @override
  String get editorReplaceAllButton => 'Tümünü değiştir';

  @override
  String get editorTitleHint => 'Başlık';

  @override
  String get editorTitleOptionalHint => 'Başlık (isteğe bağlı)';

  @override
  String get editorBodyHint => 'Yazmaya başla…';

  @override
  String get editorTocTitle => 'İçindekiler';

  @override
  String get editorTocFoldAllTooltip => 'Tümünü daralt';

  @override
  String get editorTocUnfoldAllTooltip => 'Tümünü genişlet';

  @override
  String get editorTocEmpty =>
      'Bu notta başlık yok. # ile başlayan satırlar burada listelenir.';

  @override
  String get editorTocUntitledSection => 'Başlıksız bölüm';

  @override
  String get editorTocUnfoldTooltip => 'Bölümü aç';

  @override
  String get editorTocFoldTooltip => 'Bölümü daralt (Ctrl+.)';

  @override
  String get editorToTextTooltip => 'Metne çevir';

  @override
  String get editorToChecklistTooltip => 'Listeye çevir';

  @override
  String get editorFindTooltip => 'Notta ara (Ctrl+F)';

  @override
  String get editorTrashBanner =>
      'Bu not çöp kutusunda. Düzenlemek için geri yükle.';

  @override
  String editorLastEdited(String date) {
    return 'Son düzenleme $date';
  }

  @override
  String get editorEmptyMessage => 'Bir not seç ya da yeni bir not oluştur.';

  @override
  String get editorNewNoteButton => 'Yeni not';

  @override
  String get layoutOpenMenuTooltip => 'Menüyü aç';

  @override
  String get layoutFocusEnterTooltip => 'Odak modu (F11)';

  @override
  String get layoutFocusExitTooltip => 'Odak modundan çık (F11)';

  @override
  String get layoutMenuTooltip => 'Görünüm';

  @override
  String get layoutSidebar => 'Sol menü';

  @override
  String get layoutNoteList => 'Not listesi';

  @override
  String get layoutFocusMode => 'Odak modu (yalnızca editör)';

  @override
  String get layoutTextWidth => 'Metin genişliği';

  @override
  String get layoutFocusTextWidth => 'Odak modunda metin genişliği';

  @override
  String get layoutResetWidths => 'Panel genişliklerini sıfırla';

  @override
  String get textWidthReadable => 'Okunaklı (760 px)';

  @override
  String get textWidthWide => 'Geniş (alanın %92\'si, en fazla 1400 px)';

  @override
  String get textWidthFull => 'Tam genişlik';

  @override
  String get formatHeadingTooltip => 'Başlık';

  @override
  String formatHeadingLevel(int level) {
    return 'Başlık $level';
  }

  @override
  String get formatNormalText => 'Normal metin';

  @override
  String get formatBoldTooltip => 'Kalın (Ctrl+B)';

  @override
  String get formatItalicTooltip => 'İtalik (Ctrl+I)';

  @override
  String get formatStrikeTooltip => 'Üstü çizili';

  @override
  String get formatCodeTooltip => 'Kod';

  @override
  String get formatBulletListTooltip => 'Madde listesi';

  @override
  String get formatTaskListTooltip => 'Yapılacaklar (Ctrl+Enter)';

  @override
  String get formatNumberedListTooltip => 'Numaralı liste';

  @override
  String get formatTextColorTooltip => 'Yazı rengi';

  @override
  String get formatHighlightTooltip => 'Vurgu rengi';

  @override
  String get checklistDeleteCheckedTitle => 'İşaretlenenleri sil';

  @override
  String checklistDeleteCheckedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count işaretli madde silinecek. Gerekirse sürüm geçmişinden geri alabilirsin.',
    );
    return '$_temp0';
  }

  @override
  String get checklistItemHint => 'Liste öğesi';

  @override
  String checklistCheckedSection(int count) {
    return 'İşaretlenenler ($count)';
  }

  @override
  String get checklistActionsTooltip => 'Liste işlemleri';

  @override
  String get checklistUncheckAll => 'Tüm işaretleri kaldır';

  @override
  String get checklistDeleteItemTooltip => 'Öğeyi sil';

  @override
  String get colorRed => 'Kırmızı';

  @override
  String get colorOrange => 'Turuncu';

  @override
  String get colorYellow => 'Sarı';

  @override
  String get colorGreen => 'Yeşil';

  @override
  String get colorTeal => 'Turkuaz';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorPurple => 'Mor';

  @override
  String get colorGray => 'Gri';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonCopy => 'Kopyala';

  @override
  String get lockShowPasswordTooltip => 'Parolayı göster';

  @override
  String get lockHidePasswordTooltip => 'Parolayı gizle';

  @override
  String lockPasswordTooShortError(int min) {
    return 'Parola en az $min karakter olmalı.';
  }

  @override
  String get lockPasswordsMismatchError => 'Parolalar aynı değil.';

  @override
  String get quickPinNotSetUp => 'PIN kilidi kurulu değil; ana parolanla aç.';

  @override
  String get quickBiometricNotSetUp => 'Parmak iziyle açma kurulu değil.';

  @override
  String get quickPinRequired => 'Önce bir PIN belirle.';

  @override
  String get quickCorrupted =>
      'Bu cihazdaki kilit bilgileri bozulmuş; ana parolanla aç.';

  @override
  String get quickSecretMissing =>
      'Bu cihazdaki anahtar bulunamadı; ana parolanla aç.';

  @override
  String get quickDeviceNotSetUp =>
      'Bu cihazda kayıtlı anahtar yok; ana parolanla aç.';

  @override
  String setupFailedError(String error) {
    return 'Kurulum tamamlanamadı: $error';
  }

  @override
  String get setupWelcomeTitle => 'Müsvedde\'ye hoş geldin';

  @override
  String get setupWelcomeMessage =>
      'Bu cihazda Müsvedde\'yi nasıl kullanmak istersin?';

  @override
  String get setupCreateTitle => 'Yeni kasa oluştur';

  @override
  String get setupCreateText =>
      'Müsvedde\'yi ilk kez kullanıyorsan. Notların için yeni bir ana parola belirlersin.';

  @override
  String get setupJoinTitle => 'Mevcut senkronizasyona katıl';

  @override
  String get setupJoinText =>
      'Başka bir cihazda zaten kullanıyorsan. Google hesabına bağlanır, o cihazdaki ana parolanla notlarını buraya getirirsin.';

  @override
  String get setupPasswordTitle => 'Ana parolanı belirle';

  @override
  String get setupPasswordMessage =>
      'Notların bu parolayla şifrelenir. Bu cihazda açılışta sorulmaz; yeni bir cihaz bağlarken ve ayda bir hatırlatma olarak sorulur. Parolayı unutursan notlarına yalnızca bir sonraki adımda vereceğim kurtarma anahtarıyla ulaşabilirsin.';

  @override
  String get setupConfirmPasswordLabel => 'Parolayı tekrar yaz';

  @override
  String get setupPasswordButton => 'Parolayı belirle';

  @override
  String get setupRecoveryCopied =>
      'Kopyalandı. Kaydettikten sonra panoyu temizlemeyi unutma.';

  @override
  String get setupRecoveryTitle => 'Kurtarma anahtarın';

  @override
  String get setupRecoveryMessage =>
      'Parolanı unutursan notlarını bu anahtarla açarsın. Bir kâğıda yaz ya da parola yöneticine kaydet. Bu anahtar bir daha gösterilmeyecek.';

  @override
  String get setupRecoverySavedCheck =>
      'Kurtarma anahtarını güvenli bir yere kaydettim';

  @override
  String get joinGoogleNotConfigured =>
      'Google istemci bilgileri bu sürümde tanımlı değil.';

  @override
  String get joinNoSyncFound =>
      'Bu Google hesabında Müsvedde senkronizasyonu bulunamadı. Önce diğer cihazda Senkronizasyon penceresinden Google hesabını bağla ve bir kez eşitle; ya da burada yeni bir kasa oluştur.';

  @override
  String get joinSignInTimeout =>
      'Giriş 5 dakika içinde tamamlanmadı. Tekrar dene.';

  @override
  String joinConnectFailed(String error) {
    return 'Google hesabına bağlanılamadı: $error';
  }

  @override
  String get joinWrongPassword =>
      'Parola yanlış. Diğer cihazda kullandığın ana parolayı gir.';

  @override
  String joinFailed(String error) {
    return 'Katılım tamamlanamadı: $error';
  }

  @override
  String get joinConnectedMessage =>
      'Google hesabı bağlandı ve senkronizasyon bulundu. Şimdi diğer cihazda kullandığın ana parolayı gir.';

  @override
  String get joinIntroMessage =>
      'Başka bir cihazda kullandığın Müsvedde\'nin notlarını bu cihaza getirir. Önce o cihazda bağladığın Google hesabıyla giriş yap.';

  @override
  String get joinConnectButton => 'Google hesabına bağlan';

  @override
  String get joinBrowserOpened =>
      'Tarayıcıda Google giriş sayfası açıldı. Sayfa açılmadıysa bağlantıyı kopyalayıp tarayıcına yapıştır.';

  @override
  String get joinCopyLinkButton => 'Giriş bağlantısını kopyala';

  @override
  String get joinButton => 'Katıl';

  @override
  String get securityTitle => 'Kilit ve güvenlik';

  @override
  String get securityLockSection => 'Açılışta kilit';

  @override
  String get securityLockIntro =>
      'Ana parola bu cihazda açılışta sorulmaz; unutmaman için ayda bir kez sorulur. Yeni bir cihaz bağlarken de gerekir.';

  @override
  String get securityModeNone => 'Kilit yok';

  @override
  String get securityModeNoneHint =>
      'Uygulama doğrudan açılır. Bu cihazdaki kullanıcı hesabına ya da kilidi açık telefona erişen herkes notlarını görebilir. Drive\'daki veriler ve yedekler yine şifrelidir.';

  @override
  String get securityModePin => 'PIN ya da parmak izi';

  @override
  String securityModePinHint(int max) {
    return 'Açılışta PIN sorulur. PIN yalnızca bu cihazda geçerlidir; $max yanlış denemede kapanır ve ana parola gerekir.';
  }

  @override
  String get securityPinMissing =>
      'PIN kapatıldı (çok fazla yanlış deneme ya da cihaz anahtarı silindi). Uygulama şimdilik ana parolayla açılıyor; yeniden PIN belirle ya da kilidi kapat.';

  @override
  String get securitySetPin => 'PIN belirle';

  @override
  String get securityChangePin => 'PIN\'i değiştir';

  @override
  String get securityToNoneTitle => 'Kilit kapatılsın mı?';

  @override
  String get securityToNoneMessage =>
      'Uygulama bundan sonra parola ya da PIN sormadan açılır.';

  @override
  String get securityToNoneConfirm => 'Kilidi kapat';

  @override
  String get securityBiometricHint =>
      'Parmak izi, PIN\'den daha kolay ama güvenliği telefonun kilidine dayanır.';

  @override
  String get securityBiometricReason => 'Parmak iziyle açmayı etkinleştir';

  @override
  String get securityAutoLockSection => 'Otomatik kilitleme';

  @override
  String get securityAutoLockHint =>
      'Uygulama arka plana geçtikten (telefonda başka uygulamaya geçince, bilgisayarda simge durumuna küçültünce) ne kadar sonra kilitlensin?';

  @override
  String get securityAutoLockNow => 'Hemen';

  @override
  String get securityAutoLockNever => 'Hiçbir zaman';

  @override
  String get securityAutoLockHour => '1 saat sonra';

  @override
  String securityAutoLockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dakika sonra',
    );
    return '$_temp0';
  }

  @override
  String securityPinInvalid(int min, int max) {
    return 'PIN $min-$max rakamdan oluşmalı.';
  }

  @override
  String get securityPinMismatch => 'PIN\'ler aynı değil.';

  @override
  String get securityPinTooEasy =>
      'Bu PIN tahmin edilmesi çok kolay; başka bir PIN seç.';

  @override
  String securityPinLabel(int min, int max) {
    return 'PIN ($min-$max rakam)';
  }

  @override
  String get securityPinConfirmLabel => 'PIN\'i tekrar yaz';

  @override
  String get securityPinWithBiometric => 'Parmak iziyle de açılsın';

  @override
  String get commonOk => 'Tamam';

  @override
  String get commonLoading => 'Yükleniyor…';

  @override
  String countNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not',
    );
    return '$_temp0';
  }

  @override
  String countTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiket',
    );
    return '$_temp0';
  }

  @override
  String countNewTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni etiket',
    );
    return '$_temp0';
  }

  @override
  String countFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klasör',
    );
    return '$_temp0';
  }

  @override
  String get importTitle => 'İçe aktar';

  @override
  String get importStandardNotesSubtitle =>
      'Şifresiz (\"Decrypted\") yedek: .zip ya da .txt';

  @override
  String get importTextFilesTitle => 'Metin ve Markdown dosyaları';

  @override
  String get importTextFilesSubtitle =>
      '.md, .markdown ya da .txt; bir ya da birden çok dosya';

  @override
  String get importFolderTitle => 'Markdown klasörü';

  @override
  String get importFolderSubtitle =>
      'Alt klasörler, klasör ağacı olarak aktarılır';

  @override
  String get importComingSoon => 'Yakında';

  @override
  String get importKeepSubtitle =>
      'Google Takeout: .zip ya da Keep klasöründeki .json dosyaları';

  @override
  String get importSnFileType => 'Standard Notes yedeği';

  @override
  String get importTextFileType => 'Metin ve Markdown';

  @override
  String get importReadingBackup => 'Yedek okunuyor…';

  @override
  String get importReadingKeep => 'Keep notları okunuyor…';

  @override
  String get importReadingFiles => 'Dosyalar okunuyor…';

  @override
  String get importReadingFolder => 'Klasör okunuyor…';

  @override
  String get importChooseFolder => 'Bu klasörü seç';

  @override
  String get importFailedTitle => 'İçe aktarılamadı';

  @override
  String importZipUnreadable(String error) {
    return 'ZIP dosyası okunamadı: $error';
  }

  @override
  String get importSnZipMissingBackup =>
      'ZIP içinde Standard Notes yedek dosyası bulunamadı.';

  @override
  String get importSnNotBackup =>
      'Dosya bir Standard Notes yedeği gibi görünmüyor.';

  @override
  String get importSnEncrypted =>
      'Bu yedek şifreli. Standard Notes\'ta yedeği \"Decrypted\" seçeneğiyle yeniden dışa aktar.';

  @override
  String get importKeepNotFound =>
      'Seçimde Google Keep notu bulunamadı. Google Takeout\'ta \"Keep\"i seçip dışa aktardığın .zip dosyasını ya da içindeki Keep klasöründeki .json dosyalarını seç.';

  @override
  String get importSnReviewTitle => 'Standard Notes\'tan içe aktar';

  @override
  String get importKeepReviewTitle => 'Google Keep\'ten içe aktar';

  @override
  String get importFilesReviewTitle => 'Dosyalardan içe aktar';

  @override
  String get importFolderReviewTitle => 'Klasörden içe aktar';

  @override
  String importBackupSummary(String notes, String tags) {
    return 'Yedekte $notes ve $tags var.';
  }

  @override
  String importSelectionSummary(String notes) {
    return 'Seçimde $notes var.';
  }

  @override
  String importSelectionSummaryTags(String notes, String tags) {
    return 'Seçimde $notes ve $tags var.';
  }

  @override
  String importAllPresentBackup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yedekteki $count notun hepsi zaten Müsvedde\'de bulunuyor.',
    );
    return '$_temp0';
  }

  @override
  String importAllPresentSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seçilen $count notun hepsi zaten Müsvedde\'de bulunuyor.',
    );
    return '$_temp0';
  }

  @override
  String importSnPlacement(String folder) {
    return 'Notlar \"$folder\" klasörüne konacak; sonra istediğin klasörlere taşıyabilirsin. Aynı adlı mevcut etiketlerle birleştirilir.';
  }

  @override
  String importKeepPlacement(String folder) {
    return 'Notlar kısa not olarak \"$folder\" klasörüne konacak; sonra istediğin klasörlere taşıyabilirsin. Keep etiketleri aynı adlı mevcut etiketlerle birleştirilir.';
  }

  @override
  String importFilesPlacement(String folder) {
    return 'Notlar \"$folder\" klasörüne konacak; sonra istediğin klasörlere taşıyabilirsin.';
  }

  @override
  String importFolderPlacement(String folder) {
    return 'Notlar kökte açılacak \"$folder\" klasörüne, alt klasör yapısı korunarak konacak.';
  }

  @override
  String get importFrontMatterTags =>
      'Ön bilgideki etiketler aynı adlı mevcut etiketlerle birleştirilir.';

  @override
  String importSnTrashed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Standard Notes\'un çöp kutusundaki $count not aktarılmayacak.',
    );
    return '$_temp0';
  }

  @override
  String importKeepTrashed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep\'in çöp kutusundaki $count not aktarılmayacak.',
    );
    return '$_temp0';
  }

  @override
  String importKeepAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notun resim ya da ses ekleri alınmayacak; yalnızca metinleri aktarılacak.',
    );
    return '$_temp0';
  }

  @override
  String importKeepEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Metni olmayan $count not (yalnızca ek içeren) atlandı.',
    );
    return '$_temp0';
  }

  @override
  String importKeepDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count not seçimde birden fazla kez bulunduğu için bir kez alınacak.',
    );
    return '$_temp0';
  }

  @override
  String importUnreadableFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya okunamadığı için atlandı.',
    );
    return '$_temp0';
  }

  @override
  String importTextDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Birebir aynı içerikli $count dosya yalnızca bir kez alınacak.',
    );
    return '$_temp0';
  }

  @override
  String importTextUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya desteklenmeyen türde olduğu için atlandı.',
    );
    return '$_temp0';
  }

  @override
  String importTextTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '5 MB\'tan büyük $count dosya atlandı.',
    );
    return '$_temp0';
  }

  @override
  String importTextUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya metin olarak okunamadığı için atlandı.',
    );
    return '$_temp0';
  }

  @override
  String get importNothingTitle => 'İçe aktarılacak not yok';

  @override
  String get importNothingMessage =>
      'Seçimde içe aktarılabilecek bir dosya bulunamadı.';

  @override
  String get importNothingNewTitle => 'Eklenecek bir şey yok';

  @override
  String importWillAdd(String items) {
    return 'Eklenecek: $items.';
  }

  @override
  String importAlreadyImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not zaten içe aktarılmış; tekrar eklenmeyecek.',
    );
    return '$_temp0';
  }

  @override
  String get importButton => 'İçe aktar';

  @override
  String get importProgress => 'İçe aktarılıyor…';

  @override
  String importDone(String notes, String tags) {
    return '$notes ve $tags içe aktarıldı.';
  }

  @override
  String get importFilesFolderName => 'İçe aktarılan dosyalar';

  @override
  String get importFolderFallbackName => 'Klasör';

  @override
  String get backupTitle => 'Yedekleme';

  @override
  String get backupUseFolder => 'Bu klasörü kullan';

  @override
  String get backupDriveConnectFailed => 'Google Drive\'a bağlanılamadı.';

  @override
  String get backupFailed => 'Yedek alınamadı.';

  @override
  String get backupDoneDrive =>
      'Yedek Google Drive\'a (uygulama klasörü) alındı ve doğrulandı.';

  @override
  String get backupDone => 'Yedek alındı ve doğrulandı.';

  @override
  String backupDoneFile(String file) {
    return 'Yedek alındı ve doğrulandı: $file';
  }

  @override
  String get backupPlaceDrive => 'Google Drive (uygulama klasörü)';

  @override
  String get backupConnected => 'Bağlı';

  @override
  String backupAccount(String email) {
    return 'Hesap: $email';
  }

  @override
  String get backupCheckingGoogle => 'Google bağlantısı denetleniyor…';

  @override
  String get backupNotConnected =>
      'Henüz bağlı değil. Yedeklerken Google hesabını seçmen istenecek.';

  @override
  String get backupConnectButton => 'Bağlan';

  @override
  String get backupPlaceLocal => 'Bu bilgisayarda';

  @override
  String get backupChangeFolder => 'Klasörü değiştir';

  @override
  String get backupOpenFolder => 'Klasörü aç';

  @override
  String get backupDestination => 'Yedeğin alınacağı yer';

  @override
  String get backupRunning => 'Yedek alınıyor…';

  @override
  String get backupNowButton => 'Şimdi yedekle';

  @override
  String get backupPasswordFirstHint =>
      'İlk yedekte bir yedek parolası belirlemen istenecek.';

  @override
  String get backupNo7zip =>
      '7-Zip bulunamadı. Yedek almak ve yedekleri açmak için 7-zip.org adresinden 7-Zip\'i kur.';

  @override
  String get backupSearchAgain => 'Yeniden ara';

  @override
  String get backupInfoDrive =>
      'Notlar AES-256 ile şifreli bir ZIP arşivi olarak Drive\'ın uygulamaya özel klasörüne kaydedilir. Bu klasör Drive\'da görünmez; yedekleri buradan ya da bilgisayardaki Müsvedde\'den geri yükleyebilirsin. İçinde notlar Markdown dosyaları olarak, klasör yapınla birlikte durur.';

  @override
  String get backupInfoLocal =>
      'Notlar şifreli bir 7-Zip arşivi olarak kaydedilir. Arşivi uygulama olmadan da 7-Zip ve yedek parolanla açabilirsin; içinde notlar Markdown dosyaları olarak, klasör yapınla birlikte durur.';

  @override
  String get backupPasswordSection => 'Yedek parolası';

  @override
  String get backupPasswordSetInfo =>
      'Belirlendi. Değiştirirsen yeni parola yalnızca bundan sonraki yedeklerde geçerli olur; eski yedekler eski parolayla açılır.';

  @override
  String get backupPasswordUnsetPhone =>
      'Henüz belirlenmedi. Bilgisayardaki Müsvedde\'de kullandığın yedek parolasını girersen iki cihazın yedekleri aynı parolayla açılır.';

  @override
  String get backupPasswordUnsetLocal =>
      'Henüz belirlenmedi. Arşivleri 7-Zip ile açarken bu parolayı gireceksin.';

  @override
  String get backupChangePassword => 'Parolayı değiştir';

  @override
  String get backupSetPassword => 'Parola belirle';

  @override
  String get backupAutoTitle => 'Otomatik yedekle';

  @override
  String get backupAutoHint =>
      'Değişiklikten 2 dakika sonra (PIN kilidi açıksa kilitlerken de). Son 24 saatin tüm yedekleri ve 30 güne kadar her günün son yedeği saklanır; daha eskiler silinir.';

  @override
  String get backupRestoreSection => 'Geri yükleme';

  @override
  String get backupRestoreHint =>
      'Bir yedekteki notlardan uygulamada bulunmayanları geri getirir. Mevcut notların üzerine yazılmaz.';

  @override
  String get backupRestoreDrive => 'Drive\'daki yedekten…';

  @override
  String get backupRestoreFile => 'Dosyadan…';

  @override
  String get backupRestoreBackup => 'Yedekten geri yükle…';

  @override
  String backupLast(String when) {
    return 'Son yedek: $when';
  }

  @override
  String backupLocation(String place) {
    return 'Konum: $place';
  }

  @override
  String get backupNone => 'Henüz yedek alınmadı.';

  @override
  String get backupChangePasswordTitle => 'Yedek parolasını değiştir';

  @override
  String get backupPasswordWarning =>
      'Bu parolayı unutursan yedekleri açamazsın. Ana parolandan farklı bir parola seçmen önerilir.';

  @override
  String get backup7zOnPhone =>
      'Bu bir .7z yedeği (masaüstünde alınmış). Telefonda yalnızca .zip yedekleri açılır.';

  @override
  String get backup7zipMissingRestore =>
      '7-Zip bulunamadı. Yedeği açmak için 7-zip.org adresinden kur.';

  @override
  String get backupWrongPasswordOrCorrupt =>
      'Yedek açılamadı. Parola yanlış ya da dosya bozuk olabilir.';

  @override
  String get backupDriveNotConnected => 'Google Drive bağlı değil.';

  @override
  String get backup7zipMissingBackup =>
      '7-Zip bulunamadı. 7-zip.org adresinden kurduktan sonra tekrar dene.';

  @override
  String get backupNoPassword => 'Yedek parolası belirlenmemiş.';

  @override
  String get backupDriveNotConnectedHint =>
      'Google Drive bağlı değil. Önce senkronizasyon ayarlarından bağlan.';

  @override
  String backupFailedWith(String error) {
    return 'Yedek alınamadı: $error';
  }

  @override
  String get restoreFileType => 'Müsvedde yedekleri';

  @override
  String get restoreChoose => 'Seç';

  @override
  String get restoreLoadingDrive => 'Drive\'daki yedekler alınıyor…';

  @override
  String get restoreListFailed => 'Yedekler alınamadı';

  @override
  String get restoreNoBackupsTitle => 'Yedek yok';

  @override
  String get restoreNoBackupsMessage => 'Drive\'da henüz bir yedek bulunmuyor.';

  @override
  String get restoreDriveTitle => 'Drive\'daki yedekler';

  @override
  String get restoreOpening => 'Yedek açılıyor…';

  @override
  String get restoreOpenFailed => 'Yedek açılamadı';

  @override
  String get restoreWrongPassword => 'Bu parola yedeği açmadı.';

  @override
  String get restoreInvalid => 'Geçersiz yedek';

  @override
  String get restoreTitle => 'Yedekten geri yükle';

  @override
  String restoreDate(String date) {
    return 'Yedek tarihi: $date';
  }

  @override
  String restoreContains(String notes, String folders, String tags) {
    return 'Yedekte $notes, $folders, $tags var.';
  }

  @override
  String restoreWillAdd(String notes, String folders, String tags) {
    return 'Eklenecek: $notes, $folders, $tags.';
  }

  @override
  String restoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Uygulamada zaten bulunan $count not olduğu gibi kalacak; hiçbir notun üzerine yazılmaz. Çöp kutusundaki notlar da \"bulunan\" sayılır; onları çöp kutusundan geri alabilirsin.',
    );
    return '$_temp0';
  }

  @override
  String get restoreProgress => 'Geri yükleniyor…';

  @override
  String restoreDone(String notes, String folders, String tags) {
    return '$notes, $folders ve $tags geri yüklendi.';
  }

  @override
  String get restorePasswordPrompt =>
      'Kayıtlı yedek parolası bu dosyayı açmadı. Yedek, parolayı değiştirmeden önce alınmış olabilir. Bu yedeğin parolasını gir.';

  @override
  String get restoreOpenButton => 'Aç';

  @override
  String get syncTitle => 'Senkronizasyon';

  @override
  String syncPushed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değişiklik gönderildi',
    );
    return '$_temp0';
  }

  @override
  String syncPulled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değişiklik alındı',
    );
    return '$_temp0';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count çakışan kopya oluşturuldu',
    );
    return '$_temp0';
  }

  @override
  String get syncUpToDate => 'Her şey güncel.';

  @override
  String get syncDisconnectTitle => 'Bağlantı kaldırılsın mı?';

  @override
  String get syncDisconnectMessage =>
      'Müsvedde\'nin Google hesabına erişim izni geri alınır. Drive\'daki şifreli senkronizasyon dosyaları silinmez; tekrar bağlandığında kaldığın yerden devam edilir.';

  @override
  String get syncDisconnectButton => 'Bağlantıyı kaldır';

  @override
  String get syncIntro =>
      'Notların cihazlar arasında Google Drive üzerinden eşitlenir. Drive\'a gönderilen her şey bu cihazda önceden şifrelenir; Google içeriği okuyamaz. Uygulama, Drive\'ında yalnızca kendine ait gizli bir klasörü görür.';

  @override
  String syncConnectedAs(String email) {
    return 'Bağlı: $email';
  }

  @override
  String get syncNotConnected => 'Google hesabı bağlı değil.';

  @override
  String get syncBrowserOpened =>
      'Tarayıcıda Google giriş sayfası açıldı. Girişi orada tamamla. Sayfa açılmadıysa bağlantıyı kopyalayıp tarayıcına yapıştır.';

  @override
  String get syncSection => 'Eşitleme';

  @override
  String get syncRunning => 'Eşitleniyor…';

  @override
  String get syncNever => 'Henüz eşitlenmedi.';

  @override
  String syncLast(String date, String report) {
    return 'Son eşitleme: $date. $report';
  }

  @override
  String get syncAutoTitle => 'Otomatik eşitle';

  @override
  String get syncAutoHint =>
      'Uygulama açılırken ve dakikada bir; PIN kilidi açıksa kilitlerken de.';

  @override
  String get syncNowButton => 'Şimdi eşitle';

  @override
  String get syncTestButton => 'Bağlantıyı test et';

  @override
  String get syncConnectButton => 'Google hesabını bağla';

  @override
  String syncFailed(String error) {
    return 'Eşitleme yapılamadı: $error';
  }

  @override
  String get syncVaultMismatch =>
      'Drive\'daki senkronizasyon başka bir kasaya ait. Bu cihaz, senkronizasyona katılmadan ayrıca kurulmuş. Hiçbir veri gönderilmedi.';

  @override
  String syncBadSegment(String segment) {
    return 'Senkronizasyon paketi açılamadı ($segment): bozuk ya da başka bir kasaya ait.';
  }

  @override
  String syncMisplacedSegment(String segment) {
    return 'Senkronizasyon paketi beklenen yerde değil ($segment).';
  }

  @override
  String googleSessionLoadFailed(String error) {
    return 'Kayıtlı Google oturumu açılamadı: $error';
  }

  @override
  String googleTestOk(int ms, int count) {
    return 'Bağlantı çalışıyor: yazma, okuma ve silme $ms ms sürdü. Uygulama klasöründe şu an $count dosya var.';
  }

  @override
  String googleTestFailed(String error) {
    return 'Drive testi başarısız: $error';
  }

  @override
  String googleDetail(String detail) {
    return ' Ayrıntı: $detail';
  }

  @override
  String googleSignInCanceled(String detail) {
    return 'Google girişi iptal edildi.$detail';
  }

  @override
  String googleSignInFailed(String code, String detail) {
    return 'Google girişi tamamlanamadı ($code).$detail';
  }

  @override
  String googleApiError(String status, String message) {
    return 'Google yanıtı $status: $message';
  }

  @override
  String googleAccessDenied(String message) {
    return 'Erişim reddedildi ($message).';
  }

  @override
  String googleConsentIncomplete(String message) {
    return 'Google girişi tamamlanmadı ($message).';
  }

  @override
  String googleRefreshFailed(String message) {
    return 'Google oturumu yenilenemedi; bağlantıyı kaldırıp yeniden bağlan ($message).';
  }

  @override
  String get networkProxyHost => 'Proxy sunucusunun adı çözümlenemedi.';

  @override
  String get networkHostUnresolved => 'Sunucu adı çözümlenemedi.';

  @override
  String get networkConnectFailed => 'Bağlantı kurulamadı.';

  @override
  String get networkNotFound =>
      'Sunucu dosyayı bulamadı ya da erişimi reddetti.';

  @override
  String get networkTimeout => 'Zaman aşımı.';

  @override
  String get networkTls => 'Güvenli bağlantı kurulamadı.';

  @override
  String get networkInterrupted => 'Bağlantı yarıda kesildi.';

  @override
  String get networkCert => 'Sunucu sertifikası doğrulanamadı.';

  @override
  String networkCurlCode(int code) {
    return 'İndirme başarısız (curl kodu $code).';
  }

  @override
  String networkCertInspection(String error) {
    return 'Sunucu sertifikası doğrulanamadı. Kurum ağındaki SSL denetimi buna yol açıyor olabilir. ($error)';
  }

  @override
  String get networkProxyAuth => 'Proxy kimlik doğrulaması istiyor (HTTP 407).';

  @override
  String networkUnexpected(String message) {
    return 'Sunucu beklenmeyen yanıt verdi ($message).';
  }

  @override
  String networkSocket(String detail) {
    return 'Bağlantı kurulamadı. Proxy ayarı okunamamış ya da adrese erişim engelli olabilir. ($detail)';
  }

  @override
  String get networkSlow => 'Zaman aşımı; bağlantı çok yavaş ya da engelli.';

  @override
  String networkBadVersionInfo(String message) {
    return 'Sürüm bilgisi okunamadı ($message).';
  }

  @override
  String proxyManual(String value) {
    return 'Proxy (elle ayarlı): $value';
  }

  @override
  String proxyPac(String url) {
    return 'Windows otomatik proxy betiği (PAC) kullanıyor: $url. Uygulama bu betiği okuyamıyor; doğrudan bağlanmaya çalışıyor.';
  }

  @override
  String get proxyNone => 'Proxy kullanılmıyor (doğrudan bağlantı)';

  @override
  String proxyUsing(String value) {
    return 'Proxy: $value';
  }

  @override
  String get updatePhoneInfo =>
      'Telefonda güncellemeler Google Play üzerinden otomatik olarak gelir.';

  @override
  String get updateUnsupported =>
      'Güncelleme denetimi bu platformda henüz yok.';

  @override
  String get updateChecking => 'Denetleniyor…';

  @override
  String updateDownloading(int percent) {
    return 'İndiriliyor… %$percent';
  }

  @override
  String get updateInstallInfo =>
      'Kurulum başlamadan önce notların kaydedilir, yedek alınır ve uygulama kapatılır. Kurulum bitince Müsvedde yeniden açılır.';

  @override
  String get updateUpToDate => 'En güncel sürümü kullanıyorsun.';

  @override
  String get updateDevBuild => 'Geliştirme sürümü';

  @override
  String updateVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get aboutDescription =>
      'Şifreli, kişisel not uygulaması. Notların yalnızca senin cihazlarında ve senin anahtarınla açılır.';

  @override
  String get proxyMenuButton => 'Proxy ayarı…';

  @override
  String get proxyTitle => 'Proxy ayarı';

  @override
  String get proxyHint =>
      'Uygulama Windows\'un proxy ayarını otomatik bulamıyorsa adresi buraya yaz. Boş bırakırsan otomatik algılanır.';

  @override
  String get proxyLabel => 'Proxy sunucusu';

  @override
  String get proxySaveAndCheck => 'Kaydet ve denetle';

  @override
  String get updateCheckButton => 'Güncellemeleri denetle';

  @override
  String get updateInstallButton => 'İndir ve kur';

  @override
  String get updateKeyMissing => 'Güncelleme anahtarı henüz tanımlanmadı.';

  @override
  String updateInfoFailed(String error) {
    return 'Güncelleme bilgisi alınamadı: $error';
  }

  @override
  String get updateSignatureInvalid =>
      'Güncelleme bilgisinin imzası doğrulanamadı; güncelleme yapılmadı.';

  @override
  String get updateWrongRepo => 'Güncelleme adresi beklenen depoya ait değil.';

  @override
  String get updateSizeMismatch =>
      'İndirilen dosyanın boyutu beklenenden farklı; silindi.';

  @override
  String get updateHashMismatch =>
      'İndirilen dosya doğrulanamadı (özet uyuşmuyor); silindi.';

  @override
  String updateDownloadFailed(String error) {
    return 'Güncelleme indirilemedi: $error';
  }
}
