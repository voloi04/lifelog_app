import 'dart:math' as math;

import '../core/utils/date_utils.dart';

class StreakDayPoint {
  const StreakDayPoint({
    required this.isoDate,
    required this.active,
    required this.isToday,
  });

  final String isoDate;
  final bool active;
  final bool isToday;
}

/// Dữ liệu Game hóa RPG: **100 Cấp độ** & **8 bậc Danh hiệu**, Thanh XP & Chuỗi Streak.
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
  });

  static const int kMaxLevel = 100;
  static const int kMaxLevelMinXp = 50 * (kMaxLevel - 1) * (kMaxLevel - 1);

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

  bool get isMaxLevel => level >= maxLevel;
  int get remainingXp =>
      isMaxLevel ? 0 : math.max(0, xpNeededForNext - xpIntoLevel);

  /// Tính toán 100 Cấp độ (mỗi cấp tăng bậc thang: 50 * (Lv-1)^2) & Streak.
  /// Sau khi chạm mốc Cấp 100 (490,050 XP), cấp giữ ở 100 và tiếp tục tích lũy XP.
  factory GamificationSummary.compute({
    required int totalXp,
    required Set<String> activeDateSet,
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

    final today = DateTime.now();
    final todayStr = AppDateUtils.toIsoDate(today);

    // Tính Best Streak trên toàn bộ lịch sử ngày có tương tác
    final sorted = activeDateSet.toList()..sort();
    int bestStreak = 0;
    if (sorted.isNotEmpty) {
      bestStreak = 1;
      int running = 1;
      for (int i = 1; i < sorted.length; i++) {
        final prev = DateTime.parse('${sorted[i - 1]}T00:00:00Z');
        final curr = DateTime.parse('${sorted[i]}T00:00:00Z');
        final diff = curr.difference(prev).inDays;
        if (diff == 1) {
          running += 1;
          if (running > bestStreak) bestStreak = running;
        } else if (diff > 1) {
          running = 1;
        }
      }
    }

    // Tính Current Streak từ hôm nay (hoặc hôm qua nếu hôm nay chưa hoàn thành việc nào)
    int currentStreak = 0;
    DateTime cursor = DateTime.utc(today.year, today.month, today.day);
    if (!activeDateSet.contains(todayStr)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (true) {
      final iso = AppDateUtils.toIsoDate(cursor);
      if (activeDateSet.contains(iso)) {
        currentStreak += 1;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    // Lưới 7 ngày gần nhất
    final last7Days = List.generate(7, (i) {
      final d = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i));
      final iso = AppDateUtils.toIsoDate(d);
      return StreakDayPoint(
        isoDate: iso,
        active: activeDateSet.contains(iso),
        isToday: iso == todayStr,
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
