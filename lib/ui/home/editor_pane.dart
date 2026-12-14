import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_settings.dart';
import '../../app/l10n.dart';
import '../../core/text/checklist.dart';
import '../../data/db/database.dart';
import '../../data/repository/notes_repository.dart';
import '../common/format.dart';
import '../common/note_colors.dart';
import '../editor/checklist_view.dart';
import '../editor/format_toolbar.dart';
import '../editor/markdown_controller.dart';
import 'home_state.dart';
import 'note_actions.dart';
import 'pane_layout.dart';

/// Not editörü.
///
/// Yazılanlar 600 ms durakladıktan sonra otomatik kaydedilir. Not
/// değiştirildiğinde, editör kapandığında ve uygulama kilitlenmeden önce
/// bekleyen kayıt hemen yazılır.
class EditorPane extends ConsumerStatefulWidget {
  final String noteId;
  const EditorPane({super.key, required this.noteId});

  @override
  ConsumerState<EditorPane> createState() => _EditorPaneState();
}

class _EditorPaneState extends ConsumerState<EditorPane> {
  static const _saveDelay = Duration(milliseconds: 600);

  /// Bu genişliğin üzerinde içindekiler paneli yan tarafta açılır.
  static const _sideTocMinWidth = 900.0;

  final _title = TextEditingController();
  final _body = MarkdownEditingController();
  final _titleFocus = FocusNode();
  final _bodyFocus = FocusNode();
  final _bodyScroll = ScrollController();

  /// Sütun imleçlerini çizen katmanın anahtarı (koordinat dönüşümü için).
  final _bodyPaintKey = GlobalKey();
  late final _columnRepaint = Listenable.merge([_body, _bodyScroll]);

  /// Sütun seçimi açıkken metin alanının kendi imleci gizlenir.
  bool _columnShown = false;
  final _find = TextEditingController();
  final _findFocus = FocusNode();
  final _replace = TextEditingController();

  late final NotesRepository _repo;
  Timer? _saveTimer;
  bool _loaded = false;
  bool _dirty = false;
  String _savedTitle = '';
  String _savedBody = '';

  bool _tocOpen = true;
  bool _sideTocAvailable = true;

  bool _findOpen = false;
  List<TextRange> _matches = const [];
  int _current = -1;
  String? _lastFindText;
  bool _replaceMode = false;
  bool _matchCase = false;
  bool _wholeWord = false;
  bool _regex = false;
  String? _findError;
  String? _replaceInfo;

  /// Not çöp kutusundaysa salt okunur; build içinde güncellenir.
  bool _readOnly = false;

  /// Liste notu (type = checklist) mu; build içinde güncellenir. Liste
  /// görünümünde biçim çubuğu, içindekiler ve not içi arama yoktur.
  bool _isChecklist = false;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(repositoryProvider);
    pendingEditorSaves.add(_flush);
    _bodyFocus.addListener(_onBodyFocus);
    _load();
  }

  Future<void> _load() async {
    final note = await _repo.getNote(widget.noteId);
    if (!mounted || note == null) return;
    _savedTitle = note.title;
    _savedBody = note.body;
    _title.text = note.title;
    _body.text = note.body;
    _title.addListener(_onChanged);
    _body.addListener(_onChanged);
    setState(() => _loaded = true);

    if (note.title.isEmpty && note.body.isEmpty && note.deletedAt == null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _titleFocus.requestFocus());
    }
  }

  void _onBodyFocus() => _body.setFocused(_bodyFocus.hasFocus);

  void _onChanged() {
    final column = _body.hasColumnSelection;
    if (mounted && column != _columnShown) {
      setState(() => _columnShown = column);
    }

    // Metin değiştiyse not içi arama sonuçlarını güncelle.
    if (_findOpen && _body.text != _lastFindText) _runFind(reveal: false);

    if (_title.text == _savedTitle && _body.text == _savedBody) return;
    _dirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, _flush);
  }

  Future<void> _flush() async {
    _saveTimer?.cancel();
    if (!_dirty) return;
    _dirty = false;
    final title = _title.text;
    final body = _body.text;
    try {
      await _repo.updateNote(
          widget.noteId, NoteChanges(title: Value(title), body: Value(body)));
      _savedTitle = title;
      _savedBody = body;
    } catch (_) {
      _dirty = true; // veritabanı kapanmışsa (kilitleme sırasında)
    }
  }

  /// Not ↔ liste dönüşümü.
  ///
  /// Listeye çevirirken her dolu satır bir madde olur ("- [ ] …"); önceki
  /// metin sürüm geçmişinde kalır. Metne çevirirken yalnızca tür değişir,
  /// gövde Markdown kutucuklarıyla aynen kalır.
  Future<void> _toggleChecklist(Note note) async {
    await _flush();
    final toList = note.type != NoteType.checklist;
    try {
      if (toList) {
        final body = Checklist.fromText(_body.text);
        await _repo.updateNote(
            widget.noteId,
            NoteChanges(
                type: const Value(NoteType.checklist), body: Value(body)));
        // Önce kayıtlı hal güncellenir; böylece aşağıdaki atama "değişiklik"
        // sayılıp yeniden kaydedilmez.
        _savedBody = body;
        _body.text = body;
      } else {
        await _repo.updateNote(
            widget.noteId, const NoteChanges(type: Value(NoteType.text)));
      }
    } catch (_) {
      return; // veritabanı kapanmışsa (kilitleme sırasında)
    }
    if (!mounted || !toList || !_findOpen) return;
    // Liste görünümünde arama çubuğu yok.
    setState(() {
      _findOpen = false;
      _replaceMode = false;
      _matches = const [];
      _current = -1;
      _findError = null;
      _replaceInfo = null;
    });
    _body.setSearchMatches(const [], -1);
  }

  @override
  void dispose() {
    pendingEditorSaves.remove(_flush);
    _bodyFocus.removeListener(_onBodyFocus);
    _flush();
    _title.dispose();
    _body.dispose();
    _titleFocus.dispose();
    _bodyFocus.dispose();
    _bodyScroll.dispose();
    _find.dispose();
    _findFocus.dispose();
    _replace.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ Yardımcılar

  /// Metindeki bir konumu görünür alana kaydırır (editör odakta olmasa da).
  void _bringIntoView(int offset) {
    final ctx = _bodyFocus.context;
    final editable = ctx?.findAncestorStateOfType<EditableTextState>();
    editable?.bringIntoView(TextPosition(offset: offset));
  }

  RenderEditable? _bodyEditable() => _bodyFocus.context
      ?.findAncestorStateOfType<EditableTextState>()
      ?.renderEditable;

  /// Alt+Shift+ok: sütun seçimi (Notepad++ tarzı).
  void _extendColumn(int lines, int cols) {
    _body.extendColumn(lines, cols);
    final sel = _body.selection;
    if (!sel.isValid) return;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _bringIntoView(sel.extentOffset));
  }

  void _onBodyTap() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sel = _body.selection;
      if (sel.isValid && sel.isCollapsed) _body.toggleCheckboxAt(sel.baseOffset);
    });
  }

  Map<ShortcutActivator, VoidCallback> get _formatShortcuts => {
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): () =>
            _body.wrapSelection('**'),
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () =>
            _body.wrapSelection('*'),
        const SingleActivator(LogicalKeyboardKey.enter, control: true):
            _body.toggleCheckboxOnCurrentLine,
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            _body.toggleHeading(1),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            _body.toggleHeading(2),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            _body.toggleHeading(3),
        const SingleActivator(LogicalKeyboardKey.digit0, control: true): () =>
            _body.toggleHeading(0),
        const SingleActivator(LogicalKeyboardKey.arrowDown,
            alt: true, shift: true): () => _extendColumn(1, 0),
        const SingleActivator(LogicalKeyboardKey.arrowUp,
            alt: true, shift: true): () => _extendColumn(-1, 0),
        const SingleActivator(LogicalKeyboardKey.arrowRight,
            alt: true, shift: true): () => _extendColumn(0, 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft,
            alt: true, shift: true): () => _extendColumn(0, -1),
      };

  /// Liste görünümünde boş: Ctrl+F not listesindeki aramaya gider.
  Map<ShortcutActivator, VoidCallback> get _editorShortcuts =>
      _isChecklist ? const {} : _textEditorShortcuts;

  Map<ShortcutActivator, VoidCallback> get _textEditorShortcuts => {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _openFind,
        const SingleActivator(LogicalKeyboardKey.keyH, control: true): () =>
            _openFind(replace: true),
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_body.hasColumnSelection) {
            _body.exitColumnSelection();
          } else if (_findOpen) {
            _closeFind();
          }
        },
        const SingleActivator(LogicalKeyboardKey.period, control: true):
            _body.toggleFoldAtCaret,
      };

  // ------------------------------------------------------- İçindekiler

  void _toggleToc() {
    if (_sideTocAvailable) {
      setState(() => _tocOpen = !_tocOpen);
    } else {
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SizedBox(
          height: 420,
          child: _tocPanel(afterJump: () => Navigator.of(ctx).pop()),
        ),
      );
    }
  }

  void _jumpTo(HeadingRef h) {
    _body.selection = TextSelection.collapsed(offset: h.lineEnd);
    _bodyFocus.requestFocus();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _bringIntoView(h.lineStart));
  }

  Widget _tocPanel({VoidCallback? afterJump}) {
    return ListenableBuilder(
      listenable: _body,
      builder: (context, _) {
        final refs = _body.headingRefs();
        final line = _body.caretLine;
        String? activeKey;
        if (line != null) {
          for (final r in refs) {
            if (r.lineIndex <= line) activeKey = r.key;
          }
        }
        return _TocPanel(
          headings: refs,
          isFolded: _body.isFolded,
          activeKey: activeKey,
          onJump: (h) {
            afterJump?.call();
            _jumpTo(h);
          },
          onToggleFold: _body.toggleFold,
          onFoldAll: _body.foldAll,
          onUnfoldAll: _body.unfoldAll,
        );
      },
    );
  }

  // ------------------------------------------------- Not içi arama / değiştir

  FindOptions get _options => FindOptions(
      matchCase: _matchCase, wholeWord: _wholeWord, regex: _regex);

  /// Ctrl+F arama çubuğunu, Ctrl+H değiştirme satırıyla birlikte açar.
  void _openFind({bool replace = false}) {
    final sel = _body.selection;
    if (sel.isValid && !sel.isCollapsed) {
      final s = _body.text.substring(sel.start, sel.end);
      if (!s.contains('\n') && s.length <= 80) _find.text = s;
    }
    setState(() {
      _findOpen = true;
      _replaceMode = replace && !_readOnly;
      _replaceInfo = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _findFocus.requestFocus();
      _find.selection =
          TextSelection(baseOffset: 0, extentOffset: _find.text.length);
      _runFind();
    });
  }

  void _closeFind() {
    setState(() {
      _findOpen = false;
      _replaceMode = false;
      _matches = const [];
      _current = -1;
      _findError = null;
      _replaceInfo = null;
    });
    _body.setSearchMatches(const [], -1);
    _bodyFocus.requestFocus();
  }

  /// Eşleşmeleri yeniden bulur. [from] verilirse o konumdan sonraki ilk
  /// eşleşme seçilir (değiştirdikten sonra sıradakine geçmek için).
  void _runFind({bool reveal = true, int? from}) {
    _lastFindText = _body.text;
    List<TextRange> matches;
    String? error;
    try {
      matches = MarkdownEditingController.findAll(
          _body.text, _find.text, _options);
    } on FormatException catch (e) {
      matches = const [];
      error = context.l10n.editorFindRegexError(e.message);
    }

    var current = -1;
    if (matches.isNotEmpty) {
      if (from != null) {
        current = matches.indexWhere((m) => m.start >= from);
        if (current < 0) current = 0;
      } else if (!reveal && _current >= 0) {
        current = min(_current, matches.length - 1);
      } else {
        final start = _body.selection.isValid ? _body.selection.start : 0;
        current = matches.indexWhere((m) => m.start >= start);
        if (current < 0) current = 0;
      }
    }
    setState(() {
      _matches = matches;
      _current = current;
      _findError = error;
    });
    _body.setSearchMatches(matches, current);
    if (reveal && current >= 0) _reveal(current);
  }

  void _step(int delta) {
    if (_matches.isEmpty) return;
    final next = (_current + delta) % _matches.length;
    setState(() => _current = next);
    _body.setSearchMatches(_matches, next);
    _reveal(next);
  }

  void _reveal(int i) {
    final m = _matches[i];
    // Seçim katlanmış bir bölümdeyse denetleyici o bölümü açar.
    _body.selection = TextSelection(baseOffset: m.start, extentOffset: m.end);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bringIntoView(m.start));
  }

  void _toggleOption(void Function() change) {
    setState(() {
      change();
      _replaceInfo = null;
    });
    _runFind();
  }

  bool get _canReplace =>
      !_readOnly && _findError == null && _matches.isNotEmpty && _current >= 0;

  /// Seçili eşleşmeyi değiştirir ve sıradakine geçer.
  void _replaceCurrent() {
    if (!_canReplace) return;
    final m = _matches[_current];
    final rep = MarkdownEditingController.replacementsFor(
        _body.text, [m], _find.text, _replace.text, _options).first;
    _body.replaceRanges([m], [rep]);
    setState(() => _replaceInfo = null);
    _runFind(from: m.start + rep.length);
  }

  /// Hepsini tek düzenlemede değiştirir; notta Ctrl+Z tek adımda geri alır.
  void _replaceAll() {
    if (!_canReplace) return;
    final text = _body.text;
    final matches =
        MarkdownEditingController.findAll(text, _find.text, _options);
    if (matches.isEmpty) return;
    final reps = MarkdownEditingController.replacementsFor(
        text, matches, _find.text, _replace.text, _options);
    _body.replaceRanges(matches, reps);
    setState(() =>
        _replaceInfo = context.l10n.editorReplaceAllDone(matches.length));
    _runFind(reveal: false);
  }

  Widget _optionToggle(
      String label, String tooltip, bool value, void Function() change) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => _toggleOption(change),
          child: Container(
            width: 30,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: value ? scheme.primaryContainer : null,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                  color: value ? scheme.primary : scheme.outlineVariant),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: MarkdownTheme.monoFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: value
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _findBar(ThemeData theme, bool readOnly) {
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final muted =
        theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final status = _matches.isEmpty
        ? (_find.text.isEmpty || _findError != null
            ? ''
            : l10n.editorFindNoResults)
        : '${_current + 1}/${_matches.length}';
    final message = _findError ?? _replaceInfo;

    return LayoutBuilder(builder: (context, c) {
      final narrow = c.maxWidth < 560;

      final options = Row(mainAxisSize: MainAxisSize.min, children: [
        _optionToggle('Aa', l10n.editorFindMatchCaseTooltip, _matchCase,
            () => _matchCase = !_matchCase),
        _optionToggle('ab', l10n.editorFindWholeWordTooltip, _wholeWord,
            () => _wholeWord = !_wholeWord),
        _optionToggle('.*', l10n.editorFindRegexTooltip, _regex,
            () => _regex = !_regex),
      ]);
      final statusText = Text(status, textAlign: TextAlign.center, style: muted);

      final findRow = Row(children: [
        Expanded(
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter, shift: true): () =>
                  _step(-1),
              const SingleActivator(LogicalKeyboardKey.escape): _closeFind,
            },
            child: TextField(
              controller: _find,
              focusNode: _findFocus,
              onChanged: (_) {
                _replaceInfo = null;
                _runFind();
              },
              onSubmitted: (_) => _step(1),
              onEditingComplete: () {}, // Enter odağı kaybettirmesin
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.editorFindHint,
                prefixIcon: const Icon(Icons.search, size: 18),
              ),
            ),
          ),
        ),
        if (!narrow) ...[
          const SizedBox(width: 6),
          options,
          SizedBox(width: 64, child: statusText),
        ],
        IconButton(
          tooltip: l10n.editorFindPreviousTooltip,
          icon: const Icon(Icons.keyboard_arrow_up),
          onPressed: _matches.isEmpty ? null : () => _step(-1),
        ),
        IconButton(
          tooltip: l10n.editorFindNextTooltip,
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: _matches.isEmpty ? null : () => _step(1),
        ),
        if (!readOnly)
          IconButton(
            tooltip: l10n.editorReplaceToggleTooltip,
            isSelected: _replaceMode,
            icon: const Icon(Icons.find_replace, size: 20),
            onPressed: () => setState(() {
              _replaceMode = !_replaceMode;
              _replaceInfo = null;
            }),
          ),
        IconButton(
          tooltip: l10n.editorFindCloseTooltip,
          icon: const Icon(Icons.close, size: 20),
          onPressed: _closeFind,
        ),
      ]);

      final replaceRow = Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          Expanded(
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape): _closeFind,
              },
              child: TextField(
                controller: _replace,
                onSubmitted: (_) => _replaceCurrent(),
                onEditingComplete: () {}, // Enter odağı kaybettirmesin
                decoration: InputDecoration(
                  isDense: true,
                  hintText: _regex
                      ? l10n.editorReplaceRegexHint
                      : l10n.editorReplaceHint,
                  prefixIcon: const Icon(Icons.edit_outlined, size: 18),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: _canReplace ? _replaceCurrent : null,
            child: Text(l10n.editorReplaceButton),
          ),
          TextButton(
            onPressed: _canReplace ? _replaceAll : null,
            child: Text(narrow
                ? l10n.editorReplaceAllShortButton
                : l10n.editorReplaceAllButton),
          ),
        ]),
      );

      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            findRow,
            if (narrow)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(children: [
                  options,
                  const SizedBox(width: 12),
                  statusText,
                ]),
              ),
            if (_replaceMode && !readOnly) replaceRow,
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  message,
                  style: muted?.copyWith(
                      color: _findError != null ? scheme.error : null),
                ),
              ),
          ],
        ),
      );
    });
  }

  // ----------------------------------------------------------------- Görünüm

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = ref.watch(noteProvider(widget.noteId)).when(
        data: (n) => n, loading: () => null, error: (_, __) => null);

    if (!_loaded || note == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final readOnly = note.deletedAt != null;
    _readOnly = readOnly;
    _isChecklist = note.type == NoteType.checklist;
    final tint = tintFor(context, note.color);
    _body.theme = MarkdownTheme.of(context);
    // LayoutBuilder içinde değil burada okunur: ref.watch build sırasında
    // çağrılmalı.
    final textWidth = _textWidth();

    return Material(
      color: tint ?? theme.colorScheme.surface,
      child: CallbackShortcuts(
        bindings: _editorShortcuts,
        child: Column(children: [
          if (readOnly)
            _TrashBanner(note: note)
          else
            _Toolbar(
              note: note,
              tocOpen: _tocOpen && _sideTocAvailable,
              onToggleToc: _toggleToc,
              onFind: _openFind,
              onToggleChecklist: () => _toggleChecklist(note),
            ),
          Expanded(
            child: LayoutBuilder(builder: (context, c) {
              _sideTocAvailable = c.maxWidth >= _sideTocMinWidth;
              final showSide =
                  !_isChecklist && _sideTocAvailable && _tocOpen;
              return Row(children: [
                Expanded(
                    child: _content(theme, note, readOnly, textWidth)),
                if (showSide) ...[
                  const VerticalDivider(width: 1),
                  SizedBox(width: 240, child: _tocPanel()),
                ],
              ]);
            }),
          ),
          _Footer(note: note),
        ]),
      ),
    );
  }

  /// Metin sütununun en büyük genişliği: odak modunda ayrı bir ayar
  /// kullanılır. Telefonda (PaneHost yok) odak modu yoktur.
  TextWidth _textWidth() {
    final (normal, focus, focusMode) = ref.watch(layoutProvider
        .select((l) => (l.textWidth, l.focusTextWidth, l.focusMode)));
    final inFocus = focusMode && PaneHost.maybeOf(context) != null;
    return inFocus ? focus : normal;
  }

  Widget _content(
      ThemeData theme, Note note, bool readOnly, TextWidth width) {
    // Telefonda (dar ekran) iç boşluk her zaman küçük tutulur.
    final narrow = PaneHost.maybeOf(context) == null;
    final side = narrow ? 16.0 : width.sidePadding;
    return LayoutBuilder(builder: (context, c) => Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width.columnWidth(c.maxWidth),
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 0),
          child: Column(children: [
            TextField(
              controller: _title,
              focusNode: _titleFocus,
              readOnly: readOnly,
              style: theme.textTheme.headlineSmall,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _bodyFocus.requestFocus(),
              decoration: InputDecoration.collapsed(
                hintText: note.kind == NoteKind.snippet
                    ? context.l10n.editorTitleOptionalHint
                    : context.l10n.editorTitleHint,
              ),
            ),
            const SizedBox(height: 4),
            _TagLine(noteId: note.id),
            if (!readOnly && !_isChecklist) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: FormatToolbar(
                  controller: _body,
                  onDone: _bodyFocus.requestFocus,
                ),
              ),
            ],
            if (_findOpen && !_isChecklist) _findBar(theme, readOnly),
            const SizedBox(height: 6),
            const Divider(),
            const SizedBox(height: 10),
            if (_isChecklist)
              Expanded(
                // Gövde yine _body üzerinden kaydedilir (otomatik kaydetme,
                // kilitlemeden önce yazma aynı yoldan).
                child: ChecklistView(
                  key: ValueKey('checklist-${note.id}'),
                  initialText: _body.text,
                  readOnly: readOnly,
                  onChanged: (text) => _body.text = text,
                ),
              )
            else
            Expanded(
              child: CallbackShortcuts(
                bindings: readOnly ? const {} : _formatShortcuts,
                child: CustomPaint(
                  key: _bodyPaintKey,
                  foregroundPainter: _ColumnCaretPainter(
                    controller: _body,
                    editable: _bodyEditable,
                    boxKey: _bodyPaintKey,
                    color: theme.textSelectionTheme.cursorColor ??
                        theme.colorScheme.primary,
                    repaint: _columnRepaint,
                  ),
                  child: TextField(
                    controller: _body,
                    focusNode: _bodyFocus,
                    scrollController: _bodyScroll,
                    readOnly: readOnly,
                    showCursor: _columnShown ? false : null,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    keyboardType: TextInputType.multiline,
                    textAlignVertical: TextAlignVertical.top,
                    inputFormatters: [ListContinuationFormatter()],
                    onTap: readOnly ? null : _onBodyTap,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                    decoration: InputDecoration.collapsed(
                        hintText: context.l10n.editorBodyHint),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    ));
  }
}

// ------------------------------------------------------ Sütun seçimi imleçleri

/// Sütun seçimindeki her satıra bir imleç çizer. Konumlar metin alanının
/// kendi düzeninden alınır; kaydırma ve metin değişince yeniden çizilir.
class _ColumnCaretPainter extends CustomPainter {
  final MarkdownEditingController controller;
  final RenderEditable? Function() editable;
  final GlobalKey boxKey;
  final Color color;

  _ColumnCaretPainter({
    required this.controller,
    required this.editable,
    required this.boxKey,
    required this.color,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    if (!controller.hasColumnSelection) return;
    final re = editable();
    final box = boxKey.currentContext?.findRenderObject();
    if (re == null || box == null || !re.attached || !re.hasSize) return;

    final transform = re.getTransformTo(box);
    final paint = Paint()..color = color;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final offset in controller.columnCaretOffsets()) {
      final r = MatrixUtils.transformRect(
          transform, re.getLocalRectForCaret(TextPosition(offset: offset)));
      canvas.drawRect(Rect.fromLTWH(r.left, r.top, 2, r.height), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ColumnCaretPainter old) => old.color != color;
}

// --------------------------------------------------------- İçindekiler paneli

class _TocPanel extends StatelessWidget {
  final List<HeadingRef> headings;
  final bool Function(String key) isFolded;
  final String? activeKey;
  final ValueChanged<HeadingRef> onJump;
  final ValueChanged<String> onToggleFold;
  final VoidCallback onFoldAll;
  final VoidCallback onUnfoldAll;

  const _TocPanel({
    required this.headings,
    required this.isFolded,
    required this.activeKey,
    required this.onJump,
    required this.onToggleFold,
    required this.onFoldAll,
    required this.onUnfoldAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 4),
        child: Row(children: [
          Expanded(
            child: Text(l10n.editorTocTitle,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          IconButton(
            tooltip: l10n.editorTocFoldAllTooltip,
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            onPressed: headings.isEmpty ? null : onFoldAll,
            icon: const Icon(Icons.unfold_less),
          ),
          IconButton(
            tooltip: l10n.editorTocUnfoldAllTooltip,
            iconSize: 18,
            visualDensity: VisualDensity.compact,
            onPressed: headings.isEmpty ? null : onUnfoldAll,
            icon: const Icon(Icons.unfold_more),
          ),
        ]),
      ),
      Expanded(
        child: headings.isEmpty
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Text(
                  l10n.editorTocEmpty,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 12),
                children: [
                  for (final h in headings)
                    _TocItem(
                      heading: h,
                      folded: isFolded(h.key),
                      active: h.key == activeKey,
                      onJump: () => onJump(h),
                      onToggle: () => onToggleFold(h.key),
                    ),
                ],
              ),
      ),
    ]);
  }
}

class _TocItem extends StatelessWidget {
  final HeadingRef heading;
  final bool folded;
  final bool active;
  final VoidCallback onJump;
  final VoidCallback onToggle;

  const _TocItem({
    required this.heading,
    required this.folded,
    required this.active,
    required this.onJump,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final title = heading.title.isEmpty
        ? context.l10n.editorTocUntitledSection
        : heading.title;

    return InkWell(
      onTap: onJump,
      child: Padding(
        padding: EdgeInsets.fromLTRB(4 + (heading.level - 1) * 14.0, 3, 12, 3),
        child: Row(children: [
          SizedBox(
            width: 28,
            child: heading.foldable
                ? IconButton(
                    tooltip: folded
                        ? context.l10n.editorTocUnfoldTooltip
                        : context.l10n.editorTocFoldTooltip,
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    padding: EdgeInsets.zero,
                    onPressed: onToggle,
                    icon: Icon(folded ? Icons.chevron_right : Icons.expand_more),
                  )
                : null,
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: active ? scheme.primary : null,
                fontWeight: active || heading.level == 1
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ----------------------------------------------------------- Araç çubuğu

class _Toolbar extends ConsumerWidget {
  final Note note;
  final bool tocOpen;
  final VoidCallback onToggleToc;
  final VoidCallback onFind;
  final VoidCallback onToggleChecklist;

  const _Toolbar({
    required this.note,
    required this.tocOpen,
    required this.onToggleToc,
    required this.onFind,
    required this.onToggleChecklist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final isChecklist = note.type == NoteType.checklist;
    final folderName = note.folderId == null
        ? null
        : ref.watch(foldersProvider).when(
            data: (fs) =>
                fs.where((f) => f.id == note.folderId).firstOrNull?.name,
            loading: () => null,
            error: (_, __) => null);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      child: Row(children: [
        // Masaüstünde: menü, odak modu ve Görünüm menüsü.
        const LayoutControls(),
        const SizedBox(width: 8),
        if (folderName != null) ...[
          Icon(Icons.folder_outlined, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(folderName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        ],
        const Spacer(),
        IconButton(
          tooltip: isChecklist
              ? l10n.editorToTextTooltip
              : l10n.editorToChecklistTooltip,
          icon: Icon(isChecklist ? Icons.notes : Icons.checklist),
          onPressed: onToggleChecklist,
        ),
        if (!isChecklist) ...[
          IconButton(
            tooltip: l10n.editorFindTooltip,
            icon: const Icon(Icons.find_in_page_outlined),
            onPressed: onFind,
          ),
          IconButton(
            tooltip: l10n.editorTocTitle,
            isSelected: tocOpen,
            icon: const Icon(Icons.toc),
            onPressed: onToggleToc,
          ),
        ],
        IconButton(
          tooltip: note.pinned ? l10n.noteActionUnpin : l10n.noteActionPin,
          isSelected: note.pinned,
          icon: const Icon(Icons.push_pin_outlined),
          selectedIcon: const Icon(Icons.push_pin),
          onPressed: () => togglePin(ref, note),
        ),
        IconButton(
          tooltip: l10n.noteTagsTitle,
          icon: const Icon(Icons.label_outline),
          onPressed: () => editNoteTagsDialog(context, ref, note.id),
        ),
        IconButton(
          tooltip: l10n.noteColorTitle,
          icon: Icon(Icons.palette_outlined,
              color: noteColorFor(note.color)?.swatch),
          onPressed: () => pickNoteColor(context, ref, note),
        ),
        Builder(
          builder: (btnContext) => IconButton(
            tooltip: l10n.commonMoreActionsTooltip,
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              final box = btnContext.findRenderObject() as RenderBox;
              final pos = box.localToGlobal(box.size.bottomLeft(Offset.zero));
              showNoteMoreMenu(context, ref, note, pos);
            },
          ),
        ),
      ]),
    );
  }
}

class _TagLine extends ConsumerWidget {
  final String noteId;
  const _TagLine({required this.noteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(noteTagsProvider(noteId)).when(
        data: (t) => t, loading: () => <Tag>[], error: (_, __) => <Tag>[]);
    if (tags.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final t in tags)
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => editNoteTagsDialog(context, ref, noteId),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.label_outline,
                      size: 13,
                      color: noteColorFor(t.color)?.swatch ??
                          scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(t.name, style: Theme.of(context).textTheme.labelMedium),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _TrashBanner extends ConsumerWidget {
  final Note note;
  const _TrashBanner({required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.primaryContainer,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(children: [
        const LayoutControls(),
        const SizedBox(width: 12),
        Expanded(
          child: Text(context.l10n.editorTrashBanner,
              style: TextStyle(color: scheme.onPrimaryContainer)),
        ),
        TextButton(
          onPressed: () => ref.read(repositoryProvider).restoreNote(note.id),
          child: Text(context.l10n.commonRestore),
        ),
      ]),
    );
  }
}

class _Footer extends StatelessWidget {
  final Note note;
  const _Footer({required this.note});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      child: Row(children: [
        const Spacer(),
        Text(
          context.l10n.editorLastEdited(formatLongDate(note.updatedAt,
              locale: context.l10n.localeName)),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ]),
    );
  }
}

/// Hiç not seçili değilken sağ panel.
class EmptyEditor extends ConsumerWidget {
  const EmptyEditor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: Stack(children: [
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.edit_note, size: 44, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(context.l10n.editorEmptyMessage,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => createNoteInView(context, ref),
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.l10n.editorNewNoteButton),
            ),
          ]),
        ),
        // Odak modunda ya da paneller gizliyken de düzene dönülebilsin.
        const Positioned(top: 6, left: 8, child: LayoutControls()),
      ]),
    );
  }
}

/// Telefonda editör ayrı sayfa olarak açılır.
class EditorPage extends ConsumerWidget {
  final String noteId;
  const EditorPage({super.key, required this.noteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(homeProvider.select((s) => s.selectedNoteId), (_, id) {
      if (id != noteId && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && ref.read(homeProvider).selectedNoteId == noteId) {
          ref.read(homeProvider.notifier).select(null);
        }
      },
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 44),
        body: SafeArea(top: false, child: EditorPane(noteId: noteId)),
      ),
    );
  }
}
