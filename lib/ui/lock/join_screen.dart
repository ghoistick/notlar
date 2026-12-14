import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis_auth/googleapis_auth.dart';
import 'package:http/http.dart' as http;

import '../../app/l10n.dart';
import '../../app/session.dart';
import '../../core/crypto/key_manager.dart';
import '../../sync/google_account.dart';
import '../../sync/google_config.dart';
import '../../sync/google_mobile_auth.dart';
import 'lock_widgets.dart';

/// Başka bir cihazda kullanılan Müsvedde'ye katılma:
/// Google'a bağlan → Drive'daki anahtar dosyasını al → ana parolayla aç.
class JoinScreen extends ConsumerStatefulWidget {
  final VoidCallback onBack;
  const JoinScreen({super.key, required this.onBack});

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends ConsumerState<JoinScreen> {
  final _password = TextEditingController();

  bool _busy = false;
  String? _error;
  String? _authUrl;

  /// Drive'a erişen istemci (masaüstünde tarayıcı girişi, telefonda Google
  /// Play Hizmetleri).
  http.Client? _client;
  AccessCredentials? _desktopCredentials;
  String? _mobileEmail;
  bool _mobileConnected = false;
  Uint8List? _keyring;
  bool _joined = false;

  @override
  void dispose() {
    _password.dispose();
    if (!_joined) _client?.close();
    super.dispose();
  }

  Future<void> _connect() async {
    final l10n = context.l10n;
    if (!googleConfigured) {
      setState(() => _error = l10n.joinGoogleNotConfigured);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final http.Client client;
      if (isMobilePlatform) {
        await GoogleMobileAuth.authorize();
        client = MobileAuthClient();
        _mobileEmail = await fetchGoogleEmail(client);
        _mobileConnected = true;
      } else {
        final desktop = await googleConsent((url) {
          if (mounted) setState(() => _authUrl = url);
        });
        client = desktop;
        _desktopCredentials = desktop.credentials;
      }
      final keyring = await fetchRemoteKeyring(client);
      if (keyring == null) {
        client.close();
        _error = l10n.joinNoSyncFound;
      } else {
        _client = client;
        _keyring = keyring;
      }
    } on TimeoutException {
      _error = l10n.joinSignInTimeout;
    } catch (e) {
      _error = l10n.joinConnectFailed(describeGoogleError(e, l10n));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _authUrl = null;
        });
      }
    }
  }

  Future<void> _join() async {
    if (_password.text.isEmpty) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .joinVault(
            _keyring!,
            _password.text,
            googleCredentials: _desktopCredentials,
            mobileConnected: _mobileConnected,
            mobileEmail: _mobileEmail,
          );
      _joined = true;
      _client!.close();
    } on WrongPasswordException {
      if (mounted) {
        setState(() => _error = l10n.joinWrongPassword);
      }
    } catch (e) {
      if (mounted) setState(() => _error = l10n.joinFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final connected = _keyring != null;
    final l10n = context.l10n;

    return LockLayout(
      title: l10n.setupJoinTitle,
      message: connected ? l10n.joinConnectedMessage : l10n.joinIntroMessage,
      children: [
        if (!connected) ...[
          BusyButton(
            label: l10n.joinConnectButton,
            busy: _busy,
            onPressed: _connect,
          ),
          if (_busy && _authUrl != null) ...[
            const SizedBox(height: 12),
            Text(l10n.joinBrowserOpened, style: muted),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => Clipboard.setData(ClipboardData(text: _authUrl!)),
              icon: const Icon(Icons.copy, size: 16),
              label: Text(l10n.joinCopyLinkButton),
            ),
          ],
        ] else ...[
          PasswordField(
            controller: _password,
            label: l10n.lockPasswordLabel,
            autofocus: true,
            onSubmitted: (_) => _join(),
          ),
          const SizedBox(height: 20),
          BusyButton(label: l10n.joinButton, busy: _busy, onPressed: _join),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : widget.onBack,
          child: Text(l10n.commonBack),
        ),
      ],
    );
  }
}
