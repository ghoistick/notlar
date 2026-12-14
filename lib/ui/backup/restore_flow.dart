import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n.dart';
import '../../backup/backup_service.dart';
import '../../backup/restore.dart';
import '../../data/repository/notes_repository.dart';
import '../../sync/google_account.dart';
import '../common/format.dart';
import '../home/home_state.dart';
import '../lock/lock_widgets.dart';

/// Yedekten geri yükleme: dosya seç → (gerekirse parola) → önizleme → onay.
///
/// Mevcut notların üzerine yazılmaz; yalnızca uygulamada bulunmayan notlar,
/// klasörler ve etiketler eklenir.
Future<void> restoreFromBackup(BuildContext context, WidgetRef ref) async {
  final service = ref.read(backupServiceProvider);
  final l10n = context.l10n;

  final file = await openFile(
    acceptedTypeGroups: [
      XTypeGroup(
        label: l10n.restoreFileType,
        extensions: const ['7z', 'zip'],
        mimeTypes: const ['application/zip', 'application/x-7z-compressed'],
      ),
    ],
    initialDirectory: service.toDrive ? null : service.directory,
    confirmButtonText: l10n.restoreChoose,
  );
  if (file == null || !context.mounted) return;

  await _restore(
    context,
    ref,
    (password) => service.readBackup(file.path, password: password),
  );
}

/// Drive'daki yedeklerden birini seçip geri yükler (telefon).
Future<void> restoreFromDrive(BuildContext context, WidgetRef ref) async {
  final service = ref.read(backupServiceProvider);
  final l10n = context.l10n;

  final List<RemoteBackup> backups;
  try {
    backups = await _withProgress(
        context, l10n.restoreLoadingDrive, service.remoteBackups);
  } catch (e) {
    if (context.mounted) {
      await _info(context, l10n.restoreListFailed, _describe(e, l10n));
    }
    return;
  }
  if (!context.mounted) return;
  if (backups.isEmpty) {
    await _info(context, l10n.restoreNoBackupsTitle, l10n.restoreNoBackupsMessage);
    return;
  }

  final chosen = await showDialog<RemoteBackup>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.restoreDriveTitle),
      content: SizedBox(
        width: 420,
        height: 360,
        child: ListView.builder(
          itemCount: backups.length,
          itemBuilder: (_, i) {
            final b = backups[i];
            return ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: Text(formatLongDate(b.time.millisecondsSinceEpoch,
                  locale: l10n.localeName)),
              subtitle: Text(b.file.name),
              onTap: () => Navigator.of(ctx).pop(b),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(l10n.commonCancel),
        ),
      ],
    ),
  );
  if (chosen == null || !context.mounted) return;

  await _restore(
    context,
    ref,
    (password) => service.readRemoteBackup(chosen, password: password),
  );
}

String _describe(Object e, AppLocalizations l10n) =>
    e is BackupException ? e.message : describeGoogleError(e, l10n);

/// Ortak akış: aç (gerekirse parola sor) → önizleme → onay → uygula.
Future<void> _restore(
  BuildContext context,
  WidgetRef ref,
  Future<BackupContent> Function(String? password) open,
) async {
  final repo = ref.read(repositoryProvider);
  final l10n = context.l10n;

  // ---- Arşivi aç
  BackupContent? content;
  String? password;
  String? passwordError;
  while (content == null) {
    try {
      content = await _withProgress(
          context, l10n.restoreOpening, () => open(password));
    } on BackupPasswordRequired {
      if (!context.mounted) return;
      password = await _askPassword(context, error: passwordError);
      if (password == null) return;
    } on BackupException catch (e) {
      if (!context.mounted) return;
      if (password == null) {
        await _info(context, l10n.restoreOpenFailed, e.message);
        return;
      }
      passwordError = l10n.restoreWrongPassword;
      password = await _askPassword(context, error: passwordError);
      if (password == null) return;
    } on InvalidBackupException catch (e) {
      if (context.mounted) await _info(context, l10n.restoreInvalid, e.message);
      return;
    } catch (e) {
      if (context.mounted) {
        await _info(context, l10n.restoreOpenFailed, _describe(e, l10n));
      }
      return;
    }
  }

  // ---- Önizleme
  final plan = await repo.importBatch(content.batch, dryRun: true);
  if (!context.mounted) return;

  final b = content.batch;
  if (plan.isEmpty) {
    await _info(
      context,
      l10n.importNothingNewTitle,
      l10n.importAllPresentBackup(b.notes.length),
    );
    return;
  }

  final date = content.createdAt == null
      ? null
      : formatLongDate(content.createdAt!.millisecondsSinceEpoch,
          locale: l10n.localeName);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.restoreTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (date != null) Text(l10n.restoreDate(date)),
            const SizedBox(height: 8),
            Text(l10n.restoreContains(
                l10n.countNotes(b.notes.length),
                l10n.countFolders(b.folders.length),
                l10n.countTags(b.tags.length))),
            const SizedBox(height: 12),
            Text(
              l10n.restoreWillAdd(
                  l10n.countNotes(plan.notesAdded),
                  l10n.countFolders(plan.foldersAdded),
                  l10n.countTags(plan.tagsAdded)),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (plan.notesSkipped > 0) ...[
              const SizedBox(height: 12),
              Text(
                l10n.restoreSkipped(plan.notesSkipped),
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.commonRestore),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;

  // ---- Uygula
  final result = await _withProgress(
      context, l10n.restoreProgress, () => repo.importBatch(content!.batch));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(l10n.restoreDone(
        l10n.countNotes(result.notesAdded),
        l10n.countFolders(result.foldersAdded),
        l10n.countTags(result.tagsAdded))),
  ));
}

Future<T> _withProgress<T>(
  BuildContext context,
  String message,
  Future<T> Function() action,
) async {
  final nav = Navigator.of(context);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const SizedBox.square(
              dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
          const SizedBox(width: 16),
          Expanded(child: Text(message)),
        ]),
      ),
    ),
  );
  try {
    return await action();
  } finally {
    nav.pop();
  }
}

Future<void> _info(BuildContext context, String title, String message) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(width: 380, child: Text(message)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(ctx.l10n.commonOk),
        ),
      ],
    ),
  );
}

Future<String?> _askPassword(BuildContext context, {String? error}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PasswordPrompt(error: error),
  );
}

class _PasswordPrompt extends StatefulWidget {
  final String? error;
  const _PasswordPrompt({this.error});

  @override
  State<_PasswordPrompt> createState() => _PasswordPromptState();
}

class _PasswordPromptState extends State<_PasswordPrompt> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.isNotEmpty) Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.backupPasswordSection),
      content: SizedBox(
        width: 380,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
            l10n.restorePasswordPrompt,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _password,
            label: l10n.backupPasswordSection,
            autofocus: true,
            errorText: widget.error,
            onSubmitted: (_) => _submit(),
          ),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.restoreOpenButton)),
      ],
    );
  }
}
