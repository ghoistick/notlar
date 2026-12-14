import 'package:flutter/material.dart';

import '../../app/l10n.dart';
import '../common/dialogs.dart';
import 'markdown_controller.dart';

/// Editörün biçim araç çubuğu.
///
/// Düğmeler odak almaz; tıklandığında imleç ve seçim metinde kalır.
class FormatToolbar extends StatelessWidget {
  final MarkdownEditingController controller;

  /// Her işlemden sonra metne geri odaklanmak için.
  final VoidCallback onDone;

  const FormatToolbar({
    super.key,
    required this.controller,
    required this.onDone,
  });

  void _run(VoidCallback action) {
    action();
    onDone();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    Widget btn(IconData icon, String tooltip, VoidCallback action) => IconButton(
          tooltip: tooltip,
          icon: Icon(icon, size: 20),
          visualDensity: VisualDensity.compact,
          onPressed: () => _run(action),
        );

    Widget gap() => Container(
          width: 1,
          height: 20,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          color: scheme.outlineVariant,
        );

    Future<void> pickColor({required bool highlight}) async {
      final choice = await showColorPicker(
        context,
        title: highlight ? l10n.formatHighlightTooltip : l10n.formatTextColorTooltip,
      );
      final key = choice?.key;
      if (key == null) {
        onDone();
        return;
      }
      _run(() => controller.applyColor(key, highlight: highlight));
    }

    return ExcludeFocus(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          PopupMenuButton<int>(
            tooltip: l10n.formatHeadingTooltip,
            icon: const Icon(Icons.title, size: 20),
            onSelected: (level) => _run(() => controller.toggleHeading(level)),
            itemBuilder: (_) => [
              for (final level in const [1, 2, 3])
                PopupMenuItem(
                    value: level,
                    child: Text(
                        '${l10n.formatHeadingLevel(level)}   (Ctrl+$level)')),
              PopupMenuItem(
                  value: 0,
                  child: Text('${l10n.formatNormalText}   (Ctrl+0)')),
            ],
          ),
          btn(Icons.format_bold, l10n.formatBoldTooltip,
              () => controller.wrapSelection('**')),
          btn(Icons.format_italic, l10n.formatItalicTooltip,
              () => controller.wrapSelection('*')),
          btn(Icons.format_strikethrough, l10n.formatStrikeTooltip,
              () => controller.wrapSelection('~~')),
          btn(Icons.code, l10n.formatCodeTooltip, () => controller.wrapSelection('`')),
          gap(),
          btn(Icons.format_list_bulleted, l10n.formatBulletListTooltip,
              () => controller.toggleList(ListKind.bullet)),
          btn(Icons.checklist, l10n.formatTaskListTooltip,
              () => controller.toggleList(ListKind.task)),
          btn(Icons.format_list_numbered, l10n.formatNumberedListTooltip,
              () => controller.toggleList(ListKind.ordered)),
          gap(),
          IconButton(
            tooltip: l10n.formatTextColorTooltip,
            icon: const Icon(Icons.format_color_text, size: 20),
            visualDensity: VisualDensity.compact,
            onPressed: () => pickColor(highlight: false),
          ),
          IconButton(
            tooltip: l10n.formatHighlightTooltip,
            icon: const Icon(Icons.border_color_outlined, size: 20),
            visualDensity: VisualDensity.compact,
            onPressed: () => pickColor(highlight: true),
          ),
        ]),
      ),
    );
  }
}
