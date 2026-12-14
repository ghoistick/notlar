import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_settings.dart';
import '../../app/l10n.dart';

typedef LanguageOption = ({String code, String label});

/// Dil menüsündeki seçenekler: önce "Sistem dili", sonra desteklenen
/// diller kendi adlarıyla, ada göre sıralı. Yeni bir ARB dosyası eklenince
/// burada kendiliğinden görünür.
List<LanguageOption> languageOptions(AppLocalizations l10n) {
  final langs = [
    for (final l in AppLocalizations.supportedLocales)
      (code: l.languageCode, label: lookupAppLocalizations(l).languageName),
  ]..sort((a, b) => a.label.compareTo(b.label));
  return [(code: LocaleSetting.system, label: l10n.languageSystem), ...langs];
}

/// Kilit ve kurulum ekranlarının köşesindeki dil düğmesi.
class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(localeSettingProvider).code;
    return PopupMenuButton<String>(
      tooltip: l10n.languageMenuTooltip,
      icon: const Icon(Icons.translate, size: 20),
      onSelected: (code) => ref.read(localeSettingProvider.notifier).set(code),
      itemBuilder: (_) => [
        for (final o in languageOptions(l10n))
          CheckedPopupMenuItem(
            value: o.code,
            checked: o.code == current,
            child: Text(o.label),
          ),
      ],
    );
  }
}
