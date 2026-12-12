import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Bộ công cụ định dạng văn bản giàu kiểu Word (H1, H2, In đậm, In nghiêng,
/// Gạch chân, Gạch ngang, Màu chữ, Danh sách chấm tròn, Danh sách đánh số, Trích dẫn)
/// tương thích ngược 100% với văn bản thuần trong Firestore & Sao lưu JSON.
class RichTextFormatter {
  RichTextFormatter._();

  static const List<({String name, String hex, Color color})> paletteColors = [
    (name: 'Đỏ', hex: '#E11D48', color: Color(0xFFE11D48)),
    (name: 'Cam', hex: '#EA580C', color: Color(0xFFEA580C)),
    (name: 'Vàng', hex: '#D97706', color: Color(0xFFD97706)),
    (name: 'Lá', hex: '#059669', color: Color(0xFF059669)),
    (name: 'Ngọc', hex: '#0891B2', color: Color(0xFF0891B2)),
    (name: 'Biển', hex: '#0284C7', color: Color(0xFF0284C7)),
    (name: 'Tím', hex: '#7C3AED', color: Color(0xFF7C3AED)),
    (name: 'Hồng', hex: '#DB2777', color: Color(0xFFDB2777)),
  ];

  static final RegExp _numberedLineRegex = RegExp(r'^(\d+)\.\s+');
  static final RegExp _anyBlockPrefixRegex =
      RegExp(r'^(#{1,2}\s+|[-*]\s+|>\s+|\d+\.\s+)');
  static final RegExp _colorOpenRegex =
      RegExp(r'^\[color=(#[0-9A-Fa-f]{6})\]');
  static final RegExp _inlineFormatDetectRegex = RegExp(
    r'(\*\*|__|~~|\*[^\s*]|\[color=#[0-9A-Fa-f]{6}\]|^(?:#{1,2}\s+|[-*]\s+|>\s+|\d+\.\s+))',
    multiLine: true,
  );

  static bool hasRichFormatting(String raw) {
    if (raw.isEmpty) return false;
    return _inlineFormatDetectRegex.hasMatch(raw);
  }

  static Color? _parseHexColor(String hex, {required bool isDark}) {
    final clean = hex.replaceFirst('#', '').trim();
    if (clean.length != 6) return null;
    final val = int.tryParse(clean, radix: 16);
    if (val == null) return null;
    final base = Color(0xFF000000 | val);
    if (!isDark) return base;
    return Color.lerp(base, Colors.white, 0.28) ?? base;
  }

  /// Loại bỏ cú pháp định dạng để tìm kiếm không dấu, hiển thị dòng tiêu đề hoặc đọc TTS.
  static String stripFormatting(String raw) {
    if (raw.isEmpty) return '';
    final lines = raw.split('\n');
    final out = <String>[];
    for (final line in lines) {
      var s = line;
      if (s.startsWith('## ')) {
        s = s.substring(3);
      } else if (s.startsWith('# ')) {
        s = s.substring(2);
      } else if (s.startsWith('> ')) {
        s = s.substring(2);
      } else if (s.startsWith('- ') || s.startsWith('* ')) {
        s = '• ${s.substring(2)}';
      }
      s = s.replaceAll(RegExp(r'\[color=#[0-9A-Fa-f]{6}\]'), '');
      s = s.replaceAll('[/color]', '');
      s = s.replaceAll('**', '');
      s = s.replaceAll('__', '');
      s = s.replaceAll('~~', '');
      s = s.replaceAllMapped(
        RegExp(r'\*([^\n*]+)\*'),
        (m) => m.group(1) ?? '',
      );
      out.add(s);
    }
    return out.join('\n').trim();
  }

  /// Bật / tắt định dạng nội tuyến (`**...**`, `*...*`, `__...__`, `~~...~~`).
  static TextEditingValue toggleInlineWrap(
    TextEditingValue value,
    String prefix,
    String suffix,
  ) {
    final text = value.text;
    final sel = value.selection;
    final int start = sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final int end = sel.isValid ? sel.end.clamp(0, text.length) : text.length;
    final int lo = start <= end ? start : end;
    final int hi = start <= end ? end : start;

    if (lo == hi) {
      // Nếu con trỏ đang nằm đúng giữa cặp prefix/suffix rỗng -> gỡ bỏ
      if (lo >= prefix.length &&
          lo + suffix.length <= text.length &&
          text.substring(lo - prefix.length, lo) == prefix &&
          text.substring(lo, lo + suffix.length) == suffix) {
        final nextText =
            text.substring(0, lo - prefix.length) + text.substring(lo + suffix.length);
        return TextEditingValue(
          text: nextText,
          selection: TextSelection.collapsed(offset: lo - prefix.length),
        );
      }
      final nextText =
          '${text.substring(0, lo)}$prefix$suffix${text.substring(hi)}';
      return TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: lo + prefix.length),
      );
    }

    final selected = text.substring(lo, hi);
    // Trường hợp vùng chọn đã bao gồm sẵn prefix & suffix
    if (selected.length >= prefix.length + suffix.length &&
        selected.startsWith(prefix) &&
        selected.endsWith(suffix)) {
      final inner =
          selected.substring(prefix.length, selected.length - suffix.length);
      final nextText = '${text.substring(0, lo)}$inner${text.substring(hi)}';
      return TextEditingValue(
        text: nextText,
        selection: TextSelection(
          baseOffset: lo,
          extentOffset: lo + inner.length,
        ),
      );
    }

    // Trường hợp prefix & suffix nằm sát ngay ngoài vùng chọn
    if (lo >= prefix.length &&
        hi + suffix.length <= text.length &&
        text.substring(lo - prefix.length, lo) == prefix &&
        text.substring(hi, hi + suffix.length) == suffix) {
      final nextText =
          '${text.substring(0, lo - prefix.length)}$selected${text.substring(hi + suffix.length)}';
      final newStart = lo - prefix.length;
      return TextEditingValue(
        text: nextText,
        selection: TextSelection(
          baseOffset: newStart,
          extentOffset: newStart + selected.length,
        ),
      );
    }

    final wrapped = '$prefix$selected$suffix';
    final nextText = '${text.substring(0, lo)}$wrapped${text.substring(hi)}';
    return TextEditingValue(
      text: nextText,
      selection: TextSelection(
        baseOffset: lo + prefix.length,
        extentOffset: lo + prefix.length + selected.length,
      ),
    );
  }

  /// Áp dụng hoặc gỡ thẻ màu chữ `[color=#RRGGBB]...[/color]`.
  static TextEditingValue applyColorTag(TextEditingValue value, String? hex) {
    final text = value.text;
    final sel = value.selection;
    final int start = sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final int end = sel.isValid ? sel.end.clamp(0, text.length) : text.length;
    final int lo = start <= end ? start : end;
    final int hi = start <= end ? end : start;

    final selected = text.substring(lo, hi);
    final strippedSelected = selected
        .replaceAll(RegExp(r'\[color=#[0-9A-Fa-f]{6}\]'), '')
        .replaceAll('[/color]', '');

    if (hex == null || hex.trim().isEmpty) {
      if (lo == hi) return value;
      final nextText =
          '${text.substring(0, lo)}$strippedSelected${text.substring(hi)}';
      return TextEditingValue(
        text: nextText,
        selection: TextSelection(
          baseOffset: lo,
          extentOffset: lo + strippedSelected.length,
        ),
      );
    }

    final open = '[color=${hex.trim().toUpperCase()}]';
    const close = '[/color]';
    if (lo == hi) {
      final nextText = '${text.substring(0, lo)}$open$close${text.substring(hi)}';
      return TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: lo + open.length),
      );
    }

    final wrapped = '$open$strippedSelected$close';
    final nextText = '${text.substring(0, lo)}$wrapped${text.substring(hi)}';
    return TextEditingValue(
      text: nextText,
      selection: TextSelection(
        baseOffset: lo + open.length,
        extentOffset: lo + open.length + strippedSelected.length,
      ),
    );
  }

  /// Bật / tắt tiền tố khối (`# `, `## `, `- `, `> `) cho toàn bộ dòng nằm trong vùng chọn.
  static TextEditingValue toggleLinePrefix(
    TextEditingValue value,
    String prefix,
  ) {
    final text = value.text;
    final sel = value.selection;
    final int rawStart =
        sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final int rawEnd =
        sel.isValid ? sel.end.clamp(0, text.length) : text.length;
    final int lo = rawStart <= rawEnd ? rawStart : rawEnd;
    final int hi = rawStart <= rawEnd ? rawEnd : rawStart;

    final lineStart = lo == 0 ? 0 : text.lastIndexOf('\n', lo - 1) + 1;
    final nextNl = text.indexOf('\n', hi);
    final lineEnd = nextNl == -1 ? text.length : nextNl;

    final segment = text.substring(lineStart, lineEnd);
    final lines = segment.split('\n');
    final nonEmpty = lines.where((l) => l.trim().isNotEmpty).toList();
    final allHavePrefix = nonEmpty.isNotEmpty
        ? nonEmpty.every((l) => l.startsWith(prefix))
        : (lines.length == 1 && lines.first.startsWith(prefix));

    final updatedLines = <String>[];
    for (final line in lines) {
      if (allHavePrefix) {
        updatedLines.add(
          line.startsWith(prefix) ? line.substring(prefix.length) : line,
        );
      } else {
        final cleaned = line.replaceFirst(_anyBlockPrefixRegex, '');
        updatedLines.add('$prefix$cleaned');
      }
    }

    final replaced = updatedLines.join('\n');
    final nextText =
        '${text.substring(0, lineStart)}$replaced${text.substring(lineEnd)}';
    final newCursor = lineStart + replaced.length;
    return TextEditingValue(
      text: nextText,
      selection: lo == hi
          ? TextSelection.collapsed(offset: newCursor)
          : TextSelection(baseOffset: lineStart, extentOffset: newCursor),
    );
  }

  /// Bật / tắt danh sách đánh số (`1. `, `2. `, `3. `...) thông minh cho 1 hoặc nhiều dòng.
  static TextEditingValue toggleNumberedList(TextEditingValue value) {
    final text = value.text;
    final sel = value.selection;
    final int rawStart =
        sel.isValid ? sel.start.clamp(0, text.length) : text.length;
    final int rawEnd =
        sel.isValid ? sel.end.clamp(0, text.length) : text.length;
    final int lo = rawStart <= rawEnd ? rawStart : rawEnd;
    final int hi = rawStart <= rawEnd ? rawEnd : rawStart;

    final lineStart = lo == 0 ? 0 : text.lastIndexOf('\n', lo - 1) + 1;
    final nextNl = text.indexOf('\n', hi);
    final lineEnd = nextNl == -1 ? text.length : nextNl;

    final segment = text.substring(lineStart, lineEnd);
    final lines = segment.split('\n');
    final nonEmpty = lines.where((l) => l.trim().isNotEmpty).toList();
    final allNumbered = nonEmpty.isNotEmpty
        ? nonEmpty.every((l) => _numberedLineRegex.hasMatch(l))
        : (lines.length == 1 && _numberedLineRegex.hasMatch(lines.first));

    // Nếu thêm dòng số kế tiếp ngay sau một dòng đã đánh số N. -> tiếp nối N+1.
    int startNum = 1;
    if (!allNumbered && lines.length == 1 && lineStart > 1) {
      final prevEnd = lineStart - 1;
      final prevStart =
          prevEnd == 0 ? 0 : text.lastIndexOf('\n', prevEnd - 1) + 1;
      final prevLine = text.substring(prevStart, prevEnd);
      final match = _numberedLineRegex.firstMatch(prevLine);
      if (match != null) {
        final prevNum = int.tryParse(match.group(1) ?? '');
        if (prevNum != null && prevNum >= 1) {
          startNum = prevNum + 1;
        }
      }
    }

    final updatedLines = <String>[];
    var numCounter = startNum;
    for (final line in lines) {
      if (allNumbered) {
        updatedLines.add(line.replaceFirst(_numberedLineRegex, ''));
      } else {
        final cleaned = line.replaceFirst(_anyBlockPrefixRegex, '');
        updatedLines.add('${numCounter++}. $cleaned');
      }
    }

    final replaced = updatedLines.join('\n');
    final nextText =
        '${text.substring(0, lineStart)}$replaced${text.substring(lineEnd)}';
    final newCursor = lineStart + replaced.length;
    return TextEditingValue(
      text: nextText,
      selection: lo == hi
          ? TextSelection.collapsed(offset: newCursor)
          : TextSelection(baseOffset: lineStart, extentOffset: newCursor),
    );
  }

  /// Phân tích cú pháp định dạng nội tuyến (in đậm, in nghiêng, gạch chân, gạch ngang, màu chữ)
  /// thành cây [TextSpan] hỗ trợ lồng nhau.
  static TextSpan parseInlineSpans(
    String input, {
    required TextStyle baseStyle,
    required bool isDark,
  }) {
    final children = _parseInlineChildren(
      input,
      style: baseStyle,
      isDark: isDark,
      depth: 0,
    );
    return TextSpan(style: baseStyle, children: children);
  }

  static List<InlineSpan> _parseInlineChildren(
    String text, {
    required TextStyle style,
    required bool isDark,
    required int depth,
  }) {
    if (text.isEmpty || depth > 6) {
      return text.isEmpty ? const [] : [TextSpan(text: text, style: style)];
    }

    final spans = <InlineSpan>[];
    final buf = StringBuffer();

    void flushPlain() {
      if (buf.isNotEmpty) {
        spans.add(TextSpan(text: buf.toString(), style: style));
        buf.clear();
      }
    }

    int i = 0;
    while (i < text.length) {
      // 1. Màu chữ: [color=#RRGGBB]...[/color]
      if (text[i] == '[') {
        final rest = text.substring(i);
        final openMatch = _colorOpenRegex.firstMatch(rest);
        if (openMatch != null) {
          final openLen = openMatch.group(0)!.length;
          final closeIdx = _findMatchingColorClose(text, i + openLen);
          if (closeIdx != -1) {
            flushPlain();
            final hex = openMatch.group(1)!;
            final inner = text.substring(i + openLen, closeIdx);
            final parsedColor = _parseHexColor(hex, isDark: isDark);
            final childStyle =
                parsedColor != null ? style.copyWith(color: parsedColor) : style;
            spans.addAll(
              _parseInlineChildren(
                inner,
                style: childStyle,
                isDark: isDark,
                depth: depth + 1,
              ),
            );
            i = closeIdx + '[/color]'.length;
            continue;
          }
        }
      }

      // 2. In đậm: **...**
      if (text.startsWith('**', i)) {
        final closeIdx = text.indexOf('**', i + 2);
        if (closeIdx != -1 && closeIdx > i + 2) {
          flushPlain();
          final inner = text.substring(i + 2, closeIdx);
          spans.addAll(
            _parseInlineChildren(
              inner,
              style: style.copyWith(fontWeight: FontWeight.w800),
              isDark: isDark,
              depth: depth + 1,
            ),
          );
          i = closeIdx + 2;
          continue;
        }
      }

      // 3. Gạch chân: __...__
      if (text.startsWith('__', i)) {
        final closeIdx = text.indexOf('__', i + 2);
        if (closeIdx != -1 && closeIdx > i + 2) {
          flushPlain();
          final inner = text.substring(i + 2, closeIdx);
          spans.addAll(
            _parseInlineChildren(
              inner,
              style: _withDecoration(style, TextDecoration.underline),
              isDark: isDark,
              depth: depth + 1,
            ),
          );
          i = closeIdx + 2;
          continue;
        }
      }

      // 4. Gạch ngang: ~~...~~
      if (text.startsWith('~~', i)) {
        final closeIdx = text.indexOf('~~', i + 2);
        if (closeIdx != -1 && closeIdx > i + 2) {
          flushPlain();
          final inner = text.substring(i + 2, closeIdx);
          spans.addAll(
            _parseInlineChildren(
              inner,
              style: _withDecoration(style, TextDecoration.lineThrough),
              isDark: isDark,
              depth: depth + 1,
            ),
          );
          i = closeIdx + 2;
          continue;
        }
      }

      // 5. In nghiêng: *...*
      if (text[i] == '*' && !text.startsWith('**', i)) {
        final closeIdx = text.indexOf('*', i + 1);
        if (closeIdx != -1 &&
            closeIdx > i + 1 &&
            !text.startsWith('**', closeIdx)) {
          flushPlain();
          final inner = text.substring(i + 1, closeIdx);
          spans.addAll(
            _parseInlineChildren(
              inner,
              style: style.copyWith(fontStyle: FontStyle.italic),
              isDark: isDark,
              depth: depth + 1,
            ),
          );
          i = closeIdx + 1;
          continue;
        }
      }

      buf.write(text[i]);
      i += 1;
    }

    flushPlain();
    return spans;
  }

  static int _findMatchingColorClose(String text, int searchFrom) {
    int depth = 1;
    int pos = searchFrom;
    while (pos < text.length) {
      final nextOpen = text.indexOf('[color=#', pos);
      final nextClose = text.indexOf('[/color]', pos);
      if (nextClose == -1) return -1;
      if (nextOpen != -1 && nextOpen < nextClose) {
        depth += 1;
        pos = nextOpen + 8;
      } else {
        depth -= 1;
        if (depth == 0) return nextClose;
        pos = nextClose + 8;
      }
    }
    return -1;
  }

  static TextStyle _withDecoration(TextStyle base, TextDecoration extra) {
    final existing = base.decoration;
    if (existing == null || existing == TextDecoration.none) {
      return base.copyWith(decoration: extra);
    }
    return base.copyWith(
      decoration: TextDecoration.combine([existing, extra]),
    );
  }

  /// Tạo [TextSpan] rút gọn để hiển thị ngay trên thẻ danh sách (có màu, đậm, nghiêng, gạch, chấm tròn).
  static TextSpan buildCompactPreviewSpan(
    String raw, {
    required TextStyle baseStyle,
    required bool isDark,
  }) {
    final lines = raw.trim().split('\n');
    final spans = <InlineSpan>[];
    for (int i = 0; i < lines.length; i++) {
      if (i > 0) spans.add(const TextSpan(text: '\n'));
      final line = lines[i];
      if (line.startsWith('# ')) {
        spans.add(
          parseInlineSpans(
            line.substring(2),
            baseStyle: baseStyle.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: (baseStyle.fontSize ?? 13.5) + 1.5,
            ),
            isDark: isDark,
          ),
        );
      } else if (line.startsWith('## ')) {
        spans.add(
          parseInlineSpans(
            line.substring(3),
            baseStyle: baseStyle.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: (baseStyle.fontSize ?? 13.5) + 0.5,
            ),
            isDark: isDark,
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        spans.add(
          TextSpan(
            text: '• ',
            style: baseStyle.copyWith(
              fontWeight: FontWeight.w800,
              color: isDark ? AppTheme.aquaSplash : AppTheme.primaryDeep,
            ),
          ),
        );
        spans.add(
          parseInlineSpans(
            line.substring(2),
            baseStyle: baseStyle,
            isDark: isDark,
          ),
        );
      } else if (line.startsWith('> ')) {
        spans.add(
          parseInlineSpans(
            line.substring(2),
            baseStyle: baseStyle.copyWith(
              fontStyle: FontStyle.italic,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade600,
            ),
            isDark: isDark,
          ),
        );
      } else {
        spans.add(
          parseInlineSpans(
            line,
            baseStyle: baseStyle,
            isDark: isDark,
          ),
        );
      }
    }
    return TextSpan(style: baseStyle, children: spans);
  }
}

/// Hiển thị đầy đủ văn bản đã định dạng (H1, H2, Bullet list, Numbered list, Quote,
/// In đậm, In nghiêng, Gạch chân, Gạch ngang, Màu chữ) với khả năng bôi đen sao chép.
class FormattedRichTextView extends StatelessWidget {
  const FormattedRichTextView({
    super.key,
    required this.text,
    this.baseStyle,
    this.accent,
    this.selectable = true,
  });

  final String text;
  final TextStyle? baseStyle;
  final Color? accent;
  final bool selectable;

  Widget _buildSpanText(TextSpan span) {
    if (selectable) {
      return SelectableText.rich(span);
    }
    return Text.rich(span);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor =
        isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final effectiveBase = (baseStyle ??
            const TextStyle(
              fontSize: 14,
              height: 1.56,
              fontWeight: FontWeight.w500,
            ))
        .copyWith(
      color: baseStyle?.color ?? defaultColor,
    );
    final effectiveAccent =
        accent ?? (isDark ? AppTheme.babyBlueMid : AppTheme.primaryDeep);
    final baseFontSize = effectiveBase.fontSize ?? 14.0;
    final lines = text.trimRight().split('\n');

    final widgets = <Widget>[];
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }

      if (line.startsWith('# ')) {
        final span = RichTextFormatter.parseInlineSpans(
          line.substring(2),
          baseStyle: effectiveBase.copyWith(
            fontSize: baseFontSize + 5.5,
            fontWeight: FontWeight.w800,
            height: 1.32,
            letterSpacing: -0.25,
          ),
          isDark: isDark,
        );
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 6, bottom: 4),
            child: _buildSpanText(span),
          ),
        );
        continue;
      }

      if (line.startsWith('## ')) {
        final span = RichTextFormatter.parseInlineSpans(
          line.substring(3),
          baseStyle: effectiveBase.copyWith(
            fontSize: baseFontSize + 2.5,
            fontWeight: FontWeight.w800,
            height: 1.36,
            color: effectiveAccent,
          ),
          isDark: isDark,
        );
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 4, bottom: 3),
            child: _buildSpanText(span),
          ),
        );
        continue;
      }

      if (line.startsWith('- ') || line.startsWith('* ')) {
        final span = RichTextFormatter.parseInlineSpans(
          line.substring(2),
          baseStyle: effectiveBase,
          isDark: isDark,
        );
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 3, left: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '•',
                    style: effectiveBase.copyWith(
                      fontWeight: FontWeight.w900,
                      color: effectiveAccent,
                    ),
                  ),
                ),
                Expanded(child: _buildSpanText(span)),
              ],
            ),
          ),
        );
        continue;
      }

      final numMatch = RichTextFormatter._numberedLineRegex.firstMatch(line);
      if (numMatch != null) {
        final numberLabel = '${numMatch.group(1)}.';
        final body = line.substring(numMatch.end);
        final span = RichTextFormatter.parseInlineSpans(
          body,
          baseStyle: effectiveBase,
          isDark: isDark,
        );
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 3, left: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 22),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      numberLabel,
                      style: effectiveBase.copyWith(
                        fontWeight: FontWeight.w800,
                        color: effectiveAccent,
                      ),
                    ),
                  ),
                ),
                Expanded(child: _buildSpanText(span)),
              ],
            ),
          ),
        );
        continue;
      }

      if (line.startsWith('> ')) {
        final span = RichTextFormatter.parseInlineSpans(
          line.substring(2),
          baseStyle: effectiveBase.copyWith(
            fontStyle: FontStyle.italic,
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
          ),
          isDark: isDark,
        );
        widgets.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
            decoration: BoxDecoration(
              color: effectiveAccent.withValues(alpha: isDark ? 0.12 : 0.06),
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(10),
              ),
              border: Border(
                left: BorderSide(color: effectiveAccent, width: 3),
              ),
            ),
            child: _buildSpanText(span),
          ),
        );
        continue;
      }

      final span = RichTextFormatter.parseInlineSpans(
        line,
        baseStyle: effectiveBase,
        isDark: isDark,
      );
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: _buildSpanText(span),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }
}

/// Thanh công cụ định dạng kiểu Word gắn trực tiếp vào bất kỳ [TextEditingController] nào
/// (hỗ trợ H1, H2, In đậm, In nghiêng, Gạch chân, Gạch ngang, Màu chữ, Bullet list, Numbered list, Trích dẫn & Xem trước).
class RichTextFormattingToolbar extends StatefulWidget {
  const RichTextFormattingToolbar({
    super.key,
    required this.controller,
    this.accent,
    this.onChanged,
    this.isPreview = false,
    this.onTogglePreview,
  });

  final TextEditingController controller;
  final Color? accent;
  final VoidCallback? onChanged;
  final bool isPreview;
  final VoidCallback? onTogglePreview;

  @override
  State<RichTextFormattingToolbar> createState() =>
      _RichTextFormattingToolbarState();
}

class _RichTextFormattingToolbarState extends State<RichTextFormattingToolbar> {
  bool _showColors = false;

  void _apply(TextEditingValue Function(TextEditingValue current) transform) {
    HapticFeedback.selectionClick();
    final updated = transform(widget.controller.value);
    widget.controller.value = updated;
    widget.onChanged?.call();
  }

  Widget _toolBtn({
    required String tooltip,
    required Widget child,
    required VoidCallback onTap,
    bool active = false,
    required Color accent,
    required bool isDark,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 31,
          constraints: const BoxConstraints(minWidth: 31),
          padding: const EdgeInsets.symmetric(horizontal: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? accent.withValues(alpha: isDark ? 0.28 : 0.16)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: active
                  ? accent.withValues(alpha: 0.65)
                  : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent =
        widget.accent ?? (isDark ? AppTheme.babyBlueMid : AppTheme.primaryDeep);
    final fg = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkSubtleSurface
                : const Color(0xFFF1F7FC),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _toolBtn(
                  tooltip: 'Tiêu đề lớn (H1)',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleLinePrefix(v, '# '),
                  ),
                  child: Text(
                    'H1',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'Tiêu đề phụ (H2)',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleLinePrefix(v, '## '),
                  ),
                  child: Text(
                    'H2',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'In đậm',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleInlineWrap(v, '**', '**'),
                  ),
                  child: Text(
                    'B',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'In nghiêng',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleInlineWrap(v, '*', '*'),
                  ),
                  child: Text(
                    'I',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'Gạch chân',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleInlineWrap(v, '__', '__'),
                  ),
                  child: Text(
                    'U',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.underline,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'Gạch ngang',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleInlineWrap(v, '~~', '~~'),
                  ),
                  child: Text(
                    'S',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.lineThrough,
                      color: fg,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'Màu chữ',
                  active: _showColors,
                  accent: accent,
                  isDark: isDark,
                  onTap: () => setState(() => _showColors = !_showColors),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.format_color_text_rounded, size: 15, color: accent),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'Danh sách chấm tròn',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleLinePrefix(v, '- '),
                  ),
                  child: Icon(Icons.format_list_bulleted_rounded, size: 16, color: fg),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'Danh sách đánh số',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(RichTextFormatter.toggleNumberedList),
                  child: Icon(Icons.format_list_numbered_rounded, size: 16, color: fg),
                ),
                const SizedBox(width: 4),
                _toolBtn(
                  tooltip: 'Trích dẫn',
                  accent: accent,
                  isDark: isDark,
                  onTap: () => _apply(
                    (v) => RichTextFormatter.toggleLinePrefix(v, '> '),
                  ),
                  child: Icon(Icons.format_quote_rounded, size: 16, color: fg),
                ),
                if (widget.onTogglePreview != null) ...[
                  const SizedBox(width: 6),
                  _toolBtn(
                    tooltip: widget.isPreview ? 'Quay lại soạn thảo' : 'Xem trước định dạng',
                    active: widget.isPreview,
                    accent: accent,
                    isDark: isDark,
                    onTap: widget.onTogglePreview!,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.isPreview
                              ? Icons.edit_rounded
                              : Icons.visibility_outlined,
                          size: 14,
                          color: widget.isPreview ? accent : fg,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          widget.isPreview ? 'Sửa' : 'Xem',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: widget.isPreview ? accent : fg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _showColors
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        for (final item in RichTextFormatter.paletteColors)
                          Padding(
                            padding: const EdgeInsets.only(right: 7),
                            child: Tooltip(
                              message: 'Màu chữ ${item.name}',
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  _apply(
                                    (v) => RichTextFormatter.applyColorTag(
                                      v,
                                      item.hex,
                                    ),
                                  );
                                  setState(() => _showColors = false);
                                },
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: item.color,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () {
                            _apply(
                              (v) => RichTextFormatter.applyColorTag(v, null),
                            );
                            setState(() => _showColors = false);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              'Xóa màu',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: fg,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Khung soạn thảo Rich Text hoàn chỉnh gồm thanh công cụ kiểu Word + ô nhập liệu + chế độ xem trước.
class RichTextEditorField extends StatefulWidget {
  const RichTextEditorField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.maxLength,
    this.minLines = 4,
    this.maxLines = 8,
    this.accent,
    this.onChanged,
  });

  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final int maxLength;
  final int minLines;
  final int maxLines;
  final Color? accent;
  final VoidCallback? onChanged;

  @override
  State<RichTextEditorField> createState() => _RichTextEditorFieldState();
}

class _RichTextEditorFieldState extends State<RichTextEditorField> {
  bool _preview = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent =
        widget.accent ?? (isDark ? AppTheme.babyBlueMid : AppTheme.primaryDeep);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        RichTextFormattingToolbar(
          controller: widget.controller,
          accent: accent,
          onChanged: () {
            widget.onChanged?.call();
            if (_preview) setState(() {});
          },
          isPreview: _preview,
          onTogglePreview: () => setState(() => _preview = !_preview),
        ),
        const SizedBox(height: 6),
        if (_preview)
          Container(
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkSubtleSurface
                  : AppTheme.lightSubtleSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accent.withValues(alpha: 0.45),
              ),
            ),
            child: widget.controller.text.trim().isEmpty
                ? Text(
                    'Chưa có nội dung để xem trước.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                : FormattedRichTextView(
                    text: widget.controller.text,
                    accent: accent,
                    selectable: false,
                  ),
          )
        else
          TextField(
            controller: widget.controller,
            maxLength: widget.maxLength,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            textInputAction: TextInputAction.newline,
            onChanged: (_) => widget.onChanged?.call(),
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
              alignLabelWithHint: true,
            ),
          ),
      ],
    );
  }
}
