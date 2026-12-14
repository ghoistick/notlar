import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n.dart';
import '../../core/text/checklist.dart';
import '../../data/db/database.dart';
import '../../data/repository/notes_repository.dart';
import '../common/format.dart';
import '../common/note_colors.dart';
import 'home_state.dart';
import 'note_actions.dart';

/// Orta panel: başlık, arama, sıralama ve notlar.
class NoteListPane extends ConsumerStatefulWidget {
  /// Dar/orta ekranda sol paneli açan menü düğmesi gösterilir.
  final bool showMenuButton;
  const NoteListPane({super.key, this.showMenuButton = false});

  @override
  ConsumerState<NoteListPane> createState() => _NoteListPaneState();
}

class _NoteListPaneState extends ConsumerState<NoteListPane> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    setState(() {}); // temizle düğmesi için
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180),
        () => ref.read(homeProvider.notifier).setSearch(text));
  }

  void _clearSearch() {
    _search.clear();
    _debounce?.cancel();
    ref.read(homeProvider.notifier).setSearch('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final home = ref.watch(homeProvider);

    // Görünüm değişince arama kutusu da temizlenir.
    ref.listen(homeProvider.select((s) => s.view), (_, __) {
      if (_search.text.isNotEmpty) {
        _search.clear();
        setState(() {});
      }
    });

    final inTrash = home.view.kind == NoteViewKind.trash;

    return Material(
      color: theme.colorScheme.surface,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
          child: Row(children: [
            if (widget.showMenuButton)
              IconButton(
                tooltip: l10n.noteListMenuTooltip,
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              )
            else
              const SizedBox(width: 8),
            Expanded(
              child: Text(
                _viewTitle(home.view),
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            _SortButton(home: home),
            if (!inTrash) ...[
              IconButton(
                tooltip: l10n.noteListNewSnippetTooltip,
                icon: const Icon(Icons.sticky_note_2_outlined),
                onPressed: () =>
                    createNoteInView(context, ref, kind: NoteKind.snippet),
              ),
              IconButton(
                tooltip: l10n.noteListNewNoteTooltip,
                icon: const Icon(Icons.edit_note),
                onPressed: () => createNoteInView(context, ref),
              ),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: TextField(
            controller: _search,
            focusNode: ref.watch(searchFocusProvider),
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.noteListSearchHint,
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.noteListClearSearchTooltip,
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: _clearSearch,
                    ),
            ),
          ),
        ),
        const Divider(),
        Expanded(
          child: ref.watch(notesProvider).when(
                data: (notes) => _NoteList(notes: notes, home: home),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.noteListLoadError('$e')),
                  ),
                ),
              ),
        ),
      ]),
    );
  }

  String _viewTitle(NoteView view) {
    final l10n = context.l10n;
    switch (view.kind) {
      case NoteViewKind.all:
        return l10n.sidebarAllNotes;
      case NoteViewKind.snippets:
        return l10n.sidebarSnippets;
      case NoteViewKind.archive:
        return l10n.sidebarArchive;
      case NoteViewKind.trash:
        return l10n.sidebarTrash;
      case NoteViewKind.folder:
        final folders = ref.watch(foldersProvider).when(
            data: (d) => d, loading: () => <Folder>[], error: (_, __) => <Folder>[]);
        return folders.where((f) => f.id == view.id).firstOrNull?.name ??
            l10n.viewFolderFallback;
      case NoteViewKind.tag:
        final tags = ref.watch(tagsProvider).when(
            data: (d) => d, loading: () => <Tag>[], error: (_, __) => <Tag>[]);
        return tags.where((t) => t.id == view.id).firstOrNull?.name ??
            l10n.viewTagFallback;
    }
  }
}

// ------------------------------------------------------------------ Sıralama

class _SortButton extends ConsumerWidget {
  final HomeState home;
  const _SortButton({required this.home});

  static Map<NoteSort, String> _labels(AppLocalizations l) => {
        NoteSort.updatedAt: l.noteSortUpdated,
        NoteSort.createdAt: l.noteSortCreated,
        NoteSort.title: l.noteSortTitle,
        NoteSort.size: l.noteSortSize,
        NoteSort.color: l.noteSortColor,
        NoteSort.tag: l.noteSortTag,
        NoteSort.relevance: l.noteSortRelevance,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final labels = _labels(l10n);
    final options = [
      if (home.searching) NoteSort.relevance,
      NoteSort.updatedAt,
      NoteSort.createdAt,
      NoteSort.title,
      NoteSort.size,
      NoteSort.color,
      NoteSort.tag,
    ];
    final hasDirection = home.sort != NoteSort.relevance;

    return PopupMenuButton<Object>(
      tooltip: l10n.noteListSortTooltip(labels[home.sort] ?? ''),
      icon: const Icon(Icons.sort),
      itemBuilder: (_) => [
        for (final s in options)
          CheckedPopupMenuItem<Object>(
            value: s,
            checked: home.sort == s,
            child: Text(labels[s]!),
          ),
        if (hasDirection) ...[
          const PopupMenuDivider(),
          CheckedPopupMenuItem<Object>(
            value: false,
            checked: !home.descending,
            child: Text(_directionLabel(l10n, home.sort, false)),
          ),
          CheckedPopupMenuItem<Object>(
            value: true,
            checked: home.descending,
            child: Text(_directionLabel(l10n, home.sort, true)),
          ),
        ],
      ],
      onSelected: (v) {
        final c = ref.read(homeProvider.notifier);
        if (v is NoteSort) {
          // Başlık ve etiket için doğal yön A→Z, diğerleri için en yeni/büyük önce.
          final natural = !(v == NoteSort.title || v == NoteSort.tag ||
              v == NoteSort.color || v == NoteSort.relevance);
          c.setSort(v, v == home.sort ? home.descending : natural);
        } else if (v is bool) {
          c.setSort(home.sort, v);
        }
      },
    );
  }

  static String _directionLabel(
      AppLocalizations l, NoteSort sort, bool descending) {
    switch (sort) {
      case NoteSort.updatedAt:
      case NoteSort.createdAt:
        return descending ? l.noteSortNewestFirst : l.noteSortOldestFirst;
      case NoteSort.size:
        return descending ? l.noteSortLargestFirst : l.noteSortSmallestFirst;
      default:
        return descending ? 'Z → A' : 'A → Z';
    }
  }
}

// --------------------------------------------------------------------- Liste

class _NoteList extends ConsumerWidget {
  final List<Note> notes;
  final HomeState home;
  const _NoteList({required this.notes, required this.home});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (notes.isEmpty) return _EmptyList(home: home);

    final headings = ref.watch(headingSummariesProvider).when(
        data: (d) => d,
        loading: () => const <String, List<String>>{},
        error: (_, __) => const <String, List<String>>{});

    // Kısa notlar görünümü: kart ızgarası.
    if (home.view.kind == NoteViewKind.snippets) {
      return GridView.extent(
        padding: const EdgeInsets.all(12),
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.15,
        children: [
          for (final n in notes)
            _SnippetCard(note: n, selected: n.id == home.selectedNoteId),
        ],
      );
    }

    // Klasör görünümü: üstte kısa not kartları, altında notlar.
    if (home.view.kind == NoteViewKind.folder) {
      final snippets = notes.where((n) => n.kind == NoteKind.snippet).toList();
      final regular = notes.where((n) => n.kind != NoteKind.snippet).toList();
      return ListView(
        children: [
          if (snippets.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: LayoutBuilder(builder: (context, c) {
                final cardWidth = c.maxWidth >= 300
                    ? (c.maxWidth - 8) / 2
                    : c.maxWidth;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final n in snippets)
                      SizedBox(
                        width: cardWidth,
                        height: 110,
                        child: _SnippetCard(
                            note: n, selected: n.id == home.selectedNoteId),
                      ),
                  ],
                );
              }),
            ),
          for (final n in regular)
            _NoteTile(
              note: n,
              headings: headings[n.id] ?? const [],
              selected: n.id == home.selectedNoteId,
            ),
        ],
      );
    }

    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, i) {
        final n = notes[i];
        return _NoteTile(
          note: n,
          headings: headings[n.id] ?? const [],
          selected: n.id == home.selectedNoteId,
        );
      },
    );
  }
}

/// Masaüstünde sürüklenebilir (klasöre bırakmak için), sağ tık ve uzun
/// basmada menü açan sarmalayıcı.
class _NoteInteraction extends ConsumerWidget {
  final Note note;
  final Widget child;
  final Widget dragFeedback;

  const _NoteInteraction({
    required this.note,
    required this.child,
    required this.dragFeedback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interactive = GestureDetector(
      onSecondaryTapDown: (d) =>
          showNoteMenu(context, ref, note, d.globalPosition),
      onLongPressStart: (d) =>
          showNoteMenu(context, ref, note, d.globalPosition),
      child: child,
    );
    if (isNarrow(context) || note.deletedAt != null) return interactive;

    return Draggable<String>(
      data: note.id,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: dragFeedback,
      child: interactive,
    );
  }
}

class _NoteTile extends ConsumerWidget {
  final Note note;
  final List<String> headings;
  final bool selected;

  const _NoteTile({
    required this.note,
    required this.headings,
    required this.selected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = noteColorFor(note.color);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant, height: 1.35);
    final title =
        note.title.trim().isEmpty ? context.l10n.noteUntitled : note.title;
    final isChecklist = note.type == NoteType.checklist;
    final preview = isChecklist ? '' : notePreview(note.body);

    final tile = Material(
      color: selected ? scheme.primaryContainer : Colors.transparent,
      child: InkWell(
        onTap: () => openNote(context, ref, note.id),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                  color: color?.swatch ?? Colors.transparent, width: 3),
              bottom: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(13, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                if (note.kind == NoteKind.snippet) ...[
                  Icon(Icons.sticky_note_2_outlined,
                      size: 15, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: note.title.trim().isEmpty
                          ? scheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                ),
                if (note.pinned)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(Icons.push_pin,
                        size: 14, color: scheme.primary),
                  ),
                const SizedBox(width: 8),
                Text(
                    formatShortDate(note.updatedAt,
                        locale: context.l10n.localeName),
                    style: muted),
              ]),
              if (isChecklist) ...[
                const SizedBox(height: 4),
                _ChecklistSummary(body: note.body, style: muted),
              ] else if (headings.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1, right: 6),
                      child: Icon(Icons.toc,
                          size: 15, color: scheme.onSurfaceVariant),
                    ),
                    Expanded(
                      child: Text(
                        headings.join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    ),
                  ],
                ),
              ] else if (preview.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(preview,
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
              ],
            ],
          ),
        ),
      ),
    );

    return _NoteInteraction(
      note: note,
      dragFeedback: _DragChip(label: title),
      child: tile,
    );
  }
}

class _SnippetCard extends ConsumerWidget {
  final Note note;
  final bool selected;
  const _SnippetCard({required this.note, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = tintFor(context, note.color);
    final title = note.title.trim();
    final isChecklist = note.type == NoteType.checklist;
    final body = isChecklist ? '' : notePreview(note.body, maxLength: 220);
    final items = isChecklist ? Checklist.parse(note.body) : const <ChecklistEntry>[];

    final card = Material(
      color: tint ?? scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openNote(context, ref, note.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty)
                Row(children: [
                  Expanded(
                    child: Text(title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  if (note.pinned)
                    Icon(Icons.push_pin, size: 14, color: scheme.primary),
                ]),
              if (title.isNotEmpty && (body.isNotEmpty || items.isNotEmpty))
                const SizedBox(height: 4),
              if (items.isNotEmpty)
                Expanded(child: _ChecklistCardItems(items: items)),
              if (body.isNotEmpty)
                Expanded(
                  child: Text(
                    body,
                    overflow: TextOverflow.fade,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
              if (title.isEmpty && body.isEmpty && items.isEmpty)
                Text(context.l10n.noteListEmptySnippet,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );

    return _NoteInteraction(
      note: note,
      dragFeedback: _DragChip(
          label: title.isEmpty ? context.l10n.noteListSnippetDragLabel : title),
      child: card,
    );
  }
}

/// Liste notunun satırdaki özeti: "3/7" ve ilk işaretsiz maddeler.
class _ChecklistSummary extends StatelessWidget {
  final String body;
  final TextStyle? style;
  const _ChecklistSummary({required this.body, this.style});

  @override
  Widget build(BuildContext context) {
    final items = Checklist.parse(body);
    if (items.isEmpty) return const SizedBox.shrink();
    final done = items.where((e) => e.checked).length;
    final open = items
        .where((e) => !e.checked && e.text.trim().isNotEmpty)
        .map((e) => e.text.trim())
        .take(4)
        .join(', ');
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 1, right: 6),
        child: Icon(Icons.checklist, size: 15, color: style?.color),
      ),
      Text('$done/${items.length}', style: style),
      if (open.isNotEmpty) ...[
        const SizedBox(width: 8),
        Expanded(
          child: Text(open,
              maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
        ),
      ],
    ]);
  }
}

/// Kısa not kartında liste: önce işaretsiz maddeler kutucuklarıyla, altta
/// ilerleme.
class _ChecklistCardItems extends StatelessWidget {
  final List<ChecklistEntry> items;
  const _ChecklistCardItems({required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final text = theme.textTheme.bodySmall?.copyWith(height: 1.3);
    final open = items.where((e) => !e.checked).toList();
    final done = items.length - open.length;

    Widget line(ChecklistEntry e) => Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(children: [
            Icon(
                e.checked
                    ? Icons.check_box_outlined
                    : Icons.check_box_outline_blank,
                size: 14,
                color: muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(e.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: e.checked
                      ? text?.copyWith(
                          color: muted, decoration: TextDecoration.lineThrough)
                      : text),
            ),
          ]),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          // Kaydırılmayan liste: sığmayan maddeler taşma uyarısı vermeden
          // kırpılır. İşaretliler yalnızca hepsi tamamlandıysa gösterilir.
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final e in (open.isEmpty ? items : open).take(8)) line(e),
            ],
          ),
        ),
        Text(context.l10n.noteListChecklistProgress(done, items.length),
            style: text?.copyWith(color: muted)),
      ],
    );
  }
}

class _DragChip extends StatelessWidget {
  final String label;
  const _DragChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(8),
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.description_outlined, size: 16, color: scheme.primary),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
        ]),
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  final HomeState home;
  const _EmptyList({required this.home});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final String text;
    if (home.searching) {
      text = l10n.noteListNoResults(home.search.trim());
    } else {
      text = switch (home.view.kind) {
        NoteViewKind.all => l10n.noteListEmptyAll,
        NoteViewKind.snippets => l10n.noteListEmptySnippets,
        NoteViewKind.folder => l10n.noteListEmptyFolder,
        NoteViewKind.tag => l10n.noteListEmptyTag,
        NoteViewKind.archive => l10n.noteListEmptyArchive,
        NoteViewKind.trash => l10n.noteListEmptyTrash,
      };
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
