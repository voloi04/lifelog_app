import 'dart:math' as math;

import '../core/utils/date_utils.dart';

class StreakDayPoint {
  const StreakDayPoint({
    required this.isoDate,
    required this.active,
    required this.isToday,
    this.isFrozen = false,
  });

  final String isoDate;
  final bool active;
  final bool isToday;

  /// Ngày lỡ quên nhưng đã được Khiên Bảo Vệ Chuỗi (Streak Freeze) tự động cứu!
  final bool isFrozen;
}

/// Dữ liệu Game hóa RPG: **100 Cấp độ** & **8 bậc Danh hiệu**, Thanh XP,
/// Chuỗi Streak & **Khiên Bảo Vệ Chuỗi (Streak Freeze — tặng +1 khiên mỗi 7 ngày, tối đa 2)**.
/// Sau Cấp 100: giữ nguyên cấp tối đa 100 và tiếp tục cộng dồn tổng XP nhận được.
/// Quy tắc tính XP từ 7 hành động kỷ luật:
/// - Hoàn thành 1 Việc cần làm (Todo):         +10 XP
/// - Ghi nhận +1 Hoạt động (Activity):          +8 XP
/// - Hoàn thành 1 Mục tiêu Ma trận (Goal):     +15 XP
/// - Cập nhật 1 mốc Chỉ số (MetricLog):         +5 XP
/// - Viết 1 dòng Nhật ký (JournalEntry):       +12 XP
/// - Đăng 1 Khoảnh khắc (Moment):              +20 XP
/// - Hoàn thành 1 Mục tiêu Cuộc đời (LifeGoal):+50 XP
class GamificationSummary {
  const GamificationSummary({
    required this.level,
    required this.maxLevel,
    required this.rankTitle,
    required this.totalXp,
    required this.xpIntoLevel,
    required this.xpNeededForNext,
    required this.xpOverMax,
    required this.progressPercent,
    required this.currentStreak,
    required this.bestStreak,
    required this.last7Days,
    this.streakFreezesAvailable = 0,
    this.streakFreezesUsed = 0,
    this.frozenDates = const <String>{},
  });

  static const int kMaxLevel = 100;
  static const int kMaxLevelMinXp = 50 * (kMaxLevel - 1) * (kMaxLevel - 1);
  static const int kMaxStreakFreezes = 2;
  static const int kStreakDaysPerFreeze = 7;

  static const int kXpPerTodo = 10;
  static const int kXpPerActivity = 8;
  static const int kXpPerGoal = 15;
  static const int kXpPerMetricLog = 5;
  static const int kXpPerJournal = 12;
  static const int kXpPerMoment = 20;
  static const int kXpPerLifeGoal = 50;

  final int level;
  final int maxLevel;
  final String rankTitle;
  final int totalXp;
  final int xpIntoLevel;
  final int xpNeededForNext;
  final int xpOverMax;
  final double progressPercent;
  final int currentStreak;
  final int bestStreak;
  final List<StreakDayPoint> last7Days;

  /// Số Khiên Bảo Vệ Chuỗi hiện có (tối đa 2 khiên, tự động cứu 1 ngày quên).
  final int streakFreezesAvailable;

  /// Tổng số Khiên đã tự động kích hoạt để cứu chuỗi.
  final int streakFreezesUsed;

  /// Tập các ngày ISO đã được Khiên bảo vệ.
  final Set<String> frozenDates;

  bool get isMaxLevel => level >= maxLevel;
  int get remainingXp =>
      isMaxLevel ? 0 : math.max(0, xpNeededForNext - xpIntoLevel);

  /// Tính toán 100 Cấp độ (mỗi cấp tăng bậc thang: 50 * (Lv-1)^2), Streak & Khiên Bảo Vệ Chuỗi.
  /// - Cứ mỗi 7 ngày liên tiếp hoạt động: thưởng +1 Khiên Bảo Vệ (tối đa giữ 2 khiên).
  /// - Nếu lỡ bỏ trống đúng 1 ngày giữa chuỗi khi đang có khiên: tự động tiêu 1 khiên để giữ chuỗi!
  factory GamificationSummary.compute({
    required int totalXp,
    required Set<String> activeDateSet,
    DateTime? nowOverride,
  }) {
    final safeXp = math.max(0, totalXp);
    final rawLevel = math.sqrt(safeXp / 50).floor() + 1;
    final level = rawLevel.clamp(1, kMaxLevel);
    final bool maxed = level >= kMaxLevel;

    final currentMin = 50 * (level - 1) * (level - 1);
    final nextMin = 50 * level * level;
    final intoLevel = maxed ? (nextMin - currentMin) : (safeXp - currentMin);
    final needed = math.max(1, nextMin - currentMin);
    final overMax = maxed ? math.max(0, safeXp - kMaxLevelMinXp) : 0;
    final progress = maxed ? 1.0 : (intoLevel / needed).clamp(0.0, 1.0);

    final today = nowOverride ?? DateTime.now();
    final todayUtc = DateTime.utc(today.year, today.month, today.day);
    final todayStr = AppDateUtils.toIsoDate(todayUtc);

    // 1. Duyệt xuôi lịch sử ngày hoạt động để tính Best Streak + tích lũy/kích hoạt Khiên Bảo Vệ Chuỗi
    final sorted = activeDateSet.where((d) => d.trim().isNotEmpty).toList()
      ..sort();
    int bestStreak = 0;
    int freezesAvailable = 0;
    int freezesUsed = 0;
    final frozenDates = <String>{};

    if (sorted.isNotEmpty) {
      bestStreak = 1;
      int running = 1;
      int daysSinceLastAward = 1;

      for (int i = 1; i < sorted.length; i++) {
        final prev = DateTime.parse('${sorted[i - 1]}T00:00:00Z');
        final curr = DateTime.parse('${sorted[i]}T00:00:00Z');
        final diff = curr.difference(prev).inDays;
        if (diff == 0) continue;

        if (diff == 1) {
          running += 1;
          daysSinceLastAward += 1;
          if (daysSinceLastAward >= kStreakDaysPerFreeze) {
            daysSinceLastAward = 0;
            if (freezesAvailable < kMaxStreakFreezes) {
              freezesAvailable += 1;
            }
          }
          if (running > bestStreak) bestStreak = running;
        } else if (diff == 2 && freezesAvailable > 0) {
          // Tự động kích hoạt 1 Khiên Bảo Vệ cho đúng ngày bị bỏ trống ở giữa!
          final missedDay = prev.add(const Duration(days: 1));
          frozenDates.add(AppDateUtils.toIsoDate(missedDay));
          freezesAvailable -= 1;
          freezesUsed += 1;
          running += 1; // Giữ liền mạch số ngày hoạt động thực
          daysSinceLastAward += 1;
          if (daysSinceLastAward >= kStreakDaysPerFreeze) {
            daysSinceLastAward = 0;
            if (freezesAvailable < kMaxStreakFreezes) {
              freezesAvailable += 1;
            }
          }
          if (running > bestStreak) bestStreak = running;
        } else {
          running = 1;
          daysSinceLastAward = 1;
        }
      }
    }

    // 2. Tính Current Streak lùi từ hôm nay (hỗ trợ cả ngày đã được Khiên bảo vệ!)
    int currentStreak = 0;
    DateTime cursor = todayUtc;
    final yesterdayStr = AppDateUtils.toIsoDate(
      todayUtc.subtract(const Duration(days: 1)),
    );
    final twoDaysAgoStr = AppDateUtils.toIsoDate(
      todayUtc.subtract(const Duration(days: 2)),
    );

    if (!activeDateSet.contains(todayStr)) {
      if (activeDateSet.contains(yesterdayStr)) {
        cursor = todayUtc.subtract(const Duration(days: 1));
      } else if (activeDateSet.contains(twoDaysAgoStr) &&
          freezesAvailable > 0) {
        // Hôm qua lỡ quên 1 ngày nhưng vẫn còn Khiên -> tạm bảo vệ hôm qua nếu hôm nay vào hoạt động
        frozenDates.add(yesterdayStr);
        freezesAvailable -= 1;
        freezesUsed += 1;
        cursor = todayUtc.subtract(const Duration(days: 2));
      } else {
        cursor = todayUtc.subtract(const Duration(days: 1));
      }
    }

    while (true) {
      final iso = AppDateUtils.toIsoDate(cursor);
      if (activeDateSet.contains(iso)) {
        currentStreak += 1;
        cursor = cursor.subtract(const Duration(days: 1));
      } else if (frozenDates.contains(iso)) {
        // Ngày có Khiên bảo vệ giữ nhịp cầu nối chuỗi nhưng không cộng khống ngày
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    // 3. Lưới 7 ngày gần nhất (đánh dấu cả ngày được Khiên bảo vệ)
    final last7Days = List.generate(7, (i) {
      final d = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i));
      final iso = AppDateUtils.toIsoDate(d);
      return StreakDayPoint(
        isoDate: iso,
        active: activeDateSet.contains(iso),
        isToday: iso == todayStr,
        isFrozen: !activeDateSet.contains(iso) && frozenDates.contains(iso),
      );
    });

    return GamificationSummary(
      level: level,
      maxLevel: kMaxLevel,
      rankTitle: _rankForLevel(level),
      totalXp: safeXp,
      xpIntoLevel: intoLevel,
      xpNeededForNext: needed,
      xpOverMax: overMax,
      progressPercent: progress,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      last7Days: last7Days,
      streakFreezesAvailable: freezesAvailable,
      streakFreezesUsed: freezesUsed,
      frozenDates: frozenDates,
    );
  }

  /// 8 bậc Danh hiệu chuẩn xuyên suốt 100 Cấp độ
  static String _rankForLevel(int level) {
    if (level >= 100) return 'Đấng Sáng Tạo Kỷ Nguyên';
    if (level >= 90) return 'Huyền thoại Kỷ luật';
    if (level >= 70) return 'Đại kiện tướng Thói quen';
    if (level >= 50) return 'Bậc thầy LifeLog';
    if (level >= 31) return 'Chuyên gia Bền bỉ';
    if (level >= 16) return 'Chiến binh Kỷ luật';
    if (level >= 7) return 'Người Kiến tạo';
    return 'Tân binh Khởi hành';
  }
}
