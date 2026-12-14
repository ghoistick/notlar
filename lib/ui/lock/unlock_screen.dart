import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/l10n.dart';
import '../../app/quick_unlock.dart';
import '../../app/session.dart';
import '../../core/crypto/key_manager.dart';
import '../../update/update_service.dart';
import '../update/update_dialog.dart';
import 'lock_widgets.dart';

enum _Mode { loading, pin, password, recovery }

/// Kilit ekranı: PIN / parmak izi (kuruluysa), ana parola, kurtarma anahtarı.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _pin = TextEditingController();
  final _password = TextEditingController();
  final _recovery = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();

  _Mode _mode = _Mode.loading;
  QuickUnlockState? _quick;
  bool _busy = false;
  String? _error;

  /// Aylık ana parola sorusu: bildirim metni dil değişince de güncellensin
  /// diye metin değil durum tutulur.
  bool _passwordDue = false;

  @override
  void initState() {
    super.initState();
    _loadQuick();
  }

  @override
  void dispose() {
    _pin.dispose();
    _password.dispose();
    _recovery.dispose();
    _newPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _loadQuick() async {
    QuickUnlockState? st;
    try {
      st = await ref.read(quickUnlockProvider).state();
    } catch (_) {}
    if (!mounted) return;

    if (st != null && st.passwordDue(DateTime.now())) {
      setState(() {
        _mode = _Mode.password;
        _passwordDue = true;
      });
      return;
    }
    // Kilitsiz mod: cihaz anahtarıyla doğrudan açılır (ör. eski bir sürümden
    // kalma elle kilitleme). Açılamazsa ana parola istenir.
    if (st != null && st.hasDevice && !st.hasPin) {
      if (await ref.read(sessionProvider.notifier).unlockWithDevice()) return;
      if (!mounted) return;
    }
    final pin = st != null && st.hasPin;
    setState(() {
      _quick = pin ? st : null;
      _mode = pin ? _Mode.pin : _Mode.password;
    });
    if (pin && st!.biometric) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _biometric());
    }
  }

  void _toPassword({String? error}) => setState(() {
        _mode = _Mode.password;
        _error = error;
      });

  // ------------------------------------------------------------------ PIN

  Future<void> _unlockPin() async {
    if (!QuickUnlock.isValidPin(_pin.text) || _busy) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).unlockWithPin(_pin.text);
    } on WrongPinException catch (e) {
      _pin.clear();
      if (e.attemptsLeft == 0) {
        _quick = null;
        _toPassword(error: l10n.lockPinTooManyError);
      } else {
        setState(() => _error = l10n.lockPinWrongError(e.attemptsLeft));
      }
    } on QuickUnlockUnavailable catch (e) {
      _quick = null;
      _toPassword(error: quickUnlockMessage(l10n, e.reason));
    } catch (e) {
      if (mounted) setState(() => _error = l10n.lockUnlockFailedError('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _biometric() async {
    if (_busy) return;
    final l10n = context.l10n;
    try {
      final ok = await LocalAuthentication().authenticate(
        localizedReason: l10n.lockBiometricReason,
        biometricOnly: true,
      );
      if (!ok || !mounted) return;
      setState(() => _busy = true);
      await ref.read(sessionProvider.notifier).unlockWithBiometric();
    } on QuickUnlockUnavailable catch (e) {
      _quick = null;
      _toPassword(error: quickUnlockMessage(l10n, e.reason));
    } catch (_) {
      // Vazgeçildi ya da parmak izi kullanılamıyor: PIN ile devam edilir.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // -------------------------------------------------------------- Parola

  Future<void> _unlock() async {
    if (_password.text.isEmpty) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).unlock(_password.text);
    } on WrongPasswordException {
      if (mounted) setState(() => _error = l10n.lockPasswordWrongError);
    } catch (e) {
      if (mounted) setState(() => _error = l10n.lockUnlockFailedError('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final l10n = context.l10n;
    final problem =
        validateNewPassword(_newPassword.text, _confirm.text, l10n);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .resetPassword(_recovery.text, _newPassword.text);
    } on InvalidRecoveryKeyException {
      if (mounted) setState(() => _error = l10n.lockRecoveryKeyInvalidError);
    } catch (e) {
      if (mounted) setState(() => _error = l10n.lockResetFailedError('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ------------------------------------------------------------- Görünüm

  Widget _updateButton() => ListenableBuilder(
        listenable: ref.watch(updateServiceProvider),
        builder: (context, _) {
          final update = ref.read(updateServiceProvider).available;
          if (update == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: OutlinedButton.icon(
              onPressed: () => showAboutUpdateDialog(context),
              icon: const Icon(Icons.system_update_alt, size: 18),
              label: Text(context.l10n.lockUpdateReadyButton(update.version)),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    switch (_mode) {
      case _Mode.loading:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));

      case _Mode.pin:
        return LockLayout(
          title: appName,
          message: l10n.lockPinMessage,
          children: [
            TextField(
              controller: _pin,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: QuickUnlock.maxPinLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 8),
              decoration: InputDecoration(counterText: '', errorText: _error),
              onSubmitted: (_) => _unlockPin(),
            ),
            const SizedBox(height: 16),
            BusyButton(
                label: l10n.lockPinUnlockButton,
                busy: _busy,
                onPressed: _unlockPin),
            if (_quick?.biometric == true) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _busy ? null : _biometric,
                icon: const Icon(Icons.fingerprint),
                label: Text(l10n.lockBiometricButton),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => _toPassword(),
              child: Text(l10n.lockUsePasswordButton),
            ),
            _updateButton(),
          ],
        );

      case _Mode.recovery:
        return LockLayout(
          title: l10n.lockResetTitle,
          message: l10n.lockResetMessage,
          children: [
            TextField(
              controller: _recovery,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.lockRecoveryKeyLabel,
                hintText: 'XXXX-XXXX-XXXX-…',
              ),
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _newPassword,
              label: l10n.lockNewPasswordLabel,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _confirm,
              label: l10n.lockConfirmPasswordLabel,
              errorText: _error,
              onSubmitted: (_) => _reset(),
            ),
            const SizedBox(height: 20),
            BusyButton(
                label: l10n.lockSaveNewPasswordButton,
                busy: _busy,
                onPressed: _reset),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => _toPassword(),
              child: Text(l10n.commonBack),
            ),
          ],
        );

      case _Mode.password:
        return LockLayout(
          title: appName,
          message: _passwordDue
              ? l10n.lockPasswordDueNotice
              : l10n.lockPasswordMessage,
          children: [
            PasswordField(
              controller: _password,
              label: l10n.lockPasswordLabel,
              autofocus: true,
              errorText: _error,
              onSubmitted: (_) => _unlock(),
            ),
            const SizedBox(height: 20),
            BusyButton(
                label: l10n.lockPasswordUnlockButton,
                busy: _busy,
                onPressed: _unlock),
            const SizedBox(height: 8),
            if (_quick != null)
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _mode = _Mode.pin;
                          _error = null;
                        }),
                child: Text(l10n.lockUsePinButton),
              ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                        _mode = _Mode.recovery;
                        _error = null;
                      }),
              child: Text(l10n.lockForgotPasswordButton),
            ),
            _updateButton(),
          ],
        );
    }
  }
}
