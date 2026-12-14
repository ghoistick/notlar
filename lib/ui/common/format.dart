import 'package:intl/intl.dart';

import '../../core/text/search_text.dart';

/// [locale] verilmezse uygulamanın seçili dili (main.dart Intl.defaultLocale'ı
/// ayarlar); o da yoksa Türkçe.
String _loc(String? locale) => locale ?? Intl.defaultLocale ?? 'tr';

/// Listede kısa tarih. Türkçe: bugün "14:32", bu yıl "15 Eki", daha eski
/// "15.10.2025". İngilizce: "2:32 PM", "Oct 15", "10/15/2025".
String formatShortDate(int millis, {DateTime? now, String? locale}) {
  final l = _loc(locale);
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  final n = now ?? DateTime.now();
  if (d.year == n.year && d.month == n.month && d.day == n.day) {
    return DateFormat.jm(l).format(d);
  }
  if (d.year == n.year) return DateFormat.MMMd(l).format(d);
  return DateFormat.yMd(l).format(d);
}

/// Editörde tam tarih. Türkçe "15 Eki 2026, 14:32",
/// İngilizce "Oct 15, 2026, 2:32 PM".
String formatLongDate(int millis, {String? locale}) {
  final l = _loc(locale);
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  return '${DateFormat.yMMMd(l).format(d)}, ${DateFormat.jm(l).format(d)}';
}

/// Seçili dile göre binlik ayraçlı sayı: "1.234" / "1,234".
String formatCount(int n, {String? locale}) =>
    NumberFormat.decimalPattern(_loc(locale)).format(n);

final _listMarker = RegExp(r'^\s*([-*+]|\d+[.)])\s+');
final _checkbox = RegExp(r'^\[[ xX]\]\s*');
final _emphasis = RegExp(r'[*_`~]+');

/// Markdown gövdeden düz metin önizleme. Başlıklar ve kod blokları atlanır;
/// başlıklar listede ayrıca "içindekiler" olarak gösterilir.
String notePreview(String body, {int maxLength = 160}) {
  final out = StringBuffer();
  var inFence = false;
  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('```') || line.startsWith('~~~')) {
      inFence = !inFence;
      continue;
    }
    if (inFence || line.isEmpty || line.startsWith('#')) continue;

    final clean = stripInlineMarkup(line)
        .replaceFirst(_listMarker, '')
        .replaceFirst(_checkbox, '')
        .replaceAll(_emphasis, '')
        .trim();
    if (clean.isEmpty) continue;

    if (out.isNotEmpty) out.write(' ');
    out.write(clean);
    if (out.length >= maxLength) break;
  }
  final s = out.toString();
  return s.length > maxLength ? '${s.substring(0, maxLength).trimRight()}…' : s;
}
