import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/app_settings.dart';
import '../../app/l10n.dart';
import '../../app/quick_unlock.dart';
import '../../app/session.dart';
import '../common/dialogs.dart';
import 'lock_widgets.dart';

Future<void> showSecurityDialog(BuildContext context) {
  return showDialog<void>(context: context, builder: (_) => const _SecurityDialog());
}

/// Kilit ve güvenlik: açılışta kilit türü (yok / PIN), parmak izi ve
/// otomatik kilitleme.
class _SecurityDialog extends ConsumerStatefulWidget {
  const _SecurityDialog();

  @override
  ConsumerState<_SecurityDialog> createState() => _SecurityDialogState();
}

class _SecurityDialogState extends ConsumerState<_SecurityDialog> {
  QuickUnlockState? _state;
  bool _biometricAvailable = false;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final st = await ref.read(quickUnlockProvider).state();
    var bio = false;
    try {
      final auth = LocalAuthentication();
      bio = await auth.isDeviceSupported() &&
          (await auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _state = st;
      _biometricAvailable = bio;
      _loading = false;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      await _load();
    } on QuickUnlockUnavailable catch (e) {
      if (mounted) setState(() => _error = quickUnlockMessage(l10n, e.reason));
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// PIN belirler ya da değiştirir; PIN moduna geçişte de kullanılır.
  Future<void> _setPin() async {
    final result = await showDialog<(String, bool)>(
      context: context,
      builder: (_) => _PinDialog(
        biometricAvailable: _biometricAvailable,
        biometricInitially: _state?.biometric ?? _biometricAvailable,
      ),
    );
    if (result == null) return;
    final (pin, biometric) = result;
    // Pencere kapandıktan sonra ref geçersizleşebilir: önce okunur.
    final quick = ref.read(quickUnlockProvider);
    final dataKey = ref.read(vaultProvider).dataKeyCopy();
    final session = ref.read(sessionProvider.notifier);
    await _run(() async {
      await quick.enable(dataKey: dataKey, pin: pin, biometric: biometric);
      await session.setLockMode(LockMode.pin);
    });
  }

  Future<void> _toNone() async {
    final l10n = context.l10n;
    final session = ref.read(sessionProvider.notifier);
    final ok = await showConfirmDialog(
      context,
      title: l10n.securityToNoneTitle,
      message: l10n.securityToNoneMessage,
      confirmLabel: l10n.securityToNoneConfirm,
    );
    if (ok) await _run(() => session.setLockMode(LockMode.none));
  }

  Future<void> _toggleBiometric(bool value) async {
    final quick = ref.read(quickUnlockProvider);
    final dataKey = ref.read(vaultProvider).dataKeyCopy();
    if (value) {
      // Parmak izinin gerçekten çalıştığını açmadan önce doğrula.
      final ok = await LocalAuthentication().authenticate(
        localizedReason: context.l10n.securityBiometricReason,
        biometricOnly: true,
      );
      if (!ok) return;
    }
    await _run(() => quick.setBiometric(value, dataKey));
  }

  static String _lockLabel(AppLocalizations l10n, int m) => switch (m) {
        0 => l10n.securityAutoLockNow,
        -1 => l10n.securityAutoLockNever,
        60 => l10n.securityAutoLockHour,
        _ => l10n.securityAutoLockMinutes(m),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final muted =
        theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final heading =
        theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);
    final st = _state;
    final mode = ref.watch(lockModeProvider) ?? LockMode.none;
    final hasPin = st?.hasPin == true;
    final autoLock = ref.watch(autoLockProvider);

    return AlertDialog(
      title: Text(l10n.securityTitle),
      content: SizedBox(
        width: 460,
        child: _loading
            ? const SizedBox(
                height: 120, child: Center(child: CircularProgressIndicator()))
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.securityLockSection, style: heading),
                    const SizedBox(height: 4),
                    Text(l10n.securityLockIntro, style: muted),
                    const SizedBox(height: 10),
                    _ModeTile(
                      title: l10n.securityModeNone,
                      text: l10n.securityModeNoneHint,
                      selected: mode == LockMode.none,
                      onTap: _busy || mode == LockMode.none ? null : _toNone,
                    ),
                    const SizedBox(height: 6),
                    _ModeTile(
                      title: l10n.securityModePin,
                      text: l10n.securityModePinHint(QuickUnlock.maxAttempts),
                      selected: mode == LockMode.pin,
                      onTap: _busy || mode == LockMode.pin ? null : _setPin,
                    ),
                    if (mode == LockMode.pin) ...[
                      if (!hasPin) ...[
                        const SizedBox(height: 10),
                        Text(l10n.securityPinMissing,
                            style: TextStyle(color: scheme.error)),
                      ],
                      const SizedBox(height: 10),
                      FilledButton.tonal(
                        onPressed: _busy ? null : _setPin,
                        child: Text(hasPin
                            ? l10n.securityChangePin
                            : l10n.securitySetPin),
                      ),
                      if (hasPin && _biometricAvailable)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: st!.biometric,
                          onChanged: _busy ? null : _toggleBiometric,
                          title: Text(l10n.lockBiometricButton),
                          subtitle:
                              Text(l10n.securityBiometricHint, style: muted),
                        ),
                      const SizedBox(height: 20),
                      Text(l10n.securityAutoLockSection, style: heading),
                      const SizedBox(height: 4),
                      Text(l10n.securityAutoLockHint, style: muted),
                      const SizedBox(height: 8),
                      DropdownButton<int>(
                        value: autoLock,
                        onChanged: (v) {
                          if (v != null) {
                            ref.read(autoLockProvider.notifier).set(v);
                          }
                        },
                        items: [
                          for (final m in AutoLockNotifier.options)
                            DropdownMenuItem(
                                value: m, child: Text(_lockLabel(l10n, m))),
                        ],
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: TextStyle(color: scheme.error)),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}

/// Kilit türü seçeneği: seçim düğmesi, başlık ve açıklama.
class _ModeTile extends StatelessWidget {
  final String title;
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  const _ModeTile({
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 20,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(text,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant, height: 1.4)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// PIN'i iki kez sorar; parmak izi seçeneğini de sunar.
class _PinDialog extends StatefulWidget {
  final bool biometricAvailable;
  final bool biometricInitially;

  const _PinDialog({required this.biometricAvailable, required this.biometricInitially});

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  late bool _biometric = widget.biometricAvailable && widget.biometricInitially;
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    if (!QuickUnlock.isValidPin(_pin.text)) {
      setState(() => _error = l10n.securityPinInvalid(
          QuickUnlock.minPinLength, QuickUnlock.maxPinLength));
      return;
    }
    if (_pin.text != _confirm.text) {
      setState(() => _error = l10n.securityPinMismatch);
      return;
    }
    if (RegExp(r'^(\d)\1+$').hasMatch(_pin.text) || '0123456789'.contains(_pin.text)) {
      setState(() => _error = l10n.securityPinTooEasy);
      return;
    }
    Navigator.of(context).pop((_pin.text, _biometric));
  }

  Widget _field(TextEditingController c, String label, {bool autofocus = false}) =>
      TextField(
        controller: c,
        autofocus: autofocus,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: QuickUnlock.maxPinLength,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label, counterText: ''),
        onSubmitted: (_) => _submit(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.securitySetPin),
      content: SizedBox(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _field(
              _pin,
              l10n.securityPinLabel(
                  QuickUnlock.minPinLength, QuickUnlock.maxPinLength),
              autofocus: true),
          const SizedBox(height: 12),
          _field(_confirm, l10n.securityPinConfirmLabel),
          if (widget.biometricAvailable)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _biometric,
              onChanged: (v) => setState(() => _biometric = v ?? false),
              title: Text(l10n.securityPinWithBiometric),
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.commonSave)),
      ],
    );
  }
}
