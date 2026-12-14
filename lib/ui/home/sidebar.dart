import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_settings.dart';
import '../../app/l10n.dart';
import '../../backup/backup_service.dart';
import '../backup/backup_dialog.dart';
import '../import/import_dialog.dart';
import '../lock/security_dialog.dart';
import '../sync/sync_dialog.dart';
import '../../sync/google_account.dart';
import '../../sync/sync_service.dart';
import '../update/update_dialog.dart';
import '../../update/update_service.dart';
import '../../data/db/database.dart';
import '../../data/repository/notes_repository.dart';
import '../common/dialogs.dart';
import '../common/language_menu.dart';
import '../common/note_colors.dart';
import 'folder_tree.dart';
import 'home_state.dart';
import 'note_actions.dart';

/// Klasör ağacında açık olan klasörler.
///
/// Yalnızca bellekte tutulur: uygulama ilk açıldığında hepsi kapalı gelir;
/// kilitlenip (otomatik kilit dahil) yeniden açıldığında bırakıldığı gibi
/// kalır. Geniş düzendeki panel ile çekmecedeki panel aynı durumu paylaşır.
final expandedFoldersProvider =
    NotifierProvider<ExpandedFoldersNotifier, Set<String>>(
        ExpandedFoldersNotifier.new);

class ExpandedFoldersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) => state =
      state.contains(id) ? ({...state}..remove(id)) : {...state, id};

  void expand(String id) {
    if (!state.contains(id)) state = {...state, id};
  }
}

/// Sol panel: görünümler, klasör ağacı, etiketler, arşiv ve çöp kutusu.
///
/// Üstteki başlık ve alttaki araçlar (İçe aktar, Kilit ve güvenlik,
/// Senkronizasyon, Yedekleme, Hakkında) sabittir; aradaki liste kayar.
/// Yükseklik çok azsa (yatay telefon) her şey tek liste olarak kayar.
class Sidebar extends ConsumerStatefulWidget {
  /// Çekmece içinde açıldıysa, seçimden sonra çekmece kapanır.
  final bool inDrawer;
  const Sidebar({super.key, this.inDrawer = false});

  @override
  ConsumerState<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends ConsumerState<Sidebar> {
  /// Bu yüksekliğin altında alt araçlar sabit tutulmaz.
  static const _fixedFooterMinHeight = 460.0;

  void _select(NoteView view) {
    ref.read(homeProvider.notifier).selectView(view);
    if (widget.inDrawer) Navigator.of(context).pop();
  }

  /// Bir pencere açar; çekmecedeysek önce çekmeceyi kapatır.
  void _openDialog(void Function(BuildContext context) show) {
    final nav = Navigator.of(context);
    if (widget.inDrawer) nav.pop();
    show(nav.context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final view = ref.watch(homeProvider.select((s) => s.view));
    final folders = ref.watch(foldersProvider).when(
        data: (d) => d, loading: () => <Folder>[], error: (_, __) => <Folder>[]);
    final tags = ref.watch(tagsProvider).when(
        data: (d) => d, loading: () => <Tag>[], error: (_, __) => <Tag>[]);
    final expanded = ref.watch(expandedFoldersProvider);
    final foldersCollapsed =
        ref.watch(layoutProvider.select((l) => l.foldersCollapsed));
    final tagsCollapsed =
        ref.watch(layoutProvider.select((l) => l.tagsCollapsed));
    final layout = ref.read(layoutProvider.notifier);

    final rows = flattenTree(buildFolderTree(folders), expanded: expanded);
    final rootCount = folders.where((f) => f.parentId == null).length;

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
      child: Row(children: [
        Expanded(
          child: Text(appName,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ),
        const _ThemeMenu(),
        // Kilit düğmesi yalnızca PIN modunda.
        if (ref.watch(lockEnabledProvider))
          IconButton(
            tooltip: l10n.sidebarLockTooltip,
            icon: const Icon(Icons.lock_outline, size: 20),
            onPressed: () => lockApp(ref),
          ),
      ]),
    );

    // Kayan kısım: görünümler, klasörler, etiketler, arşiv, çöp kutusu.
    final scrolling = <Widget>[
      _NavRow(
        icon: Icons.notes_outlined,
        label: l10n.sidebarAllNotes,
        selected: view == NoteView.all,
        onTap: () => _select(NoteView.all),
      ),
      _NavRow(
        icon: Icons.sticky_note_2_outlined,
        label: l10n.sidebarSnippets,
        selected: view == NoteView.snippets,
        onTap: () => _select(NoteView.snippets),
      ),
      _SectionHeader(
        label: l10n.sidebarFolders,
        collapsed: foldersCollapsed,
        count: rootCount,
        onToggle: layout.toggleFolders,
        addTooltip: l10n.sidebarNewFolderTooltip,
        onAdd: () => _newFolder(null),
      ),
      if (!foldersCollapsed) ...[
        if (rows.isEmpty)
          _EmptyHint(l10n.sidebarFoldersEmptyHint),
        for (final r in rows) _folderRow(r, view, expanded),
      ],
      _SectionHeader(
        label: l10n.sidebarTags,
        collapsed: tagsCollapsed,
        count: tags.length,
        onToggle: layout.toggleTags,
        addTooltip: l10n.sidebarNewTagTooltip,
        onAdd: _newTag,
      ),
      if (!tagsCollapsed) ...[
        if (tags.isEmpty)
          _EmptyHint(l10n.sidebarTagsEmptyHint),
        for (final t in tags) _tagRow(t, view),
      ],
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Divider(),
      ),
      _NavRow(
        icon: Icons.inventory_2_outlined,
        label: l10n.sidebarArchive,
        selected: view == NoteView.archive,
        onTap: () => _select(NoteView.archive),
      ),
      _NavRow(
        icon: Icons.delete_outline,
        label: l10n.sidebarTrash,
        selected: view == NoteView.trash,
        onTap: () => _select(NoteView.trash),
      ),
    ];

    // Sabit alt kısım: araçlar ve ayarlar.
    final footer = <Widget>[
      _NavRow(
        icon: Icons.move_to_inbox_outlined,
        label: l10n.sidebarImport,
        selected: false,
        onTap: () => _openDialog(showImportDialog),
      ),
      _NavRow(
        icon: Icons.shield_outlined,
        label: l10n.sidebarSecurity,
        selected: false,
        onTap: () => _openDialog(showSecurityDialog),
      ),
      ListenableBuilder(
        listenable: Listenable.merge(
            [ref.watch(googleAccountProvider), ref.watch(syncServiceProvider)]),
        builder: (context, _) {
          final google = ref.read(googleAccountProvider);
          final sync = ref.read(syncServiceProvider);
          final hasError = google.error != null || sync.lastError != null;
          return _NavRow(
            icon: sync.running
                ? Icons.sync
                : google.connected
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_outlined,
            iconColor: hasError ? Theme.of(context).colorScheme.error : null,
            label: hasError ? l10n.sidebarSyncProblem : l10n.sidebarSync,
            selected: false,
            onTap: () => _openDialog(showSyncDialog),
          );
        },
      ),
      ListenableBuilder(
        listenable: ref.watch(backupServiceProvider),
        builder: (context, _) {
          final backup = ref.read(backupServiceProvider);
          return _NavRow(
            icon: backup.running ? Icons.sync : Icons.backup_outlined,
            iconColor: backup.needsAttention
                ? Theme.of(context).colorScheme.error
                : null,
            label: backup.needsAttention
                ? l10n.sidebarBackupNeedsSetup
                : l10n.sidebarBackup,
            selected: false,
            onTap: () => _openDialog((ctx) => showBackupDialog(ctx, ref)),
          );
        },
      ),
      ListenableBuilder(
        listenable: ref.watch(updateServiceProvider),
        builder: (context, _) {
          final update = ref.read(updateServiceProvider).available;
          return _NavRow(
            icon: update != null ? Icons.system_update_alt : Icons.info_outline,
            iconColor:
                update != null ? Theme.of(context).colorScheme.primary : null,
            label: update != null
                ? l10n.sidebarNewVersion(update.version)
                : l10n.sidebarAbout,
            selected: false,
            onTap: () => _openDialog(showAboutUpdateDialog),
          );
        },
      ),
    ];

    return Material(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          if (c.maxHeight < _fixedFooterMinHeight) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
              children: [
                header,
                ...scrolling,
                const Divider(height: 9),
                ...footer,
              ],
            );
          }
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: header,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                children: scrolling,
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
              child: Column(children: footer),
            ),
          ]);
        }),
      ),
    );
  }

  // --------------------------------------------------------------- Klasör

  Widget _folderRow(FolderRow r, NoteView view, Set<String> expandedIds) {
    final l10n = context.l10n;
    final f = r.folder;
    final expanded = expandedIds.contains(f.id);
    final swatch = noteColorFor(f.color)?.swatch;

    return DragTarget<String>(
      onAcceptWithDetails: (d) => ref
          .read(repositoryProvider)
          .updateNote(d.data, NoteChanges(folderId: Value(f.id))),
      builder: (context, candidates, _) => _NavRow(
        indent: r.depth * 16.0,
        highlighted: candidates.isNotEmpty,
        leading: SizedBox(
          width: 20,
          child: r.hasChildren
              ? InkResponse(
                  radius: 14,
                  onTap: () => ref
                      .read(expandedFoldersProvider.notifier)
                      .toggle(f.id),
                  child: Icon(
                    expanded ? Icons.expand_more : Icons.chevron_right,
                    size: 18,
                  ),
                )
              : null,
        ),
        icon: expanded ? Icons.folder_open_outlined : Icons.folder_outlined,
        iconColor: swatch,
        label: f.name,
        selected: view == NoteView.folder(f.id),
        onTap: () => _select(NoteView.folder(f.id)),
        menu: _menu([
          (l10n.sidebarFolderAddSubfolder, () => _newFolder(f.id)),
          (l10n.sidebarMenuRename, () => _renameFolder(f)),
          (l10n.sidebarMenuColor, () => _folderColor(f)),
          (
            l10n.sidebarFolderMoveToRoot,
            f.parentId == null ? null : () => _moveFolderToRoot(f)
          ),
          (l10n.sidebarMenuDelete, () => _deleteFolder(f)),
        ]),
      ),
    );
  }

  Future<void> _newFolder(String? parentId) async {
    final l10n = context.l10n;
    final name = await showTextInputDialog(context,
        title: parentId == null
            ? l10n.sidebarNewFolderTitle
            : l10n.sidebarNewSubfolderTitle,
        label: l10n.sidebarFolderNameLabel,
        confirmLabel: l10n.commonCreate);
    if (name == null) return;
    final id = await ref
        .read(repositoryProvider)
        .createFolder(name: name, parentId: parentId);
    if (parentId != null) {
      ref.read(expandedFoldersProvider.notifier).expand(parentId);
      // Bölüm katlıysa yeni klasör görünsün diye açılır.
      if (ref.read(layoutProvider).foldersCollapsed) {
        ref.read(layoutProvider.notifier).toggleFolders();
      }
    }
    _select(NoteView.folder(id));
  }

  Future<void> _renameFolder(Folder f) async {
    final l10n = context.l10n;
    final name = await showTextInputDialog(context,
        title: l10n.sidebarRenameFolderTitle,
        initial: f.name,
        confirmLabel: l10n.commonSave);
    if (name == null) return;
    await ref.read(repositoryProvider).updateFolder(f.id, name: Value(name));
  }

  Future<void> _folderColor(Folder f) async {
    final c = await showColorPicker(context,
        title: context.l10n.sidebarFolderColorTitle, current: f.color);
    if (c == null) return;
    await ref.read(repositoryProvider).updateFolder(f.id, color: Value(c.key));
  }

  Future<void> _moveFolderToRoot(Folder f) =>
      ref.read(repositoryProvider).moveFolder(f.id, null);

  Future<void> _deleteFolder(Folder f) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(context,
        title: l10n.sidebarFolderDeleteTitle,
        message: l10n.sidebarFolderDeleteMessage(f.name),
        confirmLabel: l10n.sidebarMoveToTrashButton);
    if (!ok) return;
    await ref.read(repositoryProvider).trashFolder(f.id);
    final view = ref.read(homeProvider).view;
    if (view.kind == NoteViewKind.folder) _select(NoteView.all);
  }

  // --------------------------------------------------------------- Etiket

  Widget _tagRow(Tag t, NoteView view) {
    final l10n = context.l10n;
    final swatch = noteColorFor(t.color)?.swatch;
    return _NavRow(
      icon: Icons.label_outline,
      iconColor: swatch,
      label: t.name,
      selected: view == NoteView.tag(t.id),
      onTap: () => _select(NoteView.tag(t.id)),
      menu: _menu([
        (l10n.sidebarMenuRename, () => _renameTag(t)),
        (l10n.sidebarMenuColor, () => _tagColor(t)),
        (l10n.sidebarMenuDelete, () => _deleteTag(t)),
      ]),
    );
  }

  Future<void> _newTag() async {
    final l10n = context.l10n;
    final name = await showTextInputDialog(context,
        title: l10n.sidebarNewTagTitle,
        label: l10n.sidebarTagNameLabel,
        confirmLabel: l10n.commonCreate);
    if (name == null) return;
    await ref.read(repositoryProvider).createTag(name: name);
  }

  Future<void> _renameTag(Tag t) async {
    final l10n = context.l10n;
    final name = await showTextInputDialog(context,
        title: l10n.sidebarRenameTagTitle,
        initial: t.name,
        confirmLabel: l10n.commonSave);
    if (name == null) return;
    await ref.read(repositoryProvider).updateTag(t.id, name: Value(name));
  }

  Future<void> _tagColor(Tag t) async {
    final c = await showColorPicker(context,
        title: context.l10n.sidebarTagColorTitle, current: t.color);
    if (c == null) return;
    await ref.read(repositoryProvider).updateTag(t.id, color: Value(c.key));
  }

  Future<void> _deleteTag(Tag t) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(context,
        title: l10n.sidebarTagDeleteTitle,
        message: l10n.sidebarTagDeleteMessage(t.name),
        confirmLabel: l10n.sidebarTagDeleteButton);
    if (!ok) return;
    await ref.read(repositoryProvider).trashTag(t.id);
    if (ref.read(homeProvider).view == NoteView.tag(t.id)) _select(NoteView.all);
  }

  Widget _menu(List<(String, VoidCallback?)> entries) {
    return PopupMenuButton<int>(
      tooltip: context.l10n.sidebarMoreActionsTooltip,
      iconSize: 18,
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.more_horiz),
      itemBuilder: (_) => [
        for (var i = 0; i < entries.length; i++)
          if (entries[i].$2 != null)
            PopupMenuItem(value: i, child: Text(entries[i].$1)),
      ],
      onSelected: (i) => entries[i].$2?.call(),
    );
  }
}

/// Görünüm menüsü: tema (açık / koyu / sistem) ve arayüz dili.
class _ThemeMenu extends ConsumerWidget {
  const _ThemeMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = ref.watch(themeModeProvider);
    final language = ref.watch(localeSettingProvider).code;
    final themes = {
      ThemeMode.system: l10n.themeSystem,
      ThemeMode.light: l10n.themeLight,
      ThemeMode.dark: l10n.themeDark,
    };
    final headerStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w600);

    PopupMenuEntry<Object> header(String text) => PopupMenuItem<Object>(
          enabled: false,
          height: 32,
          child: Text(text, style: headerStyle),
        );

    // Değer ThemeMode ise tema, String ise dil kodudur.
    return PopupMenuButton<Object>(
      tooltip: l10n.sidebarAppearanceTooltip,
      icon: Icon(
        switch (mode) {
          ThemeMode.light => Icons.light_mode_outlined,
          ThemeMode.dark => Icons.dark_mode_outlined,
          ThemeMode.system => Icons.brightness_auto_outlined,
        },
        size: 20,
      ),
      onSelected: (v) {
        if (v is ThemeMode) ref.read(themeModeProvider.notifier).set(v);
        if (v is String) ref.read(localeSettingProvider.notifier).set(v);
      },
      itemBuilder: (_) => [
        header(l10n.sidebarThemeSection),
        for (final e in themes.entries)
          CheckedPopupMenuItem<Object>(
            value: e.key,
            checked: mode == e.key,
            child: Text(e.value),
          ),
        const PopupMenuDivider(),
        header(l10n.sidebarLanguageSection),
        for (final o in languageOptions(l10n))
          CheckedPopupMenuItem<Object>(
            value: o.code,
            checked: language == o.code,
            child: Text(o.label),
          ),
      ],
    );
  }
}

/// Sol paneldeki tek satır: görünüm, klasör ya da etiket.
class _NavRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final bool selected;
  final bool highlighted;
  final double indent;
  final Widget? leading;
  final Widget? menu;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.iconColor,
    this.highlighted = false,
    this.indent = 0,
    this.leading,
    this.menu,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = selected || highlighted ? scheme.primaryContainer : null;
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: bg ?? Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            height: 38,
            child: Row(children: [
              SizedBox(width: 8 + indent),
              if (leading != null) leading!,
              if (leading != null) const SizedBox(width: 2),
              Icon(icon, size: 20, color: iconColor ?? fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fg,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (menu != null) menu! else const SizedBox(width: 8),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Klasörler / Etiketler başlığı. Başlığa tıklayınca bölüm katlanır;
/// katlıyken öğe sayısı görünür. + düğmesi her durumda çalışır.
class _SectionHeader extends StatelessWidget {
  final String label;
  final bool collapsed;
  final int count;
  final VoidCallback onToggle;
  final String addTooltip;
  final VoidCallback onAdd;

  const _SectionHeader({
    required this.label,
    required this.collapsed,
    required this.count,
    required this.onToggle,
    required this.addTooltip,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final style = theme.textTheme.labelLarge
        ?.copyWith(color: muted, fontWeight: FontWeight.w600);

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 2),
      child: Row(children: [
        Expanded(
          child: Tooltip(
            message: collapsed
                ? context.l10n.sidebarSectionExpandTooltip
                : context.l10n.sidebarSectionCollapseTooltip,
            waitDuration: const Duration(milliseconds: 600),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onToggle,
              child: SizedBox(
                height: 34,
                child: Row(children: [
                  const SizedBox(width: 4),
                  Icon(collapsed ? Icons.chevron_right : Icons.expand_more,
                      size: 18, color: muted),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(label,
                        overflow: TextOverflow.ellipsis, style: style),
                  ),
                  if (collapsed && count > 0) ...[
                    const SizedBox(width: 6),
                    Text('$count',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: muted)),
                  ],
                ]),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: addTooltip,
          iconSize: 18,
          visualDensity: VisualDensity.compact,
          onPressed: onAdd,
          icon: const Icon(Icons.add),
        ),
      ]),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
      child: Text(
        text,
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
