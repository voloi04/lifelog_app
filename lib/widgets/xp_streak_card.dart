import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/achievement_model.dart';
import '../models/gamification_model.dart';
import 'achievements_sheet.dart';
import 'premium_ui.dart';
import 'streak_calendar_sheet.dart';

/// Đặc tả thẩm mỹ cao cấp cho 8 bậc Danh hiệu RPG của LifeLog.
/// Mỗi bậc sở hữu chất liệu bề mặt, viền vát kim loại 2 lớp, họa tiết góc,
/// ánh sáng quét chéo & huy hiệu khiên riêng biệt — nổi bật nhất là bậc
/// **VII. Huyền thoại Kỷ luật (Tím Hoàng Gia)** và **VIII. Đấng Sáng Tạo Kỷ Nguyên (Tím Vũ Trụ & Vàng 24K)**.
class RankTierVisual {
  const RankTierVisual({
    required this.tierNumber,
    required this.romanNumeral,
    required this.title,
    required this.minLevel,
    required this.maxLevel,
    required this.badgeIcon,
    required this.badgeColors,
    required this.auraColors,
    required this.lightSurfaceColors,
    required this.darkSurfaceColors,
    required this.accentColor,
    required this.accentLightText,
    required this.auraIntensity,
    required this.borderWidth,
    required this.sparkleCount,
    required this.shortTag,
    this.usesDarkLuxurySurface = false,
    this.hasDiagonalSheen = false,
  });

  final int tierNumber;
  final String romanNumeral;
  final String title;
  final int minLevel;
  final int maxLevel;
  final IconData badgeIcon;
  final List<Color> badgeColors;
  final List<Color> auraColors;
  final List<Color> lightSurfaceColors;
  final List<Color> darkSurfaceColors;
  final Color accentColor;
  final Color accentLightText;

  /// Cường độ phát sáng hào quang (0.0 -> 1.0)
  final double auraIntensity;
  final double borderWidth;
  final int sparkleCount;
  final String shortTag;

  /// Các bậc Huyền thoại (VII) & Tối Thượng (VIII) dùng nền nhung tím sang trọng như thẻ danh hiệu cao cấp
  final bool usesDarkLuxurySurface;
  final bool hasDiagonalSheen;

  bool get hasAnimatedAura => tierNumber >= 2;
  bool get isLegendary => tierNumber >= 7;

  static const List<RankTierVisual> allTiers = <RankTierVisual>[
    // Bậc I: Tân binh Khởi hành — Bạc Băng Baby Blue thanh thoát
    RankTierVisual(
      tierNumber: 1,
      romanNumeral: 'I',
      title: 'Tân binh Khởi hành',
      minLevel: 1,
      maxLevel: 6,
      badgeIcon: Icons.explore_rounded,
      badgeColors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
      auraColors: [Color(0xFFBAE6FD), Color(0xFF38BDF8), Color(0xFF0EA5E9)],
      lightSurfaceColors: [Color(0xFFFFFFFF), Color(0xFFF2FAFF)],
      darkSurfaceColors: [Color(0xFF13202D), Color(0xFF0F1923)],
      accentColor: AppTheme.primaryDeep,
      accentLightText: Color(0xFF7DD3FC),
      auraIntensity: 0.18,
      borderWidth: 1.4,
      sparkleCount: 0,
      shortTag: 'Bậc I · Khởi Hành',
    ),
    // Bậc II: Người Kiến tạo — Pha Lê Aqua Splash 2027 (#85CED1)
    RankTierVisual(
      tierNumber: 2,
      romanNumeral: 'II',
      title: 'Người Kiến tạo',
      minLevel: 7,
      maxLevel: 15,
      badgeIcon: Icons.architecture_rounded,
      badgeColors: [Color(0xFF1A8D95), Color(0xFF85CED1)],
      auraColors: [Color(0xFF85CED1), Color(0xFF229BA3), Color(0xFFA7F3D0)],
      lightSurfaceColors: [Color(0xFFFFFFFF), Color(0xFFE7F9FA)],
      darkSurfaceColors: [Color(0xFF10242A), Color(0xFF0D1B22)],
      accentColor: AppTheme.aquaSplashDeep,
      accentLightText: Color(0xFF85CED1),
      auraIntensity: 0.34,
      borderWidth: 1.8,
      sparkleCount: 0,
      shortTag: 'Bậc II · Aqua Splash',
    ),
    // Bậc III: Chiến binh Kỷ luật — Ngọc Lục Bảo Ánh Kim
    RankTierVisual(
      tierNumber: 3,
      romanNumeral: 'III',
      title: 'Chiến binh Kỷ luật',
      minLevel: 16,
      maxLevel: 30,
      badgeIcon: Icons.shield_rounded,
      badgeColors: [Color(0xFF047857), Color(0xFF10B981), Color(0xFF34D399)],
      auraColors: [Color(0xFF6EE7B7), Color(0xFF059669), Color(0xFF85CED1)],
      lightSurfaceColors: [Color(0xFFFFFFFF), Color(0xFFECFDF5)],
      darkSurfaceColors: [Color(0xFF0D241E), Color(0xFF0B1A19)],
      accentColor: Color(0xFF059669),
      accentLightText: Color(0xFF6EE7B7),
      auraIntensity: 0.48,
      borderWidth: 2.0,
      sparkleCount: 2,
      shortTag: 'Bậc III · Ngọc Bích',
      hasDiagonalSheen: true,
    ),
    // Bậc IV: Chuyên gia Bền bỉ — Lam Ngọc Sapphire Băng Giá
    RankTierVisual(
      tierNumber: 4,
      romanNumeral: 'IV',
      title: 'Chuyên gia Bền bỉ',
      minLevel: 31,
      maxLevel: 49,
      badgeIcon: Icons.diamond_rounded,
      badgeColors: [Color(0xFF1D4ED8), Color(0xFF2563EB), Color(0xFF38BDF8)],
      auraColors: [Color(0xFF67E8F9), Color(0xFF3B82F6), Color(0xFF1D4ED8)],
      lightSurfaceColors: [Color(0xFFFFFFFF), Color(0xFFEFF6FF), Color(0xFFE0F2FE)],
      darkSurfaceColors: [Color(0xFF0F1D3A), Color(0xFF111A2E)],
      accentColor: Color(0xFF1D4ED8),
      accentLightText: Color(0xFF93C5FD),
      auraIntensity: 0.58,
      borderWidth: 2.2,
      sparkleCount: 3,
      shortTag: 'Bậc IV · Lam Ngọc',
      hasDiagonalSheen: true,
    ),
    // Bậc V: Bậc thầy LifeLog — Thạch Anh Hồng Sakura & Ánh Ngọc Trai
    RankTierVisual(
      tierNumber: 5,
      romanNumeral: 'V',
      title: 'Bậc thầy LifeLog',
      minLevel: 50,
      maxLevel: 69,
      badgeIcon: Icons.auto_awesome_rounded,
      badgeColors: [Color(0xFFBE185D), Color(0xFFEC4899), Color(0xFFF9A8D4)],
      auraColors: [Color(0xFFF9A8D4), Color(0xFFEC4899), Color(0xFFFDE68A)],
      lightSurfaceColors: [Color(0xFFFFFBFE), Color(0xFFFDF2F8), Color(0xFFFCE7F3)],
      darkSurfaceColors: [Color(0xFF281224), Color(0xFF1B1222)],
      accentColor: Color(0xFFDB2777),
      accentLightText: Color(0xFFF9A8D4),
      auraIntensity: 0.70,
      borderWidth: 2.4,
      sparkleCount: 4,
      shortTag: 'Bậc V · Thạch Anh Hồng',
      hasDiagonalSheen: true,
    ),
    // Bậc VI: Đại kiện tướng Thói quen — Hoàng Kim Mặt Trời (24K Brushed Gold)
    RankTierVisual(
      tierNumber: 6,
      romanNumeral: 'VI',
      title: 'Đại kiện tướng Thói quen',
      minLevel: 70,
      maxLevel: 89,
      badgeIcon: Icons.military_tech_rounded,
      badgeColors: [Color(0xFFB45309), Color(0xFFF59E0B), Color(0xFFFDE047)],
      auraColors: [Color(0xFFFEF08A), Color(0xFFF59E0B), Color(0xFFD97706), Color(0xFFFDE047)],
      lightSurfaceColors: [Color(0xFFFFFEF8), Color(0xFFFEF9E7), Color(0xFFFEF3C7)],
      darkSurfaceColors: [Color(0xFF271C0B), Color(0xFF1B140A)],
      accentColor: Color(0xFFB45309),
      accentLightText: Color(0xFFFDE047),
      auraIntensity: 0.80,
      borderWidth: 2.6,
      sparkleCount: 4,
      shortTag: 'Bậc VI · Hoàng Kim',
      hasDiagonalSheen: true,
    ),
    // Bậc VII: Huyền thoại Kỷ luật — TÍM HOÀNG GIA (ROYAL MYSTIC PURPLE) theo yêu cầu!
    RankTierVisual(
      tierNumber: 7,
      romanNumeral: 'VII',
      title: 'Huyền thoại Kỷ luật',
      minLevel: 90,
      maxLevel: 99,
      badgeIcon: Icons.workspace_premium_rounded,
      badgeColors: [Color(0xFF5B21B6), Color(0xFF9333EA), Color(0xFFD946EF)],
      auraColors: [
        Color(0xFFE879F9),
        Color(0xFFA855F7),
        Color(0xFF6D28D9),
        Color(0xFFC084FC),
      ],
      lightSurfaceColors: [Color(0xFF240B49), Color(0xFF3B1278), Color(0xFF200A42)],
      darkSurfaceColors: [Color(0xFF1D093B), Color(0xFF331068), Color(0xFF180732)],
      accentColor: Color(0xFFA855F7),
      accentLightText: Color(0xFFE9D5FF),
      auraIntensity: 0.94,
      borderWidth: 2.9,
      sparkleCount: 6,
      shortTag: 'Bậc VII · Huyền Thoại Tím',
      usesDarkLuxurySurface: true,
      hasDiagonalSheen: true,
    ),
    // Bậc VIII: Đấng Sáng Tạo Kỷ Nguyên (Lv 100 MAX) — TÍM VŨ TRỤ & VÀNG HOÀNG GIA 24K
    RankTierVisual(
      tierNumber: 8,
      romanNumeral: 'VIII',
      title: 'Đấng Sáng Tạo Kỷ Nguyên',
      minLevel: 100,
      maxLevel: 100,
      badgeIcon: Icons.emoji_events_rounded,
      badgeColors: [Color(0xFF4C1D95), Color(0xFF9333EA), Color(0xFFF59E0B)],
      auraColors: [
        Color(0xFFFDE047),
        Color(0xFFC084FC),
        Color(0xFF7C3AED),
        Color(0xFFF59E0B),
        Color(0xFF85CED1),
      ],
      lightSurfaceColors: [Color(0xFF160830), Color(0xFF2E1065), Color(0xFF241438)],
      darkSurfaceColors: [Color(0xFF120628), Color(0xFF280D58), Color(0xFF1D1030)],
      accentColor: Color(0xFFF59E0B),
      accentLightText: Color(0xFFFEF08A),
      auraIntensity: 1.0,
      borderWidth: 3.2,
      sparkleCount: 6,
      shortTag: 'Bậc VIII · Tối Thượng',
      usesDarkLuxurySurface: true,
      hasDiagonalSheen: true,
    ),
  ];

  static RankTierVisual forLevel(int level) {
    if (level >= 100) return allTiers[7];
    if (level >= 90) return allTiers[6];
    if (level >= 70) return allTiers[5];
    if (level >= 50) return allTiers[4];
    if (level >= 31) return allTiers[3];
    if (level >= 16) return allTiers[2];
    if (level >= 7) return allTiers[1];
    return allTiers[0];
  }
}

bool _isRunningInWidgetTest() {
  return WidgetsBinding.instance.runtimeType.toString().contains('Test');
}

/// Thanh kinh nghiệm (XP), 100 Cấp độ với 8 khung danh hiệu cao cấp & Chuỗi Streak kiểu Duolingo.
class XpStreakCard extends StatefulWidget {
  const XpStreakCard({
    super.key,
    required this.summary,
    this.achievements = const <AchievementStatus>[],
    this.equippedAchievementId,
    this.onEquipAchievement,
  });

  final GamificationSummary summary;
  final List<AchievementStatus> achievements;
  final String? equippedAchievementId;
  final Future<void> Function(String? achievementId)? onEquipAchievement;

  @override
  State<XpStreakCard> createState() => _XpStreakCardState();
}

class _XpStreakCardState extends State<XpStreakCard>
    with TickerProviderStateMixin {
  late final AnimationController _auraCtrl;
  late final AnimationController _flameCtrl;

  @override
  void initState() {
    super.initState();
    _auraCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4600),
      value: 0.22,
    );
    _flameCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
      value: 0.5,
    );
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant XpStreakCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.summary.level != widget.summary.level ||
        oldWidget.summary.currentStreak != widget.summary.currentStreak ||
        oldWidget.equippedAchievementId != widget.equippedAchievementId ||
        oldWidget.achievements.length != widget.achievements.length) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    if (_isRunningInWidgetTest()) return;
    final tier = RankTierVisual.forLevel(widget.summary.level);
    final hasEquipped = _equippedAchievement != null;
    if (tier.hasAnimatedAura || hasEquipped) {
      if (!_auraCtrl.isAnimating) _auraCtrl.repeat();
    } else {
      _auraCtrl.stop();
      _auraCtrl.value = 0.22;
    }

    if (widget.summary.currentStreak > 0) {
      if (!_flameCtrl.isAnimating) _flameCtrl.repeat(reverse: true);
    } else {
      _flameCtrl.stop();
      _flameCtrl.value = 0.0;
    }
  }

  @override
  void dispose() {
    _auraCtrl.dispose();
    _flameCtrl.dispose();
    super.dispose();
  }

  String _streakMoodBadge(int streak) {
    if (streak >= 30) return 'Bất bại!';
    if (streak >= 14) return 'Rực lửa!';
    if (streak >= 7) return 'Siêu chuỗi!';
    if (streak >= 3) return 'Đang cháy!';
    return '';
  }

  void _openRankShowcase(BuildContext context, RankTierVisual currentTier) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _RankTierShowcaseSheet(
        currentLevel: widget.summary.level,
        currentTier: currentTier,
      ),
    );
  }

  void _openStreakCalendar(BuildContext context) {
    HapticFeedback.selectionClick();
    showStreakCalendarSheet(context, summary: widget.summary);
  }

  AchievementStatus? get _equippedAchievement {
    final targetId = (widget.equippedAchievementId ?? '').trim();
    if (targetId.isEmpty) return null;
    for (final s in widget.achievements) {
      if (s.definition.id == targetId && s.isUnlocked) return s;
    }
    return null;
  }

  Future<void> _openAchievementsVault(BuildContext context) async {
    if (widget.achievements.isEmpty) return;
    await showAchievementsVaultSheet(
      context,
      statuses: widget.achievements,
      equippedAchievementId: widget.equippedAchievementId,
      onEquipAchievement: (id) async {
        final handler = widget.onEquipAchievement;
        if (handler != null) {
          await handler(id);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final summary = widget.summary;
    final tier = RankTierVisual.forLevel(summary.level);
    final streakMood = _streakMoodBadge(summary.currentStreak);
    final darkCard = isDark || tier.usesDarkLuxurySurface;

    final primaryTextColor = darkCard ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = darkCard
        ? (tier.usesDarkLuxurySurface
            ? const Color(0xFFD8B4FE)
            : Colors.grey.shade400)
        : Colors.grey.shade500;
    final tierLabelColor = darkCard ? tier.accentLightText : tier.accentColor;

    return AnimatedBuilder(
      animation: Listenable.merge([_auraCtrl, _flameCtrl]),
      builder: (context, _) {
        final auraPhase = _auraCtrl.value;
        final flamePulse = Curves.easeInOutSine.transform(_flameCtrl.value);

        return _PrestigeRankContainer(
          tier: tier,
          phase: auraPhase,
          isDark: isDark,
          padding: const EdgeInsets.all(17),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Khiên Level sang trọng theo bậc — chạm để xem thử cả 8 bậc
                  BouncyTap(
                    scaleDown: 0.93,
                    onTap: () => _openRankShowcase(context, tier),
                    child: _LevelCrestEmblem(
                      level: summary.level,
                      tier: tier,
                      isDarkSurface: darkCard,
                      phase: auraPhase,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Nhãn CẤP x/100 · BẬC x... căn trái gọn gàng phía trên tiêu đề
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openRankShowcase(context, tier),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7.5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              color: tier.usesDarkLuxurySurface
                                  ? Colors.white.withValues(alpha: 0.13)
                                  : tier.accentColor.withValues(
                                      alpha: isDark ? 0.22 : 0.11,
                                    ),
                              border: Border.all(
                                color: tier.usesDarkLuxurySurface
                                    ? tier.accentLightText
                                        .withValues(alpha: 0.45)
                                    : tier.accentColor.withValues(alpha: 0.26),
                              ),
                            ),
                            child: Text(
                              summary.isMaxLevel
                                  ? 'CẤP TỐI ĐA ${summary.maxLevel} · ĐỘC TÔN'
                                  : 'CẤP ${summary.level}/${summary.maxLevel} · ${tier.shortTag.toUpperCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.45,
                                color: tierLabelColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Danh hiệu bên trái & Tổng kinh nghiệm (XP) căn phải cùng hàng, thẳng tâm ngang
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _openRankShowcase(context, tier),
                                child: Text(
                                  summary.rankTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.25,
                                    color: primaryTextColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            BouncyTap(
                              scaleDown: 0.94,
                              onTap: () => _openRankShowcase(context, tier),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: tier.usesDarkLuxurySurface
                                      ? Colors.white.withValues(alpha: 0.14)
                                      : (isDark
                                          ? tier.accentColor
                                              .withValues(alpha: 0.22)
                                          : Colors.white
                                              .withValues(alpha: 0.88)),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: tier.usesDarkLuxurySurface
                                        ? tier.accentLightText
                                            .withValues(alpha: 0.50)
                                        : tier.accentColor
                                            .withValues(alpha: 0.36),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.bolt_rounded,
                                      size: 13.5,
                                      color: tier.tierNumber == 7
                                          ? const Color(0xFFE879F9)
                                          : AppTheme.accentAmber,
                                    ),
                                    const SizedBox(width: 2.5),
                                    AnimatedCountText(
                                      value: summary.totalXp,
                                      suffix: ' XP',
                                      style: AppTheme.monoStyle(
                                        fontSize: 11.5,
                                        height: 1.1,
                                        fontWeight: FontWeight.w800,
                                        color: tierLabelColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),

                        // Thanh tiến độ EXP phát sáng đồng bộ với bậc hiện tại
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: tier.usesDarkLuxurySurface
                                ? Colors.white.withValues(alpha: 0.13)
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : const Color(0xFFE2F1FB)),
                            border: Border.all(
                              color: tier.usesDarkLuxurySurface
                                  ? Colors.white.withValues(alpha: 0.16)
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.white.withValues(alpha: 0.95)),
                              width: 0.8,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0,
                                end: summary.progressPercent.clamp(0.06, 1.0),
                              ),
                              duration: const Duration(milliseconds: 650),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) {
                                return FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: value,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(99),
                                      ),
                                      // unslop-anything-ignore slop-gradient (thanh EXP đa sắc / tím huyền thoại theo yêu cầu người dùng)
                                      gradient: LinearGradient(
                                        colors: tier.tierNumber == 7
                                            ? const [
                                                Color(0xFF7C3AED),
                                                Color(0xFFA855F7),
                                                Color(0xFFE879F9),
                                                Color(0xFFF5D0FE),
                                              ]
                                            : tier.tierNumber == 8
                                                ? const [
                                                    Color(0xFF9333EA),
                                                    Color(0xFFE879F9),
                                                    Color(0xFFF59E0B),
                                                    Color(0xFFFEF08A),
                                                  ]
                                                : const [
                                                    Color(0xFF0EA5E9),
                                                    Color(0xFF85CED1),
                                                    Color(0xFF10B981),
                                                    Color(0xFFFBBF24),
                                                    Color(0xFFFF5E2B),
                                                    Color(0xFFF472B6),
                                                  ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.14),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Stack(
                                      children: [
                                        Align(
                                          alignment: Alignment.topCenter,
                                          child: Container(
                                            height: 4,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                              color: Colors.white
                                                  .withValues(alpha: 0.44),
                                            ),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Container(
                                            width: 5,
                                            height: 5,
                                            margin:
                                                const EdgeInsets.only(right: 3),
                                            decoration: BoxDecoration(
                                              // unslop-anything-ignore status-dot (điểm sáng đầu thanh tiến độ EXP)
                                              shape: BoxShape.circle,
                                              color: Colors.white
                                                  .withValues(alpha: 0.90),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                summary.isMaxLevel
                                    ? 'Đạt đỉnh Cấp ${summary.maxLevel} · Chỉ tính XP tích lũy'
                                    : 'Còn ${summary.remainingXp} XP lên Cấp ${summary.level + 1}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: subTextColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              summary.isMaxLevel
                                  ? '+${summary.xpOverMax} XP'
                                  : '${summary.xpIntoLevel}/${summary.xpNeededForNext}',
                              style: AppTheme.monoStyle(
                                fontSize: 11,
                                color: summary.isMaxLevel
                                    ? tierLabelColor
                                    : subTextColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (widget.achievements.isNotEmpty) ...[
                const SizedBox(height: 11),
                _buildAchievementStrip(
                  context: context,
                  tier: tier,
                  isDark: isDark,
                  darkCard: darkCard,
                  primaryTextColor: primaryTextColor,
                  subTextColor: subTextColor,
                  auraPhase: auraPhase,
                ),
              ],

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Divider(
                  height: 1,
                  color: tier.usesDarkLuxurySurface
                      ? Colors.white.withValues(alpha: 0.14)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.07)
                          : const Color(0xFFE0F0FA)),
                ),
              ),

              // HÀNG STREAK RỰC LỬA ĐỎ-CAM KIỂU DUOLINGO (chạm để mở Lịch Streak: streak / bỏ lỡ / đóng băng)
              Tooltip(
                message:
                    'Xem lịch Streak (ngày streak, bỏ lỡ & đóng băng)${streakMood.isNotEmpty ? ' · $streakMood' : ''} · Kỷ lục: ${summary.bestStreak} ngày',
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openStreakCalendar(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        _DuolingoFlameBadge(
                          active: summary.currentStreak > 0,
                          pulse: flamePulse,
                          isDarkSurface: darkCard,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    AnimatedCountText(
                                      value: summary.currentStreak,
                                      style: AppTheme.monoStyle(
                                        fontSize: 18.5,
                                        fontWeight: FontWeight.w800,
                                        color: summary.currentStreak > 0
                                            ? (tier.usesDarkLuxurySurface
                                                ? const Color(0xFFFF9F43)
                                                : AppTheme.streakDuoRedOrange)
                                            : primaryTextColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'ngày streak',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: primaryTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.ac_unit_rounded,
                                      size: 12,
                                      color: tier.usesDarkLuxurySurface
                                          ? AppTheme.aquaSplash
                                          : AppTheme.aquaSplashDeep,
                                    ),
                                    const SizedBox(width: 3.5),
                                    Text(
                                      'Khiên băng: ${summary.streakFreezesAvailable}/${summary.maxStreakFreezes}',
                                      style: AppTheme.monoStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: tier.usesDarkLuxurySurface
                                            ? AppTheme.aquaSplash
                                            : AppTheme.aquaSplashDeep,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.calendar_month_rounded,
                                      size: 11.5,
                                      color: subTextColor,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // 5 ô ngày Streak rực lửa đỏ-cam (gọn gàng không chèn chữ Streak)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: (summary.last7Days.length > 5
                                  ? summary.last7Days
                                      .sublist(summary.last7Days.length - 5)
                                  : summary.last7Days)
                              .map((day) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 240),
                                    width: 25,
                                    height: 25,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      gradient: day.active
                                          ? AppTheme.streakDuoGradient
                                          : (day.isFrozen
                                              ? AppTheme.aquaSplashGradient
                                              : null),
                                      color: (day.active || day.isFrozen)
                                          ? null
                                          : (tier.usesDarkLuxurySurface
                                              ? Colors.white
                                                  .withValues(alpha: 0.10)
                                              : (isDark
                                                  ? AppTheme.darkBorder
                                                  : const Color(0xFFFFF3ED))),
                                      border: day.isToday
                                          ? Border.all(
                                              color: day.active
                                                  ? AppTheme.streakDuoYellow
                                                  : AppTheme.streakDuoRedOrange
                                                      .withValues(alpha: 0.78),
                                              width: 1.8,
                                            )
                                          : null,
                                      boxShadow: day.active
                                          ? [
                                              BoxShadow(
                                                color: AppTheme
                                                    .streakDuoRedOrange
                                                    .withValues(
                                                  alpha: 0.30 +
                                                      (day.isToday
                                                          ? 0.14 * flamePulse
                                                          : 0.0),
                                                ),
                                                blurRadius:
                                                    day.isToday ? 10 : 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: day.active
                                          ? Transform.scale(
                                              scale: day.isToday
                                                  ? 0.94 + (0.12 * flamePulse)
                                                  : 1.0,
                                              child: const Icon(
                                                Icons
                                                    .local_fire_department_rounded,
                                                size: 15,
                                                color: Colors.white,
                                              ),
                                            )
                                          : day.isFrozen
                                              ? const Icon(
                                                  Icons.shield_rounded,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                              : Text(
                                                  '·',
                                                  style: TextStyle(
                                                    color: tier
                                                            .usesDarkLuxurySurface
                                                        ? Colors.white38
                                                        : Colors.grey.shade400,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    day.isToday
                                        ? 'Nay'
                                        : AppDateUtils.dayNumberOnly(
                                            day.isoDate,
                                          ),
                                    style: AppTheme.monoStyle(
                                      fontSize: 9.5,
                                      fontWeight: day.isToday
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: day.isToday
                                          ? (tier.usesDarkLuxurySurface
                                              ? const Color(0xFFFFB86C)
                                              : AppTheme.streakDuoRedOrange)
                                          : subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildAchievementStrip({
    required BuildContext context,
    required RankTierVisual tier,
    required bool isDark,
    required bool darkCard,
    required Color primaryTextColor,
    required Color subTextColor,
    required double auraPhase,
  }) {
    final equipped = _equippedAchievement;
    final totalCount = widget.achievements.length;
    final unlockedCount = widget.achievements.where((s) => s.isUnlocked).length;
    const vaultPurple = Color(0xFF7C3AED);
    const vaultLilac = Color(0xFFD8B4FE);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: BouncyTap(
              scaleDown: 0.97,
              onTap: () => _openAchievementsVault(context),
              child: equipped != null
                  ? _EquippedAchievementFxBanner(
                      status: equipped,
                      phase: auraPhase,
                      isDark: isDark,
                      darkCard: darkCard,
                      usesDarkLuxurySurface: tier.usesDarkLuxurySurface,
                      primaryTextColor: primaryTextColor,
                    )
                  : Container(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: tier.usesDarkLuxurySurface
                            ? Colors.white.withValues(alpha: 0.08)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.white.withValues(alpha: 0.72)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: tier.usesDarkLuxurySurface
                              ? Colors.white.withValues(alpha: 0.16)
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.09)
                                  : const Color(0xFFDCECF7)),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.workspace_premium_rounded,
                            size: 16,
                            color: darkCard ? vaultLilac : vaultPurple,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              unlockedCount > 0
                                  ? 'Chọn 1 huy hiệu gắn lên thẻ Level'
                                  : 'Mở kho $totalCount huy hiệu & bí ẩn',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: subTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          // Biểu tượng Ổ khóa riêng mở popup Kho Huy Hiệu & Huy hiệu ẩn (cao bằng khít với dải huy hiệu)
          Tooltip(
            message: 'Kho Huy hiệu & Thành tựu ẩn ($unlockedCount/$totalCount)',
            child: BouncyTap(
              key: const Key('achievements_vault_lock_btn'),
              scaleDown: 0.93,
              onTap: () => _openAchievementsVault(context),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: tier.usesDarkLuxurySurface
                      ? vaultPurple.withValues(alpha: 0.34)
                      : vaultPurple.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: tier.usesDarkLuxurySurface
                        ? vaultLilac.withValues(alpha: 0.55)
                        : vaultPurple.withValues(alpha: isDark ? 0.52 : 0.34),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_rounded,
                      size: 15,
                      color: darkCard ? vaultLilac : vaultPurple,
                    ),
                    const SizedBox(width: 4.5),
                    Text(
                      '$unlockedCount/$totalCount',
                      style: AppTheme.monoStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: darkCard ? vaultLilac : vaultPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Khung trưng bày Huy hiệu đang gắn trên thẻ Level với hiệu ứng sống động theo độ hiếm:
/// - Tia sáng kính quét chéo lướt mượt theo pha `_auraCtrl`
/// - Vầng hào quang & nhịp thở nhẹ quanh huy hiệu tròn
/// - Tinh tú 4 cánh lấp lánh riêng cho Huy hiệu Sử thi & Huyền thoại
class _EquippedAchievementFxBanner extends StatelessWidget {
  const _EquippedAchievementFxBanner({
    required this.status,
    required this.phase,
    required this.isDark,
    required this.darkCard,
    required this.usesDarkLuxurySurface,
    required this.primaryTextColor,
  });

  final AchievementStatus status;
  final double phase;
  final bool isDark;
  final bool darkCard;
  final bool usesDarkLuxurySurface;
  final Color primaryTextColor;

  @override
  Widget build(BuildContext context) {
    final def = status.definition;
    final rarity = def.rarity;
    final pulse = 0.5 + 0.5 * math.sin(phase * 2 * math.pi);
    final isLegendary = rarity == AchievementRarity.legendary;
    final isEpicOrHigher = rarity.index >= AchievementRarity.epic.index;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6.5),
            decoration: BoxDecoration(
              color: usesDarkLuxurySurface
                  ? Colors.white.withValues(alpha: 0.13)
                  : rarity.color.withValues(
                      alpha: isDark
                          ? (0.18 + 0.06 * pulse)
                          : (0.09 + 0.05 * pulse),
                    ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isLegendary
                    ? Color.lerp(
                        rarity.color,
                        rarity.glowColor,
                        0.35 + 0.45 * pulse,
                      )!
                    : (usesDarkLuxurySurface
                        ? rarity.glowColor.withValues(alpha: 0.65 + 0.25 * pulse)
                        : rarity.color.withValues(alpha: 0.46 + 0.24 * pulse)),
                width: isLegendary ? 1.7 : 1.3,
              ),
              boxShadow: [
                // unslop-anything-ignore glow-shadow (hào quang động của huy hiệu đang trưng bày trên thẻ Level)
                BoxShadow(
                  color: (isLegendary ? rarity.glowColor : rarity.color)
                      .withValues(alpha: 0.16 + 0.14 * pulse),
                  blurRadius: isLegendary ? 12 : 7,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Transform.scale(
                  scale: 0.96 + 0.08 * pulse,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // unslop-anything-ignore slop-gradient (màu huy hiệu theo 4 độ hiếm RPG)
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: rarity.badgeColors.length > 2
                            ? [
                                rarity.badgeColors.first,
                                rarity.badgeColors.last,
                              ]
                            : rarity.badgeColors,
                      ),
                      border: Border.all(
                        color: rarity.glowColor.withValues(
                          alpha: 0.65 + 0.30 * pulse,
                        ),
                        width: isLegendary ? 1.5 : 1.1,
                      ),
                      boxShadow: [
                        // unslop-anything-ignore glow-shadow (vầng sáng quanh tâm huy hiệu đang gắn)
                        BoxShadow(
                          color: rarity.glowColor
                              .withValues(alpha: 0.30 + 0.30 * pulse),
                          blurRadius: isLegendary ? 9 : 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      def.icon,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              def.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: primaryTextColor,
                              ),
                            ),
                          ),
                          if (def.isSecret) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 11.5,
                              color: darkCard
                                  ? rarity.glowColor
                                  : rarity.color,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        '${def.isSecret ? 'Huy hiệu Ẩn' : 'Huy hiệu'} · ${rarity.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: darkCard ? rarity.glowColor : rarity.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Lớp ánh sáng quét chéo & tinh tú lấp lánh
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _EquippedBadgeFxPainter(
                  phase: phase,
                  shimmerColor: isLegendary ? rarity.glowColor : Colors.white,
                  sparkleColor: rarity.glowColor,
                  sparkleCount: isLegendary ? 4 : (isEpicOrHigher ? 2 : 1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EquippedBadgeFxPainter extends CustomPainter {
  const _EquippedBadgeFxPainter({
    required this.phase,
    required this.shimmerColor,
    required this.sparkleColor,
    required this.sparkleCount,
  });

  final double phase;
  final Color shimmerColor;
  final Color sparkleColor;
  final int sparkleCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // 1. Vệt sáng chéo lướt mượt từ trái sang phải
    final sweepX = -size.width * 0.4 + (size.width * 1.8 * phase);
    final bandWidth = size.width * 0.24;
    final rect = Rect.fromLTWH(sweepX - bandWidth, 0, bandWidth * 2, size.height);
    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          shimmerColor.withValues(alpha: 0.0),
          shimmerColor.withValues(alpha: 0.26),
          shimmerColor.withValues(alpha: 0.0),
        ],
      ).createShader(rect);
    final path = Path()
      ..moveTo(sweepX - bandWidth * 0.35, 0)
      ..lineTo(sweepX + bandWidth * 0.45, 0)
      ..lineTo(sweepX + bandWidth * 0.05, size.height)
      ..lineTo(sweepX - bandWidth * 0.75, size.height)
      ..close();
    canvas.drawPath(path, shimmerPaint);

    // 2. Tinh tú 4 cánh lấp lánh nhẹ ở mép phải & trên huy hiệu
    const anchors = <Offset>[
      Offset(0.92, 0.26),
      Offset(0.84, 0.76),
      Offset(0.14, 0.18),
      Offset(0.68, 0.22),
    ];
    for (int i = 0; i < sparkleCount && i < anchors.length; i++) {
      final twinkle =
          0.35 + 0.65 * (0.5 + 0.5 * math.sin((phase + i * 0.27) * 2 * math.pi));
      final cx = size.width * anchors[i].dx;
      final cy = size.height * anchors[i].dy;
      final r = (i == 0 ? 4.2 : 3.2) * (0.75 + 0.35 * twinkle);
      final paint = Paint()
        ..color = sparkleColor.withValues(alpha: 0.85 * twinkle)
        ..style = PaintingStyle.fill;
      final star = Path()
        ..moveTo(cx, cy - r)
        ..quadraticBezierTo(cx, cy, cx + r, cy)
        ..quadraticBezierTo(cx, cy, cx, cy + r)
        ..quadraticBezierTo(cx, cy, cx - r, cy)
        ..quadraticBezierTo(cx, cy, cx, cy - r)
        ..close();
      canvas.drawPath(star, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _EquippedBadgeFxPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.sparkleCount != sparkleCount ||
      oldDelegate.sparkleColor != sparkleColor;
}

/// Bán kính mép ngoài của khung thẻ: bóng đổ, nền và viền đều tính từ số này.
const double _kFrameRadius = 26;

/// Khung thẻ danh hiệu đa lớp (nền chất liệu theo bậc + vầng sáng lõi + ánh kính quét chéo + viền kim loại 2 lớp + họa tiết góc).
class _PrestigeRankContainer extends StatelessWidget {
  const _PrestigeRankContainer({
    required this.tier,
    required this.phase,
    required this.isDark,
    required this.padding,
    required this.child,
  });

  final RankTierVisual tier;
  final double phase;
  final bool isDark;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final surfaceColors =
        isDark ? tier.darkSurfaceColors : tier.lightSurfaceColors;

    final List<BoxShadow> shadows = <BoxShadow>[
      ...AppTheme.cardShadows(isDark: isDark, intensity: 1.0),
      if (tier.auraIntensity >= 0.30)
        // unslop-anything-ignore glow-shadow (hào quang bọc sáng khung Level theo yêu cầu người dùng)
        BoxShadow(
          color: tier.auraColors.first.withValues(
            alpha: (tier.isLegendary ? 0.38 : 0.24) * tier.auraIntensity,
          ),
          blurRadius: tier.isLegendary ? 24 : (14 + tier.auraIntensity * 10),
          spreadRadius: tier.isLegendary ? 1.0 : 0.0,
          offset: const Offset(0, 6),
        ),
      if (tier.isLegendary)
        // unslop-anything-ignore glow-shadow (hào quang tím huyền thoại tầng thứ 2)
        BoxShadow(
          color: tier.auraColors[1].withValues(alpha: 0.26),
          blurRadius: 34,
          spreadRadius: 1,
          offset: const Offset(0, 8),
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_kFrameRadius),
        boxShadow: shadows,
      ),
      child: CustomPaint(
        foregroundPainter: _PrestigeFramePainter(
          tier: tier,
          phase: phase,
          isDark: isDark,
        ),
        // Lùi nền 0.5px để mép nền nằm gọn dưới nét viền, không lộ viền tối.
        child: Padding(
          padding: const EdgeInsets.all(0.5),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_kFrameRadius - 0.5),
            child: Stack(
              children: [
                // Nền chất liệu riêng cho từng bậc (nhung tím cho Huyền thoại, vàng ánh kim cho Bậc VI, pha lê cho Bậc II–V...)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      // unslop-anything-ignore slop-gradient (bề mặt nhung tím huyền thoại / hồng thạch anh theo yêu cầu người dùng)
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: surfaceColors,
                      ),
                    ),
                  ),
                ),
                // Vầng sáng lõi mềm góc trên trái & góc dưới phải tăng chiều sâu 3D
                Positioned(
                  left: -38,
                  top: -42,
                  child: IgnorePointer(
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            tier.auraColors.first.withValues(
                              alpha: tier.usesDarkLuxurySurface
                                  ? 0.34
                                  : (isDark ? 0.18 : 0.20) * tier.auraIntensity,
                            ),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (tier.tierNumber >= 4)
                  Positioned(
                    right: -36,
                    bottom: -44,
                    child: IgnorePointer(
                      child: Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              tier.auraColors[1 % tier.auraColors.length]
                                  .withValues(
                                alpha: tier.usesDarkLuxurySurface
                                    ? 0.28
                                    : (isDark ? 0.14 : 0.16),
                              ),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                // Ánh kính quét chéo sang trọng cho Bậc III trở lên
                if (tier.hasDiagonalSheen)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _DiagonalSheenPainter(
                          phase: phase,
                          color: tier.usesDarkLuxurySurface
                              ? tier.accentLightText
                              : Colors.white,
                          intensity: tier.isLegendary ? 0.18 : 0.13,
                        ),
                      ),
                    ),
                  ),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Huy hiệu Khiên / Bát giác vát cạnh cho hộp LEVEL (có ánh sáng nổi và huy chương cấp bậc).
class _LevelCrestEmblem extends StatelessWidget {
  const _LevelCrestEmblem({
    required this.level,
    required this.tier,
    required this.isDarkSurface,
    required this.phase,
  });

  final int level;
  final RankTierVisual tier;
  final bool isDarkSurface;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final pulse = 0.5 + 0.5 * math.sin(phase * 2 * math.pi);
    final rimColor = tier.tierNumber == 7
        ? Color.lerp(const Color(0xFFF0ABFC), Colors.white, 0.35 + 0.35 * pulse)!
        : tier.tierNumber == 8
            ? Color.lerp(
                const Color(0xFFFEF08A),
                Colors.white,
                0.35 + 0.35 * pulse,
              )!
            : Colors.white.withValues(alpha: 0.58);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Lớp hào quang tỏa sau huy hiệu Level
        Container(
          width: 60,
          height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              // unslop-anything-ignore glow-shadow (hào quang huy hiệu Level theo yêu cầu)
              BoxShadow(
                color: tier.badgeColors[1 % tier.badgeColors.length].withValues(
                  alpha: 0.36 + (tier.auraIntensity * 0.22 * pulse),
                ),
                blurRadius: 14 + (tier.auraIntensity * 8),
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipPath(
            clipper: _CrestBevelClipper(),
            child: Container(
              decoration: BoxDecoration(
                // unslop-anything-ignore slop-gradient (khiên Level đa bậc, tím hoàng gia cho Huyền thoại)
                gradient: LinearGradient(
                  colors: tier.badgeColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: CustomPaint(
                foregroundPainter: _CrestRimPainter(
                  rimColor: rimColor,
                  strokeWidth: tier.isLegendary ? 2.2 : 1.5,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ánh phản chiếu nửa trên của mặt đá quý
                    Positioned(
                      top: -12,
                      left: -10,
                      right: -10,
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'LEVEL',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white70,
                            letterSpacing: 0.85,
                          ),
                        ),
                        AnimatedCountText(
                          value: level,
                          style: AppTheme.monoStyle(
                            fontSize: level >= 100 ? 18 : 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.08,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Huy chương nhỏ đặc trưng của bậc ở góc dưới phải
        Positioned(
          right: -5,
          bottom: -4,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              // unslop-anything-ignore slop-gradient (huy chương bậc tím huyền thoại / hồng / vàng)
              gradient: LinearGradient(
                colors: tier.tierNumber == 7
                    ? const [Color(0xFFF5D0FE), Color(0xFF9333EA)]
                    : tier.tierNumber == 8
                        ? const [Color(0xFFFEF08A), Color(0xFFD97706)]
                        : tier.tierNumber == 5
                            ? const [Color(0xFFFBCFE8), Color(0xFFDB2777)]
                            : const [Color(0xFFFDE047), Color(0xFFF59E0B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDarkSurface
                    ? (tier.usesDarkLuxurySurface
                        ? const Color(0xFF2B1058)
                        : AppTheme.darkCardSurface)
                    : Colors.white,
                width: 2.1,
              ),
              boxShadow: [
                // unslop-anything-ignore glow-shadow (ánh sáng huy chương cấp bậc)
                BoxShadow(
                  color: tier.accentColor.withValues(alpha: 0.42),
                  blurRadius: 7,
                ),
              ],
            ),
            child: Icon(
              tier.badgeIcon,
              size: 13,
              color: tier.tierNumber == 5 || tier.tierNumber == 7
                  ? Colors.white
                  : const Color(0xFF451A03),
            ),
          ),
        ),
      ],
    );
  }
}

/// Dáng khiên vát cạnh tinh tế cho hộp Level.
class _CrestBevelClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    const r = 14.0;
    return Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h * 0.68)
      ..quadraticBezierTo(w, h * 0.86, w * 0.56, h * 0.98)
      ..quadraticBezierTo(w * 0.50, h, w * 0.44, h * 0.98)
      ..quadraticBezierTo(0, h * 0.86, 0, h * 0.68)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _CrestRimPainter extends CustomPainter {
  const _CrestRimPainter({
    required this.rimColor,
    required this.strokeWidth,
  });

  final Color rimColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _CrestBevelClipper().getClip(size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = rimColor;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CrestRimPainter oldDelegate) =>
      oldDelegate.rimColor != rimColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Ánh sáng kính quét chéo lướt mượt qua bề mặt thẻ danh hiệu bậc cao.
class _DiagonalSheenPainter extends CustomPainter {
  const _DiagonalSheenPainter({
    required this.phase,
    required this.color,
    required this.intensity,
  });

  final double phase;
  final Color color;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final sweepPos = -0.6 + (phase * 2.2);
    final bandX = size.width * sweepPos;
    final rect = Offset.zero & size;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          color.withValues(alpha: intensity),
          color.withValues(alpha: intensity * 0.35),
          Colors.transparent,
        ],
        stops: const [0.0, 0.46, 0.56, 1.0],
      ).createShader(
        Rect.fromLTWH(bandX - 70, 0, 140, size.height),
      );
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _DiagonalSheenPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.color != color;
}

/// CustomPainter vẽ khung kim loại 2 lớp + họa tiết góc + hào quang xoay + sao 4 cánh lấp lánh theo bậc.
class _PrestigeFramePainter extends CustomPainter {
  const _PrestigeFramePainter({
    required this.tier,
    required this.phase,
    required this.isDark,
  });

  final RankTierVisual tier;
  final double phase;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final frame = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(_kFrameRadius),
    );
    // deflate giảm cả bán kính, nên các lớp luôn đồng tâm với mép thẻ.
    final outerRRect = frame.deflate(tier.borderWidth / 2);
    final innerRRect = frame.deflate(tier.borderWidth + 2.6);

    if (!tier.hasAnimatedAura) {
      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tier.borderWidth
        ..color = isDark ? AppTheme.darkBorder : const Color(0xFFBAE6FD);
      canvas.drawRRect(outerRRect, strokePaint);
      return;
    }

    final colors = <Color>[
      ...tier.auraColors,
      tier.auraColors.first,
    ];

    // 1. Lớp hào quang mờ tỏa sáng bám sát viền
    if (tier.tierNumber >= 3) {
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tier.borderWidth + (tier.isLegendary ? 3.8 : 2.2)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          tier.isLegendary ? 6.5 : 3.2,
        )
        ..shader = SweepGradient(
          colors: colors
              .map(
                (c) => c.withValues(
                  alpha: (tier.isLegendary ? 0.62 : 0.34) * tier.auraIntensity,
                ),
              )
              .toList(),
          transform: GradientRotation(phase * 2 * math.pi),
        ).createShader(rect);
      canvas.drawRRect(outerRRect, glowPaint);
    }

    // 2. Viền kim loại chính phát sáng xoay mượt
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tier.borderWidth
      ..shader = SweepGradient(
        colors: colors,
        transform: GradientRotation(phase * 2 * math.pi),
      ).createShader(rect);
    canvas.drawRRect(outerRRect, borderPaint);

    // 3. Viền vát lụa tinh tế phía trong (Double Bevel) cho Bậc II trở lên
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = tier.usesDarkLuxurySurface
          ? tier.accentLightText.withValues(alpha: 0.36)
          : tier.auraColors.first.withValues(alpha: isDark ? 0.30 : 0.42);
    canvas.drawRRect(innerRRect, innerPaint);

    // 4. Họa tiết góc vát sắc sảo cho Bậc II trở lên (tăng độ cầu kỳ theo bậc)
    _drawCornerOrnaments(canvas, size, innerRRect);

    // 5. Tia sao 4 cánh lấp lánh cho Bậc III trở lên
    if (tier.sparkleCount > 0) {
      final anchors = <Offset>[
        Offset(size.width - 17, 13),
        Offset(17, size.height - 13),
        Offset(size.width * 0.54, 7),
        Offset(size.width - 15, size.height - 15),
        Offset(size.width * 0.28, size.height - 7),
        Offset(24, 9),
      ];
      final count = math.min(tier.sparkleCount, anchors.length);
      for (int i = 0; i < count; i++) {
        final twinkle =
            0.42 + 0.58 * math.sin((phase * 2 * math.pi) + (i * 1.25));
        final starRadius = (tier.isLegendary ? 6.2 : 4.4) * twinkle;
        final starColor = tier.tierNumber == 7
            ? (i.isEven ? const Color(0xFFF5D0FE) : const Color(0xFFC084FC))
            : tier.auraColors[i % tier.auraColors.length];
        _drawFourPointStar(
          canvas,
          anchors[i],
          starRadius,
          starColor.withValues(alpha: 0.78 + 0.22 * twinkle),
        );
      }
    }
  }

  void _drawCornerOrnaments(Canvas canvas, Size size, RRect inner) {
    // Độ dài cung ở mỗi góc (độ), bậc càng cao cung càng dài.
    final sweepDeg =
        tier.isLegendary ? 80.0 : (tier.tierNumber >= 5 ? 66.0 : 52.0);
    final sweep = sweepDeg * math.pi / 180;
    final skip = (math.pi / 2 - sweep) / 2;
    final ornamentColor = tier.usesDarkLuxurySurface
        ? tier.accentLightText.withValues(alpha: 0.78)
        : tier.accentColor.withValues(alpha: 0.42);

    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tier.isLegendary ? 1.9 : 1.4
      ..strokeCap = StrokeCap.round
      ..color = ornamentColor;

    // 4 cung góc nằm đúng trên đường chỉ phía trong
    final d = inner.tlRadiusX * 2;
    void hook(double left, double top, double quadrantStart) {
      canvas.drawArc(
        Rect.fromLTWH(left, top, d, d),
        quadrantStart + skip,
        sweep,
        false,
        p,
      );
    }

    hook(inner.left, inner.top, math.pi); // trên trái
    hook(inner.right - d, inner.top, math.pi * 1.5); // trên phải
    hook(inner.right - d, inner.bottom - d, 0); // dưới phải
    hook(inner.left, inner.bottom - d, math.pi / 2); // dưới trái

    // Điểm nhấn kim cương nhỏ ở đỉnh trên-giữa cho bậc Huyền thoại & Tối Thượng
    if (tier.isLegendary) {
      final cx = size.width / 2;
      final diamond = Path()
        ..moveTo(cx, 1.5)
        ..lineTo(cx + 6, 5.5)
        ..lineTo(cx, 9.5)
        ..lineTo(cx - 6, 5.5)
        ..close();
      canvas.drawPath(
        diamond,
        Paint()
          ..color = tier.tierNumber == 7
              ? const Color(0xFFF0ABFC)
              : const Color(0xFFFEF08A),
      );
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final path = Path();
    final inner = radius * 0.27;
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - (math.pi / 2);
      final r = i.isEven ? radius : inner;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PrestigeFramePainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.tier.tierNumber != tier.tierNumber ||
        oldDelegate.isDark != isDark;
  }
}

/// Nút lửa Streak đỏ-cam bùng cháy kiểu Duolingo có hiệu ứng nhấp nhô & lõi lửa vàng sáng.
class _DuolingoFlameBadge extends StatelessWidget {
  const _DuolingoFlameBadge({
    required this.active,
    required this.pulse,
    required this.isDarkSurface,
  });

  final bool active;
  final double pulse;
  final bool isDarkSurface;

  @override
  Widget build(BuildContext context) {
    if (!active) {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDarkSurface
              ? Colors.white.withValues(alpha: 0.10)
              : const Color(0xFFF1F5F9),
          border: Border.all(
            color: isDarkSurface ? Colors.white12 : const Color(0xFFE2E8F0),
          ),
        ),
        child: Icon(
          Icons.local_fire_department_rounded,
          color: isDarkSurface ? Colors.white38 : Colors.grey.shade400,
          size: 24,
        ),
      );
    }

    final flameScale = 0.96 + (0.11 * pulse);
    final flameTilt = (pulse - 0.5) * 0.08;

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFB800),
            Color(0xFFFF6D00),
            Color(0xFFFF3D1F),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(
          color: Color.lerp(
            const Color(0xFFFFE066),
            Colors.white,
            0.35 * pulse,
          )!,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.streakDuoRedOrange
                .withValues(alpha: 0.38 + 0.18 * pulse),
            blurRadius: 12 + (6 * pulse),
            spreadRadius: 0.5 + (0.8 * pulse),
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppTheme.streakDuoOrange
                .withValues(alpha: 0.25 + 0.12 * pulse),
            blurRadius: 18,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFFF099).withValues(alpha: 0.55),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Transform.rotate(
            angle: flameTilt,
            child: Transform.scale(
              scale: flameScale,
              child: const Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    color: Colors.white,
                    size: 27,
                  ),
                  Positioned(
                    bottom: 3,
                    child: Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFFFE066),
                      size: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bảng giới thiệu & xem thử trực tiếp toàn bộ 8 khung danh hiệu cao cấp (có nút chọn nhanh từng bậc).
class _RankTierShowcaseSheet extends StatefulWidget {
  const _RankTierShowcaseSheet({
    required this.currentLevel,
    required this.currentTier,
  });

  final int currentLevel;
  final RankTierVisual currentTier;

  @override
  State<_RankTierShowcaseSheet> createState() => _RankTierShowcaseSheetState();
}

class _RankTierShowcaseSheetState extends State<_RankTierShowcaseSheet>
    with SingleTickerProviderStateMixin {
  late RankTierVisual _previewTier;
  late final AnimationController _previewCtrl;

  @override
  void initState() {
    super.initState();
    _previewTier = widget.currentTier;
    _previewCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
      value: 0.2,
    );
    if (!_isRunningInWidgetTest()) {
      _previewCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _previewCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenH = MediaQuery.of(context).size.height;
    final previewDark = isDark || _previewTier.usesDarkLuxurySurface;

    return Container(
      constraints: BoxConstraints(maxHeight: screenH * 0.88),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    // unslop-anything-ignore slop-gradient (biểu tượng tím huyền thoại cho bảng 8 bậc)
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6D28D9), Color(0xFFC084FC)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '8 Bậc Danh Hiệu & Hào Quang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Chạm vào từng bậc bên dưới để xem thử trực tiếp khung thẻ',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          // Khung xem thử sống động y như ngoài Trang tổng quan
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
            child: AnimatedBuilder(
              animation: _previewCtrl,
              builder: (context, _) {
                final phase = _previewCtrl.value;
                return _PrestigeRankContainer(
                  tier: _previewTier,
                  phase: phase,
                  isDark: isDark,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _LevelCrestEmblem(
                        level: _previewTier.minLevel,
                        tier: _previewTier,
                        isDarkSurface: previewDark,
                        phase: phase,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7.5,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: _previewTier.usesDarkLuxurySurface
                                    ? Colors.white.withValues(alpha: 0.14)
                                    : _previewTier.accentColor
                                        .withValues(alpha: 0.12),
                              ),
                              child: Text(
                                'XEM THỬ · ${_previewTier.shortTag.toUpperCase()}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: previewDark
                                      ? _previewTier.accentLightText
                                      : _previewTier.accentColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _previewTier.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: previewDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _previewTier.minLevel == _previewTier.maxLevel
                                  ? 'Mở khóa ở Cấp ${_previewTier.minLevel} (Tối đa)'
                                  : 'Áp dụng từ Cấp ${_previewTier.minLevel} đến Cấp ${_previewTier.maxLevel}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: previewDark
                                    ? const Color(0xFFD8B4FE)
                                    : Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 24),
              itemCount: RankTierVisual.allTiers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final t = RankTierVisual.allTiers[index];
                final unlocked = widget.currentLevel >= t.minLevel;
                final isSelected = _previewTier.tierNumber == t.tierNumber;
                final isCurrent =
                    widget.currentTier.tierNumber == t.tierNumber;

                return BouncyTap(
                  scaleDown: 0.98,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _previewTier = t);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: isSelected
                          ? t.accentColor.withValues(
                              alpha: isDark ? 0.24 : 0.11,
                            )
                          : (isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface),
                      border: Border.all(
                        color: isSelected
                            ? t.accentColor
                            : (isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder),
                        width: isSelected ? 1.8 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            // unslop-anything-ignore slop-gradient (biểu trưng cấp bậc danh hiệu)
                            gradient: LinearGradient(
                              colors: t.badgeColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Icon(
                            t.badgeIcon,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      t.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (isCurrent) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.aquaSplashGradient,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: const Text(
                                        'Hiện tại',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.minLevel == t.maxLevel
                                    ? 'Cấp ${t.minLevel} · ${t.shortTag}'
                                    : 'Cấp ${t.minLevel}–${t.maxLevel} · ${t.shortTag}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          unlocked
                              ? Icons.check_circle_rounded
                              : Icons.lock_outline_rounded,
                          size: 18,
                          color: unlocked
                              ? AppTheme.accentEmerald
                              : Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}