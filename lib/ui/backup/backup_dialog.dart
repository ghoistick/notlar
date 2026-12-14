import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n.dart';
import '../../backup/backup_service.dart';
import '../../sync/google_account.dart';
import '../common/format.dart';
import '../lock/lock_widgets.dart';
import 'restore_flow.dart';

/// Pencere kendi `ref`ini kullanır; çağıran widget kapanmış olsa da
/// (ör. telefonda çekmece) sorunsuz çalışır.
Future<void> showBackupDialog(BuildContext context, [WidgetRef? _]) {
  return showDialog<void>(
    context: context,
    builder: (_) => Consumer(
      builder: (ctx, ref, __) => _BackupDialog(
        service: ref.watch(backupServiceProvider),
        google: ref.watch(googleAccountProvider),
        onRestore: () => restoreFromBackup(ctx, ref),
        onRestoreDrive: () => restoreFromDrive(ctx, ref),
      ),
    ),
  );
}

class _BackupDialog extends StatelessWidget {
  final BackupService service;
  final GoogleAccount google;
  final VoidCallback onRestore;
  final VoidCallback onRestoreDrive;
  const _BackupDialog({
    required this.service,
    required this.google,
    required this.onRestore,
    required this.onRestoreDrive,
  });

  Future<void> _changeDirectory(BuildContext context) async {
    final dir = await getDirectoryPath(
      initialDirectory: service.directory,
      confirmButtonText: context.l10n.backupUseFolder,
    );
    if (dir != null) await service.setDirectory(dir);
  }

  Future<void> _openDirectory() async {
    final dir = service.directory;
    if (dir == null) return;
    await Directory(dir).create(recursive: true);
    if (Platform.isWindows) {
      await Process.run('explorer', [dir]);
    } else if (Platform.isLinux) {
      await Process.run('xdg-open', [dir]);
    }
  }

  Future<void> _setPassword(BuildContext context) async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => _BackupPasswordDialog(isChange: service.hasPassword),
    );
    if (password != null) await service.setPassword(password);
  }

  /// Kayıtlı Google oturumu açılış sırasında okunur; pencere o bitmeden
  /// açıldıysa kısa bir süre bekler.
  Future<void> _waitForGoogle() async {
    if (google.loaded) return;
    final done = Completer<void>();
    void check() {
      if (google.loaded && !done.isCompleted) done.complete();
    }

    google.addListener(check);
    try {
      await done.future.timeout(const Duration(seconds: 10), onTimeout: () {});
    } finally {
      google.removeListener(check);
    }
  }

  /// "Şimdi yedekle" her zaman basılabilir: eksik olan (parola, Drive
  /// bağlantısı) sırayla istenir, sonra yedek alınır.
  Future<void> _backupNow(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    void say(String msg) =>
        messenger.showSnackBar(SnackBar(content: Text(msg)));

    if (!service.hasPassword) {
      await _setPassword(context);
      if (!service.hasPassword) return; // vazgeçildi
    }

    if (service.toDrive && !service.driveConnected) {
      await _waitForGoogle();
      if (!service.driveConnected) {
        if (google.busy) return; // bağlanma zaten sürüyor
        await google.connect();
        if (!service.driveConnected) {
          say(google.error ?? l10n.backupDriveConnectFailed);
          return;
        }
      }
    }

    final ok = await service.backupNow();
    if (!ok) {
      say(service.lastError ?? l10n.backupFailed);
    } else if (service.toDrive) {
      say(l10n.backupDoneDrive);
    } else {
      final file = service.lastFile;
      say(file == null ? l10n.backupDone : l10n.backupDoneFile(file));
    }
  }

  /// Yedeğin gideceği yer ve "Şimdi yedekle" düğmesi: pencerenin başında.
  Widget _destination(BuildContext context, BackupService s) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted =
        theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final phone = s.toDrive;
    final l10n = context.l10n;

    final String place;
    final String detail;
    final List<Widget> actions;
    if (phone) {
      place = l10n.backupPlaceDrive;
      if (s.driveConnected) {
        detail = google.email == null
            ? l10n.backupConnected
            : l10n.backupAccount(google.email!);
      } else if (!google.loaded || google.busy) {
        detail = l10n.backupCheckingGoogle;
      } else {
        detail = l10n.backupNotConnected;
      }
      actions = [
        if (google.loaded && !google.busy && !s.driveConnected)
          TextButton(
              onPressed: google.connect,
              child: Text(l10n.backupConnectButton)),
      ];
    } else {
      place = l10n.backupPlaceLocal;
      detail = s.directory ?? '…';
      actions = [
        TextButton(
          onPressed: () => _changeDirectory(context),
          child: Text(l10n.backupChangeFolder),
        ),
        TextButton(
            onPressed: _openDirectory, child: Text(l10n.backupOpenFolder)),
      ];
    }

    final busy = s.running || (phone && google.busy);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(phone ? Icons.cloud_outlined : Icons.folder_outlined,
                size: 28, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.backupDestination, style: muted),
                  const SizedBox(height: 2),
                  Text(place,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  SelectableText(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ]),
          if (actions.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(spacing: 4, children: actions),
            )
          else
            const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: !s.loaded || busy ? null : () => _backupNow(context),
              icon: busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.backup_outlined),
              label: Text(s.running ? l10n.backupRunning : l10n.backupNowButton),
            ),
          ),
          if (s.loaded && !s.hasPassword) ...[
            const SizedBox(height: 6),
            Text(l10n.backupPasswordFirstHint, style: muted),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([service, google]),
      builder: (context, _) {
        final s = service;
        final phone = s.toDrive;
        final engineReady = phone || s.sevenZipPath != null;
        return AlertDialog(
          title: Text(l10n.backupTitle),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _destination(context, s),
                  const SizedBox(height: 12),
                  _StatusBox(service: s),
                  if (s.loaded && !phone && s.sevenZipPath == null) ...[
                    const SizedBox(height: 12),
                    _Warning(
                      text: l10n.backupNo7zip,
                      action: TextButton(
                        onPressed: s.relocateSevenZip,
                        child: Text(l10n.backupSearchAgain),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    phone ? l10n.backupInfoDrive : l10n.backupInfoLocal,
                    style: muted,
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.backupPasswordSection,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    s.hasPassword
                        ? l10n.backupPasswordSetInfo
                        : phone
                            ? l10n.backupPasswordUnsetPhone
                            : l10n.backupPasswordUnsetLocal,
                    style: muted,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => _setPassword(context),
                    child: Text(s.hasPassword
                        ? l10n.backupChangePassword
                        : l10n.backupSetPassword),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: s.auto,
                    onChanged: s.setAuto,
                    title: Text(l10n.backupAutoTitle),
                    subtitle: Text(
                      l10n.backupAutoHint,
                      style: muted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.backupRestoreSection,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    l10n.backupRestoreHint,
                    style: muted,
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    if (phone)
                      OutlinedButton.icon(
                        onPressed: !s.driveConnected || s.running
                            ? null
                            : onRestoreDrive,
                        icon: const Icon(Icons.cloud_download_outlined, size: 18),
                        label: Text(l10n.backupRestoreDrive),
                      ),
                    OutlinedButton.icon(
                      onPressed: !engineReady || s.running ? null : onRestore,
                      icon: const Icon(Icons.restore, size: 18),
                      label: Text(phone
                          ? l10n.backupRestoreFile
                          : l10n.backupRestoreBackup),
                    ),
                  ]),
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
      },
    );
  }
}

class _StatusBox extends StatelessWidget {
  final BackupService service;
  const _StatusBox({required this.service});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = service;
    final l10n = context.l10n;

    final String text;
    IconData icon = Icons.check_circle_outline;
    Color color = scheme.primary;

    if (!s.loaded) {
      text = l10n.commonLoading;
      icon = Icons.hourglass_empty;
    } else if (s.running) {
      text = l10n.backupRunning;
      icon = Icons.sync;
    } else if (s.lastError != null) {
      text = s.lastError!;
      icon = Icons.error_outline;
      color = scheme.error;
    } else if (s.lastSuccessAt != null) {
      final when = formatLongDate(s.lastSuccessAt!.millisecondsSinceEpoch,
          locale: l10n.localeName);
      final file = s.lastFile;
      final String where;
      if (s.toDrive) {
        // Telefonda lastFile "Drive: notlar-yedek-....zip" biçimindedir.
        final name = file?.replaceFirst('Drive: ', '');
        where = '\n${l10n.backupLocation(l10n.backupPlaceDrive)}'
            '${name == null ? '' : '\n$name'}';
      } else {
        where = file == null ? '' : '\n${l10n.backupLocation(file)}';
      }
      text = '${l10n.backupLast(when)}$where';
    } else {
      text = l10n.backupNone;
      icon = Icons.info_outline;
      color = scheme.onSurfaceVariant;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ]),
    );
  }
}

class _Warning extends StatelessWidget {
  final String text;
  final Widget action;
  const _Warning({required this.text, required this.action});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Icon(Icons.warning_amber_rounded, size: 20, color: scheme.error),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
        action,
      ]),
    );
  }
}

class _BackupPasswordDialog extends StatefulWidget {
  final bool isChange;
  const _BackupPasswordDialog({required this.isChange});

  @override
  State<_BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<_BackupPasswordDialog> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final problem = validateNewPassword(_password.text, _confirm.text, context.l10n);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.isChange
          ? l10n.backupChangePasswordTitle
          : l10n.backupPasswordSection),
      content: SizedBox(
        width: 380,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
            l10n.backupPasswordWarning,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _password,
            label: l10n.backupPasswordSection,
            autofocus: true,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          PasswordField(
            controller: _confirm,
            label: l10n.setupConfirmPasswordLabel,
            errorText: _error,
            onSubmitted: (_) => _submit(),
          ),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonSave)),
      ],
    );
  }
}
