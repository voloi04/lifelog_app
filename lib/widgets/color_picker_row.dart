import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Bảng 18 màu rực rỡ tuyển chọn dùng nhanh cho Hoạt động, Đếm ngày, Chỉ số, Ghi chú & Mục tiêu.
/// Ngoài ra người dùng có thể bấm nút "Màu bất kỳ" để mở bộ chọn phổ màu 2D HSV + mã HEX chuẩn Web.
const List<String> kVibrantHexColors = <String>[
  '#10B981', // Emerald
  '#14B8A6', // Teal
  '#85CED1', // Aqua Splash (PANTONE 2027)
  '#29B6F6', // Baby Blue
  '#0EA5E9', // Sky
  '#3B82F6', // Blue
  '#6366F1', // Indigo
  '#8B5CF6', // Violet
  '#A855F7', // Purple
  '#F472B6', // Cute Pink
  '#EC4899', // Pink
  '#F43F5E', // Rose
  '#EF4444', // Red
  '#FF5E2B', // Flame Orange
  '#F59E0B', // Amber
  '#EAB308', // Yellow
  '#84CC16', // Lime
  '#475569', // Slate
];

/// Chuyển chuỗi "#10B981" thành Color an toàn.
Color colorFromHex(String hex, {Color fallback = const Color(0xFF10B981)}) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final val = int.tryParse('FF$cleaned', radix: 16);
    if (val != null) return Color(val);
  } else if (cleaned.length == 8) {
    final val = int.tryParse(cleaned, radix: 16);
    if (val != null) return Color(val);
  }
  return fallback;
}

/// Chuyển Color thành chuỗi mã màu HEX chuẩn `#RRGGBB`.
String colorToHex(Color color) {
  final r = (color.r * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final g = (color.g * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final b = (color.b * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${(r + g + b).toUpperCase()}';
}

/// Mở hộp thoại chọn màu tự do 16 triệu màu (khung phổ màu 2D Saturation/Brightness +
/// thanh cầu vồng Hue + ô nhập mã #HEX trực tiếp — giống công cụ chọn màu trên Web).
Future<String?> showFullSpectrumColorPicker(
  BuildContext context, {
  required String initialHex,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _FullSpectrumColorDialog(initialHex: initialHex),
  );
}

/// Bộ chọn màu gồm 18 màu chọn nhanh + nút cầu vồng "Màu bất kỳ" mở bảng phổ màu 16 triệu màu.
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    super.key,
    required this.selectedHex,
    required this.onChanged,
    this.label,
  });

  final String selectedHex;
  final ValueChanged<String> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final normalizedSelected = selectedHex.toUpperCase();
    final isCustomColor = !kVibrantHexColors
        .any((h) => h.toUpperCase() == normalizedSelected);
    final selectedColor = colorFromHex(selectedHex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (label != null)
              Expanded(
                child: Text(
                  label!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  ),
                ),
              )
            else
              const Spacer(),
            InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () async {
                HapticFeedback.selectionClick();
                final picked = await showFullSpectrumColorPicker(
                  context,
                  initialHex: selectedHex,
                );
                if (picked != null && picked.isNotEmpty) {
                  onChanged(picked);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: isCustomColor
                      ? null
                      // unslop-anything-ignore slop-gradient (thanh cầu vồng HSV chọn mọi màu theo yêu cầu)
                      : const LinearGradient(
                          colors: [
                            Color(0xFFEF4444),
                            Color(0xFFF59E0B),
                            Color(0xFF10B981),
                            Color(0xFF0EA5E9),
                            Color(0xFF8B5CF6),
                          ],
                        ),
                  color: isCustomColor ? selectedColor : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.colorize_rounded,
                      size: 13.5,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isCustomColor ? normalizedSelected : 'Chọn mọi màu',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8.5,
          runSpacing: 8.5,
          children: [
            ...kVibrantHexColors.map((hex) {
              final active = normalizedSelected == hex.toUpperCase();
              final color = colorFromHex(hex);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(hex);
                },
                child: AnimatedScale(
                  scale: active ? 1.12 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: active
                          ? Border.all(
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              width: 2.5,
                            )
                          : Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                              width: 1,
                            ),
                      boxShadow: active
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.58),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: active
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                ),
              );
            }),
            // Ô cầu vồng mở bộ chọn 16 triệu màu trực tiếp trên hàng chấm màu
            GestureDetector(
              onTap: () async {
                HapticFeedback.selectionClick();
                final picked = await showFullSpectrumColorPicker(
                  context,
                  initialHex: selectedHex,
                );
                if (picked != null && picked.isNotEmpty) {
                  onChanged(picked);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isCustomColor
                      ? null
                      // unslop-anything-ignore slop-gradient (vòng màu quang phổ HSV)
                      : const SweepGradient(
                          colors: [
                            Color(0xFFFF0000),
                            Color(0xFFFFFF00),
                            Color(0xFF00FF00),
                            Color(0xFF00FFFF),
                            Color(0xFF0000FF),
                            Color(0xFFFF00FF),
                            Color(0xFFFF0000),
                          ],
                        ),
                  color: isCustomColor ? selectedColor : null,
                  border: Border.all(
                    color: isCustomColor
                        ? (isDark ? Colors.white : const Color(0xFF0F172A))
                        : Colors.white.withValues(alpha: 0.5),
                    width: isCustomColor ? 2.5 : 1.2,
                  ),
                ),
                child: Icon(
                  isCustomColor ? Icons.check_rounded : Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FullSpectrumColorDialog extends StatefulWidget {
  const _FullSpectrumColorDialog({required this.initialHex});

  final String initialHex;

  @override
  State<_FullSpectrumColorDialog> createState() =>
      _FullSpectrumColorDialogState();
}

class _FullSpectrumColorDialogState extends State<_FullSpectrumColorDialog> {
  late HSVColor _hsv;
  late TextEditingController _hexCtrl;
  bool _hexError = false;

  static const List<String> _extraTones = <String>[
    '#BAE6FD', '#7DD3FC', '#0284C7', '#1D4ED8', '#312E81',
    '#FBCFE8', '#F472B6', '#BE185D', '#DC2626', '#991B1B',
    '#FED7AA', '#FB923C', '#D97706', '#65A30D', '#15803D',
    '#99F6E4', '#0F766E', '#6D28D9', '#78350F', '#0F172A',
  ];

  @override
  void initState() {
    super.initState();
    final initialColor = colorFromHex(widget.initialHex);
    _hsv = HSVColor.fromColor(initialColor);
    _hexCtrl = TextEditingController(text: colorToHex(initialColor));
  }

  @override
  void dispose() {
    _hexCtrl.dispose();
    super.dispose();
  }

  void _updateHsv(HSVColor next) {
    setState(() {
      _hsv = next;
      _hexError = false;
      final hex = colorToHex(next.toColor());
      if (_hexCtrl.text.toUpperCase() != hex) {
        _hexCtrl.value = TextEditingValue(
          text: hex,
          selection: TextSelection.collapsed(offset: hex.length),
        );
      }
    });
  }

  void _onHexSubmitted(String raw) {
    final cleaned = raw.trim().replaceAll('#', '');
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) {
        setState(() {
          _hsv = HSVColor.fromColor(Color(parsed));
          _hexError = false;
        });
        return;
      }
    }
    setState(() => _hexError = cleaned.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _hsv.toColor();
    final currentHex = colorToHex(currentColor);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onCurrent =
        currentColor.computeLuminance() > 0.55 ? Colors.black87 : Colors.white;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: currentColor,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: isDark ? Colors.white24 : Colors.black12,
              ),
            ),
            child: Icon(Icons.palette_rounded, size: 18, color: onCurrent),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Chọn màu tự do',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
          ),
          Text(
            currentHex,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 320,
        // unslop-anything-ignore unvirtualized-list (hộp thoại chọn màu cố định)
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Khung phổ màu 2D Saturation × Brightness (giống công cụ chọn màu Web)
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  const height = 186.0;

                  void handlePos(Offset localPos) {
                    final s = (localPos.dx / width).clamp(0.0, 1.0);
                    final v = 1.0 - (localPos.dy / height).clamp(0.0, 1.0);
                    _updateHsv(_hsv.withSaturation(s).withValue(v));
                  }

                  return GestureDetector(
                    onPanDown: (d) => handlePos(d.localPosition),
                    onPanUpdate: (d) => handlePos(d.localPosition),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: width,
                        height: height,
                        child: CustomPaint(
                          painter: _SvSquarePainter(
                            hue: _hsv.hue,
                            saturation: _hsv.saturation,
                            value: _hsv.value,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 2. Thanh trượt cầu vồng Hue 0°..360°
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  const height = 26.0;

                  void handleHue(Offset localPos) {
                    final h = ((localPos.dx / width).clamp(0.0, 1.0)) * 360.0;
                    _updateHsv(_hsv.withHue(h == 360.0 ? 359.9 : h));
                  }

                  return GestureDetector(
                    onPanDown: (d) => handleHue(d.localPosition),
                    onPanUpdate: (d) => handleHue(d.localPosition),
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: CustomPaint(
                        painter: _HueSliderPainter(hue: _hsv.hue),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 3. Ô nhập mã HEX + ô xem trước màu thực
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: currentColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? Colors.white24 : Colors.black12,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: currentColor.withValues(alpha: 0.38),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _hexCtrl,
                      maxLength: 7,
                      autocorrect: false,
                      onChanged: _onHexSubmitted,
                      decoration: InputDecoration(
                        labelText: 'Mã màu HEX',
                        hintText: '#29B6F6',
                        counterText: '',
                        errorText: _hexError ? 'Mã gồm 6 ký tự 0-9, A-F' : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 4. Bảng màu mở rộng pastel / trầm / nổi bật
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: _extraTones.map((hex) {
                  final c = colorFromHex(hex);
                  final active = currentHex == hex;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _updateHsv(HSVColor.fromColor(c));
                    },
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active
                              ? (isDark ? Colors.white : Colors.black87)
                              : Colors.black12,
                          width: active ? 2.2 : 1,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, currentHex),
          style: FilledButton.styleFrom(
            backgroundColor: currentColor,
            foregroundColor: onCurrent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: Icon(Icons.check_rounded, size: 18, color: onCurrent),
          label: Text(
            'Dùng màu này',
            style: TextStyle(fontWeight: FontWeight.w800, color: onCurrent),
          ),
        ),
      ],
    );
  }
}

class _SvSquarePainter extends CustomPainter {
  const _SvSquarePainter({
    required this.hue,
    required this.saturation,
    required this.value,
  });

  final double hue;
  final double saturation;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final hueColor = HSVColor.fromAHSV(1.0, hue, 1.0, 1.0).toColor();

    final satPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.white, hueColor],
      ).createShader(rect);
    canvas.drawRect(rect, satPaint);

    final valPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black],
      ).createShader(rect);
    canvas.drawRect(rect, valPaint);

    final dx = (saturation * size.width).clamp(0.0, size.width);
    final dy = ((1.0 - value) * size.height).clamp(0.0, size.height);
    final center = Offset(dx, dy);

    canvas.drawCircle(
      center,
      9,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(covariant _SvSquarePainter oldDelegate) =>
      oldDelegate.hue != hue ||
      oldDelegate.saturation != saturation ||
      oldDelegate.value != value;
}

class _HueSliderPainter extends CustomPainter {
  const _HueSliderPainter({required this.hue});

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final trackRect = Rect.fromLTWH(0, 5, size.width, size.height - 10);
    final rrect = RRect.fromRectAndRadius(trackRect, const Radius.circular(99));

    final paint = Paint()
      // unslop-anything-ignore slop-gradient (thanh trượt dải sắc độ Hue 0-360)
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFF0000),
          Color(0xFFFFFF00),
          Color(0xFF00FF00),
          Color(0xFF00FFFF),
          Color(0xFF0000FF),
          Color(0xFFFF00FF),
          Color(0xFFFF0000),
        ],
      ).createShader(trackRect);
    canvas.drawRRect(rrect, paint);

    final thumbX = ((hue / 360.0) * size.width).clamp(10.0, size.width - 10.0);
    final center = Offset(thumbX, size.height / 2);
    final thumbColor = HSVColor.fromAHSV(1.0, hue, 1.0, 1.0).toColor();

    canvas.drawCircle(
      center,
      11.5,
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    canvas.drawCircle(center, 10, Paint()..color = Colors.white);
    canvas.drawCircle(center, 7.2, Paint()..color = thumbColor);
  }

  @override
  bool shouldRepaint(covariant _HueSliderPainter oldDelegate) =>
      oldDelegate.hue != hue;
}
