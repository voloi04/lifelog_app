import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'color_picker_row.dart';

/// Kiểu khối cho từng dòng văn bản (giống Word: Thường, Tiêu đề H1, H2, Trích dẫn).
enum RichBlockType { normal, h1, h2, quote }

/// Định dạng nội tuyến cho từng ký tự trong trình soạn thảo WYSIWYG.
@immutable
class RichCharStyle {
  const RichCharStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
    this.colorHex,
  });

  static const RichCharStyle plain = RichCharStyle();

  final bool bold;
  final bool italic;
  final bool underline;
  final bool strike;
  final String? colorHex;

  bool get isPlain =>
      !bold && !italic && !underline && !strike && colorHex == null;

  RichCharStyle copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strike,
    String? colorHex,
    bool clearColor = false,
  }) {
    return RichCharStyle(
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
      strike: strike ?? this.strike,
      colorHex: clearColor ? null : (colorHex ?? this.colorHex),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RichCharStyle &&
        other.bold == bold &&
        other.italic == italic &&
        other.underline == underline &&
        other.strike == strike &&
        other.colorHex == colorHex;
  }

  @override
  int get hashCode => Object.hash(bold, italic, underline, strike, colorHex);
}

/// Tài liệu văn bản giàu định dạng đã giải mã thành:
/// - [plainText]: văn bản thuần hoàn toàn KHÔNG chứa ký tự thẻ (`**`, `[c=...]`, `# `...)
/// - [charStyles]: định dạng song song 1-1 cho từng ký tự trong [plainText]
/// - [lineBlocks]: kiểu khối (`normal` / `h1` / `h2` / `quote`) cho từng dòng
class RichDocument {
  const RichDocument({
    required this.plainText,
    required this.charStyles,
    required this.lineBlocks,
  });

  static const RichDocument empty = RichDocument(
    plainText: '',
    charStyles: <RichCharStyle>[],
    lineBlocks: <RichBlockType>[RichBlockType.normal],
  );

  final String plainText;
  final List<RichCharStyle> charStyles;
  final List<RichBlockType> lineBlocks;

  bool get hasAnyFormatting =>
      lineBlocks.any((b) => b != RichBlockType.normal) ||
      charStyles.any((s) => !s.isPlain);

  /// Chuyển tài liệu về chuỗi lưu Firestore/JSON gọn nhẹ:
  /// - Nếu không dùng định dạng nào -> trả về đúng văn bản thuần 100%.
  /// - Nếu có định dạng -> lưu bằng thẻ tường minh `[b]`, `[i]`, `[u]`, `[s]`, `[c=#HEX]`
  ///   và tiền tố khối `# `, `## `, `> ` (không bao giờ xung đột với dấu `*` hay `_` thường).
  String serialize() {
    if (plainText.isEmpty) return '';
    if (!hasAnyFormatting) return plainText;

    final lines = plainText.split('\n');
    final out = StringBuffer();
    int cursor = 0;

    for (int lineIdx = 0; lineIdx < lines.length; lineIdx++) {
      if (lineIdx > 0) out.write('\n');
      final line = lines[lineIdx];
      final block = lineIdx < lineBlocks.length
          ? lineBlocks[lineIdx]
          : RichBlockType.normal;

      switch (block) {
        case RichBlockType.h1:
          out.write('# ');
          break;
        case RichBlockType.h2:
          out.write('## ');
          break;
        case RichBlockType.quote:
          out.write('> ');
          break;
        case RichBlockType.normal:
          break;
      }

      if (line.isNotEmpty) {
        int runStart = 0;
        RichCharStyle currentStyle = cursor < charStyles.length
            ? charStyles[cursor]
            : RichCharStyle.plain;

        for (int i = 1; i <= line.length; i++) {
          final nextStyle = i < line.length && (cursor + i) < charStyles.length
              ? charStyles[cursor + i]
              : null;
          if (i == line.length || nextStyle != currentStyle) {
            final segment = line.substring(runStart, i);
            _writeStyledSegment(out, segment, currentStyle);
            runStart = i;
            if (nextStyle != null) currentStyle = nextStyle;
          }
        }
      }

      cursor += line.length + 1;
    }

    return out.toString();
  }

  static void _writeStyledSegment(
    StringBuffer out,
    String text,
    RichCharStyle style,
  ) {
    if (text.isEmpty) return;
    if (style.isPlain) {
      out.write(text);
      return;
    }
    if (style.bold) out.write('[b]');
    if (style.italic) out.write('[i]');
    if (style.underline) out.write('[u]');
    if (style.strike) out.write('[s]');
    if (style.colorHex != null) out.write('[c=${style.colorHex}]');
    out.write(text);
    if (style.colorHex != null) out.write('[/c]');
    if (style.strike) out.write('[/s]');
    if (style.underline) out.write('[/u]');
    if (style.italic) out.write('[/i]');
    if (style.bold) out.write('[/b]');
  }

  /// Giải mã cả định dạng mới (`[b]`, `[i]`, `[u]`, `[s]`, `[c=#HEX]`)
  /// lẫn định dạng cũ (`**`, `*`, `__`, `~~`, `[color=#HEX]`) về [RichDocument].
  static RichDocument parse(String raw) {
    if (raw.isEmpty) return RichDocument.empty;

    final normalized = raw.replaceAll('\r\n', '\n');
    final rawLines = normalized.split('\n');
    final plainBuf = StringBuffer();
    final styles = <RichCharStyle>[];
    final blocks = <RichBlockType>[];

    for (int lineIdx = 0; lineIdx < rawLines.length; lineIdx++) {
      if (lineIdx > 0) {
        plainBuf.write('\n');
        styles.add(RichCharStyle.plain);
      }

      var line = rawLines[lineIdx];
      RichBlockType block = RichBlockType.normal;
      if (line.startsWith('## ')) {
        block = RichBlockType.h2;
        line = line.substring(3);
      } else if (line.startsWith('# ')) {
        block = RichBlockType.h1;
        line = line.substring(2);
      } else if (line.startsWith('> ')) {
        block = RichBlockType.quote;
        line = line.substring(2);
      }
      blocks.add(block);

      _parseInlineInto(
        line,
        RichCharStyle.plain,
        plainBuf,
        styles,
      );
    }

    return RichDocument(
      plainText: plainBuf.toString(),
      charStyles: styles,
      lineBlocks: blocks.isEmpty ? <RichBlockType>[RichBlockType.normal] : blocks,
    );
  }

  static final RegExp _newColorOpenRe =
      RegExp(r'^\[c=(#[0-9A-Fa-f]{6})\]');
  static final RegExp _legacyColorOpenRe =
      RegExp(r'^\[color=(#[0-9A-Fa-f]{6})\]');

  static void _parseInlineInto(
    String input,
    RichCharStyle current,
    StringBuffer out,
    List<RichCharStyle> styles,
  ) {
    int i = 0;
    final len = input.length;

    while (i < len) {
      // 1. Thẻ màu mới [c=#RRGGBB]...[/c]
      if (input.codeUnitAt(i) == 0x5B /* [ */) {
        final tail = input.substring(i);
        final cMatch = _newColorOpenRe.firstMatch(tail);
        if (cMatch != null) {
          final closeIdx = input.indexOf('[/c]', i + cMatch.end);
          if (closeIdx != -1) {
            final hex = cMatch.group(1)!.toUpperCase();
            final inner = input.substring(i + cMatch.end, closeIdx);
            _parseInlineInto(
              inner,
              current.copyWith(colorHex: hex),
              out,
              styles,
            );
            i = closeIdx + 4;
            continue;
          }
        }

        // Thẻ màu cũ [color=#RRGGBB]...[/color]
        final legacyColor = _legacyColorOpenRe.firstMatch(tail);
        if (legacyColor != null) {
          final closeIdx = input.indexOf('[/color]', i + legacyColor.end);
          if (closeIdx != -1) {
            final hex = legacyColor.group(1)!.toUpperCase();
            final inner = input.substring(i + legacyColor.end, closeIdx);
            _parseInlineInto(
              inner,
              current.copyWith(colorHex: hex),
              out,
              styles,
            );
            i = closeIdx + 8;
            continue;
          }
        }

        // Thẻ tường minh [b]...[/b], [i]...[/i], [u]...[/u], [s]...[/s]
        if (tail.startsWith('[b]')) {
          final closeIdx = input.indexOf('[/b]', i + 3);
          if (closeIdx != -1) {
            _parseInlineInto(
              input.substring(i + 3, closeIdx),
              current.copyWith(bold: true),
              out,
              styles,
            );
            i = closeIdx + 4;
            continue;
          }
        }
        if (tail.startsWith('[i]')) {
          final closeIdx = input.indexOf('[/i]', i + 3);
          if (closeIdx != -1) {
            _parseInlineInto(
              input.substring(i + 3, closeIdx),
              current.copyWith(italic: true),
              out,
              styles,
            );
            i = closeIdx + 4;
            continue;
          }
        }
        if (tail.startsWith('[u]')) {
          final closeIdx = input.indexOf('[/u]', i + 3);
          if (closeIdx != -1) {
            _parseInlineInto(
              input.substring(i + 3, closeIdx),
              current.copyWith(underline: true),
              out,
              styles,
            );
            i = closeIdx + 4;
            continue;
          }
        }
        if (tail.startsWith('[s]')) {
          final closeIdx = input.indexOf('[/s]', i + 3);
          if (closeIdx != -1) {
            _parseInlineInto(
              input.substring(i + 3, closeIdx),
              current.copyWith(strike: true),
              out,
              styles,
            );
            i = closeIdx + 4;
            continue;
          }
        }
      }

      // 2. Tương thích ngược Markdown cũ: **bold**, __underline__, ~~strike~~, *italic*
      if (i + 1 < len) {
        final pair = input.substring(i, i + 2);
        if (pair == '**') {
          final closeIdx = input.indexOf('**', i + 2);
          if (closeIdx != -1 && closeIdx > i + 2) {
            _parseInlineInto(
              input.substring(i + 2, closeIdx),
              current.copyWith(bold: true),
              out,
              styles,
            );
            i = closeIdx + 2;
            continue;
          }
        } else if (pair == '__') {
          final closeIdx = input.indexOf('__', i + 2);
          if (closeIdx != -1 && closeIdx > i + 2) {
            _parseInlineInto(
              input.substring(i + 2, closeIdx),
              current.copyWith(underline: true),
              out,
              styles,
            );
            i = closeIdx + 2;
            continue;
          }
        } else if (pair == '~~') {
          final closeIdx = input.indexOf('~~', i + 2);
          if (closeIdx != -1 && closeIdx > i + 2) {
            _parseInlineInto(
              input.substring(i + 2, closeIdx),
              current.copyWith(strike: true),
              out,
              styles,
            );
            i = closeIdx + 2;
            continue;
          }
        }
      }

      if (input.codeUnitAt(i) == 0x2A /* * */ &&
          (i + 1 >= len || input.codeUnitAt(i + 1) != 0x2A)) {
        final closeIdx = input.indexOf('*', i + 1);
        if (closeIdx != -1 &&
            closeIdx > i + 1 &&
            input[i + 1] != ' ' &&
            input[closeIdx - 1] != ' ') {
          _parseInlineInto(
            input.substring(i + 1, closeIdx),
            current.copyWith(italic: true),
            out,
            styles,
          );
          i = closeIdx + 1;
          continue;
        }
      }

      out.writeCharCode(input.codeUnitAt(i));
      styles.add(current);
      i += 1;
    }
  }
}

/// Bộ tiện ích bảng màu, trích xuất văn bản thuần & dựng preview gọn cho thẻ danh sách.
class RichTextFormatter {
  RichTextFormatter._();

  static const List<({String name, String hex, Color light, Color dark})>
      paletteColors = [
    (
      name: 'Đỏ nổi bật',
      hex: '#E11D48',
      light: Color(0xFFE11D48),
      dark: Color(0xFFFB7185),
    ),
    (
      name: 'Đỏ cờ Đức',
      hex: '#DC2626',
      light: Color(0xFFDC2626),
      dark: Color(0xFFF87171),
    ),
    (
      name: 'Đỏ rượu vang',
      hex: '#9F1239',
      light: Color(0xFF9F1239),
      dark: Color(0xFFFDA4AF),
    ),
    (
      name: 'San hô tươi',
      hex: '#F43F5E',
      light: Color(0xFFF43F5E),
      dark: Color(0xFFFB7185),
    ),
    (
      name: 'Cam ấm',
      hex: '#EA580C',
      light: Color(0xFFEA580C),
      dark: Color(0xFFFB923C),
    ),
    (
      name: 'Vàng hổ phách',
      hex: '#D97706',
      light: Color(0xFFD97706),
      dark: Color(0xFFFBBF24),
    ),
    (
      name: 'Vàng kim',
      hex: '#CA8A04',
      light: Color(0xFFCA8A04),
      dark: Color(0xFFFACC15),
    ),
    (
      name: 'Xanh ô-liu',
      hex: '#65A30D',
      light: Color(0xFF65A30D),
      dark: Color(0xFFA3E635),
    ),
    (
      name: 'Xanh lá',
      hex: '#059669',
      light: Color(0xFF059669),
      dark: Color(0xFF34D399),
    ),
    (
      name: 'Xanh rừng sâu',
      hex: '#0F766E',
      light: Color(0xFF0F766E),
      dark: Color(0xFF2DD4BF),
    ),
    (
      name: 'Xanh ngọc',
      hex: '#0891B2',
      light: Color(0xFF0891B2),
      dark: Color(0xFF22D3EE),
    ),
    (
      name: 'Xanh Baby Blue',
      hex: '#0284C7',
      light: Color(0xFF0284C7),
      dark: Color(0xFF38BDF8),
    ),
    (
      name: 'Xanh dương',
      hex: '#2563EB',
      light: Color(0xFF2563EB),
      dark: Color(0xFF60A5FA),
    ),
    (
      name: 'Xanh chàm',
      hex: '#4338CA',
      light: Color(0xFF4338CA),
      dark: Color(0xFF818CF8),
    ),
    (
      name: 'Tím mộng mơ',
      hex: '#7C3AED',
      light: Color(0xFF7C3AED),
      dark: Color(0xFFA78BFA),
    ),
    (
      name: 'Tím oải hương đậm',
      hex: '#9333EA',
      light: Color(0xFF9333EA),
      dark: Color(0xFFC084FC),
    ),
    (
      name: 'Tím hồng cánh sen',
      hex: '#C026D3',
      light: Color(0xFFC026D3),
      dark: Color(0xFFE879F9),
    ),
    (
      name: 'Hồng điểm nhấn',
      hex: '#DB2777',
      light: Color(0xFFDB2777),
      dark: Color(0xFFF472B6),
    ),
    (
      name: 'Nâu gỗ trầm',
      hex: '#92400E',
      light: Color(0xFF92400E),
      dark: Color(0xFFF59E0B),
    ),
    (
      name: 'Xám than đậm',
      hex: '#334155',
      light: Color(0xFF334155),
      dark: Color(0xFFCBD5E1),
    ),
  ];

  static final RegExp numberedLineRegex = RegExp(r'^(\d+)\.\s');
  static final RegExp anyListPrefixRegex =
      RegExp(r'^(•\s|◦\s|-\s|\*\s|\d+\.\s)');

  static Color? resolveColorHex(String? hex, {required bool isDark}) {
    if (hex == null || hex.isEmpty) return null;
    final upper = hex.trim().toUpperCase();
    for (final c in paletteColors) {
      if (c.hex == upper) return isDark ? c.dark : c.light;
    }
    final clean = upper.replaceFirst('#', '');
    if (clean.length != 6) return null;
    final parsed = int.tryParse(clean, radix: 16);
    if (parsed == null) return null;
    final base = Color(0xFF000000 | parsed);
    if (!isDark) return base;
    return Color.lerp(base, Colors.white, 0.32) ?? base;
  }

  static bool hasRichFormatting(String text) {
    if (text.isEmpty) return false;
    return RichDocument.parse(text).hasAnyFormatting;
  }

  /// Loại bỏ toàn bộ thẻ định dạng để phục vụ Tìm kiếm toàn app, tiêu đề thông báo & hộp thoại xác nhận.
  static String stripFormatting(String text) {
    if (text.isEmpty) return '';
    return RichDocument.parse(text).plainText.trim();
  }

  /// Dựng `TextStyle` thực tế từ [RichCharStyle] & [baseStyle].
  static TextStyle resolveCharTextStyle(
    RichCharStyle charStyle,
    TextStyle baseStyle, {
    required bool isDark,
  }) {
    final decorations = <TextDecoration>[];
    if (baseStyle.decoration != null &&
        baseStyle.decoration != TextDecoration.none) {
      decorations.add(baseStyle.decoration!);
    }
    if (charStyle.underline) decorations.add(TextDecoration.underline);
    if (charStyle.strike) decorations.add(TextDecoration.lineThrough);

    final resolvedColor = resolveColorHex(charStyle.colorHex, isDark: isDark);

    return baseStyle.copyWith(
      fontWeight: charStyle.bold ? FontWeight.w800 : baseStyle.fontWeight,
      fontStyle: charStyle.italic ? FontStyle.italic : baseStyle.fontStyle,
      color: resolvedColor ?? baseStyle.color,
      decoration: decorations.isEmpty
          ? TextDecoration.none
          : TextDecoration.combine(decorations),
      decorationColor: resolvedColor ?? baseStyle.color,
    );
  }

  /// Dựng `InlineSpan` gọn giữ nguyên màu, in đậm/nghiêng/gạch chân cho thẻ tóm tắt 1–3 dòng.
  static TextSpan buildCompactPreviewSpan(
    String rawText, {
    required TextStyle baseStyle,
    required bool isDark,
    Color? accent,
  }) {
    final doc = RichDocument.parse(rawText);
    if (doc.plainText.isEmpty) return TextSpan(text: '', style: baseStyle);

    final effectiveAccent =
        accent ?? (isDark ? AppTheme.babyBlueMid : AppTheme.primaryDeep);
    final lines = doc.plainText.split('\n');
    final children = <InlineSpan>[];
    int offset = 0;

    for (int lineIdx = 0; lineIdx < lines.length; lineIdx++) {
      if (lineIdx > 0) {
        children.add(const TextSpan(text: '\n'));
      }
      final line = lines[lineIdx];
      final block = lineIdx < doc.lineBlocks.length
          ? doc.lineBlocks[lineIdx]
          : RichBlockType.normal;

      TextStyle lineStyle = baseStyle;
      if (block == RichBlockType.h1 || block == RichBlockType.h2) {
        lineStyle = baseStyle.copyWith(
          fontWeight: FontWeight.w800,
          color: block == RichBlockType.h2 ? effectiveAccent : baseStyle.color,
        );
      } else if (block == RichBlockType.quote) {
        lineStyle = baseStyle.copyWith(
          fontStyle: FontStyle.italic,
          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
        );
      }

      if (line.isNotEmpty) {
        final bulletMatch = anyListPrefixRegex.firstMatch(line);
        final bulletEnd = bulletMatch?.end ?? 0;
        int runStart = 0;
        bool prevBullet = 0 < bulletEnd;
        RichCharStyle curStyle = offset < doc.charStyles.length
            ? doc.charStyles[offset]
            : RichCharStyle.plain;

        for (int i = 1; i <= line.length; i++) {
          final curBullet = i < bulletEnd;
          final nextStyle =
              i < line.length && (offset + i) < doc.charStyles.length
                  ? doc.charStyles[offset + i]
                  : null;
          if (i == line.length ||
              nextStyle != curStyle ||
              curBullet != prevBullet) {
            children.add(
              TextSpan(
                text: line.substring(runStart, i),
                style: prevBullet
                    ? lineStyle.copyWith(
                        color: effectiveAccent,
                        fontWeight: FontWeight.w900,
                      )
                    : resolveCharTextStyle(
                        curStyle,
                        lineStyle,
                        isDark: isDark,
                      ),
              ),
            );
            runStart = i;
            prevBullet = curBullet;
            if (nextStyle != null) curStyle = nextStyle;
          }
        }
      }

      offset += line.length + 1;
    }

    return TextSpan(style: baseStyle, children: children);
  }
}

/// Controller soạn thảo WYSIWYG chuẩn Word chạy trực tiếp trong `TextField` gốc Flutter:
/// - **TUYỆT ĐỐI KHÔNG** hiển thị ký tự lạ (`**`, `[c=...]`, `# `...) trong ô nhập.
/// - Hiển thị ngay tức thì In đậm, In nghiêng, Gạch chân, Gạch ngang, Màu chữ, Tiêu đề H1/H2,
///   Trích dẫn và 3 kiểu danh sách (`• ` chấm tròn đậm, `◦ ` chấm tròn phụ, `1. ` đánh số).
/// - Giữ 100% gõ tiếng Việt Telex/VNI, con trỏ chuẩn từng ký tự & tự động nối tiếp bullet khi nhấn Enter.
class WysiwygRichTextController extends TextEditingController {
  WysiwygRichTextController({
    String? richText,
    this.accent,
  }) : super(text: '') {
    if (richText != null && richText.isNotEmpty) {
      loadRichText(richText, notify: false);
    }
  }

  final Color? accent;

  List<RichCharStyle> _charStyles = <RichCharStyle>[];
  List<RichBlockType> _lineBlocks = <RichBlockType>[RichBlockType.normal];
  RichCharStyle _typingStyle = RichCharStyle.plain;
  bool _hasExplicitTypingStyle = false;
  bool _internalUpdate = false;

  /// Đọc văn bản thuần không thẻ.
  String get plainText => text;

  /// Xuất chuỗi giàu định dạng để lưu Firestore / JSON (nếu không định dạng thì trả văn bản thuần).
  String toRichText() {
    _ensureInvariants();
    if (text.trim().isEmpty) return '';
    return RichDocument(
      plainText: text,
      charStyles: List<RichCharStyle>.from(_charStyles),
      lineBlocks: List<RichBlockType>.from(_lineBlocks),
    ).serialize().trim();
  }

  /// Nạp chuỗi giàu định dạng (từ Firestore hoặc văn bản cũ) vào trình soạn thảo WYSIWYG.
  void loadRichText(String raw, {bool notify = true}) {
    final doc = RichDocument.parse(raw);
    _charStyles = List<RichCharStyle>.from(doc.charStyles);
    _lineBlocks = List<RichBlockType>.from(doc.lineBlocks);
    _typingStyle = _charStyles.isNotEmpty
        ? _charStyles.last
        : RichCharStyle.plain;
    _hasExplicitTypingStyle = false;
    _internalUpdate = true;
    try {
      super.value = TextEditingValue(
        text: doc.plainText,
        selection: TextSelection.collapsed(offset: doc.plainText.length),
      );
    } finally {
      _internalUpdate = false;
    }
    if (notify) notifyListeners();
  }

  @override
  void clear() {
    _charStyles = <RichCharStyle>[];
    _lineBlocks = <RichBlockType>[RichBlockType.normal];
    _typingStyle = RichCharStyle.plain;
    _hasExplicitTypingStyle = false;
    _internalUpdate = true;
    try {
      super.value = TextEditingValue.empty;
    } finally {
      _internalUpdate = false;
    }
    notifyListeners();
  }

  void _ensureInvariants() {
    final len = text.length;
    if (_charStyles.length < len) {
      _charStyles.addAll(
        List<RichCharStyle>.filled(len - _charStyles.length, _typingStyle),
      );
    } else if (_charStyles.length > len) {
      _charStyles.removeRange(len, _charStyles.length);
    }

    final lineCount = text.split('\n').length;
    if (_lineBlocks.length < lineCount) {
      _lineBlocks.addAll(
        List<RichBlockType>.filled(
          lineCount - _lineBlocks.length,
          RichBlockType.normal,
        ),
      );
    } else if (_lineBlocks.length > lineCount) {
      _lineBlocks.removeRange(lineCount, _lineBlocks.length);
    }
  }

  ({int lo, int hi}) _normalizedSelection() {
    final len = text.length;
    if (!selection.isValid) return (lo: len, hi: len);
    final a = selection.start.clamp(0, len);
    final b = selection.end.clamp(0, len);
    return a <= b ? (lo: a, hi: b) : (lo: b, hi: a);
  }

  int _lineIndexAtOffset(int offset) {
    final clamped = offset.clamp(0, text.length);
    int idx = 0;
    for (int i = 0; i < clamped; i++) {
      if (text.codeUnitAt(i) == 0x0A /* \n */) idx += 1;
    }
    return idx;
  }

  ({int startLine, int endLine}) _selectedLineRange() {
    final sel = _normalizedSelection();
    final startLine = _lineIndexAtOffset(sel.lo);
    final endOffset =
        sel.hi > sel.lo && sel.hi > 0 && text.codeUnitAt(sel.hi - 1) == 0x0A
            ? sel.hi - 1
            : sel.hi;
    final endLine = _lineIndexAtOffset(endOffset);
    return (startLine: startLine, endLine: math.max(startLine, endLine));
  }

  ({int start, int end}) _lineBounds(int lineIndex) {
    int curLine = 0;
    int lineStart = 0;
    for (int i = 0; i < text.length; i++) {
      if (curLine == lineIndex) {
        final nextNl = text.indexOf('\n', i);
        return (start: lineStart, end: nextNl == -1 ? text.length : nextNl);
      }
      if (text.codeUnitAt(i) == 0x0A) {
        curLine += 1;
        lineStart = i + 1;
      }
    }
    return (start: lineStart, end: text.length);
  }

  // --- Trạng thái định dạng trực tiếp tại con trỏ / vùng chọn (để highlight nút toolbar) ---

  bool _isInlineActive(bool Function(RichCharStyle s) pred) {
    _ensureInvariants();
    final sel = _normalizedSelection();
    if (sel.lo < sel.hi) {
      for (int i = sel.lo; i < sel.hi; i++) {
        if (!pred(_charStyles[i])) return false;
      }
      return true;
    }
    return pred(_typingStyle);
  }

  bool get isBoldActive => _isInlineActive((s) => s.bold);
  bool get isItalicActive => _isInlineActive((s) => s.italic);
  bool get isUnderlineActive => _isInlineActive((s) => s.underline);
  bool get isStrikeActive => _isInlineActive((s) => s.strike);

  String? get activeColorHex {
    _ensureInvariants();
    final sel = _normalizedSelection();
    if (sel.lo < sel.hi) {
      return _charStyles[sel.lo].colorHex;
    }
    return _typingStyle.colorHex;
  }

  RichBlockType get activeBlockType {
    _ensureInvariants();
    final range = _selectedLineRange();
    if (range.startLine >= _lineBlocks.length) return RichBlockType.normal;
    return _lineBlocks[range.startLine];
  }

  String _currentLineText() {
    final range = _selectedLineRange();
    final bounds = _lineBounds(range.startLine);
    return text.substring(bounds.start, bounds.end);
  }

  bool get isDotBulletActive => _currentLineText().startsWith('• ');
  bool get isCircleBulletActive => _currentLineText().startsWith('◦ ');
  bool get isNumberedListActive =>
      RichTextFormatter.numberedLineRegex.hasMatch(_currentLineText());

  // --- Thao tác định dạng tức thì (không chèn ký tự lạ!) ---

  void _applyInlineToggle(
    bool Function(RichCharStyle s) getter,
    RichCharStyle Function(RichCharStyle s, bool next) setter,
  ) {
    _ensureInvariants();
    final sel = _normalizedSelection();
    if (sel.lo < sel.hi) {
      final allOn = _isInlineActive(getter);
      final target = !allOn;
      for (int i = sel.lo; i < sel.hi; i++) {
        _charStyles[i] = setter(_charStyles[i], target);
      }
      _typingStyle = setter(_typingStyle, target);
      _hasExplicitTypingStyle = true;
    } else {
      final target = !getter(_typingStyle);
      _typingStyle = setter(_typingStyle, target);
      _hasExplicitTypingStyle = true;
    }
    notifyListeners();
  }

  void toggleBold() =>
      _applyInlineToggle((s) => s.bold, (s, v) => s.copyWith(bold: v));

  void toggleItalic() =>
      _applyInlineToggle((s) => s.italic, (s, v) => s.copyWith(italic: v));

  void toggleUnderline() =>
      _applyInlineToggle((s) => s.underline, (s, v) => s.copyWith(underline: v));

  void toggleStrike() =>
      _applyInlineToggle((s) => s.strike, (s, v) => s.copyWith(strike: v));

  void applyColor(String? hex) {
    _ensureInvariants();
    final normalizedHex =
        (hex == null || hex.trim().isEmpty) ? null : hex.trim().toUpperCase();
    final sel = _normalizedSelection();
    if (sel.lo < sel.hi) {
      for (int i = sel.lo; i < sel.hi; i++) {
        _charStyles[i] = normalizedHex == null
            ? _charStyles[i].copyWith(clearColor: true)
            : _charStyles[i].copyWith(colorHex: normalizedHex);
      }
    }
    _typingStyle = normalizedHex == null
        ? _typingStyle.copyWith(clearColor: true)
        : _typingStyle.copyWith(colorHex: normalizedHex);
    _hasExplicitTypingStyle = true;
    notifyListeners();
  }

  void toggleBlockType(RichBlockType type) {
    _ensureInvariants();
    final range = _selectedLineRange();
    bool allMatch = true;
    for (int l = range.startLine; l <= range.endLine; l++) {
      if (l < _lineBlocks.length && _lineBlocks[l] != type) {
        allMatch = false;
        break;
      }
    }
    final nextType = allMatch ? RichBlockType.normal : type;
    for (int l = range.startLine; l <= range.endLine; l++) {
      if (l < _lineBlocks.length) {
        _lineBlocks[l] = nextType;
      }
    }
    notifyListeners();
  }

  /// Bật / tắt dấu đầu dòng chấm tròn đặc (`• `) hoặc chấm tròn phụ (`◦ `).
  void toggleBullet(String bulletPrefix) {
    _ensureInvariants();
    final sel = _normalizedSelection();
    final range = _selectedLineRange();
    final lines = text.split('\n');

    bool allHaveThisBullet = true;
    for (int l = range.startLine; l <= range.endLine; l++) {
      if (!lines[l].startsWith(bulletPrefix)) {
        allHaveThisBullet = false;
        break;
      }
    }

    _rewriteSelectedLines(
      range: range,
      originalSelection: sel,
      transform: (lineIndex, rawLine, lineStyles) {
        if (allHaveThisBullet) {
          return (
            text: rawLine.substring(bulletPrefix.length),
            styles: lineStyles.sublist(bulletPrefix.length),
          );
        }
        final existing = RichTextFormatter.anyListPrefixRegex.firstMatch(rawLine);
        final strippedText =
            existing != null ? rawLine.substring(existing.end) : rawLine;
        final strippedStyles = existing != null
            ? lineStyles.sublist(existing.end)
            : lineStyles;
        return (
          text: '$bulletPrefix$strippedText',
          styles: <RichCharStyle>[
            ...List<RichCharStyle>.filled(
              bulletPrefix.length,
              RichCharStyle.plain,
            ),
            ...strippedStyles,
          ],
        );
      },
    );
  }

  /// Bật / tắt danh sách đánh số tự động (`1. `, `2. `, `3. `).
  void toggleNumberedList() {
    _ensureInvariants();
    final sel = _normalizedSelection();
    final range = _selectedLineRange();
    final lines = text.split('\n');

    bool allNumbered = true;
    for (int l = range.startLine; l <= range.endLine; l++) {
      if (!RichTextFormatter.numberedLineRegex.hasMatch(lines[l])) {
        allNumbered = false;
        break;
      }
    }

    int counter = 1;
    _rewriteSelectedLines(
      range: range,
      originalSelection: sel,
      transform: (lineIndex, rawLine, lineStyles) {
        final existing = RichTextFormatter.anyListPrefixRegex.firstMatch(rawLine);
        final strippedText =
            existing != null ? rawLine.substring(existing.end) : rawLine;
        final strippedStyles = existing != null
            ? lineStyles.sublist(existing.end)
            : lineStyles;
        if (allNumbered) {
          return (text: strippedText, styles: strippedStyles);
        }
        final prefix = '${counter++}. ';
        return (
          text: '$prefix$strippedText',
          styles: <RichCharStyle>[
            ...List<RichCharStyle>.filled(prefix.length, RichCharStyle.plain),
            ...strippedStyles,
          ],
        );
      },
    );
  }

  void _rewriteSelectedLines({
    required ({int startLine, int endLine}) range,
    required ({int lo, int hi}) originalSelection,
    required ({String text, List<RichCharStyle> styles}) Function(
      int lineIndex,
      String lineText,
      List<RichCharStyle> lineStyles,
    ) transform,
  }) {
    final lines = text.split('\n');
    final newBuf = StringBuffer();
    final newStyles = <RichCharStyle>[];
    int offset = 0;
    int newLo = originalSelection.lo;
    int newHi = originalSelection.hi;

    for (int l = 0; l < lines.length; l++) {
      if (l > 0) {
        newBuf.write('\n');
        newStyles.add(RichCharStyle.plain);
      }
      final rawLine = lines[l];
      final lineStart = offset;
      final lineEnd = offset + rawLine.length;
      final lineStyles = _charStyles.sublist(lineStart, lineEnd);

      if (l >= range.startLine && l <= range.endLine) {
        final res = transform(l, rawLine, lineStyles);
        final delta = res.text.length - rawLine.length;
        final currentNewLineStart = newBuf.length;
        newBuf.write(res.text);
        newStyles.addAll(res.styles);

        if (l == range.startLine) {
          if (originalSelection.lo == originalSelection.hi) {
            final rel = (originalSelection.lo - lineStart + delta)
                .clamp(0, res.text.length);
            newLo = currentNewLineStart + rel;
            newHi = newLo;
          } else {
            newLo = currentNewLineStart;
          }
        }
        if (l == range.endLine && originalSelection.lo != originalSelection.hi) {
          newHi = currentNewLineStart + res.text.length;
        }
      } else {
        newBuf.write(rawLine);
        newStyles.addAll(lineStyles);
      }
      offset = lineEnd + 1;
    }

    final finalText = newBuf.toString();
    _charStyles = newStyles;
    _internalUpdate = true;
    try {
      super.value = TextEditingValue(
        text: finalText,
        selection: TextSelection(
          baseOffset: newLo.clamp(0, finalText.length),
          extentOffset: newHi.clamp(0, finalText.length),
        ),
      );
    } finally {
      _internalUpdate = false;
    }
    notifyListeners();
  }

  /// Xóa toàn bộ định dạng trên vùng đang chọn (hoặc đặt lại định dạng gõ & dòng hiện tại).
  void clearFormatting() {
    _ensureInvariants();
    final sel = _normalizedSelection();
    final range = _selectedLineRange();
    if (sel.lo < sel.hi) {
      for (int i = sel.lo; i < sel.hi; i++) {
        _charStyles[i] = RichCharStyle.plain;
      }
    }
    for (int l = range.startLine; l <= range.endLine; l++) {
      if (l < _lineBlocks.length) {
        _lineBlocks[l] = RichBlockType.normal;
      }
    }
    _typingStyle = RichCharStyle.plain;
    _hasExplicitTypingStyle = true;
    notifyListeners();
  }

  @override
  set value(TextEditingValue newValue) {
    if (_internalUpdate) {
      super.value = newValue;
      return;
    }

    final oldSelection = super.value.selection;
    final oldText = super.value.text;
    final newText = newValue.text;
    _ensureInvariants();

    if (oldText == newText) {
      super.value = newValue;
      // Chỉ đồng bộ lại kiểu gõ khi con trỏ THỰC SỰ di chuyển sang vị trí khác trên văn bản đã có
      // (tránh bàn phím Android gửi lại selection trùng làm mất màu/đậm vừa bấm trước khi gõ!).
      if (newText.isNotEmpty && newValue.selection != oldSelection) {
        final sel = _normalizedSelection();
        if (sel.lo == sel.hi) {
          _hasExplicitTypingStyle = false;
          if (sel.lo > 0 && sel.lo - 1 < _charStyles.length) {
            _typingStyle = _charStyles[sel.lo - 1];
          } else if (sel.lo == 0 && _charStyles.isNotEmpty) {
            _typingStyle = _charStyles[0];
          }
        }
      }
      return;
    }

    // Tính chính xác đoạn thay đổi (hỗ trợ hoàn hảo gõ Telex/VNI, dán, xóa & chọn thay thế)
    final oldLen = oldText.length;
    final newLen = newText.length;

    int prefix = 0;
    int suffix = 0;
    bool anchored = false;

    if (newValue.selection.isValid &&
        newValue.selection.isCollapsed &&
        newLen > oldLen) {
      final ins = newLen - oldLen;
      final cursor = newValue.selection.baseOffset;
      if (cursor >= ins && cursor <= newLen) {
        final candPrefix = cursor - ins;
        if (oldText.substring(0, candPrefix) ==
                newText.substring(0, candPrefix) &&
            oldText.substring(candPrefix) == newText.substring(cursor)) {
          prefix = candPrefix;
          suffix = oldLen - candPrefix;
          anchored = true;
        }
      }
    }

    if (!anchored) {
      final minLen = math.min(oldLen, newLen);
      while (prefix < minLen &&
          oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
        prefix += 1;
      }
      final maxSuffix = minLen - prefix;
      while (suffix < maxSuffix &&
          oldText.codeUnitAt(oldLen - 1 - suffix) ==
              newText.codeUnitAt(newLen - 1 - suffix)) {
        suffix += 1;
      }
    }

    final oldEnd = oldLen - suffix;
    final newEnd = newLen - suffix;
    final removedText = oldText.substring(prefix, oldEnd);
    final insertedText = newText.substring(prefix, newEnd);

    // Xác định style cho ký tự mới nhập
    RichCharStyle insertStyle;
    if (_hasExplicitTypingStyle) {
      insertStyle = _typingStyle;
    } else if (removedText.isNotEmpty && prefix < _charStyles.length) {
      // Giữ nguyên style khi bàn phím tiếng Việt thay chữ đang ghép (VD: "a" -> "á")
      insertStyle = _charStyles[prefix];
    } else if (prefix > 0 && prefix - 1 < _charStyles.length) {
      insertStyle = _charStyles[prefix - 1];
    } else {
      insertStyle = _typingStyle;
    }

    // 1. Cập nhật mảng style ký tự
    _charStyles.replaceRange(
      prefix,
      oldEnd,
      List<RichCharStyle>.filled(insertedText.length, insertStyle),
    );

    // 2. Cập nhật kiểu khối cho các dòng bị ảnh hưởng bởi \n
    final startLineIdx = _countNewlines(oldText, 0, prefix);
    final removedNewlines = _countNewlines(removedText, 0, removedText.length);
    final insertedNewlines =
        _countNewlines(insertedText, 0, insertedText.length);

    if (removedNewlines > 0) {
      final removeStart = (startLineIdx + 1).clamp(0, _lineBlocks.length);
      final removeEnd =
          (removeStart + removedNewlines).clamp(removeStart, _lineBlocks.length);
      _lineBlocks.removeRange(removeStart, removeEnd);
    }
    if (insertedNewlines > 0) {
      final sourceBlock = startLineIdx < _lineBlocks.length
          ? _lineBlocks[startLineIdx]
          : RichBlockType.normal;
      // Nhấn Enter ở dòng H1/H2 -> dòng mới tự quay về kiểu thường như Word
      final newLineBlock =
          sourceBlock == RichBlockType.quote ? RichBlockType.quote : RichBlockType.normal;
      final insertPos = (startLineIdx + 1).clamp(0, _lineBlocks.length);
      _lineBlocks.insertAll(
        insertPos,
        List<RichBlockType>.filled(insertedNewlines, newLineBlock),
      );
    }

    // 3. Tự động nối tiếp danh sách (• , ◦ , 1. -> 2. ) khi người dùng nhấn Enter
    if (removedText.isEmpty &&
        insertedText == '\n' &&
        newValue.composing.isCollapsed) {
      final prevLineStart = newText.lastIndexOf('\n', prefix - 1) + 1;
      final prevLine = newText.substring(prevLineStart, prefix);

      String? continuation;
      bool removeEmptyBullet = false;

      if (prevLine == '• ' || prevLine == '◦ ') {
        removeEmptyBullet = true;
      } else {
        final emptyNum = RegExp(r'^(\d+)\.\s$').firstMatch(prevLine);
        if (emptyNum != null) {
          removeEmptyBullet = true;
        } else if (prevLine.startsWith('• ')) {
          continuation = '• ';
        } else if (prevLine.startsWith('◦ ')) {
          continuation = '◦ ';
        } else {
          final numMatch = RichTextFormatter.numberedLineRegex.firstMatch(prevLine);
          if (numMatch != null) {
            final nextNum = (int.tryParse(numMatch.group(1)!) ?? 0) + 1;
            continuation = '$nextNum. ';
          }
        }
      }

      if (removeEmptyBullet) {
        // Nhấn Enter lần 2 trên dòng bullet rỗng -> thoát danh sách gọn gàng
        final cleaned =
            newText.substring(0, prevLineStart) + newText.substring(prefix + 1);
        _charStyles.removeRange(prevLineStart, prefix + 1);
        final removeLineIdx = (startLineIdx + 1).clamp(0, _lineBlocks.length - 1);
        if (_lineBlocks.length > 1) {
          _lineBlocks.removeAt(removeLineIdx);
        }
        _internalUpdate = true;
        try {
          super.value = TextEditingValue(
            text: cleaned,
            selection: TextSelection.collapsed(offset: prevLineStart),
          );
        } finally {
          _internalUpdate = false;
        }
        return;
      }

      if (continuation != null) {
        final withBullet = newText.substring(0, prefix + 1) +
            continuation +
            newText.substring(prefix + 1);
        _charStyles.insertAll(
          prefix + 1,
          List<RichCharStyle>.filled(continuation.length, RichCharStyle.plain),
        );
        final nextCursor = prefix + 1 + continuation.length;
        _internalUpdate = true;
        try {
          super.value = TextEditingValue(
            text: withBullet,
            selection: TextSelection.collapsed(offset: nextCursor),
          );
        } finally {
          _internalUpdate = false;
        }
        return;
      }
    }

    _typingStyle = insertStyle;
    super.value = newValue;
  }

  static int _countNewlines(String s, int start, int end) {
    int count = 0;
    for (int i = start; i < end; i++) {
      if (s.codeUnitAt(i) == 0x0A) count += 1;
    }
    return count;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    _ensureInvariants();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseStyle = style ?? const TextStyle(fontSize: 14.5, height: 1.5);
    final baseSize = baseStyle.fontSize ?? 14.5;
    final effectiveAccent =
        accent ?? (isDark ? AppTheme.babyBlueMid : AppTheme.primaryDeep);

    if (text.isEmpty) {
      return TextSpan(text: '', style: baseStyle);
    }

    final composing = withComposing &&
            value.composing.isValid &&
            !value.composing.isCollapsed
        ? value.composing
        : null;

    final children = <InlineSpan>[];
    final lines = text.split('\n');
    int offset = 0;

    for (int lineIdx = 0; lineIdx < lines.length; lineIdx++) {
      final line = lines[lineIdx];
      final block = lineIdx < _lineBlocks.length
          ? _lineBlocks[lineIdx]
          : RichBlockType.normal;

      TextStyle lineBase = baseStyle;
      switch (block) {
        case RichBlockType.h1:
          lineBase = baseStyle.copyWith(
            fontSize: baseSize + 5.5,
            fontWeight: FontWeight.w800,
            height: 1.35,
            letterSpacing: -0.25,
          );
          break;
        case RichBlockType.h2:
          lineBase = baseStyle.copyWith(
            fontSize: baseSize + 2.5,
            fontWeight: FontWeight.w800,
            height: 1.38,
            color: effectiveAccent,
          );
          break;
        case RichBlockType.quote:
          lineBase = baseStyle.copyWith(
            fontStyle: FontStyle.italic,
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade600,
          );
          break;
        case RichBlockType.normal:
          break;
      }

      // Tô nổi bật ký hiệu bullet (• , ◦ , 1. ) ngay trong ô nhập
      final bulletMatch = RichTextFormatter.anyListPrefixRegex.firstMatch(line);
      final bulletEnd = bulletMatch?.end ?? 0;

      if (line.isNotEmpty) {
        int runStart = 0;
        bool prevBullet = 0 < bulletEnd;
        bool prevComp = composing != null &&
            offset >= composing.start &&
            offset < composing.end;
        RichCharStyle prevStyle = _charStyles[offset];

        for (int i = 1; i <= line.length; i++) {
          final absIdx = offset + i;
          final curBullet = i < bulletEnd;
          final curComp = composing != null &&
              absIdx >= composing.start &&
              absIdx < composing.end;
          final curStyle = i < line.length ? _charStyles[absIdx] : null;

          if (i == line.length ||
              curStyle != prevStyle ||
              curBullet != prevBullet ||
              curComp != prevComp) {
            final seg = line.substring(runStart, i);
            TextStyle resolved = prevBullet
                ? lineBase.copyWith(
                    color: effectiveAccent,
                    fontWeight: FontWeight.w900,
                  )
                : RichTextFormatter.resolveCharTextStyle(
                    prevStyle,
                    lineBase,
                    isDark: isDark,
                  );
            if (prevComp) {
              final mergedDec = resolved.decoration == null ||
                      resolved.decoration == TextDecoration.none
                  ? TextDecoration.underline
                  : TextDecoration.combine([
                      resolved.decoration!,
                      TextDecoration.underline,
                    ]);
              resolved = resolved.copyWith(decoration: mergedDec);
            }
            children.add(TextSpan(text: seg, style: resolved));

            runStart = i;
            prevBullet = curBullet;
            prevComp = curComp;
            if (curStyle != null) prevStyle = curStyle;
          }
        }
      }

      if (lineIdx < lines.length - 1) {
        // BẮT BUỘC giữ chính xác 1 ký tự '\n' để khớp 100% vị trí con trỏ
        children.add(TextSpan(text: '\n', style: lineBase));
      }
      offset += line.length + 1;
    }

    return TextSpan(style: baseStyle, children: children);
  }
}

/// Hiển thị văn bản giàu định dạng kiểu Word đẹp mắt trong chế độ xem chi tiết.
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

  TextSpan _buildLineSpan(
    String line,
    int startOffset,
    List<RichCharStyle> styles,
    TextStyle lineStyle, {
    required bool isDark,
  }) {
    if (line.isEmpty) return TextSpan(text: '', style: lineStyle);
    final children = <InlineSpan>[];
    int runStart = 0;
    RichCharStyle curStyle =
        startOffset < styles.length ? styles[startOffset] : RichCharStyle.plain;

    for (int i = 1; i <= line.length; i++) {
      final nextStyle = i < line.length && (startOffset + i) < styles.length
          ? styles[startOffset + i]
          : null;
      if (i == line.length || nextStyle != curStyle) {
        children.add(
          TextSpan(
            text: line.substring(runStart, i),
            style: RichTextFormatter.resolveCharTextStyle(
              curStyle,
              lineStyle,
              isDark: isDark,
            ),
          ),
        );
        runStart = i;
        if (nextStyle != null) curStyle = nextStyle;
      }
    }

    return TextSpan(style: lineStyle, children: children);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor =
        isDark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A);
    final effectiveBase = (baseStyle ??
            const TextStyle(
              fontSize: 14,
              height: 1.56,
              fontWeight: FontWeight.w500,
            ))
        .copyWith(color: baseStyle?.color ?? defaultColor);
    final effectiveAccent =
        accent ?? (isDark ? AppTheme.babyBlueMid : AppTheme.primaryDeep);
    final baseFontSize = effectiveBase.fontSize ?? 14.0;

    final doc = RichDocument.parse(text.trimRight());
    final lines = doc.plainText.split('\n');
    final widgets = <Widget>[];
    int offset = 0;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final block = i < doc.lineBlocks.length
          ? doc.lineBlocks[i]
          : RichBlockType.normal;

      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 8));
        offset += line.length + 1;
        continue;
      }

      if (block == RichBlockType.h1) {
        final span = _buildLineSpan(
          line,
          offset,
          doc.charStyles,
          effectiveBase.copyWith(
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
        offset += line.length + 1;
        continue;
      }

      if (block == RichBlockType.h2) {
        final span = _buildLineSpan(
          line,
          offset,
          doc.charStyles,
          effectiveBase.copyWith(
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
        offset += line.length + 1;
        continue;
      }

      if (block == RichBlockType.quote) {
        final span = _buildLineSpan(
          line,
          offset,
          doc.charStyles,
          effectiveBase.copyWith(
            fontStyle: FontStyle.italic,
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
          ),
          isDark: isDark,
        );
        widgets.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.fromLTRB(11, 6, 8, 6),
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
        offset += line.length + 1;
        continue;
      }

      if (line.startsWith('• ') ||
          line.startsWith('◦ ') ||
          line.startsWith('- ') ||
          line.startsWith('* ')) {
        final glyph = line.startsWith('◦ ') ? '◦' : '•';
        final span = _buildLineSpan(
          line.substring(2),
          offset + 2,
          doc.charStyles,
          effectiveBase,
          isDark: isDark,
        );
        widgets.add(
          Padding(
            padding: EdgeInsets.only(
              bottom: 3,
              left: glyph == '◦' ? 14 : 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    glyph,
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
        offset += line.length + 1;
        continue;
      }

      final numMatch = RichTextFormatter.numberedLineRegex.firstMatch(line);
      if (numMatch != null) {
        final numberLabel = '${numMatch.group(1)}.';
        final span = _buildLineSpan(
          line.substring(numMatch.end),
          offset + numMatch.end,
          doc.charStyles,
          effectiveBase,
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
        offset += line.length + 1;
        continue;
      }

      final span = _buildLineSpan(
        line,
        offset,
        doc.charStyles,
        effectiveBase,
        isDark: isDark,
      );
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: _buildSpanText(span),
        ),
      );
      offset += line.length + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }
}

/// Thanh công cụ định dạng kiểu Word WYSIWYG:
/// - Được bọc `TextFieldTapRegion` + `Focus(canRequestFocus: false)` nên khi chạm nút
///   **TUYỆT ĐỐI KHÔNG** đóng bàn phím hay làm mất đoạn chữ đang bôi đen!
/// - Đèn trạng thái sáng trực tiếp theo vị trí con trỏ (B, I, U, S, Màu chữ, H1, H2, •, ◦, 1., ❝).
class WysiwygFormattingToolbar extends StatefulWidget {
  const WysiwygFormattingToolbar({
    super.key,
    required this.controller,
    this.accent = AppTheme.primaryDeep,
    this.activeFieldLabel,
    this.onFormatApplied,
  });

  final WysiwygRichTextController controller;
  final Color accent;
  final String? activeFieldLabel;
  final VoidCallback? onFormatApplied;

  @override
  State<WysiwygFormattingToolbar> createState() =>
      _WysiwygFormattingToolbarState();
}

class _WysiwygFormattingToolbarState extends State<WysiwygFormattingToolbar> {
  bool _showColors = false;

  void _run(VoidCallback action) {
    HapticFeedback.selectionClick();
    action();
    widget.onFormatApplied?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final bgColor =
        isDark ? AppTheme.darkSubtleSurface : AppTheme.lightSubtleSurface;

    return TextFieldTapRegion(
      child: Focus(
        canRequestFocus: false,
        descendantsAreFocusable: false,
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final ctrl = widget.controller;
            final activeColorHex = ctrl.activeColorHex;
            final activeColor =
                RichTextFormatter.resolveColorHex(activeColorHex, isDark: isDark);
            final block = ctrl.activeBlockType;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: widget.accent.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.activeFieldLabel != null &&
                          widget.activeFieldLabel!.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 1, 4, 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.text_format_rounded,
                                size: 13.5,
                                color: widget.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Định dạng: ${widget.activeFieldLabel}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: widget.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _RibbonBtn(
                              tooltip: 'Tiêu đề lớn (H1)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: block == RichBlockType.h1,
                              onTap: () => _run(
                                () => ctrl.toggleBlockType(RichBlockType.h1),
                              ),
                              child: const Text(
                                'H1',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'Tiêu đề phụ (H2)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: block == RichBlockType.h2,
                              onTap: () => _run(
                                () => ctrl.toggleBlockType(RichBlockType.h2),
                              ),
                              child: const Text(
                                'H2',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            _RibbonDivider(color: borderColor),
                            _RibbonBtn(
                              tooltip: 'In đậm (Bold)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: ctrl.isBoldActive,
                              onTap: () => _run(ctrl.toggleBold),
                              child: const Text(
                                'B',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'In nghiêng (Italic)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: ctrl.isItalicActive,
                              onTap: () => _run(ctrl.toggleItalic),
                              child: const Text(
                                'I',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'Gạch chân (Underline)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: ctrl.isUnderlineActive,
                              onTap: () => _run(ctrl.toggleUnderline),
                              child: const Text(
                                'U',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'Gạch ngang (Strikethrough)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: ctrl.isStrikeActive,
                              onTap: () => _run(ctrl.toggleStrike),
                              child: const Text(
                                'S',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'Màu chữ',
                              accent: widget.accent,
                              isDark: isDark,
                              active: _showColors || activeColor != null,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _showColors = !_showColors);
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'A',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      height: 1.05,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Container(
                                    width: 12,
                                    height: 2.8,
                                    decoration: BoxDecoration(
                                      color: activeColor ??
                                          (isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade600),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _RibbonDivider(color: borderColor),
                            _RibbonBtn(
                              tooltip: 'Danh sách chấm tròn (•)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: ctrl.isDotBulletActive,
                              onTap: () => _run(() => ctrl.toggleBullet('• ')),
                              child: const Text(
                                '•',
                                style: TextStyle(
                                  fontSize: 20,
                                  height: 1.0,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'Danh sách chấm phụ (◦)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: ctrl.isCircleBulletActive,
                              onTap: () => _run(() => ctrl.toggleBullet('◦ ')),
                              child: const Text(
                                '◦',
                                style: TextStyle(
                                  fontSize: 18,
                                  height: 1.0,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'Danh sách đánh số (1. 2. 3.)',
                              accent: widget.accent,
                              isDark: isDark,
                              active: ctrl.isNumberedListActive,
                              onTap: () => _run(ctrl.toggleNumberedList),
                              child: const Icon(
                                Icons.format_list_numbered_rounded,
                                size: 16.5,
                              ),
                            ),
                            _RibbonBtn(
                              tooltip: 'Trích dẫn',
                              accent: widget.accent,
                              isDark: isDark,
                              active: block == RichBlockType.quote,
                              onTap: () => _run(
                                () => ctrl.toggleBlockType(RichBlockType.quote),
                              ),
                              child: const Icon(
                                Icons.format_quote_rounded,
                                size: 16.5,
                              ),
                            ),
                            _RibbonDivider(color: borderColor),
                            _RibbonBtn(
                              tooltip: 'Xóa định dạng',
                              accent: widget.accent,
                              isDark: isDark,
                              active: false,
                              onTap: () => _run(ctrl.clearFormatting),
                              child: const Icon(
                                Icons.format_clear_rounded,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 170),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _showColors
                      ? Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: borderColor),
                          ),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final swatch
                                  in RichTextFormatter.paletteColors)
                                Tooltip(
                                  message: swatch.name,
                                  child: InkWell(
                                    canRequestFocus: false,
                                    onTap: () {
                                      _run(() => ctrl.applyColor(swatch.hex));
                                      setState(() => _showColors = false);
                                    },
                                    borderRadius: BorderRadius.circular(99),
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isDark
                                            ? swatch.dark
                                            : swatch.light,
                                        border: Border.all(
                                          color: activeColorHex == swatch.hex
                                              ? (isDark
                                                  ? Colors.white
                                                  : const Color(0xFF0F172A))
                                              : Colors.white
                                                  .withValues(alpha: 0.75),
                                          width: activeColorHex == swatch.hex
                                              ? 2.2
                                              : 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              InkWell(
                                canRequestFocus: false,
                                onTap: () async {
                                  final picked =
                                      await showFullSpectrumColorPicker(
                                    context,
                                    initialHex: activeColorHex ?? '#0284C7',
                                  );
                                  if (picked != null && mounted) {
                                    _run(() => ctrl.applyColor(picked));
                                    setState(() => _showColors = false);
                                  }
                                },
                                borderRadius: BorderRadius.circular(99),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    color: widget.accent.withValues(
                                      alpha: isDark ? 0.20 : 0.10,
                                    ),
                                    border: Border.all(
                                      color: widget.accent.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.palette_rounded,
                                        size: 13,
                                        color: widget.accent,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '16M màu',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: widget.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              InkWell(
                                canRequestFocus: false,
                                onTap: () {
                                  _run(() => ctrl.applyColor(null));
                                  setState(() => _showColors = false);
                                },
                                borderRadius: BorderRadius.circular(99),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: const Text(
                                    'Xóa màu',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RibbonDivider extends StatelessWidget {
  const _RibbonDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: color,
    );
  }
}

class _RibbonBtn extends StatelessWidget {
  const _RibbonBtn({
    required this.tooltip,
    required this.accent,
    required this.isDark,
    required this.active,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final Color accent;
  final bool isDark;
  final bool active;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fg = active
        ? (isDark ? Colors.white : accent)
        : (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B));

    return Tooltip(
      message: tooltip,
      child: Material(
        color: active
            ? accent.withValues(alpha: isDark ? 0.34 : 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          canRequestFocus: false,
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 30),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: fg),
              child: IconTheme.merge(
                data: IconThemeData(color: fg),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ô nhập văn bản WYSIWYG độc lập kèm thanh công cụ kiểu Word phía trên.
class WysiwygRichTextField extends StatelessWidget {
  const WysiwygRichTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.maxLength,
    this.labelText,
    this.minLines = 3,
    this.maxLines = 8,
    this.accent = AppTheme.primaryDeep,
    this.autofocus = false,
    this.focusNode,
    this.onChanged,
  });

  final WysiwygRichTextController controller;
  final String? labelText;
  final String hintText;
  final int maxLength;
  final int minLines;
  final int maxLines;
  final Color accent;
  final bool autofocus;
  final FocusNode? focusNode;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        WysiwygFormattingToolbar(
          controller: controller,
          accent: accent,
          onFormatApplied: onChanged,
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          focusNode: focusNode,
          autofocus: autofocus,
          maxLength: maxLength,
          minLines: minLines,
          maxLines: maxLines,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          onChanged: (_) => onChanged?.call(),
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}
