import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n.dart';
import '../../data/repository/import_records.dart';
import '../../data/repository/notes_repository.dart';
import '../../importers/google_keep.dart';
import '../../importers/standard_notes.dart';
import '../../importers/text_files.dart';
import '../home/home_state.dart';

/// Klasör seçimi yalnızca masaüstünde.
bool get _canPickFolder => !(Platform.isAndroid || Platform.isIOS);

Future<void> showImportDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => Consumer(
      builder: (ctx, ref, __) {
        final l10n = ctx.l10n;

        /// Pencereyi kapatıp işlemi başlatır. Depo, pencere kapanmadan önce
        /// okunur: bu pencerenin `ref`i kapandıktan sonra kullanılamaz
        /// (dosya seçiciden dönünce okumak sessizce hata veriyordu).
        void run(
            Future<void> Function(BuildContext, NotesRepository) action) {
          final repo = ref.read(repositoryProvider);
          Navigator.of(ctx).pop();
          action(context, repo);
        }

        return AlertDialog(
          title: Text(l10n.importTitle),
          contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
          content: SizedBox(
            width: 440,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Standard Notes'),
                subtitle: Text(l10n.importStandardNotesSubtitle),
                onTap: () => run(_importStandardNotes),
              ),
              ListTile(
                leading: const Icon(Icons.article_outlined),
                title: Text(l10n.importTextFilesTitle),
                subtitle: Text(l10n.importTextFilesSubtitle),
                onTap: () => run(_importTextFiles),
              ),
              if (_canPickFolder)
                ListTile(
                  leading: const Icon(Icons.folder_open_outlined),
                  title: Text(l10n.importFolderTitle),
                  subtitle: Text(l10n.importFolderSubtitle),
                  onTap: () => run(_importFolder),
                ),
              ListTile(
                enabled: false,
                leading: const Icon(Icons.notes_outlined),
                title: const Text('Simplenote'),
                subtitle: Text(l10n.importComingSoon),
              ),
              ListTile(
                leading: const Icon(Icons.sticky_note_2_outlined),
                title: const Text('Google Keep'),
                subtitle: Text(l10n.importKeepSubtitle),
                onTap: () => run(_importGoogleKeep),
              ),
            ]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.commonClose),
            ),
          ],
        );
      },
    ),
  );
}

String _importProblemText(AppLocalizations l10n, ImportFormatException e) =>
    switch (e.problem) {
      ImportProblem.zipMissingBackup => l10n.importSnZipMissingBackup,
      ImportProblem.notBackup => l10n.importSnNotBackup,
      ImportProblem.encrypted => l10n.importSnEncrypted,
      null => e.message,
    };

// ------------------------------------------------------------ Standard Notes

Future<void> _importStandardNotes(BuildContext context, NotesRepository repo) async {
  final l10n = context.l10n;
  final file = await openFile(acceptedTypeGroups: [
    XTypeGroup(label: l10n.importSnFileType, extensions: const ['zip', 'txt', 'json']),
  ]);
  if (file == null || !context.mounted) return;

  StandardNotesResult parsed;
  try {
    parsed = await _withProgress(context, l10n.importReadingBackup,
        () => StandardNotesImporter.readFile(file.path));
  } on ImportFormatException catch (e) {
    if (context.mounted) {
      await _info(context, l10n.importFailedTitle, _importProblemText(l10n, e));
    }
    return;
  } on FormatException catch (e) {
    if (context.mounted) await _info(context, l10n.importFailedTitle, e.message);
    return;
  }
  if (!context.mounted) return;

  final b = parsed.batch;
  await _reviewAndImport(
    context,
    repo,
    title: l10n.importSnReviewTitle,
    batch: b,
    summary: l10n.importBackupSummary(
        l10n.countNotes(b.notes.length), l10n.countTags(b.tags.length)),
    allPresent: l10n.importAllPresentBackup(b.notes.length),
    placement: l10n.importSnPlacement(StandardNotesImporter.folderName),
    remarks: [
      if (parsed.skippedTrashed > 0) l10n.importSnTrashed(parsed.skippedTrashed),
    ],
  );
}

// ---------------------------------------------------------------- Google Keep

Future<void> _importGoogleKeep(BuildContext context, NotesRepository repo) async {
  final l10n = context.l10n;
  final files = await openFiles(
    acceptedTypeGroups: Platform.isAndroid
        ? const []
        : const [
            XTypeGroup(label: 'Google Takeout (Keep)', extensions: ['zip', 'json']),
          ],
  );
  if (files.isEmpty || !context.mounted) return;

  final KeepResult parsed;
  try {
    parsed = await _withProgress(context, l10n.importReadingKeep,
        () => GoogleKeepImporter.readFiles(files));
  } on FormatException catch (e) {
    if (context.mounted) {
      await _info(
          context, l10n.importFailedTitle, l10n.importZipUnreadable(e.message));
    }
    return;
  } catch (e) {
    if (context.mounted) await _info(context, l10n.importFailedTitle, '$e');
    return;
  }
  if (!context.mounted) return;

  final b = parsed.batch;
  final remarks = [
    if (parsed.skippedTrashed > 0) l10n.importKeepTrashed(parsed.skippedTrashed),
    if (parsed.withAttachments > 0)
      l10n.importKeepAttachments(parsed.withAttachments),
    if (parsed.skippedEmpty > 0) l10n.importKeepEmpty(parsed.skippedEmpty),
    if (parsed.duplicates > 0) l10n.importKeepDuplicates(parsed.duplicates),
    if (parsed.unreadable > 0) l10n.importUnreadableFiles(parsed.unreadable),
  ];

  if (b.notes.isEmpty &&
      parsed.skippedTrashed == 0 &&
      parsed.skippedEmpty == 0) {
    await _info(context, l10n.importFailedTitle, l10n.importKeepNotFound);
    return;
  }

  final tagCount = {
    for (final n in b.notes)
      for (final t in n.tagNames) t.toLowerCase(),
  }.length;

  await _reviewAndImport(
    context,
    repo,
    title: l10n.importKeepReviewTitle,
    batch: b,
    summary: l10n.importSelectionSummaryTags(
        l10n.countNotes(b.notes.length), l10n.countTags(tagCount)),
    allPresent: l10n.importAllPresentSelection(b.notes.length),
    placement: l10n.importKeepPlacement(GoogleKeepImporter.folderName),
    remarks: remarks,
  );
}

// ------------------------------------------------- Metin ve Markdown dosyaları

Future<void> _importTextFiles(BuildContext context, NotesRepository repo) async {
  final l10n = context.l10n;
  // Android'de .md dosyalarının türü çoğu zaman tanınmadığından süzgeç
  // konmaz; desteklenmeyen dosyalar okunurken ayıklanır.
  final files = await openFiles(
    acceptedTypeGroups: Platform.isAndroid
        ? const []
        : [
            XTypeGroup(
                label: l10n.importTextFileType,
                extensions: TextFilesImporter.extensions),
          ],
  );
  if (files.isEmpty || !context.mounted) return;

  // Klasör adı yalnızca ilk oluşturulurken kullanılır (seçili dilde);
  // kimliği sabit olduğundan sonraki içe aktarmalar aynı klasöre gider.
  final folderName = l10n.importFilesFolderName;
  final TextFilesResult parsed;
  try {
    parsed = await _withProgress(context, l10n.importReadingFiles,
        () => TextFilesImporter.readFiles(files, filesFolderName: folderName));
  } catch (e) {
    if (context.mounted) await _info(context, l10n.importFailedTitle, '$e');
    return;
  }
  if (!context.mounted) return;

  await _reviewTextFiles(
    context,
    repo,
    parsed,
    title: l10n.importFilesReviewTitle,
    placement: l10n.importFilesPlacement(folderName),
  );
}

Future<void> _importFolder(BuildContext context, NotesRepository repo) async {
  final l10n = context.l10n;
  final dir = await getDirectoryPath(confirmButtonText: l10n.importChooseFolder);
  if (dir == null || !context.mounted) return;

  final TextFilesResult parsed;
  try {
    parsed = await _withProgress(
        context,
        l10n.importReadingFolder,
        () => TextFilesImporter.readDirectory(dir,
            fallbackName: l10n.importFolderFallbackName));
  } catch (e) {
    if (context.mounted) await _info(context, l10n.importFailedTitle, '$e');
    return;
  }
  if (!context.mounted) return;

  await _reviewTextFiles(
    context,
    repo,
    parsed,
    title: l10n.importFolderReviewTitle,
    placement: l10n.importFolderPlacement(parsed.rootName ?? ''),
  );
}

Future<void> _reviewTextFiles(
  BuildContext context,
  NotesRepository repo,
  TextFilesResult r, {
  required String title,
  required String placement,
}) {
  final l10n = context.l10n;
  final b = r.batch;
  final tagCount = {
    for (final n in b.notes)
      for (final t in n.tagNames) t.toLowerCase(),
  }.length;

  return _reviewAndImport(
    context,
    repo,
    title: title,
    batch: b,
    summary: tagCount == 0
        ? l10n.importSelectionSummary(l10n.countNotes(b.notes.length))
        : l10n.importSelectionSummaryTags(
            l10n.countNotes(b.notes.length), l10n.countTags(tagCount)),
    allPresent: l10n.importAllPresentSelection(b.notes.length),
    placement: '$placement ${l10n.importFrontMatterTags}',
    remarks: [
      if (r.duplicates > 0) l10n.importTextDuplicates(r.duplicates),
      if (r.skippedUnsupported > 0)
        l10n.importTextUnsupported(r.skippedUnsupported),
      if (r.skippedLarge > 0) l10n.importTextTooLarge(r.skippedLarge),
      if (r.skippedUnreadable > 0)
        l10n.importTextUnreadable(r.skippedUnreadable),
    ],
  );
}

// ------------------------------------------------------- Ortak önizleme akışı

/// Önce kuru çalıştırmayla ne ekleneceğini gösterir, onaylanırsa içe aktarır.
Future<void> _reviewAndImport(
  BuildContext context,
  NotesRepository repo, {
  required String title,
  required ImportBatch batch,
  required String summary,
  required String allPresent,
  required String placement,
  List<String> remarks = const [],
}) async {
  final l10n = context.l10n;
  if (batch.notes.isEmpty) {
    await _info(context, l10n.importNothingTitle,
        [l10n.importNothingMessage, ...remarks].join('\n\n'));
    return;
  }

  final plan = await repo.importBatch(batch, dryRun: true);
  if (!context.mounted) return;

  if (plan.notesAdded == 0) {
    await _info(context, l10n.importNothingNewTitle, allPresent);
    return;
  }

  final added = [
    l10n.countNotes(plan.notesAdded),
    l10n.countNewTags(plan.tagsAdded),
    if (plan.foldersAdded > 0) l10n.countFolders(plan.foldersAdded),
  ].join(', ');

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final muted = Theme.of(ctx).textTheme.bodySmall
          ?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant);
      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(summary),
              const SizedBox(height: 12),
              Text(l10n.importWillAdd(added),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(placement, style: muted),
              if (plan.notesSkipped > 0) ...[
                const SizedBox(height: 8),
                Text(l10n.importAlreadyImported(plan.notesSkipped),
                    style: muted),
              ],
              for (final r in remarks) ...[
                const SizedBox(height: 8),
                Text(r, style: muted),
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
            child: Text(l10n.importButton),
          ),
        ],
      );
    },
  );
  if (ok != true || !context.mounted) return;

  final result = await _withProgress(
      context, l10n.importProgress, () => repo.importBatch(batch));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(l10n.importDone(
        l10n.countNotes(result.notesAdded), l10n.countTags(result.tagsAdded))),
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
