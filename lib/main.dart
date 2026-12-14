import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'app/app_settings.dart';
import 'app/l10n.dart';
import 'app/session.dart';
import 'app/theme.dart';
import 'update/update_service.dart';
import 'ui/common/language_menu.dart';
import 'ui/home/home_screen.dart';
import 'ui/lock/language_screen.dart';
import 'ui/lock/setup_screen.dart';
import 'ui/lock/unlock_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Ayarlar ilk kareden önce okunur: tema ve dil kilit ekranında doğru gelir.
  final settings = await AppSettingsStore().load();
  runApp(ProviderScope(
    overrides: [initialSettingsProvider.overrideWithValue(settings)],
    child: const NotlarApp(),
  ));
}

class NotlarApp extends ConsumerWidget {
  const NotlarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dil seçimi gelmeden önce kurulmuş kasalar Türkçede kalır. Oturum
    // yükleme bitip kilit ekranı gelmeden çalışır, ekran yanlış dilde
    // görünmez.
    ref.listen(sessionProvider, (_, next) {
      if (next is SessionLocked || next is SessionUnlocked) {
        ref.read(localeSettingProvider.notifier).keepLegacyDefault();
      }
    });

    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeSettingProvider.select((s) => s.locale)),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: (locales, _) => resolveAppLocale(locales),
      builder: (context, child) {
        // Tarih biçimleri (format.dart) dil verilmezse bunu kullanır.
        Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
        return child!;
      },
      home: const SessionGate(),
    );
  }
}

/// Oturum durumuna göre doğru ekranı gösterir.
class SessionGate extends ConsumerWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final languageChosen =
        ref.watch(localeSettingProvider.select((s) => s.chosen));
    // Güncelleme denetimi kilit açılmasını beklemez: bir sürüm kilit açmayı
    // bozsa bile düzeltmeyi içeren güncellemeye ulaşılabilir.
    ref.watch(startupUpdateCheckProvider);
    final Widget screen = switch (session) {
      SessionLoading() =>
        const Scaffold(body: Center(child: CircularProgressIndicator())),
      // İlk kurulumda önce dil sorulur.
      SessionNeedsSetup() when !languageChosen => const LanguageSetupScreen(),
      SessionNeedsSetup() => const _WithLanguageButton(child: SetupScreen()),
      SessionLocked() => const _WithLanguageButton(child: UnlockScreen()),
      SessionUnlocked() => const HomeScreen(),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: KeyedSubtree(
        key: ValueKey((session.runtimeType, languageChosen)),
        child: screen,
      ),
    );
  }
}

/// Kilit ve kurulum ekranlarının sağ üst köşesine dil düğmesi koyar.
class _WithLanguageButton extends StatelessWidget {
  final Widget child;
  const _WithLanguageButton({required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      child,
      const PositionedDirectional(
        top: 0,
        end: 0,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(8),
            child: Material(
              type: MaterialType.transparency,
              child: LanguageMenuButton(),
            ),
          ),
        ),
      ),
    ]);
  }
}
