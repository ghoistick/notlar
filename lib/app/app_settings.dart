import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../l10n/app_localizations.dart';
import 'paths.dart';

/// Kilit açılmadan önce de gereken, gizli olmayan cihaz ayarları.
///
/// Şifreli veritabanının dışında, uygulamanın destek klasöründe
/// settings.json dosyasında durur. Buraya not içeriği ya da kişisel bilgi
/// konmaz.
class AppSettingsStore {
  Future<File> _file() async {
    final dir = await appDataDirectory();
    return File(p.join(dir.path, 'settings.json'));
  }

  Future<Map<String, dynamic>> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return {};
      return jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      return {}; // bozuk ya da okunamayan ayar dosyası varsayılanlara döner
    }
  }

  /// Yazmalar sıraya alınır: art arda gelen iki güncelleme aynı anda
  /// dosyayı okuyup birbirinin değişikliğini ezmesin. Sıra, tüm
  /// örnekler arasında ortaktır.
  static Future<void> _queue = Future.value();

  Future<void> update(String key, Object? value) {
    return _queue = _queue.then((_) => _write(key, value));
  }

  Future<void> _write(String key, Object? value) async {
    try {
      final data = await load();
      data[key] = value;
      await (await _file()).writeAsString(jsonEncode(data), flush: true);
    } catch (_) {
      // Ayar kaydedilemezse uygulama çalışmaya devam eder.
    }
  }
}

final settingsStoreProvider = Provider((ref) => AppSettingsStore());

/// Uygulama başlamadan önce okunan settings.json içeriği.
///
/// main() dosyayı runApp'ten önce okuyup bu sağlayıcıyı doldurur; böylece
/// tema, dil ve panel düzeni ilk karede doğru gelir (kilit ekranı bir an
/// yanlış dilde görünmez). Doldurulmazsa (testler) boş harita: her ayar
/// varsayılanında başlar.
final initialSettingsProvider =
    Provider<Map<String, dynamic>>((ref) => const {});

// ------------------------------------------------------------------- Tema

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => switch (ref.read(initialSettingsProvider)['theme']) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  void set(ThemeMode mode) {
    state = mode;
    ref.read(settingsStoreProvider).update('theme', mode.name);
  }
}

// -------------------------------------------------------------------- Dil

/// Arayüz dili tercihi.
///
/// settings.json'da `locale` anahtarında `system` ya da bir dil kodu
/// (`tr`, `en`) olarak durur. Anahtar hiç yoksa kullanıcı henüz seçmemiştir:
/// yeni kurulumda ilk ekranda dil sorulur; bu sürümden önce kurulmuş
/// kasalarda ise Türkçe seçilmiş sayılır ([LocaleSettingNotifier.keepLegacyDefault]).
class LocaleSetting {
  static const system = 'system';

  /// [system] ya da desteklenen bir dil kodu.
  final String code;

  /// Kullanıcı bir seçim yaptı ve kaydedildi mi.
  final bool chosen;

  const LocaleSetting(this.code, {required this.chosen});

  /// MaterialApp.locale için: sistem dilinde null.
  Locale? get locale => code == system ? null : Locale(code);

  static bool isSupported(String code) =>
      code == system ||
      AppLocalizations.supportedLocales.any((l) => l.languageCode == code);
}

final localeSettingProvider =
    NotifierProvider<LocaleSettingNotifier, LocaleSetting>(
        LocaleSettingNotifier.new);

class LocaleSettingNotifier extends Notifier<LocaleSetting> {
  @override
  LocaleSetting build() {
    final v = ref.read(initialSettingsProvider)['locale'];
    if (v is! String) {
      return const LocaleSetting(LocaleSetting.system, chosen: false);
    }
    // Kaldırılmış bir dil kayıtlıysa sistem diline dönülür.
    return LocaleSetting(
        LocaleSetting.isSupported(v) ? v : LocaleSetting.system,
        chosen: true);
  }

  /// Seçimi uygular ve kaydeder.
  void set(String code) {
    if (!LocaleSetting.isSupported(code)) return;
    state = LocaleSetting(code, chosen: true);
    ref.read(settingsStoreProvider).update('locale', code);
  }

  /// İlk açılış ekranında önizleme: arayüz hemen o dile geçer ama
  /// kaydedilmez, "Devam" basılana kadar seçilmiş sayılmaz.
  void preview(String code) {
    if (!LocaleSetting.isSupported(code)) return;
    state = LocaleSetting(code, chosen: false);
  }

  /// Dil seçimi gelmeden önce kurulmuş kasalar Türkçede kalır: sistem dili
  /// İngilizce olan bir bilgisayarda güncellemeden sonra arayüz
  /// kendiliğinden değişmesin.
  void keepLegacyDefault() {
    if (!state.chosen) set('tr');
  }
}

// ------------------------------------------------------------- Kilit türü

/// Uygulama açılırken ne sorulsun.
///
/// [none]: hiçbir şey; veri anahtarı cihazın güvenli deposuna bağlı olarak
/// saklanır (varsayılan). [pin]: PIN ya da parmak izi; kilit düğmesi ve
/// otomatik kilit yalnızca bu modda vardır. İki modda da ana parola ayda
/// bir sorulur.
enum LockMode { none, pin }

/// settings.json'da `lockMode`. Kayıt yoksa null: bu sürümden önceki bir
/// kurulumdur; ilk kilit açılışında kurulu PIN'e göre karar verilir
/// (session.dart).
final lockModeProvider =
    NotifierProvider<LockModeNotifier, LockMode?>(LockModeNotifier.new);

class LockModeNotifier extends Notifier<LockMode?> {
  @override
  LockMode? build() =>
      LockMode.values.asNameMap()[ref.read(initialSettingsProvider)['lockMode']];

  void set(LockMode mode) {
    state = mode;
    ref.read(settingsStoreProvider).update('lockMode', mode.name);
  }
}

/// Kilit düğmesi, Ctrl+L ve otomatik kilit yalnızca PIN modunda çalışır.
final lockEnabledProvider =
    Provider<bool>((ref) => ref.watch(lockModeProvider) == LockMode.pin);

// -------------------------------------------------------------- Otomatik kilit

/// Uygulama arka plana geçtikten kaç dakika sonra kilitlensin (yalnızca PIN
/// modunda). 0: hemen, -1: hiçbir zaman. Varsayılan 5 dakika.
final autoLockProvider =
    NotifierProvider<AutoLockNotifier, int>(AutoLockNotifier.new);

class AutoLockNotifier extends Notifier<int> {
  static const options = [0, 1, 5, 15, 60, -1];

  @override
  int build() {
    final v = ref.read(initialSettingsProvider)['autoLockMinutes'];
    return v is int && options.contains(v) ? v : 5;
  }

  void set(int minutes) {
    state = minutes;
    ref.read(settingsStoreProvider).update('autoLockMinutes', minutes);
  }
}

// ------------------------------------------------------------------ Düzen

/// Editördeki metin sütununun genişliği.
///
/// Okunaklı sabit bir sütundur. Geniş, editör alanının büyük kısmını kullanır
/// (kenarlarda ince bir boşluk kalır), çok geniş ekranda 1400 px'te durur.
/// Tam, editör alanının tamamını kullanır.
///
/// Görünen adlar ARB dosyalarındadır (pane_layout.dart: textWidthLabel).
enum TextWidth {
  readable,
  wide,
  full;

  /// [available]: editör alanının genişliği.
  double columnWidth(double available) => switch (this) {
        TextWidth.readable => min(760, available),
        TextWidth.wide => min(available, max(760, min(1400, available * 0.92))),
        TextWidth.full => available,
      };

  /// Metnin iki yanındaki iç boşluk: geniş seçeneklerde daha dar.
  double get sidePadding => this == TextWidth.readable ? 28 : 16;
}

/// Masaüstü panel düzeni ve sol menü bölümlerinin katlanma durumu.
///
/// settings.json içinde tek bir `layout` anahtarında durur. Odak modu
/// dosyaya yazılmaz: uygulama her açılışta normal düzende başlar
/// (kilitleyip açınca ise bellekte kaldığı için korunur).
class LayoutPrefs {
  static const sidebarMin = 180.0, sidebarMax = 400.0, sidebarDefault = 250.0;
  static const listMin = 240.0, listMax = 560.0, listDefault = 340.0;

  final double sidebarWidth;
  final double listWidth;
  final bool sidebarVisible;
  final bool listVisible;
  final bool focusMode;
  final bool foldersCollapsed;
  final bool tagsCollapsed;
  final TextWidth textWidth;
  final TextWidth focusTextWidth;

  const LayoutPrefs({
    this.sidebarWidth = sidebarDefault,
    this.listWidth = listDefault,
    this.sidebarVisible = true,
    this.listVisible = true,
    this.focusMode = false,
    this.foldersCollapsed = false,
    this.tagsCollapsed = false,
    this.textWidth = TextWidth.readable,
    this.focusTextWidth = TextWidth.readable,
  });

  /// Odak modu dikkate alınarak panellerin gerçekten görünüp görünmediği.
  bool get showSidebar => sidebarVisible && !focusMode;
  bool get showList => listVisible && !focusMode;

  LayoutPrefs copyWith({
    double? sidebarWidth,
    double? listWidth,
    bool? sidebarVisible,
    bool? listVisible,
    bool? focusMode,
    bool? foldersCollapsed,
    bool? tagsCollapsed,
    TextWidth? textWidth,
    TextWidth? focusTextWidth,
  }) =>
      LayoutPrefs(
        sidebarWidth: sidebarWidth ?? this.sidebarWidth,
        listWidth: listWidth ?? this.listWidth,
        sidebarVisible: sidebarVisible ?? this.sidebarVisible,
        listVisible: listVisible ?? this.listVisible,
        focusMode: focusMode ?? this.focusMode,
        foldersCollapsed: foldersCollapsed ?? this.foldersCollapsed,
        tagsCollapsed: tagsCollapsed ?? this.tagsCollapsed,
        textWidth: textWidth ?? this.textWidth,
        focusTextWidth: focusTextWidth ?? this.focusTextWidth,
      );

  Map<String, Object?> toJson() => {
        'sidebarWidth': sidebarWidth,
        'listWidth': listWidth,
        'sidebarVisible': sidebarVisible,
        'listVisible': listVisible,
        'foldersCollapsed': foldersCollapsed,
        'tagsCollapsed': tagsCollapsed,
        'textWidth': textWidth.name,
        'focusTextWidth': focusTextWidth.name,
      };

  /// Eksik ya da bozuk değerler varsayılana döner.
  factory LayoutPrefs.fromJson(Map<String, dynamic> j) {
    double width(Object? v, double def, double lo, double hi) =>
        v is num ? v.toDouble().clamp(lo, hi) : def;
    final widths = TextWidth.values.asNameMap();
    return LayoutPrefs(
      sidebarWidth:
          width(j['sidebarWidth'], sidebarDefault, sidebarMin, sidebarMax),
      listWidth: width(j['listWidth'], listDefault, listMin, listMax),
      sidebarVisible: j['sidebarVisible'] != false,
      listVisible: j['listVisible'] != false,
      foldersCollapsed: j['foldersCollapsed'] == true,
      tagsCollapsed: j['tagsCollapsed'] == true,
      textWidth: widths[j['textWidth']] ?? TextWidth.readable,
      focusTextWidth: widths[j['focusTextWidth']] ?? TextWidth.readable,
    );
  }
}

final layoutProvider =
    NotifierProvider<LayoutNotifier, LayoutPrefs>(LayoutNotifier.new);

class LayoutNotifier extends Notifier<LayoutPrefs> {
  @override
  LayoutPrefs build() {
    final raw = ref.read(initialSettingsProvider)['layout'];
    return raw is Map
        ? LayoutPrefs.fromJson(raw.cast<String, dynamic>())
        : const LayoutPrefs();
  }

  void _set(LayoutPrefs p, {bool save = true}) {
    state = p;
    if (save) saveNow();
  }

  /// Geçerli düzeni dosyaya yazar (sürükleme bitince çağrılır).
  void saveNow() =>
      ref.read(settingsStoreProvider).update('layout', state.toJson());

  /// Sol menüyü göster/gizle. Odak modundayken çıkar ve menüyü gösterir.
  void toggleSidebar() => _set(state.focusMode
      ? state.copyWith(focusMode: false, sidebarVisible: true)
      : state.copyWith(sidebarVisible: !state.sidebarVisible));

  /// Not listesini göster/gizle. Odak modundayken çıkar ve listeyi gösterir.
  void toggleList() => _set(state.focusMode
      ? state.copyWith(focusMode: false, listVisible: true)
      : state.copyWith(listVisible: !state.listVisible));

  /// Odak modu yalnızca bellekte tutulur; diğer ayarlara dokunmaz.
  void toggleFocus() => state = state.copyWith(focusMode: !state.focusMode);

  /// Not listesi gizliyse görünür yapar. Değişiklik olduysa true döner.
  bool revealList() {
    if (state.showList) return false;
    _set(state.copyWith(focusMode: false, listVisible: true));
    return true;
  }

  /// Sürükleme sırasında her karede çağrılır; dosyaya yazmaz.
  void setSidebarWidth(double w) => _set(
      state.copyWith(
          sidebarWidth:
              w.clamp(LayoutPrefs.sidebarMin, LayoutPrefs.sidebarMax)),
      save: false);

  void setListWidth(double w) => _set(
      state.copyWith(
          listWidth: w.clamp(LayoutPrefs.listMin, LayoutPrefs.listMax)),
      save: false);

  void resetSidebarWidth() =>
      _set(state.copyWith(sidebarWidth: LayoutPrefs.sidebarDefault));

  void resetListWidth() =>
      _set(state.copyWith(listWidth: LayoutPrefs.listDefault));

  void resetWidths() => _set(state.copyWith(
      sidebarWidth: LayoutPrefs.sidebarDefault,
      listWidth: LayoutPrefs.listDefault));

  void toggleFolders() =>
      _set(state.copyWith(foldersCollapsed: !state.foldersCollapsed));

  void toggleTags() =>
      _set(state.copyWith(tagsCollapsed: !state.tagsCollapsed));

  void setTextWidth(TextWidth w) => _set(state.copyWith(textWidth: w));

  void setFocusTextWidth(TextWidth w) =>
      _set(state.copyWith(focusTextWidth: w));
}
