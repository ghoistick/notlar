// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get languageSystem => 'System language';

  @override
  String languageSystemResolved(String language) {
    return 'System language ($language)';
  }

  @override
  String get languageMenuTooltip => 'Language';

  @override
  String get languageSetupTitle => 'Choose your language';

  @override
  String get languageSetupMessage =>
      'You can change the interface language later from the lock screen or from the Appearance menu in the sidebar.';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCreate => 'Create';

  @override
  String get commonSave => 'Save';

  @override
  String get commonBack => 'Back';

  @override
  String get lockPasswordDueNotice =>
      'Your master password is asked once a month so you don\'t forget it.';

  @override
  String get lockPinTooManyError =>
      'Too many wrong PIN attempts. For your security, quick unlock has been turned off; unlock with your master password.';

  @override
  String lockPinWrongError(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong PIN. $count attempts left.',
      one: 'Wrong PIN. 1 attempt left.',
    );
    return '$_temp0';
  }

  @override
  String lockUnlockFailedError(String error) {
    return 'Couldn\'t unlock: $error';
  }

  @override
  String get lockBiometricReason => 'Verify your identity to open Müsvedde';

  @override
  String get lockPasswordWrongError => 'Wrong password.';

  @override
  String get lockRecoveryKeyInvalidError => 'Invalid recovery key.';

  @override
  String lockResetFailedError(String error) {
    return 'Couldn\'t reset the password: $error';
  }

  @override
  String lockUpdateReadyButton(String version) {
    return 'New version ready: $version';
  }

  @override
  String get lockPinMessage => 'Enter your PIN.';

  @override
  String get lockPinUnlockButton => 'Unlock';

  @override
  String get lockBiometricButton => 'Unlock with fingerprint';

  @override
  String get lockUsePasswordButton => 'Use master password';

  @override
  String get lockResetTitle => 'Reset your password';

  @override
  String get lockResetMessage =>
      'Enter your recovery key and a new master password. Your notes are not deleted; only the password changes.';

  @override
  String get lockRecoveryKeyLabel => 'Recovery key';

  @override
  String get lockNewPasswordLabel => 'New master password';

  @override
  String get lockConfirmPasswordLabel => 'Repeat the new password';

  @override
  String get lockSaveNewPasswordButton => 'Save new password';

  @override
  String get lockPasswordMessage => 'Enter your master password to continue.';

  @override
  String get lockPasswordLabel => 'Master password';

  @override
  String get lockPasswordUnlockButton => 'Unlock';

  @override
  String get lockUsePinButton => 'Use PIN';

  @override
  String get lockForgotPasswordButton => 'I forgot my password';

  @override
  String get sidebarLockTooltip => 'Lock (Ctrl+L)';

  @override
  String get sidebarAllNotes => 'All notes';

  @override
  String get sidebarSnippets => 'Quick notes';

  @override
  String get sidebarFolders => 'Folders';

  @override
  String get sidebarNewFolderTooltip => 'New folder';

  @override
  String get sidebarFoldersEmptyHint =>
      'Create folders to organize your notes by project.';

  @override
  String get sidebarTags => 'Tags';

  @override
  String get sidebarNewTagTooltip => 'New tag';

  @override
  String get sidebarTagsEmptyHint =>
      'Tags group notes independently of folders.';

  @override
  String get sidebarArchive => 'Archive';

  @override
  String get sidebarTrash => 'Trash';

  @override
  String get sidebarImport => 'Import';

  @override
  String get sidebarSecurity => 'Lock & security';

  @override
  String get sidebarSync => 'Sync';

  @override
  String get sidebarSyncProblem => 'Sync: there is a problem';

  @override
  String get sidebarBackup => 'Backup';

  @override
  String get sidebarBackupNeedsSetup => 'Backup: setup needed';

  @override
  String sidebarNewVersion(String version) {
    return 'New version: $version';
  }

  @override
  String get sidebarAbout => 'About';

  @override
  String get sidebarSectionExpandTooltip => 'Expand section';

  @override
  String get sidebarSectionCollapseTooltip => 'Collapse section';

  @override
  String get sidebarMoreActionsTooltip => 'More actions';

  @override
  String get sidebarMenuRename => 'Rename';

  @override
  String get sidebarMenuColor => 'Color';

  @override
  String get sidebarMenuDelete => 'Delete';

  @override
  String get sidebarFolderAddSubfolder => 'Add subfolder';

  @override
  String get sidebarFolderMoveToRoot => 'Move to top level';

  @override
  String get sidebarNewFolderTitle => 'New folder';

  @override
  String get sidebarNewSubfolderTitle => 'New subfolder';

  @override
  String get sidebarFolderNameLabel => 'Folder name';

  @override
  String get sidebarRenameFolderTitle => 'Rename folder';

  @override
  String get sidebarFolderColorTitle => 'Folder color';

  @override
  String get sidebarFolderDeleteTitle => 'Delete folder?';

  @override
  String sidebarFolderDeleteMessage(String name) {
    return '“$name”, its subfolders and the notes in them will be moved to the trash. You can restore them from the trash.';
  }

  @override
  String get sidebarMoveToTrashButton => 'Move to trash';

  @override
  String get sidebarNewTagTitle => 'New tag';

  @override
  String get sidebarTagNameLabel => 'Tag name';

  @override
  String get sidebarRenameTagTitle => 'Rename tag';

  @override
  String get sidebarTagColorTitle => 'Tag color';

  @override
  String get sidebarTagDeleteTitle => 'Delete tag?';

  @override
  String sidebarTagDeleteMessage(String name) {
    return 'The tag “$name” will be removed from all notes. The notes themselves are not deleted.';
  }

  @override
  String get sidebarTagDeleteButton => 'Delete tag';

  @override
  String get sidebarAppearanceTooltip => 'Appearance & language';

  @override
  String get sidebarThemeSection => 'Theme';

  @override
  String get sidebarLanguageSection => 'Language';

  @override
  String get themeSystem => 'Follow system';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRestore => 'Restore';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonMoreActionsTooltip => 'More actions';

  @override
  String get colorNone => 'No color';

  @override
  String get viewFolderFallback => 'Folder';

  @override
  String get viewTagFallback => 'Tag';

  @override
  String get noteUntitled => 'Untitled';

  @override
  String get noteListMenuTooltip => 'Folders and tags';

  @override
  String get noteListNewSnippetTooltip => 'New quick note (Ctrl+Shift+N)';

  @override
  String get noteListNewNoteTooltip => 'New note (Ctrl+N)';

  @override
  String get noteListSearchHint => 'Search';

  @override
  String get noteListClearSearchTooltip => 'Clear search';

  @override
  String noteListLoadError(String error) {
    return 'Couldn\'t load notes: $error';
  }

  @override
  String noteListSortTooltip(String sort) {
    return 'Sort: $sort';
  }

  @override
  String get noteSortUpdated => 'Date modified';

  @override
  String get noteSortCreated => 'Date created';

  @override
  String get noteSortTitle => 'Title';

  @override
  String get noteSortSize => 'Size';

  @override
  String get noteSortColor => 'Color';

  @override
  String get noteSortTag => 'Tag';

  @override
  String get noteSortRelevance => 'Best match';

  @override
  String get noteSortNewestFirst => 'Newest first';

  @override
  String get noteSortOldestFirst => 'Oldest first';

  @override
  String get noteSortLargestFirst => 'Largest first';

  @override
  String get noteSortSmallestFirst => 'Smallest first';

  @override
  String get noteListEmptySnippet => 'Empty quick note';

  @override
  String get noteListSnippetDragLabel => 'Quick note';

  @override
  String noteListChecklistProgress(int done, int total) {
    return '$done/$total done';
  }

  @override
  String noteListNoResults(String query) {
    return 'No results for “$query”.';
  }

  @override
  String get noteListEmptyAll =>
      'No notes yet. Press Ctrl+N to create your first note.';

  @override
  String get noteListEmptySnippets =>
      'No quick notes. Keep bite-sized information here as cards.';

  @override
  String get noteListEmptyFolder => 'There are no notes in this folder.';

  @override
  String get noteListEmptyTag => 'No notes have this tag.';

  @override
  String get noteListEmptyArchive => 'The archive is empty.';

  @override
  String get noteListEmptyTrash => 'The trash is empty.';

  @override
  String get noteActionPin => 'Pin';

  @override
  String get noteActionUnpin => 'Unpin';

  @override
  String get noteActionToFullNote => 'Convert to full note';

  @override
  String get noteActionToSnippet => 'Convert to quick note';

  @override
  String get noteActionMoveMenu => 'Move to folder…';

  @override
  String get noteActionTagsMenu => 'Tags…';

  @override
  String get noteActionColorMenu => 'Color…';

  @override
  String get noteActionArchive => 'Archive';

  @override
  String get noteActionUnarchive => 'Unarchive';

  @override
  String get noteActionTrash => 'Move to trash';

  @override
  String get noteColorTitle => 'Note color';

  @override
  String get noteTrashedSnack => 'Note moved to trash.';

  @override
  String get noteMoveTitle => 'Move to folder';

  @override
  String get noteMoveNoFolder => 'No folder';

  @override
  String get noteTagsTitle => 'Tags';

  @override
  String get noteTagsNewLabel => 'New tag';

  @override
  String get noteTagsAddTooltip => 'Add tag';

  @override
  String get noteTagsEmpty => 'No tags yet. You can add one above.';

  @override
  String editorFindRegexError(String error) {
    return 'Invalid regular expression: $error';
  }

  @override
  String editorReplaceAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replacements made. Press Ctrl+Z in the note to undo.',
      one: '1 replacement made. Press Ctrl+Z in the note to undo.',
    );
    return '$_temp0';
  }

  @override
  String get editorFindMatchCaseTooltip => 'Match case and Turkish characters';

  @override
  String get editorFindWholeWordTooltip => 'Whole word only';

  @override
  String get editorFindRegexTooltip => 'Regular expression';

  @override
  String get editorFindNoResults => 'No results';

  @override
  String get editorFindHint => 'Find in note';

  @override
  String get editorFindPreviousTooltip => 'Previous (Shift+Enter)';

  @override
  String get editorFindNextTooltip => 'Next (Enter)';

  @override
  String get editorReplaceToggleTooltip => 'Replace (Ctrl+H)';

  @override
  String get editorFindCloseTooltip => 'Close (Esc)';

  @override
  String get editorReplaceHint => 'Replace with';

  @override
  String get editorReplaceRegexHint => 'Replace with (\$1, \$2… groups)';

  @override
  String get editorReplaceButton => 'Replace';

  @override
  String get editorReplaceAllShortButton => 'All';

  @override
  String get editorReplaceAllButton => 'Replace all';

  @override
  String get editorTitleHint => 'Title';

  @override
  String get editorTitleOptionalHint => 'Title (optional)';

  @override
  String get editorBodyHint => 'Start writing…';

  @override
  String get editorTocTitle => 'Contents';

  @override
  String get editorTocFoldAllTooltip => 'Collapse all';

  @override
  String get editorTocUnfoldAllTooltip => 'Expand all';

  @override
  String get editorTocEmpty =>
      'This note has no headings. Lines starting with # are listed here.';

  @override
  String get editorTocUntitledSection => 'Untitled section';

  @override
  String get editorTocUnfoldTooltip => 'Expand section';

  @override
  String get editorTocFoldTooltip => 'Collapse section (Ctrl+.)';

  @override
  String get editorToTextTooltip => 'Convert to text';

  @override
  String get editorToChecklistTooltip => 'Convert to checklist';

  @override
  String get editorFindTooltip => 'Find in note (Ctrl+F)';

  @override
  String get editorTrashBanner =>
      'This note is in the trash. Restore it to edit.';

  @override
  String editorLastEdited(String date) {
    return 'Last edited $date';
  }

  @override
  String get editorEmptyMessage => 'Select a note or create a new one.';

  @override
  String get editorNewNoteButton => 'New note';

  @override
  String get layoutOpenMenuTooltip => 'Open menu';

  @override
  String get layoutFocusEnterTooltip => 'Focus mode (F11)';

  @override
  String get layoutFocusExitTooltip => 'Exit focus mode (F11)';

  @override
  String get layoutMenuTooltip => 'View';

  @override
  String get layoutSidebar => 'Sidebar';

  @override
  String get layoutNoteList => 'Note list';

  @override
  String get layoutFocusMode => 'Focus mode (editor only)';

  @override
  String get layoutTextWidth => 'Text width';

  @override
  String get layoutFocusTextWidth => 'Text width in focus mode';

  @override
  String get layoutResetWidths => 'Reset panel widths';

  @override
  String get textWidthReadable => 'Readable (760 px)';

  @override
  String get textWidthWide => 'Wide (92% of the area, up to 1400 px)';

  @override
  String get textWidthFull => 'Full width';

  @override
  String get formatHeadingTooltip => 'Heading';

  @override
  String formatHeadingLevel(int level) {
    return 'Heading $level';
  }

  @override
  String get formatNormalText => 'Normal text';

  @override
  String get formatBoldTooltip => 'Bold (Ctrl+B)';

  @override
  String get formatItalicTooltip => 'Italic (Ctrl+I)';

  @override
  String get formatStrikeTooltip => 'Strikethrough';

  @override
  String get formatCodeTooltip => 'Code';

  @override
  String get formatBulletListTooltip => 'Bulleted list';

  @override
  String get formatTaskListTooltip => 'To-do list (Ctrl+Enter)';

  @override
  String get formatNumberedListTooltip => 'Numbered list';

  @override
  String get formatTextColorTooltip => 'Text color';

  @override
  String get formatHighlightTooltip => 'Highlight color';

  @override
  String get checklistDeleteCheckedTitle => 'Delete checked items';

  @override
  String checklistDeleteCheckedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count checked items will be deleted. You can get them back from the version history if needed.',
      one: '1 checked item will be deleted. You can get it back from the version history if needed.',
    );
    return '$_temp0';
  }

  @override
  String get checklistItemHint => 'List item';

  @override
  String checklistCheckedSection(int count) {
    return 'Checked items ($count)';
  }

  @override
  String get checklistActionsTooltip => 'List actions';

  @override
  String get checklistUncheckAll => 'Uncheck all';

  @override
  String get checklistDeleteItemTooltip => 'Delete item';

  @override
  String get colorRed => 'Red';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorGray => 'Gray';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCopy => 'Copy';

  @override
  String get lockShowPasswordTooltip => 'Show password';

  @override
  String get lockHidePasswordTooltip => 'Hide password';

  @override
  String lockPasswordTooShortError(int min) {
    return 'The password must be at least $min characters long.';
  }

  @override
  String get lockPasswordsMismatchError => 'The passwords don\'t match.';

  @override
  String get quickPinNotSetUp =>
      'PIN lock isn\'t set up; unlock with your master password.';

  @override
  String get quickBiometricNotSetUp => 'Fingerprint unlock isn\'t set up.';

  @override
  String get quickPinRequired => 'Set a PIN first.';

  @override
  String get quickCorrupted =>
      'The unlock data on this device is damaged; unlock with your master password.';

  @override
  String get quickSecretMissing =>
      'The key on this device wasn\'t found; unlock with your master password.';

  @override
  String get quickDeviceNotSetUp =>
      'No key is saved on this device; unlock with your master password.';

  @override
  String setupFailedError(String error) {
    return 'Setup couldn\'t be completed: $error';
  }

  @override
  String get setupWelcomeTitle => 'Welcome to Müsvedde';

  @override
  String get setupWelcomeMessage =>
      'How would you like to use Müsvedde on this device?';

  @override
  String get setupCreateTitle => 'Create a new vault';

  @override
  String get setupCreateText =>
      'If you\'re using Müsvedde for the first time. You\'ll set a new master password for your notes.';

  @override
  String get setupJoinTitle => 'Join an existing sync';

  @override
  String get setupJoinText =>
      'If you already use it on another device. You\'ll connect your Google account and bring your notes here with that device\'s master password.';

  @override
  String get setupPasswordTitle => 'Set your master password';

  @override
  String get setupPasswordMessage =>
      'Your notes are encrypted with this password. It isn\'t asked when the app opens on this device; it\'s asked when you connect a new device and once a month as a reminder. If you forget it, you can reach your notes only with the recovery key shown in the next step.';

  @override
  String get setupConfirmPasswordLabel => 'Repeat the password';

  @override
  String get setupPasswordButton => 'Set password';

  @override
  String get setupRecoveryCopied =>
      'Copied. Remember to clear the clipboard after saving it.';

  @override
  String get setupRecoveryTitle => 'Your recovery key';

  @override
  String get setupRecoveryMessage =>
      'If you forget your password, you\'ll open your notes with this key. Write it on paper or save it in your password manager. It won\'t be shown again.';

  @override
  String get setupRecoverySavedCheck =>
      'I\'ve saved the recovery key in a safe place';

  @override
  String get joinGoogleNotConfigured =>
      'Google client details aren\'t configured in this build.';

  @override
  String get joinNoSyncFound =>
      'No Müsvedde sync was found in this Google account. First connect the Google account on the other device from the Sync window and sync once, or create a new vault here.';

  @override
  String get joinSignInTimeout =>
      'Sign-in wasn\'t completed within 5 minutes. Try again.';

  @override
  String joinConnectFailed(String error) {
    return 'Couldn\'t connect to the Google account: $error';
  }

  @override
  String get joinWrongPassword =>
      'Wrong password. Enter the master password you use on the other device.';

  @override
  String joinFailed(String error) {
    return 'Couldn\'t join: $error';
  }

  @override
  String get joinConnectedMessage =>
      'The Google account is connected and a sync was found. Now enter the master password you use on the other device.';

  @override
  String get joinIntroMessage =>
      'Brings the notes from Müsvedde on another device to this one. First sign in with the Google account you connected on that device.';

  @override
  String get joinConnectButton => 'Connect Google account';

  @override
  String get joinBrowserOpened =>
      'The Google sign-in page opened in your browser. If it didn\'t open, copy the link and paste it into your browser.';

  @override
  String get joinCopyLinkButton => 'Copy sign-in link';

  @override
  String get joinButton => 'Join';

  @override
  String get securityTitle => 'Lock & security';

  @override
  String get securityLockSection => 'Lock on open';

  @override
  String get securityLockIntro =>
      'Your master password isn\'t asked when the app opens on this device; it\'s asked once a month so you don\'t forget it. You\'ll also need it to connect a new device.';

  @override
  String get securityModeNone => 'No lock';

  @override
  String get securityModeNoneHint =>
      'The app opens directly. Anyone with access to this device\'s user account or to the unlocked phone can see your notes. Data on Drive and backups stay encrypted.';

  @override
  String get securityModePin => 'PIN or fingerprint';

  @override
  String securityModePinHint(int max) {
    return 'A PIN is asked when the app opens. The PIN works only on this device; after $max wrong attempts it is turned off and the master password is needed.';
  }

  @override
  String get securityPinMissing =>
      'The PIN was turned off (too many wrong attempts or the device key was removed). For now the app opens with the master password; set a PIN again or turn the lock off.';

  @override
  String get securitySetPin => 'Set PIN';

  @override
  String get securityChangePin => 'Change PIN';

  @override
  String get securityToNoneTitle => 'Turn off the lock?';

  @override
  String get securityToNoneMessage =>
      'From now on the app will open without asking for a password or PIN.';

  @override
  String get securityToNoneConfirm => 'Turn off lock';

  @override
  String get securityBiometricHint =>
      'Fingerprint is easier than a PIN, but its security relies on the phone\'s own lock.';

  @override
  String get securityBiometricReason => 'Turn on fingerprint unlock';

  @override
  String get securityAutoLockSection => 'Auto-lock';

  @override
  String get securityAutoLockHint =>
      'How long after the app goes to the background (switching to another app on the phone, minimizing on the computer) should it lock?';

  @override
  String get securityAutoLockNow => 'Immediately';

  @override
  String get securityAutoLockNever => 'Never';

  @override
  String get securityAutoLockHour => 'After 1 hour';

  @override
  String securityAutoLockMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count minutes',
      one: 'After 1 minute',
    );
    return '$_temp0';
  }

  @override
  String securityPinInvalid(int min, int max) {
    return 'The PIN must be $min-$max digits.';
  }

  @override
  String get securityPinMismatch => 'The PINs don\'t match.';

  @override
  String get securityPinTooEasy =>
      'This PIN is too easy to guess; choose another one.';

  @override
  String securityPinLabel(int min, int max) {
    return 'PIN ($min-$max digits)';
  }

  @override
  String get securityPinConfirmLabel => 'Repeat the PIN';

  @override
  String get securityPinWithBiometric => 'Also unlock with fingerprint';

  @override
  String get commonOk => 'OK';

  @override
  String get commonLoading => 'Loading…';

  @override
  String countNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String countTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String countNewTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new tags',
      one: '1 new tag',
    );
    return '$_temp0';
  }

  @override
  String countFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String get importTitle => 'Import';

  @override
  String get importStandardNotesSubtitle =>
      'Unencrypted (\"Decrypted\") backup: .zip or .txt';

  @override
  String get importTextFilesTitle => 'Text and Markdown files';

  @override
  String get importTextFilesSubtitle =>
      '.md, .markdown or .txt; one or more files';

  @override
  String get importFolderTitle => 'Markdown folder';

  @override
  String get importFolderSubtitle => 'Subfolders are imported as a folder tree';

  @override
  String get importComingSoon => 'Coming soon';

  @override
  String get importKeepSubtitle =>
      'Google Takeout: the .zip or the .json files in the Keep folder';

  @override
  String get importSnFileType => 'Standard Notes backup';

  @override
  String get importTextFileType => 'Text and Markdown';

  @override
  String get importReadingBackup => 'Reading the backup…';

  @override
  String get importReadingKeep => 'Reading Keep notes…';

  @override
  String get importReadingFiles => 'Reading files…';

  @override
  String get importReadingFolder => 'Reading the folder…';

  @override
  String get importChooseFolder => 'Choose this folder';

  @override
  String get importFailedTitle => 'Couldn\'t import';

  @override
  String importZipUnreadable(String error) {
    return 'Couldn\'t read the ZIP file: $error';
  }

  @override
  String get importSnZipMissingBackup =>
      'No Standard Notes backup file was found in the ZIP.';

  @override
  String get importSnNotBackup =>
      'The file doesn\'t look like a Standard Notes backup.';

  @override
  String get importSnEncrypted =>
      'This backup is encrypted. Export it again from Standard Notes with the \"Decrypted\" option.';

  @override
  String get importKeepNotFound =>
      'No Google Keep notes were found in the selection. Choose the .zip you exported from Google Takeout with \"Keep\" selected, or the .json files in its Keep folder.';

  @override
  String get importSnReviewTitle => 'Import from Standard Notes';

  @override
  String get importKeepReviewTitle => 'Import from Google Keep';

  @override
  String get importFilesReviewTitle => 'Import from files';

  @override
  String get importFolderReviewTitle => 'Import from folder';

  @override
  String importBackupSummary(String notes, String tags) {
    return 'The backup contains $notes and $tags.';
  }

  @override
  String importSelectionSummary(String notes) {
    return 'The selection contains $notes.';
  }

  @override
  String importSelectionSummaryTags(String notes, String tags) {
    return 'The selection contains $notes and $tags.';
  }

  @override
  String importAllPresentBackup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count notes in the backup are already in Müsvedde.',
      one: 'The note in the backup is already in Müsvedde.',
    );
    return '$_temp0';
  }

  @override
  String importAllPresentSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count selected notes are already in Müsvedde.',
      one: 'The selected note is already in Müsvedde.',
    );
    return '$_temp0';
  }

  @override
  String importSnPlacement(String folder) {
    return 'Notes will go into the \"$folder\" folder; you can move them later. Tags are merged with existing tags of the same name.';
  }

  @override
  String importKeepPlacement(String folder) {
    return 'Notes will go into the \"$folder\" folder as quick notes; you can move them later. Keep labels are merged with existing tags of the same name.';
  }

  @override
  String importFilesPlacement(String folder) {
    return 'Notes will go into the \"$folder\" folder; you can move them later.';
  }

  @override
  String importFolderPlacement(String folder) {
    return 'Notes will go into a new top-level \"$folder\" folder, keeping the subfolder structure.';
  }

  @override
  String get importFrontMatterTags =>
      'Tags in the front matter are merged with existing tags of the same name.';

  @override
  String importSnTrashed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes in the Standard Notes trash won\'t be imported.',
      one: '1 note in the Standard Notes trash won\'t be imported.',
    );
    return '$_temp0';
  }

  @override
  String importKeepTrashed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes in the Keep trash won\'t be imported.',
      one: '1 note in the Keep trash won\'t be imported.',
    );
    return '$_temp0';
  }

  @override
  String importKeepAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The image or audio attachments of $count notes won\'t be imported; only their text will.',
      one: 'The image or audio attachments of 1 note won\'t be imported; only its text will.',
    );
    return '$_temp0';
  }

  @override
  String importKeepEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes without text (attachments only) were skipped.',
      one: '1 note without text (attachments only) was skipped.',
    );
    return '$_temp0';
  }

  @override
  String importKeepDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notes appear more than once in the selection and will be imported once.',
      one: '1 note appears more than once in the selection and will be imported once.',
    );
    return '$_temp0';
  }

  @override
  String importUnreadableFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn\'t be read and were skipped.',
      one: '1 file couldn\'t be read and was skipped.',
    );
    return '$_temp0';
  }

  @override
  String importTextDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files with identical content will be imported only once.',
      one: '1 file with identical content will be imported only once.',
    );
    return '$_temp0';
  }

  @override
  String importTextUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files of an unsupported type were skipped.',
      one: '1 file of an unsupported type was skipped.',
    );
    return '$_temp0';
  }

  @override
  String importTextTooLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files larger than 5 MB were skipped.',
      one: '1 file larger than 5 MB was skipped.',
    );
    return '$_temp0';
  }

  @override
  String importTextUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files couldn\'t be read as text and were skipped.',
      one: '1 file couldn\'t be read as text and was skipped.',
    );
    return '$_temp0';
  }

  @override
  String get importNothingTitle => 'No notes to import';

  @override
  String get importNothingMessage =>
      'No importable files were found in the selection.';

  @override
  String get importNothingNewTitle => 'Nothing to add';

  @override
  String importWillAdd(String items) {
    return 'To be added: $items.';
  }

  @override
  String importAlreadyImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes were already imported and won\'t be added again.',
      one: '1 note was already imported and won\'t be added again.',
    );
    return '$_temp0';
  }

  @override
  String get importButton => 'Import';

  @override
  String get importProgress => 'Importing…';

  @override
  String importDone(String notes, String tags) {
    return '$notes and $tags imported.';
  }

  @override
  String get importFilesFolderName => 'Imported files';

  @override
  String get importFolderFallbackName => 'Folder';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupUseFolder => 'Use this folder';

  @override
  String get backupDriveConnectFailed => 'Couldn\'t connect to Google Drive.';

  @override
  String get backupFailed => 'The backup failed.';

  @override
  String get backupDoneDrive =>
      'Backed up to Google Drive (app folder) and verified.';

  @override
  String get backupDone => 'Backed up and verified.';

  @override
  String backupDoneFile(String file) {
    return 'Backed up and verified: $file';
  }

  @override
  String get backupPlaceDrive => 'Google Drive (app folder)';

  @override
  String get backupConnected => 'Connected';

  @override
  String backupAccount(String email) {
    return 'Account: $email';
  }

  @override
  String get backupCheckingGoogle => 'Checking the Google connection…';

  @override
  String get backupNotConnected =>
      'Not connected yet. You\'ll be asked to choose your Google account when backing up.';

  @override
  String get backupConnectButton => 'Connect';

  @override
  String get backupPlaceLocal => 'On this computer';

  @override
  String get backupChangeFolder => 'Change folder';

  @override
  String get backupOpenFolder => 'Open folder';

  @override
  String get backupDestination => 'Backup destination';

  @override
  String get backupRunning => 'Backing up…';

  @override
  String get backupNowButton => 'Back up now';

  @override
  String get backupPasswordFirstHint =>
      'You\'ll be asked to set a backup password for the first backup.';

  @override
  String get backupNo7zip =>
      '7-Zip wasn\'t found. Install 7-Zip from 7-zip.org to create and open backups.';

  @override
  String get backupSearchAgain => 'Search again';

  @override
  String get backupInfoDrive =>
      'Notes are saved as an AES-256 encrypted ZIP archive in Drive\'s app-specific folder. This folder isn\'t visible in Drive; you can restore backups from here or from Müsvedde on your computer. Inside, notes are Markdown files with your folder structure.';

  @override
  String get backupInfoLocal =>
      'Notes are saved as an encrypted 7-Zip archive. You can open it without the app using 7-Zip and your backup password; inside, notes are Markdown files with your folder structure.';

  @override
  String get backupPasswordSection => 'Backup password';

  @override
  String get backupPasswordSetInfo =>
      'Set. If you change it, the new password applies only to future backups; older backups open with the old password.';

  @override
  String get backupPasswordUnsetPhone =>
      'Not set yet. If you enter the backup password you use in Müsvedde on your computer, backups from both devices open with the same password.';

  @override
  String get backupPasswordUnsetLocal =>
      'Not set yet. You\'ll enter this password when opening archives with 7-Zip.';

  @override
  String get backupChangePassword => 'Change password';

  @override
  String get backupSetPassword => 'Set password';

  @override
  String get backupAutoTitle => 'Back up automatically';

  @override
  String get backupAutoHint =>
      '2 minutes after a change (and when locking, if the PIN lock is on). All backups from the last 24 hours and the last backup of each day for up to 30 days are kept; older ones are deleted.';

  @override
  String get backupRestoreSection => 'Restore';

  @override
  String get backupRestoreHint =>
      'Brings back the notes from a backup that aren\'t in the app. Existing notes are never overwritten.';

  @override
  String get backupRestoreDrive => 'From a backup on Drive…';

  @override
  String get backupRestoreFile => 'From a file…';

  @override
  String get backupRestoreBackup => 'Restore from backup…';

  @override
  String backupLast(String when) {
    return 'Last backup: $when';
  }

  @override
  String backupLocation(String place) {
    return 'Location: $place';
  }

  @override
  String get backupNone => 'No backup yet.';

  @override
  String get backupChangePasswordTitle => 'Change backup password';

  @override
  String get backupPasswordWarning =>
      'If you forget this password, you can\'t open your backups. Choosing a password different from your master password is recommended.';

  @override
  String get backup7zOnPhone =>
      'This is a .7z backup (made on a computer). Only .zip backups can be opened on the phone.';

  @override
  String get backup7zipMissingRestore =>
      '7-Zip wasn\'t found. Install it from 7-zip.org to open the backup.';

  @override
  String get backupWrongPasswordOrCorrupt =>
      'Couldn\'t open the backup. The password may be wrong or the file damaged.';

  @override
  String get backupDriveNotConnected => 'Google Drive isn\'t connected.';

  @override
  String get backup7zipMissingBackup =>
      '7-Zip wasn\'t found. Install it from 7-zip.org and try again.';

  @override
  String get backupNoPassword => 'No backup password is set.';

  @override
  String get backupDriveNotConnectedHint =>
      'Google Drive isn\'t connected. Connect it first in the sync settings.';

  @override
  String backupFailedWith(String error) {
    return 'The backup failed: $error';
  }

  @override
  String get restoreFileType => 'Müsvedde backups';

  @override
  String get restoreChoose => 'Choose';

  @override
  String get restoreLoadingDrive => 'Getting the backups on Drive…';

  @override
  String get restoreListFailed => 'Couldn\'t get the backups';

  @override
  String get restoreNoBackupsTitle => 'No backups';

  @override
  String get restoreNoBackupsMessage => 'There are no backups on Drive yet.';

  @override
  String get restoreDriveTitle => 'Backups on Drive';

  @override
  String get restoreOpening => 'Opening the backup…';

  @override
  String get restoreOpenFailed => 'Couldn\'t open the backup';

  @override
  String get restoreWrongPassword => 'This password didn\'t open the backup.';

  @override
  String get restoreInvalid => 'Invalid backup';

  @override
  String get restoreTitle => 'Restore from backup';

  @override
  String restoreDate(String date) {
    return 'Backup date: $date';
  }

  @override
  String restoreContains(String notes, String folders, String tags) {
    return 'The backup contains $notes, $folders and $tags.';
  }

  @override
  String restoreWillAdd(String notes, String folders, String tags) {
    return 'To be added: $notes, $folders, $tags.';
  }

  @override
  String restoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notes already in the app stay as they are; no note is overwritten. Notes in the trash also count as present; you can restore them from the trash.',
      one: '1 note already in the app stays as it is; no note is overwritten. Notes in the trash also count as present; you can restore them from the trash.',
    );
    return '$_temp0';
  }

  @override
  String get restoreProgress => 'Restoring…';

  @override
  String restoreDone(String notes, String folders, String tags) {
    return '$notes, $folders and $tags restored.';
  }

  @override
  String get restorePasswordPrompt =>
      'The saved backup password didn\'t open this file. The backup may have been made before the password was changed. Enter this backup\'s password.';

  @override
  String get restoreOpenButton => 'Open';

  @override
  String get syncTitle => 'Sync';

  @override
  String syncPushed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes sent',
      one: '1 change sent',
    );
    return '$_temp0';
  }

  @override
  String syncPulled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes received',
      one: '1 change received',
    );
    return '$_temp0';
  }

  @override
  String syncConflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflicting copies created',
      one: '1 conflicting copy created',
    );
    return '$_temp0';
  }

  @override
  String get syncUpToDate => 'Everything is up to date.';

  @override
  String get syncDisconnectTitle => 'Remove the connection?';

  @override
  String get syncDisconnectMessage =>
      'Müsvedde\'s access to your Google account is revoked. The encrypted sync files on Drive aren\'t deleted; when you connect again, it continues where it left off.';

  @override
  String get syncDisconnectButton => 'Disconnect';

  @override
  String get syncIntro =>
      'Your notes are synced between devices through Google Drive. Everything sent to Drive is encrypted on this device first; Google can\'t read it. The app only sees its own hidden folder in your Drive.';

  @override
  String syncConnectedAs(String email) {
    return 'Connected: $email';
  }

  @override
  String get syncNotConnected => 'No Google account is connected.';

  @override
  String get syncBrowserOpened =>
      'The Google sign-in page opened in your browser. Complete the sign-in there. If it didn\'t open, copy the link and paste it into your browser.';

  @override
  String get syncSection => 'Syncing';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String get syncNever => 'Not synced yet.';

  @override
  String syncLast(String date, String report) {
    return 'Last sync: $date. $report';
  }

  @override
  String get syncAutoTitle => 'Sync automatically';

  @override
  String get syncAutoHint =>
      'When the app opens and every minute; also when locking, if the PIN lock is on.';

  @override
  String get syncNowButton => 'Sync now';

  @override
  String get syncTestButton => 'Test connection';

  @override
  String get syncConnectButton => 'Connect Google account';

  @override
  String syncFailed(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get syncVaultMismatch =>
      'The sync on Drive belongs to a different vault. This device was set up separately instead of joining the sync. Nothing was sent.';

  @override
  String syncBadSegment(String segment) {
    return 'Couldn\'t open a sync package ($segment): it\'s damaged or belongs to another vault.';
  }

  @override
  String syncMisplacedSegment(String segment) {
    return 'A sync package isn\'t where it was expected ($segment).';
  }

  @override
  String googleSessionLoadFailed(String error) {
    return 'Couldn\'t open the saved Google session: $error';
  }

  @override
  String googleTestOk(int ms, int count) {
    return 'The connection works: writing, reading and deleting took $ms ms. The app folder currently has $count files.';
  }

  @override
  String googleTestFailed(String error) {
    return 'Drive test failed: $error';
  }

  @override
  String googleDetail(String detail) {
    return ' Details: $detail';
  }

  @override
  String googleSignInCanceled(String detail) {
    return 'Google sign-in was canceled.$detail';
  }

  @override
  String googleSignInFailed(String code, String detail) {
    return 'Google sign-in couldn\'t be completed ($code).$detail';
  }

  @override
  String googleApiError(String status, String message) {
    return 'Google response $status: $message';
  }

  @override
  String googleAccessDenied(String message) {
    return 'Access denied ($message).';
  }

  @override
  String googleConsentIncomplete(String message) {
    return 'Google sign-in wasn\'t completed ($message).';
  }

  @override
  String googleRefreshFailed(String message) {
    return 'The Google session couldn\'t be renewed; disconnect and connect again ($message).';
  }

  @override
  String get networkProxyHost => 'The proxy server name couldn\'t be resolved.';

  @override
  String get networkHostUnresolved => 'The server name couldn\'t be resolved.';

  @override
  String get networkConnectFailed => 'Couldn\'t connect.';

  @override
  String get networkNotFound =>
      'The server couldn\'t find the file or denied access.';

  @override
  String get networkTimeout => 'Timed out.';

  @override
  String get networkTls => 'Couldn\'t establish a secure connection.';

  @override
  String get networkInterrupted => 'The connection was interrupted.';

  @override
  String get networkCert => 'The server certificate couldn\'t be verified.';

  @override
  String networkCurlCode(int code) {
    return 'Download failed (curl code $code).';
  }

  @override
  String networkCertInspection(String error) {
    return 'The server certificate couldn\'t be verified. SSL inspection on a corporate network may be causing this. ($error)';
  }

  @override
  String get networkProxyAuth =>
      'The proxy requires authentication (HTTP 407).';

  @override
  String networkUnexpected(String message) {
    return 'The server gave an unexpected response ($message).';
  }

  @override
  String networkSocket(String detail) {
    return 'Couldn\'t connect. The proxy setting may not have been read, or access to the address may be blocked. ($detail)';
  }

  @override
  String get networkSlow => 'Timed out; the connection is too slow or blocked.';

  @override
  String networkBadVersionInfo(String message) {
    return 'Couldn\'t read the version information ($message).';
  }

  @override
  String proxyManual(String value) {
    return 'Proxy (set manually): $value';
  }

  @override
  String proxyPac(String url) {
    return 'Windows uses an automatic proxy script (PAC): $url. The app can\'t read this script; it tries to connect directly.';
  }

  @override
  String get proxyNone => 'No proxy (direct connection)';

  @override
  String proxyUsing(String value) {
    return 'Proxy: $value';
  }

  @override
  String get updatePhoneInfo =>
      'On the phone, updates come automatically through Google Play.';

  @override
  String get updateUnsupported =>
      'Update checks aren\'t available on this platform yet.';

  @override
  String get updateChecking => 'Checking…';

  @override
  String updateDownloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get updateInstallInfo =>
      'Before installing, your notes are saved, a backup is made and the app closes. Müsvedde reopens when the installation finishes.';

  @override
  String get updateUpToDate => 'You\'re using the latest version.';

  @override
  String get updateDevBuild => 'Development build';

  @override
  String updateVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDescription =>
      'An encrypted, personal notes app. Your notes open only on your devices and with your key.';

  @override
  String get proxyMenuButton => 'Proxy settings…';

  @override
  String get proxyTitle => 'Proxy settings';

  @override
  String get proxyHint =>
      'If the app can\'t find Windows\' proxy setting automatically, enter the address here. Leave it empty for automatic detection.';

  @override
  String get proxyLabel => 'Proxy server';

  @override
  String get proxySaveAndCheck => 'Save and check';

  @override
  String get updateCheckButton => 'Check for updates';

  @override
  String get updateInstallButton => 'Download and install';

  @override
  String get updateKeyMissing => 'The update key isn\'t configured yet.';

  @override
  String updateInfoFailed(String error) {
    return 'Couldn\'t get update information: $error';
  }

  @override
  String get updateSignatureInvalid =>
      'The update information\'s signature couldn\'t be verified; nothing was updated.';

  @override
  String get updateWrongRepo =>
      'The update address doesn\'t belong to the expected repository.';

  @override
  String get updateSizeMismatch =>
      'The downloaded file\'s size is different than expected; it was deleted.';

  @override
  String get updateHashMismatch =>
      'The downloaded file couldn\'t be verified (hash mismatch); it was deleted.';

  @override
  String updateDownloadFailed(String error) {
    return 'Couldn\'t download the update: $error';
  }
}
