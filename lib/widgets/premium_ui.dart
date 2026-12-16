import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'rich_text_editor.dart';

/// ============================================================================
/// LIFELOG PREMIUM UI & MOTION SYSTEM (BABY BLUE EDITION — 60FPS GPU-FRIENDLY)
/// - KeyboardDismissWrapper: Chạm ra ngoài ô nhập chữ lập tức tắt con trỏ & đóng bàn phím,
///   ĐỒNG THỜI giữ nguyên thanh Copy / Cut / Paste / Select All (`TextFieldTapRegion`)!
/// - LifeLogBrandLogo: Biểu trưng LifeLog tông Baby Blue trong trẻo
/// - DepthCard, StaggeredFadeSlide, BouncyTap, PlusOneBurstButton, AnimatedCheckToggle,
///   AnimatedCountText, AnimatedAuroraBackdrop, XpCelebrationOverlay, showDetailInfoSheet
/// ============================================================================

/// Bọc toàn app để khi đang focus ô nhập liệu (`TextField` / `TextFormField`),
/// chạm ra khoảng trống bên ngoài sẽ lập tức mất con trỏ & đóng bàn phím.
/// QUAN TRỌNG: Bỏ qua các điểm chạm thuộc `TextFieldTapRegion` (gồm chính ô nhập,
/// tay kéo bôi đen và thanh menu Copy/Cut/Paste/Chọn tất cả) và `SelectableText`
/// để người dùng luôn bôi đen & sao chép nội dung mượt mà 100%!
class KeyboardDismissWrapper extends StatelessWidget {
  const KeyboardDismissWrapper({super.key, required this.child});

  final Widget child;

  void _handlePointerDown(PointerDownEvent event) {
    final currentFocus = FocusManager.instance.primaryFocus;
    if (currentFocus == null || currentFocus.context == null) return;

    // 1. Chỉ xử lý unfocus khi focus hiện tại nằm trong EditableText (TextField / SelectableText)
    bool isTextInput = currentFocus.context!.widget is EditableText;
    BuildContext? fieldContext;
    currentFocus.context!.visitAncestorElements((el) {
      if (el.widget is EditableText) {
        isTextInput = true;
        fieldContext ??= el;
      }
      if (el.widget is TextField ||
          el.widget is TextFormField ||
          el.widget is SelectableText) {
        isTextInput = true;
        fieldContext = el;
        return false;
      }
      return true;
    });
    if (!isTextInput) return;
    fieldContext ??= currentFocus.context;

    // 2. Nếu điểm chạm nằm bên trong khung bao TextField / SelectableText -> giữ focus
    final renderObj = fieldContext?.findRenderObject();
    if (renderObj is RenderBox && renderObj.hasSize) {
      final topLeft = renderObj.localToGlobal(Offset.zero);
      final rect = topLeft & renderObj.size;
      if (rect.contains(event.position)) {
        return;
      }
    }

    // 3. Kiểm tra HitTest: nếu chạm vào thanh menu Copy/Cut/Paste/Select All
    //    (được Flutter bọc bằng TextFieldTapRegion với groupId == EditableText),
    //    hoặc chạm sang một ô EditableText khác -> KHÔNG unfocus để nút Copy hoạt động 100%!
    final hitResult = HitTestResult();
    WidgetsBinding.instance
        .hitTestInView(hitResult, event.position, event.viewId);
    for (final entry in hitResult.path) {
      final target = entry.target;
      if (target is RenderEditable) return;
      if (target is RenderTapRegion && target.groupId == EditableText) {
        return;
      }
    }

    // 4. Chạm ra khoảng trống ngoài khung nhập -> hủy focus & đóng bàn phím ngay!
    currentFocus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      child: child,
    );
  }
}

/// Logo thương hiệu LifeLog mới tông Baby Blue tươi sáng, tối giản.
class LifeLogBrandLogo extends StatelessWidget {
  const LifeLogBrandLogo({
    super.key,
    this.size = 36,
    this.borderRadius,
    this.showShadow = true,
  });

  final double size;
  final double? borderRadius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.30);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF38BDF8),
            Color(0xFF89CFF0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: size * 0.28,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _LifeLogMarkPainter(),
      ),
    );
  }
}

class _LifeLogMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.31, h * 0.26)
      ..lineTo(w * 0.31, h * 0.68)
      ..quadraticBezierTo(w * 0.31, h * 0.74, w * 0.37, h * 0.74)
      ..lineTo(w * 0.69, h * 0.74);

    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.115
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);

    final risePath = Path()
      ..moveTo(w * 0.48, h * 0.56)
      ..lineTo(w * 0.68, h * 0.36);

    final risePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(risePath, risePaint);

    final dotPaint = Paint()
      ..color = const Color(0xFFFEF08A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.69, h * 0.34), w * 0.085, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Popup xem chi tiết nội dung đầy đủ (chỉ đọc, hỗ trợ bôi đen copy & nút Sao chép 1 chạm).
Future<void> showDetailInfoSheet(
  BuildContext context, {
  required String headerTitle,
  required IconData headerIcon,
  required Color accent,
  String? badgeText,
  required String mainTitle,
  bool renderRichMainTitle = false,
  List<({IconData icon, String label, String value, Color? valueColor})>
      metaRows = const [],
  String? bodySectionTitle,
  String? bodyText,
  bool renderRichBody = false,
  Widget? extraBodyWidget,
  List<Widget> Function(BuildContext sheetCtx)? extraActionsBuilder,
  List<Widget> extraActions = const [],
  double? minHeightFactor,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final resolvedExtra =
          extraActionsBuilder != null ? extraActionsBuilder(ctx) : extraActions;
      final screenH = MediaQuery.of(ctx).size.height;
      final double minH =
          minHeightFactor != null ? screenH * minHeightFactor : 0.0;

      return Container(
        constraints: BoxConstraints(
          minHeight: minH,
          maxHeight: screenH * 0.88,
        ),
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 10, 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.12),
                    ),
                    child: Icon(headerIcon, color: accent, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headerTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (badgeText != null && badgeText.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            badgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              // unslop-anything-ignore unvirtualized-list (popup chi tiết có vài dòng metadata)
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : AppTheme.lightSubtleSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                        ),
                      ),
                      child: renderRichMainTitle
                          ? FormattedRichTextView(
                              text: mainTitle,
                              accent: accent,
                              selectable: true,
                              baseStyle: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                height: 1.45,
                                color: Color.lerp(
                                  isDark
                                      ? const Color(0xFFF1F5F9)
                                      : const Color(0xFF0F172A),
                                  accent,
                                  isDark ? 0.30 : 0.34,
                                ),
                              ),
                            )
                          : SelectableText(
                              mainTitle,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                height: 1.45,
                                color: Color.lerp(
                                  isDark
                                      ? const Color(0xFFF1F5F9)
                                      : const Color(0xFF0F172A),
                                  accent,
                                  isDark ? 0.30 : 0.34,
                                ),
                              ),
                            ),
                    ),
                    if (metaRows.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              accent.withValues(alpha: isDark ? 0.12 : 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Column(
                          children: metaRows.asMap().entries.map((entry) {
                            final i = entry.key;
                            final row = entry.value;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: i < metaRows.length - 1 ? 8 : 0,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    row.icon,
                                    size: 16,
                                    color: row.valueColor ?? accent,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${row.label}: ',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      row.value,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: row.valueColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                    if (bodyText != null && bodyText.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      if (bodySectionTitle != null) ...[
                        Text(
                          bodySectionTitle,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      Container(
                        constraints: minHeightFactor != null
                            ? const BoxConstraints(minHeight: 112)
                            : null,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder,
                          ),
                        ),
                        child: renderRichBody
                            ? FormattedRichTextView(
                                text: bodyText.trim(),
                                accent: accent,
                                selectable: true,
                                baseStyle: TextStyle(
                                  fontSize: 14,
                                  height: 1.58,
                                  color: Color.lerp(
                                    isDark
                                        ? const Color(0xFFF1F5F9)
                                        : const Color(0xFF0F172A),
                                    accent,
                                    isDark ? 0.22 : 0.26,
                                  ),
                                ),
                              )
                            : SelectableText(
                                bodyText.trim(),
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.58,
                                  color: Color.lerp(
                                    isDark
                                        ? const Color(0xFFF1F5F9)
                                        : const Color(0xFF0F172A),
                                    accent,
                                    isDark ? 0.22 : 0.26,
                                  ),
                                ),
                              ),
                      ),
                    ],
                    if (extraBodyWidget != null) ...[
                      const SizedBox(height: 14),
                      extraBodyWidget,
                    ],
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...resolvedExtra,
                        SizedBox(
                          width: resolvedExtra.isEmpty ? double.infinity : null,
                          child: FilledButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: FilledButton.styleFrom(
                              backgroundColor: isDark
                                  ? const Color(0xFF1F3040)
                                  : const Color(0xFFE2EFF7),
                              foregroundColor: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text(
                              'Đóng',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Thẻ giao diện cao cấp có chiều sâu ánh sáng, bóng đổ mềm và viền Baby Blue tinh tế.
class DepthCard extends StatelessWidget {
  const DepthCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.accentGlow,
    this.borderColor,
    this.onTap,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? accentGlow;
  final Color? borderColor;
  final VoidCallback? onTap;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [
              const Color(0xFF14202C),
              const Color(0xFF101922),
            ]
          : [
              Colors.white,
              const Color(0xFFFAFDFF),
            ],
    );

    final effectiveBorder = borderColor ??
        (accentGlow != null
            ? accentGlow!.withValues(alpha: isDark ? 0.28 : 0.22)
            : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder));

    Widget content = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: gradient ?? defaultGradient,
        border: Border.all(color: effectiveBorder, width: 1),
        boxShadow: AppTheme.cardShadows(
          isDark: isDark,
          tint: accentGlow,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: [
            if (accentGlow != null)
              Positioned(
                top: -42,
                right: -36,
                child: IgnorePointer(
                  child: Container(
                    width: 126,
                    height: 126,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accentGlow!.withValues(alpha: isDark ? 0.14 : 0.09),
                          accentGlow!.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );

    if (onTap != null) {
      content = BouncyTap(
        onTap: onTap,
        scaleDown: 0.98,
        child: content,
      );
    }

    return content;
  }
}

/// Hiệu ứng xuất hiện trượt nhẹ từ dưới lên + rõ dần theo thứ tự (staggered).
class StaggeredFadeSlide extends StatefulWidget {
  const StaggeredFadeSlide({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 14,
    this.duration = const Duration(milliseconds: 420),
  });

  final Widget child;
  final int index;
  final double offsetY;
  final Duration duration;

  @override
  State<StaggeredFadeSlide> createState() => _StaggeredFadeSlideState();
}

class _StaggeredFadeSlideState extends State<StaggeredFadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _slide;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween<double>(begin: widget.offsetY, end: 0.0).animate(curved);

    final delayMs = math.min(widget.index * 50, 300);
    if (delayMs <= 0) {
      _ctrl.forward();
    } else {
      _delayTimer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        if (_ctrl.isCompleted) return child!;
        return Opacity(
          opacity: _fade.value,
          child: Transform.translate(
            offset: Offset(0, _slide.value),
            child: child,
          ),
        );
      },
    );
  }
}

/// Wrapper đàn hồi nảy mượt khi chạm.
class BouncyTap extends StatefulWidget {
  const BouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.94,
    this.enableHaptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;
  final bool enableHaptic;

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _scale = Tween<double>(begin: 1.0, end: widget.scaleDown).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: Curves.easeOutQuad,
        reverseCurve: Curves.easeOutBack,
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    _ctrl.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    _ctrl.reverse();
  }

  void _handleTapCancel() {
    if (widget.onTap == null) return;
    _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.enableHaptic) {
                HapticFeedback.selectionClick();
              }
              widget.onTap!();
            },
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}

/// Nút bấm `+1` chuyên biệt có hiệu ứng nảy đàn hồi + pháo sáng hạt (radial burst) 60fps.
class PlusOneBurstButton extends StatefulWidget {
  const PlusOneBurstButton({
    super.key,
    required this.accent,
    required this.isBusy,
    required this.onPressed,
  });

  final Color accent;
  final bool isBusy;
  final Future<void> Function() onPressed;

  @override
  State<PlusOneBurstButton> createState() => _PlusOneBurstButtonState();
}

class _PlusOneBurstButtonState extends State<PlusOneBurstButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstCtrl;

  @override
  void initState() {
    super.initState();
    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
  }

  @override
  void dispose() {
    _burstCtrl.dispose();
    super.dispose();
  }

  Future<void> _trigger() async {
    if (widget.isBusy) return;
    _burstCtrl.forward(from: 0);
    await widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final darker =
        Color.lerp(widget.accent, Colors.black, 0.14) ?? widget.accent;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _burstCtrl,
        builder: (context, child) {
          final t = _burstCtrl.value;
          double scale = 1.0;
          if (_burstCtrl.isAnimating) {
            if (t < 0.22) {
              scale = 1.0 - (t / 0.22) * 0.12;
            } else if (t < 0.55) {
              scale = 0.88 + ((t - 0.22) / 0.33) * 0.22;
            } else {
              scale = 1.10 - ((t - 0.55) / 0.45) * 0.10;
            }
          }

          return CustomPaint(
            foregroundPainter: _burstCtrl.isAnimating
                ? _SparkleBurstPainter(progress: t, color: widget.accent)
                : null,
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          );
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.isBusy ? null : _trigger,
            borderRadius: BorderRadius.circular(15),
            child: Ink(
              width: 56,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: LinearGradient(
                  colors: [widget.accent, darker],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: widget.isBusy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          Text(
                            '1',
                            style: AppTheme.monoStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SparkleBurstPainter extends CustomPainter {
  _SparkleBurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = Offset(size.width / 2, size.height / 2);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final easeOut = Curves.easeOutCubic.transform(progress);

    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.45 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * fade;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: size.width + 26 * easeOut,
          height: size.height + 26 * easeOut,
        ),
        const Radius.circular(20),
      ),
      ringPaint,
    );

    const int count = 8;
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final baseRadius = math.max(size.width, size.height) * 0.42;
    final travel = 22.0 * easeOut;

    for (int i = 0; i < count; i++) {
      final angle = (i * 2 * math.pi / count) - math.pi / 8;
      final dist = baseRadius + travel;
      final pos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist,
      );
      dotPaint.color = (i.isEven ? color : const Color(0xFFFBBF24))
          .withValues(alpha: 0.9 * fade);
      canvas.drawCircle(pos, 3.2 * fade + 0.6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleBurstPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// Nút tick hoàn thành công việc / mục tiêu (chỉ bấm đúng vòng tròn này mới hoàn thành!).
class AnimatedCheckToggle extends StatefulWidget {
  const AnimatedCheckToggle({
    super.key,
    required this.isCompleted,
    required this.onTap,
    this.activeColor = AppTheme.accentEmerald,
    this.uncheckedColor,
    this.size = 23,
  });

  final bool isCompleted;
  final VoidCallback onTap;
  final Color activeColor;
  final Color? uncheckedColor;
  final double size;

  @override
  State<AnimatedCheckToggle> createState() => _AnimatedCheckToggleState();
}

class _AnimatedCheckToggleState extends State<AnimatedCheckToggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popCtrl;

  @override
  void initState() {
    super.initState();
    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedCheckToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isCompleted && widget.isCompleted) {
      _popCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _popCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final idleColor = widget.uncheckedColor ?? Colors.grey.shade400;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: AnimatedBuilder(
          animation: _popCtrl,
          builder: (context, child) {
            final t = _popCtrl.value;
            final bounce = _popCtrl.isAnimating
                ? 1.0 + math.sin(t * math.pi) * 0.26
                : 1.0;
            return CustomPaint(
              foregroundPainter: _popCtrl.isAnimating
                  ? _SparkleBurstPainter(progress: t, color: widget.activeColor)
                  : null,
              child: Transform.scale(
                scale: bounce,
                child: child,
              ),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: widget.isCompleted
                  ? LinearGradient(
                      colors: [
                        widget.activeColor,
                        Color.lerp(
                          widget.activeColor,
                          AppTheme.babyBlueMid,
                          0.28,
                        )!,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              border: widget.isCompleted
                  ? null
                  : Border.all(color: idleColor, width: 1.9),
              boxShadow: widget.isCompleted
                  ? [
                      BoxShadow(
                        color: widget.activeColor.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: widget.isCompleted
                ? Icon(
                    Icons.check_rounded,
                    size: widget.size * 0.66,
                    color: Colors.white,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Hiển thị con số chuyển động tăng/giảm mượt mà (XP, Streak, KPI, Đếm ngày).
class AnimatedCountText extends StatelessWidget {
  const AnimatedCountText({
    super.key,
    required this.value,
    required this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 520),
  });

  final int value;
  final TextStyle style;
  final String prefix;
  final String suffix;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedVal, _) {
        return Text(
          '$prefix${animatedVal.round()}$suffix',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }
}

/// Nền ánh sáng đám mây Baby Blue dịu nhẹ chuyển động êm (60fps).
class AnimatedAuroraBackdrop extends StatefulWidget {
  const AnimatedAuroraBackdrop({
    super.key,
    required this.isDark,
    this.intensity = 1.0,
  });

  final bool isDark;
  final double intensity;

  @override
  State<AnimatedAuroraBackdrop> createState() => _AnimatedAuroraBackdropState();
}

class _AnimatedAuroraBackdropState extends State<AnimatedAuroraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            return CustomPaint(
              size: Size.infinite,
              painter: _AuroraMeshPainter(
                t: _ctrl.value,
                isDark: widget.isDark,
                intensity: widget.intensity,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AuroraMeshPainter extends CustomPainter {
  _AuroraMeshPainter({
    required this.t,
    required this.isDark,
    required this.intensity,
  });

  final double t;
  final bool isDark;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final alphaBase = (isDark ? 0.16 : 0.24) * intensity;

    void drawOrb(Offset center, double radius, Color color, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(rect);
      canvas.drawCircle(center, radius, paint);
    }

    final dx1 = size.width * (0.14 + 0.14 * t);
    final dy1 = size.height * (0.06 + 0.06 * math.sin(t * math.pi));
    drawOrb(
      Offset(dx1, dy1),
      size.width * 0.65,
      AppTheme.babyBlueMid,
      alphaBase,
    );

    final dx2 = size.width * (0.86 - 0.14 * t);
    final dy2 = size.height * (0.18 + 0.08 * t);
    drawOrb(
      Offset(dx2, dy2),
      size.width * 0.56,
      const Color(0xFFFDE68A), // Ánh nắng vàng ấm dịu
      alphaBase * 0.65,
    );

    final dx3 = size.width * (0.72 - 0.16 * (1 - t));
    final dy3 = size.height * (0.86 - 0.08 * t);
    drawOrb(
      Offset(dx3, dy3),
      size.width * 0.60,
      const Color(0xFF6EE7B7), // Sắc xanh bạc hà tươi tắn
      alphaBase * 0.50,
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraMeshPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.isDark != isDark ||
        oldDelegate.intensity != intensity;
  }
}

/// Viên nang thông báo bay mượt ở phía trên màn hình.
class XpCelebrationOverlay {
  static OverlayEntry? _currentEntry;
  static Timer? _dismissTimer;

  static void show(
    BuildContext context, {
    required String message,
    Color accent = AppTheme.primaryDeep,
  }) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    _dismissTimer?.cancel();
    _currentEntry?.remove();
    _currentEntry = null;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _FloatingXpCapsule(
        message: message,
        accent: accent,
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);

    _dismissTimer = Timer(const Duration(milliseconds: 2200), () {
      if (_currentEntry == entry) {
        entry.remove();
        _currentEntry = null;
      }
    });
  }
}

class _FloatingXpCapsule extends StatefulWidget {
  const _FloatingXpCapsule({
    required this.message,
    required this.accent,
  });

  final String message;
  final Color accent;

  @override
  State<_FloatingXpCapsule> createState() => _FloatingXpCapsuleState();
}

class _FloatingXpCapsuleState extends State<_FloatingXpCapsule>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _slideY;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();

    _scale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _slideY = Tween<double>(begin: -24.0, end: 0.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.65)),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top + 60;
    final darker = Color.lerp(widget.accent, const Color(0xFF0A1118), 0.22) ??
        widget.accent;

    return Positioned(
      top: topPad,
      left: 20,
      right: 20,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, child) => Opacity(
              opacity: _opacity.value,
              child: Transform.translate(
                offset: Offset(0, _slideY.value),
                child: Transform.scale(
                  scale: _scale.value,
                  child: child,
                ),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 360),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: LinearGradient(
                    colors: [widget.accent, darker],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.20),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.sansFontFamily,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
