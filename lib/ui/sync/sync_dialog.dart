import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n.dart';
import '../../sync/google_account.dart';
import '../../sync/sync_service.dart';
import '../common/dialogs.dart';
import '../common/format.dart';

Future<void> showSyncDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => Consumer(
      builder: (ctx, ref, __) => _SyncDialog(
        account: ref.watch(googleAccountProvider),
        sync: ref.watch(syncServiceProvider),
      ),
    ),
  );
}

class _SyncDialog extends StatelessWidget {
  final GoogleAccount account;
  final SyncService sync;
  const _SyncDialog({required this.account, required this.sync});

  String _reportText(AppLocalizations l10n, SyncService s) {
    final r = s.lastReport;
    if (r == null) return '';
    final parts = <String>[
      if (r.pushedOps > 0) l10n.syncPushed(r.pushedOps),
      if (r.applied.applied > 0) l10n.syncPulled(r.applied.applied),
      if (r.applied.conflicts > 0) l10n.syncConflicts(r.applied.conflicts),
    ];
    return parts.isEmpty ? l10n.syncUpToDate : '${parts.join(', ')}.';
  }

  Future<void> _disconnect(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.syncDisconnectTitle,
      message: l10n.syncDisconnectMessage,
      confirmLabel: l10n.syncDisconnectButton,
    );
    if (ok) await account.disconnect();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([account, sync]),
      builder: (context, _) {
        final a = account;
        final s = sync;
        return AlertDialog(
          title: Text(l10n.syncTitle),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.syncIntro,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(children: [
                      Icon(
                        a.connected ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                        color: a.connected ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          !a.loaded
                              ? l10n.commonLoading
                              : a.connected
                                  ? (a.email != null
                                      ? l10n.syncConnectedAs(a.email!)
                                      : l10n.backupConnected)
                                  : l10n.syncNotConnected,
                        ),
                      ),
                    ]),
                  ),
                  if (a.busy && a.pendingAuthUrl != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.syncBrowserOpened,
                      style: muted,
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () =>
                          Clipboard.setData(ClipboardData(text: a.pendingAuthUrl!)),
                      icon: const Icon(Icons.copy, size: 16),
                      label: Text(l10n.joinCopyLinkButton),
                    ),
                  ],
                  if (a.connected) ...[
                    const SizedBox(height: 20),
                    Text(l10n.syncSection,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      s.running
                          ? l10n.syncRunning
                          : s.lastSyncAt == null
                              ? l10n.syncNever
                              : l10n.syncLast(
                                  formatLongDate(
                                      s.lastSyncAt!.millisecondsSinceEpoch,
                                      locale: l10n.localeName),
                                  _reportText(l10n, s)),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (s.lastError != null) ...[
                      const SizedBox(height: 6),
                      SelectableText(s.lastError!, style: TextStyle(color: scheme.error)),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: s.enabled,
                      onChanged: s.setEnabled,
                      title: Text(l10n.syncAutoTitle),
                      subtitle: Text(
                        l10n.syncAutoHint,
                        style: muted,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: s.running || !s.enabled ? null : s.syncNow,
                        icon: const Icon(Icons.sync, size: 18),
                        label: Text(l10n.syncNowButton),
                      ),
                    ),
                  ],
                  if (a.testResult != null) ...[
                    const SizedBox(height: 12),
                    Text(a.testResult!, style: TextStyle(color: scheme.primary)),
                  ],
                  if (a.error != null) ...[
                    const SizedBox(height: 12),
                    SelectableText(a.error!, style: TextStyle(color: scheme.error)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            if (a.connected)
              TextButton(
                onPressed: a.busy ? null : () => _disconnect(context),
                child: Text(l10n.syncDisconnectButton),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonClose),
            ),
            if (a.connected)
              FilledButton(
                onPressed: a.busy ? null : a.test,
                child: a.busy
                    ? const SizedBox.square(
                        dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l10n.syncTestButton),
              )
            else
              FilledButton(
                onPressed: a.busy || !a.loaded ? null : a.connect,
                child: a.busy
                    ? const SizedBox.square(
                        dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l10n.syncConnectButton),
              ),
          ],
        );
      },
    );
  }
}
