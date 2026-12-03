import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/gamification_model.dart';
import 'premium_ui.dart';

/// Thanh kinh nghiệm (XP), 100 Cấp độ (Level), 8 Danh hiệu & Chuỗi Streak 7 ngày tông Baby Blue.
class XpStreakCard extends StatelessWidget {
  const XpStreakCard({super.key, required this.summary});

  final GamificationSummary summary;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DepthCard(
      accentGlow: AppTheme.primaryBrand,
      padding: const EdgeInsets.all(17),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: summary.isMaxLevel
                          ? const LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : AppTheme.brandButtonGradient,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (summary.isMaxLevel
                                  ? AppTheme.accentAmber
                                  : AppTheme.primaryBrand)
                              .withValues(alpha: 0.34),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'LEVEL',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white70,
                            letterSpacing: 0.9,
                          ),
                        ),
                        AnimatedCountText(
                          value: summary.level,
                          style: AppTheme.monoStyle(
                            fontSize: summary.level >= 100 ? 18 : 21,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      width: 21,
                      height: 21,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppTheme.darkCardSurface : Colors.white,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        size: 11.5,
                        color: Color(0xFF451A03),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                summary.isMaxLevel
                                    ? 'CẤP TỐI ĐA ${summary.maxLevel} · ĐỘC TÔN'
                                    : 'CẤP ${summary.level}/${summary.maxLevel}',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                  color: summary.isMaxLevel
                                      ? AppTheme.accentWarm
                                      : Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                summary.rankTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4.5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.primaryBrand.withValues(alpha: 0.22)
                                : AppTheme.babyBlueSoft,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color:
                                  AppTheme.primaryBrand.withValues(alpha: 0.30),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 13.5,
                                color: AppTheme.accentAmber,
                              ),
                              const SizedBox(width: 2),
                              AnimatedCountText(
                                value: summary.totalXp,
                                suffix: ' XP',
                                style: AppTheme.monoStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppTheme.babyBlueMid
                                      : AppTheme.primaryDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 13,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: isDark
                            ? AppTheme.darkBorder
                            : const Color(0xFFE2F1FB),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.white.withValues(alpha: 0.92),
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
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF0284C7), // Xanh đại dương
                                      Color(0xFF06B6D4), // Ngọc lam sáng
                                      Color(0xFF10B981), // Xanh ngọc lục bảo
                                      Color(0xFFFBBF24), // Vàng nắng RPG
                                      Color(0xFFF97316), // Cam rực rỡ
                                    ],
                                    stops: [0.0, 0.28, 0.54, 0.80, 1.0],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.14),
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
                                              .withValues(alpha: 0.40),
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Container(
                                        width: 5,
                                        height: 5,
                                        margin: const EdgeInsets.only(right: 3),
                                        decoration: BoxDecoration(
                                          // unslop-anything-ignore status-dot (điểm sáng đầu thanh tiến độ EXP)
                                          shape: BoxShape.circle,
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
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
                              color: Colors.grey.shade500,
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
                                ? AppTheme.accentWarm
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Divider(
              height: 1,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : const Color(0xFFE0F0FA),
            ),
          ),

          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: summary.currentStreak > 0
                      ? const LinearGradient(
                          colors: [Color(0xFFFBBF24), Color(0xFFF97316)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: summary.currentStreak > 0
                      ? null
                      : (isDark
                          ? AppTheme.darkBorder
                          : const Color(0xFFEAF5FC)),
                  boxShadow: summary.currentStreak > 0
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  Icons.local_fire_department_rounded,
                  color: summary.currentStreak > 0
                      ? Colors.white
                      : Colors.grey.shade400,
                  size: 23,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        AnimatedCountText(
                          value: summary.currentStreak,
                          style: AppTheme.monoStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: summary.currentStreak > 0
                                ? const Color(0xFFF97316)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Flexible(
                          child: Text(
                            'ngày streak',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Kỷ lục: ${summary.bestStreak} ngày',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: (summary.last7Days.length > 5
                        ? summary.last7Days
                            .sublist(summary.last7Days.length - 5)
                        : summary.last7Days)
                    .map((day) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: day.active
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFFFBBF24),
                                      Color(0xFFF97316),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: day.active
                                ? null
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : const Color(0xFFEAF5FC)),
                            border: day.isToday
                                ? Border.all(
                                    color: day.active
                                        ? Colors.white.withValues(alpha: 0.7)
                                        : AppTheme.primaryBrand,
                                    width: 1.7,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: day.active
                                ? const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : Text(
                                    '·',
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          day.isToday
                              ? 'Nay'
                              : AppDateUtils.dayNumberOnly(day.isoDate),
                          style: AppTheme.monoStyle(
                            fontSize: 9.5,
                            fontWeight:
                                day.isToday ? FontWeight.w800 : FontWeight.w600,
                            color: day.isToday
                                ? AppTheme.primaryDeep
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
