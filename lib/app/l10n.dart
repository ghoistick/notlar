import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'app_settings.dart';

export '../l10n/app_localizations.dart';

/// Uygulamanın adı; marka olduğu için çevrilmez.
const appName = 'Müsvedde';

/// Sistem dili desteklenmiyorsa kullanılan dil.
const fallbackLocale = Locale('tr');

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Tercih edilen diller arasından ilk desteklenen; hiçbiri yoksa Türkçe.
/// Yalnızca dil kodu karşılaştırılır (en_GB → en).
Locale resolveAppLocale(Iterable<Locale>? preferred) {
  for (final p in preferred ?? const <Locale>[]) {
    for (final s in AppLocalizations.supportedLocales) {
      if (s.languageCode == p.languageCode) return s;
    }
  }
  return fallbackLocale;
}

/// İşletim sisteminin dil listesine göre seçilecek dil.
Locale systemAppLocale() =>
    resolveAppLocale(WidgetsBinding.instance.platformDispatcher.locales);

/// BuildContext olmayan yerler için seçili dilin metinleri.
///
/// Yalnızca bir kez yazılıp sonra değişmeyen metinler (varsayılan klasör
/// adları, "çakışan kopya" eki gibi) ve servis mesajları için kullanılır.
/// Widget'larda `context.l10n` tercih edilir.
final appL10nProvider = Provider<AppLocalizations>((ref) {
  final explicit = ref.watch(localeSettingProvider).locale;
  final locale =
      explicit != null ? resolveAppLocale([explicit]) : systemAppLocale();
  return lookupAppLocalizations(locale);
});
