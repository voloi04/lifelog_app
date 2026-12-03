import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/gamification_model.dart';
import '../services/device_bridge_service.dart';
import '../services/sound_feedback_service.dart';
import 'premium_ui.dart';
import 'xp_streak_card.dart';

enum CelebrationType { levelUp, rankTierUp, streakMilestone }

/// Các cột mốc Streak đáng nhớ sẽ tự động mở màn hình ăn mừng.
const Set<int> kStreakCelebrationMilestones = <int>{
  3,
  7,
  14,
  30,
  60,
  100,
  365,
};

class CelebrationEvent {
  const CelebrationEvent({
    required this.type,
    required this.level,
    required this.rankTitle,
    required this.streak,
  });

  final CelebrationType type;
  final int level;
  final String rankTitle;
  final int streak;

  /// Mức độ lộng lẫy của hiệu ứng ăn mừng (1..8) — cấp bậc hoặc mốc Streak càng cao càng rực rỡ!
  int get visualGrandeurTier {
    if (type == CelebrationType.streakMilestone) {
      if (streak >= 365) return 8;
      if (streak >= 100) return 7;
      if (streak >= 60) return 6;
      if (streak >= 30) return 5;
      if (streak >= 14) return 4;
      if (streak >= 7) return 3;
      return 2;
    }
    return RankTierVisual.forLevel(level).tierNumber;
  }
}

/// Theo dõi cột mốc Level / Bậc Danh hiệu / Chuỗi Streak đã ăn mừng theo từng tài khoản
/// để chỉ bật ăn mừng đúng thời điểm vừa vượt mốc (không làm phiền khi mở app lần đầu).
class CelebrationTracker {
  CelebrationTracker._();

  static String _levelKey(String uid) => 'lifelog_celebrate_lv_$uid';
  static String _streakKey(String uid) => 'lifelog_celebrate_streak_$uid';

  static Future<CelebrationEvent?> evaluate({
    required String uid,
    required GamificationSummary summary,
  }) async {
    if (uid.trim().isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final lastLv = prefs.getInt(_levelKey(uid));
    final lastStreak = prefs.getInt(_streakKey(uid));

    if (lastLv == null) {
      await prefs.setInt(_levelKey(uid), summary.level);
      await prefs.setInt(_streakKey(uid), summary.currentStreak);
      return null;
    }

    if (summary.level > lastLv) {
      final oldTier = RankTierVisual.forLevel(lastLv).tierNumber;
      final newTier = RankTierVisual.forLevel(summary.level).tierNumber;
      await prefs.setInt(_levelKey(uid), summary.level);
      if (summary.currentStreak > (lastStreak ?? 0)) {
        await prefs.setInt(_streakKey(uid), summary.currentStreak);
      }
      return CelebrationEvent(
        type: newTier > oldTier
            ? CelebrationType.rankTierUp
            : CelebrationType.levelUp,
        level: summary.level,
        rankTitle: summary.rankTitle,
        streak: summary.currentStreak,
      );
    }

    final prevStreak = lastStreak ?? 0;
    if (summary.currentStreak != prevStreak) {
      await prefs.setInt(_streakKey(uid), summary.currentStreak);
    }
    if (summary.currentStreak > prevStreak) {
      final crossed = kStreakCelebrationMilestones
          .where((m) => m > prevStreak && m <= summary.currentStreak)
          .toList()
        ..sort();
      if (crossed.isNotEmpty) {
        return CelebrationEvent(
          type: CelebrationType.streakMilestone,
          level: summary.level,
          rankTitle: summary.rankTitle,
          streak: crossed.last,
        );
      }
    }

    return null;
  }
}

/// Hiển thị màn hình ăn mừng pháo giấy cao cấp theo cấp bậc (càng lên bậc cao
/// pháo giấy, tia sáng hào quang, vòng kim loại & hiệu ứng càng lộng lẫy!),
/// kèm nút lưu ảnh kỷ niệm 3x HD & chia sẻ khoe bạn bè.
Future<void> showCelebrationModal(
  BuildContext context, {
  required CelebrationEvent event,
  required String displayName,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Đóng ăn mừng',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, _, _) => _CelebrationModalContent(
      event: event,
      displayName: displayName,
    ),
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.84, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _CelebrationModalContent extends StatefulWidget {
  const _CelebrationModalContent({
    required this.event,
    required this.displayName,
  });

  final CelebrationEvent event;
  final String displayName;

  @override
  State<_CelebrationModalContent> createState() =>
      _CelebrationModalContentState();
}

class _CelebrationModalContentState extends State<_CelebrationModalContent>
    with TickerProviderStateMixin {
  final GlobalKey _posterKey = GlobalKey();
  late final AnimationController _confettiCtrl;
  late final AnimationController _auraCtrl;
  late final List<_ConfettiParticle> _particles;
  late final int _grandeur;
  bool _saving = false;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _grandeur = widget.event.visualGrandeurTier.clamp(1, 8);
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2400 + _grandeur * 140),
    );
    _auraCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );

    final tier = RankTierVisual.forLevel(widget.event.level);
    final isStreak = widget.event.type == CelebrationType.streakMilestone;
    final rng = math.Random(widget.event.level * 41 + widget.event.streak * 19);

    final palette = <Color>[
      if (isStreak) ...const [
        AppTheme.streakDuoYellow,
        AppTheme.streakDuoOrange,
        AppTheme.streakDuoRedOrange,
        Color(0xFFFDE047),
        Colors.white,
      ] else ...[
        ...tier.auraColors,
        ...tier.badgeColors,
        AppTheme.aquaSplash,
        AppTheme.cutePink,
        if (_grandeur >= 6) const Color(0xFFFDE047),
        Colors.white,
      ],
    ];

    // Số hạt pháo giấy & ngôi sao tăng theo cấp bậc: 44 (Bậc I) -> 108 (Bậc VIII)!
    final particleCount = 36 + _grandeur * 9;
    _particles = List<_ConfettiParticle>.generate(particleCount, (i) {
      final secondWave = i >= particleCount ~/ 2;
      final shapeKind = _grandeur >= 5
          ? i % 4 // ribbon, circle, 4-point star, diamond
          : i % 3; // ribbon, circle, star
      return _ConfettiParticle(
        startX: 0.08 + rng.nextDouble() * 0.84,
        driftX: (rng.nextDouble() - 0.5) * (0.48 + _grandeur * 0.03),
        speed: 0.52 + rng.nextDouble() * 0.78,
        size: (5.2 + rng.nextDouble() * 6.0) * (1.0 + _grandeur * 0.03),
        rotation: rng.nextDouble() * math.pi * 2,
        spin: (rng.nextDouble() - 0.5) * 11,
        delay: (secondWave ? 0.16 : 0.0) + rng.nextDouble() * 0.22,
        color: palette[i % palette.length],
        shapeKind: shapeKind,
      );
    });

    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest) {
      _confettiCtrl.forward();
      _auraCtrl.repeat();
      HapticFeedback.heavyImpact();
      SoundFeedbackService.instance.playLevelUp();
    } else {
      _confettiCtrl.value = 0.42;
      _auraCtrl.value = 0.30;
    }
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _auraCtrl.dispose();
    super.dispose();
  }

  Future<Uint8List?> _capturePosterPng() async {
    try {
      final boundary =
          _posterKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> _savePoster() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final bytes = await _capturePosterPng();
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) {
        XpCelebrationOverlay.show(
          context,
          message: 'Không thể tạo ảnh kỷ niệm lúc này.',
          accent: AppTheme.accentCoral,
        );
        return;
      }
      final tag = widget.event.type == CelebrationType.streakMilestone
          ? 'lifelog_streak_${widget.event.streak}'
          : 'lifelog_level_${widget.event.level}';
      final saved = await DeviceBridgeService.instance.saveMediaToDevice(
        bytes: bytes,
        baseName: tag,
        isVideoHint: false,
      );
      if (!mounted) return;
      SoundFeedbackService.instance.playTing();
      XpCelebrationOverlay.show(
        context,
        message: saved != null
            ? 'Đã lưu ảnh khoe bạn bè vào $saved!'
            : 'Đã lưu ảnh thành tích!',
        accent: AppTheme.aquaSplashDeep,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sharePoster() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await _capturePosterPng();
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) return;
      final caption = widget.event.type == CelebrationType.streakMilestone
          ? 'Mình vừa chạm mốc ${widget.event.streak} ngày liên tiếp giữ kỷ luật trên LifeLog!'
          : 'Mình vừa lên LV.${widget.event.level} (${widget.event.rankTitle}) trên LifeLog!';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'lifelog_milestone.png',
            ),
          ],
          text: caption,
        ),
      );
    } catch (_) {
      if (mounted) {
        XpCelebrationOverlay.show(
          context,
          message: 'Hãy dùng nút Lưu ảnh khoe để giữ lại thẻ thành tích này nhé!',
          accent: AppTheme.aquaSplashDeep,
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  List<Color> _resolvePosterBackground(RankTierVisual tier, bool isStreak) {
    if (isStreak) {
      if (_grandeur >= 7) {
        return const [Color(0xFF2B081B), Color(0xFF7C1D15), Color(0xFF451A03)];
      }
      return const [Color(0xFF2B0E0A), Color(0xFF661E0F), Color(0xFF2E120B)];
    }
    if (tier.usesDarkLuxurySurface) return tier.darkSurfaceColors;
    return [
      Color.lerp(const Color(0xFF0D1B2E), tier.accentColor, 0.34)!,
      Color.lerp(const Color(0xFF14243D), tier.auraColors.first, 0.24)!,
      const Color(0xFF0B1424),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ev = widget.event;
    final tier = RankTierVisual.forLevel(ev.level);
    final isStreak = ev.type == CelebrationType.streakMilestone;
    final isRankUp = ev.type == CelebrationType.rankTierUp;
    final todayDisplay = AppDateUtils.formatVn(AppDateUtils.todayIso());
    final cleanName = widget.displayName.trim().isEmpty
        ? 'Bạn'
        : widget.displayName.trim();

    final posterBg = _resolvePosterBackground(tier, isStreak);
    final Color borderColor = isStreak
        ? AppTheme.streakDuoYellow
        : (_grandeur >= 7
            ? const Color(0xFFFDE047)
            : tier.auraColors.first);
    final Color primaryAccent = isStreak
        ? AppTheme.streakDuoOrange
        : tier.accentColor;

    final String kicker = isStreak
        ? 'CỘT MỐC CHUỖI KỶ LUẬT'
        : (isRankUp ? 'THĂNG HẠNG DANH HIỆU MỚI' : 'CHÚC MỪNG LÊN CẤP MỚI');
    final String headline = isStreak ? '${ev.streak} NGÀY' : 'LV.${ev.level}';
    final String subTitle =
        isStreak ? 'Giữ vững ngọn lửa liên tiếp' : ev.rankTitle;
    final String encouragingLine = isStreak
        ? 'Kỷ luật nhỏ mỗi ngày tạo nên phiên bản rực rỡ nhất của $cleanName.'
        : (isRankUp
            ? 'Khung danh hiệu ${tier.shortTag} đã chính thức mở khóa cho $cleanName!'
            : 'Mỗi ngày đều đặn đều giúp $cleanName tiến xa hơn một bước vững chắc.');

    // Số sao huy chương đỉnh thẻ tỷ lệ thuận với cấp bậc (1..5 sao)
    final starCount = (_grandeur / 2).ceil().clamp(1, 5);

    return Stack(
      children: [
        // Lớp pháo giấy + ngôi sao + kim cương 60fps toàn màn hình
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _confettiCtrl,
              builder: (_, _) => CustomPaint(
                painter: _ConfettiPainter(
                  progress: _confettiCtrl.value,
                  particles: _particles,
                ),
              ),
            ),
          ),
        ),
        Center(
          // unslop-anything-ignore unvirtualized-list (single RepaintBoundary poster card with at most 5 star icons)
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Material(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Thẻ thành tích có hào quang xoay, tia sáng & viền kim loại theo cấp bậc
                    RepaintBoundary(
                      key: _posterKey,
                      child: Container(
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          // unslop-anything-ignore slop-gradient (Intentional celebratory milestone poster scaling with rank tier)
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: posterBg,
                          ),
                          border: Border.all(
                            color: borderColor.withValues(
                              alpha: _grandeur >= 6 ? 0.92 : 0.72,
                            ),
                            width: _grandeur >= 7
                                ? 3.0
                                : (_grandeur >= 4 ? 2.4 : 1.9),
                          ),
                          boxShadow: [
                            // unslop-anything-ignore glow-shadow (Intentional rank-scaled milestone glow requested by user)
                            BoxShadow(
                              color: primaryAccent.withValues(
                                alpha: 0.28 + _grandeur * 0.035,
                              ),
                              blurRadius: 22 + _grandeur * 3.0,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Hào quang tia sáng quay tròn phía sau huy hiệu — càng lên bậc cao càng dày & rực
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _auraCtrl,
                                builder: (_, _) => CustomPaint(
                                  painter: _CelebrationAuraPainter(
                                    phase: _auraCtrl.value,
                                    grandeur: _grandeur,
                                    rayColor: borderColor,
                                    secondaryColor: primaryAccent,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 16, 20, 15),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Kicker pill + hàng sao cấp bậc
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color:
                                            borderColor.withValues(alpha: 0.62),
                                      ),
                                    ),
                                    child: Text(
                                      kicker,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.8,
                                        color: isStreak
                                            ? AppTheme.streakDuoYellow
                                            : tier.accentLightText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                      starCount,
                                      (idx) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        child: Icon(
                                          Icons.star_rounded,
                                          size: idx == starCount ~/ 2 &&
                                                  starCount >= 3
                                              ? 17
                                              : 13.5,
                                          color: borderColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Huy hiệu tròn đa tầng (1 / 2 / 3 vòng kim loại theo bậc!)
                                  AnimatedBuilder(
                                    animation: _auraCtrl,
                                    builder: (_, child) {
                                      final pulse = 1.0 +
                                          0.035 *
                                              math.sin(
                                                _auraCtrl.value * math.pi * 2,
                                              );
                                      return Transform.scale(
                                        scale: pulse,
                                        child: child,
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.all(
                                        _grandeur >= 6 ? 6 : 3.5,
                                      ),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: _grandeur >= 4
                                            ? Border.all(
                                                color: borderColor.withValues(
                                                  alpha: 0.55,
                                                ),
                                                width: _grandeur >= 7 ? 2.2 : 1.4,
                                              )
                                            : null,
                                      ),
                                      child: Container(
                                        width: 76,
                                        height: 76,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          // unslop-anything-ignore slop-gradient (Intentional rank/streak emblem crest)
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: isStreak
                                                ? const [
                                                    AppTheme.streakDuoYellow,
                                                    AppTheme.streakDuoOrange,
                                                    AppTheme.streakDuoRedOrange,
                                                  ]
                                                : tier.badgeColors,
                                          ),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                            width: 2.6,
                                          ),
                                          boxShadow: [
                                            // unslop-anything-ignore glow-shadow (Intentional crest halo)
                                            BoxShadow(
                                              color: borderColor.withValues(
                                                alpha: 0.50,
                                              ),
                                              blurRadius: 16,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          isStreak
                                              ? Icons
                                                  .local_fire_department_rounded
                                              : tier.badgeIcon,
                                          size: 38,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // Con số ấn tượng
                                  Text(
                                    headline,
                                    style: AppTheme.monoStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: -0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    subTitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w900,
                                      color: isStreak
                                          ? AppTheme.streakDuoYellow
                                          : tier.accentLightText,
                                    ),
                                  ),
                                  if (!isStreak) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      tier.shortTag,
                                      style: AppTheme.monoStyle(
                                        fontSize: 10.8,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            Colors.white.withValues(alpha: 0.72),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Text(
                                    encouragingLine,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.2,
                                      height: 1.42,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          Colors.white.withValues(alpha: 0.88),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Thanh chữ ký chủ sở hữu + ngày đạt mốc
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.14),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            cleanName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'LifeLog · $todayDisplay',
                                          style: AppTheme.monoStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white
                                                .withValues(alpha: 0.76),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Hàng nút Lưu ảnh + Chia sẻ
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _savePoster,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.aquaSplashDeep,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            icon: _saving
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.download_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                            label: const Text(
                              'Lưu ảnh khoe',
                              style: TextStyle(
                                fontSize: 12.8,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _sharing ? null : _sharePoster,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.share_rounded, size: 17),
                            label: const Text(
                              'Chia sẻ',
                              style: TextStyle(
                                fontSize: 12.8,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Tiếp tục hành trình',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tia sáng xoay hào quang & lấp lánh nền thẻ ăn mừng — càng lên bậc cao càng dày và lung linh.
class _CelebrationAuraPainter extends CustomPainter {
  const _CelebrationAuraPainter({
    required this.phase,
    required this.grandeur,
    required this.rayColor,
    required this.secondaryColor,
  });

  final double phase;
  final int grandeur;
  final Color rayColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.34);
    final maxR = size.width * (0.58 + grandeur * 0.03);

    // 1. Vòng tỏa sáng trung tâm
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          rayColor.withValues(alpha: 0.16 + grandeur * 0.022),
          secondaryColor.withValues(alpha: 0.08 + grandeur * 0.01),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawCircle(center, maxR, glowPaint);

    // 2. Các tia sáng xoay đều (8 tia ở Bậc I -> 22 tia ở Bậc VIII)
    final rayCount = 6 + grandeur * 2;
    final rot = phase * math.pi * 2;
    final rayPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          rayColor.withValues(alpha: 0.14 + grandeur * 0.015),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    final spread = math.pi / (rayCount * 2.4);
    for (int i = 0; i < rayCount; i++) {
      final a = rot + (i * 2 * math.pi / rayCount);
      final p = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(a - spread) * maxR,
          center.dy + math.sin(a - spread) * maxR,
        )
        ..lineTo(
          center.dx + math.cos(a + spread) * maxR,
          center.dy + math.sin(a + spread) * maxR,
        )
        ..close();
      canvas.drawPath(p, rayPaint);
    }

    // 3. Ngôi sao lấp lánh xung quanh huy hiệu (từ bậc 3 trở lên)
    if (grandeur >= 3) {
      final starPaint = Paint()..style = PaintingStyle.fill;
      final starTotal = 3 + grandeur;
      for (int i = 0; i < starTotal; i++) {
        final a = i * (2 * math.pi / starTotal) + 0.35;
        final dist = size.width * (0.28 + (i % 3) * 0.07);
        final pos = Offset(
          center.dx + math.cos(a) * dist,
          center.dy + math.sin(a) * dist * 0.72,
        );
        final twinkle = 0.4 + 0.6 * math.sin(rot * 2 + i * 1.4).abs();
        final r = (3.5 + (i % 2) * 2.5) * twinkle;
        starPaint.color =
            Colors.white.withValues(alpha: (0.45 + grandeur * 0.05) * twinkle);
        final sp = Path()
          ..moveTo(pos.dx, pos.dy - r)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx + r, pos.dy)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + r)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx - r, pos.dy)
          ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - r)
          ..close();
        canvas.drawPath(sp, starPaint);
      }
    }

    // 4. Dải gương sáng quét chéo sang trọng cho Bậc V trở lên
    if (grandeur >= 5) {
      final sheenX = -size.width * 0.4 + size.width * 1.8 * phase;
      final sheenPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.09),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromLTWH(sheenX, 0, size.width * 0.32, size.height),
        );
      canvas.save();
      canvas.skew(-0.24, 0);
      canvas.drawRect(
        Rect.fromLTWH(sheenX, 0, size.width * 0.32, size.height),
        sheenPaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationAuraPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.grandeur != grandeur;
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.startX,
    required this.driftX,
    required this.speed,
    required this.size,
    required this.rotation,
    required this.spin,
    required this.delay,
    required this.color,
    required this.shapeKind,
  });

  final double startX;
  final double driftX;
  final double speed;
  final double size;
  final double rotation;
  final double spin;
  final double delay;
  final Color color;
  final int shapeKind; // 0: ribbon, 1: circle, 2: star, 3: diamond
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.particles,
  });

  final double progress;
  final List<_ConfettiParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      final t = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final fade = t > 0.72 ? (1.0 - (t - 0.72) / 0.28).clamp(0.0, 1.0) : 1.0;
      paint.color = p.color.withValues(alpha: fade * 0.94);

      final x = (p.startX + p.driftX * t + math.sin(t * 7 + p.rotation) * 0.028) *
          size.width;
      final y = (-0.06 + t * (1.05 * p.speed + 0.28)) * size.height;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + p.spin * t);
      if (p.shapeKind == 1) {
        canvas.drawCircle(Offset.zero, p.size * 0.44, paint);
      } else if (p.shapeKind == 2) {
        final r = p.size * 0.65;
        final star = Path()
          ..moveTo(0, -r)
          ..quadraticBezierTo(0, 0, r, 0)
          ..quadraticBezierTo(0, 0, 0, r)
          ..quadraticBezierTo(0, 0, -r, 0)
          ..quadraticBezierTo(0, 0, 0, -r)
          ..close();
        canvas.drawPath(star, paint);
      } else if (p.shapeKind == 3) {
        final r = p.size * 0.56;
        final diamond = Path()
          ..moveTo(0, -r)
          ..lineTo(r * 0.7, 0)
          ..lineTo(0, r)
          ..lineTo(-r * 0.7, 0)
          ..close();
        canvas.drawPath(diamond, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.2,
              height: p.size * 0.54,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
