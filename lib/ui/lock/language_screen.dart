import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_settings.dart';
import '../../app/l10n.dart';
import '../common/language_menu.dart';
import 'lock_widgets.dart';

/// İlk açılış: kurulumdan önce arayüz dili seçilir.
///
/// Seçenekler dokunulunca hemen önizlenir (ekran o dile geçer); seçim
/// "Devam" ile kaydedilir ve kurulum ekranına geçilir.
class LanguageSetupScreen extends ConsumerWidget {
  const LanguageSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final setting = ref.watch(localeSettingProvider);
    final notifier = ref.read(localeSettingProvider.notifier);
    final systemName = lookupAppLocalizations(systemAppLocale()).languageName;

    return LockLayout(
      title: l10n.languageSetupTitle,
      message: l10n.languageSetupMessage,
      children: [
        for (final o in languageOptions(l10n))
          _LanguageTile(
            label: o.code == LocaleSetting.system
                ? l10n.languageSystemResolved(systemName)
                : o.label,
            selected: setting.code == o.code,
            onTap: () => notifier.preview(o.code),
          ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => notifier.set(setting.code),
          child: Text(l10n.commonContinue),
        ),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        selected: selected,
        selectedTileColor: scheme.primaryContainer,
        selectedColor: scheme.onPrimaryContainer,
        leading: Icon(selected
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked),
        title: Text(label),
        onTap: onTap,
      ),
    );
  }
}
