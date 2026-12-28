import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';
import 'activity_model.dart';

/// Quy tắc Hệ thống toàn ứng dụng do Admin tự chủ chỉnh sửa (không cần lập trình lại):
/// điểm XP của cả 7 nguồn kỷ luật, nhịp tặng Khiên băng, nhắc sao lưu JSON & thông tin liên hệ Admin.
class AppSystemRulesConfig {
  const AppSystemRulesConfig({
    this.xpPerTodo = 10,
    this.xpPerActivity = 8,
    this.xpPerGoal = 15,
    this.xpPerMetricLog = 5,
    this.xpPerJournal = 12,
    this.xpPerMoment = 20,
    this.xpPerLifeGoal = 50,
    this.streakDaysPerFreeze = 7,
    this.maxStreakFreezes = 2,
    this.backupReminderDays = 30,
    this.adminContactEmail = '17vovanloi@gmail.com',
    this.appTagline = 'Sống kỷ luật · Ghi dấu hành trình mỗi ngày',
    this.updatedAt,
  });

  static const AppSystemRulesConfig defaults = AppSystemRulesConfig();

  final int xpPerTodo;
  final int xpPerActivity;
  final int xpPerGoal;
  final int xpPerMetricLog;
  final int xpPerJournal;
  final int xpPerMoment;
  final int xpPerLifeGoal;
  final int streakDaysPerFreeze;
  final int maxStreakFreezes;
  final int backupReminderDays;
  final String adminContactEmail;
  final String appTagline;
  final DateTime? updatedAt;

  AppSystemRulesConfig copyWith({
    int? xpPerTodo,
    int? xpPerActivity,
    int? xpPerGoal,
    int? xpPerMetricLog,
    int? xpPerJournal,
    int? xpPerMoment,
    int? xpPerLifeGoal,
    int? streakDaysPerFreeze,
    int? maxStreakFreezes,
    int? backupReminderDays,
    String? adminContactEmail,
    String? appTagline,
  }) {
    return AppSystemRulesConfig(
      xpPerTodo: (xpPerTodo ?? this.xpPerTodo).clamp(1, 200),
      xpPerActivity: (xpPerActivity ?? this.xpPerActivity).clamp(1, 200),
      xpPerGoal: (xpPerGoal ?? this.xpPerGoal).clamp(1, 200),
      xpPerMetricLog: (xpPerMetricLog ?? this.xpPerMetricLog).clamp(1, 200),
      xpPerJournal: (xpPerJournal ?? this.xpPerJournal).clamp(1, 200),
      xpPerMoment: (xpPerMoment ?? this.xpPerMoment).clamp(1, 300),
      xpPerLifeGoal: (xpPerLifeGoal ?? this.xpPerLifeGoal).clamp(5, 500),
      streakDaysPerFreeze:
          (streakDaysPerFreeze ?? this.streakDaysPerFreeze).clamp(3, 30),
      maxStreakFreezes: (maxStreakFreezes ?? this.maxStreakFreezes).clamp(1, 5),
      backupReminderDays:
          (backupReminderDays ?? this.backupReminderDays).clamp(7, 180),
      adminContactEmail: (adminContactEmail ?? this.adminContactEmail).trim(),
      appTagline: (appTagline ?? this.appTagline).trim(),
    );
  }

  Map<String, dynamic> toJsonMap() => <String, dynamic>{
        'xpPerTodo': xpPerTodo,
        'xpPerActivity': xpPerActivity,
        'xpPerGoal': xpPerGoal,
        'xpPerMetricLog': xpPerMetricLog,
        'xpPerJournal': xpPerJournal,
        'xpPerMoment': xpPerMoment,
        'xpPerLifeGoal': xpPerLifeGoal,
        'streakDaysPerFreeze': streakDaysPerFreeze,
        'maxStreakFreezes': maxStreakFreezes,
        'backupReminderDays': backupReminderDays,
        'adminContactEmail': adminContactEmail,
        'appTagline': appTagline,
      };

  Map<String, dynamic> toMap() => <String, dynamic>{
        ...toJsonMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory AppSystemRulesConfig.fromMap(Map<String, dynamic>? data) {
    if (data == null || data.isEmpty) return AppSystemRulesConfig.defaults;
    return AppSystemRulesConfig(
      xpPerTodo: ((data['xpPerTodo'] as num?)?.toInt() ?? 10).clamp(1, 200),
      xpPerActivity:
          ((data['xpPerActivity'] as num?)?.toInt() ?? 8).clamp(1, 200),
      xpPerGoal: ((data['xpPerGoal'] as num?)?.toInt() ?? 15).clamp(1, 200),
      xpPerMetricLog:
          ((data['xpPerMetricLog'] as num?)?.toInt() ?? 5).clamp(1, 200),
      xpPerJournal:
          ((data['xpPerJournal'] as num?)?.toInt() ?? 12).clamp(1, 200),
      xpPerMoment: ((data['xpPerMoment'] as num?)?.toInt() ?? 20).clamp(1, 300),
      xpPerLifeGoal:
          ((data['xpPerLifeGoal'] as num?)?.toInt() ?? 50).clamp(5, 500),
      streakDaysPerFreeze:
          ((data['streakDaysPerFreeze'] as num?)?.toInt() ?? 7).clamp(3, 30),
      maxStreakFreezes:
          ((data['maxStreakFreezes'] as num?)?.toInt() ?? 2).clamp(1, 5),
      backupReminderDays:
          ((data['backupReminderDays'] as num?)?.toInt() ?? 30).clamp(7, 180),
      adminContactEmail:
          ((data['adminContactEmail'] as String?) ?? '17vovanloi@gmail.com')
              .trim(),
      appTagline: ((data['appTagline'] as String?) ??
              'Sống kỷ luật · Ghi dấu hành trình mỗi ngày')
          .trim(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Trạng thái hiển thị từng ngày trên Lịch Streak kiểu Duolingo.
enum StreakCalendarDayState {
  active,
  frozen,
  missed,
  todayPending,
  inactive,
}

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
    this.maxStreakFreezes = kMaxStreakFreezes,
    this.streakDaysPerFreeze = kStreakDaysPerFreeze,
    this.activeDates = const <String>{},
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

  /// Số Khiên Bảo Vệ Chuỗi hiện có (tối đa theo quy tắc Admin `maxStreakFreezes`, tự động cứu 1 ngày quên).
  final int streakFreezesAvailable;

  /// Tổng số Khiên đã tự động kích hoạt để cứu chuỗi.
  final int streakFreezesUsed;

  /// Trần Khiên băng tối đa đang áp dụng từ bảng Quy tắc Hệ thống (mặc định 2, Admin chỉnh 1–5).
  final int maxStreakFreezes;

  /// Số ngày streak liên tiếp để tích 1 Khiên băng mới từ bảng Quy tắc Hệ thống (mặc định 7, Admin chỉnh 3–30).
  final int streakDaysPerFreeze;

  /// Tập toàn bộ ngày ISO (`YYYY-MM-DD`) có hoạt động kỷ luật.
  final Set<String> activeDates;

  /// Tập các ngày ISO đã được Khiên bảo vệ.
  final Set<String> frozenDates;

  bool get isMaxLevel => level >= maxLevel;
  int get remainingXp =>
      isMaxLevel ? 0 : math.max(0, xpNeededForNext - xpIntoLevel);

  /// Số ngày liên tiếp còn cần để nhận thêm 1 Khiên băng miễn phí (0 nếu đã đầy `maxStreakFreezes`).
  int get daysUntilNextFreeze {
    if (streakFreezesAvailable >= maxStreakFreezes) return 0;
    final perFreeze =
        streakDaysPerFreeze < 1 ? kStreakDaysPerFreeze : streakDaysPerFreeze;
    final rem = currentStreak % perFreeze;
    return rem == 0 ? perFreeze : perFreeze - rem;
  }

  /// Ngày bắt đầu sớm nhất trong lịch sử Streak (để xác định ngày bỏ lỡ hợp lệ).
  String? get earliestTrackedIsoDate {
    String? earliest;
    for (final d in activeDates) {
      if (d.trim().isEmpty) continue;
      if (earliest == null || d.compareTo(earliest) < 0) earliest = d;
    }
    for (final d in frozenDates) {
      if (d.trim().isEmpty) continue;
      if (earliest == null || d.compareTo(earliest) < 0) earliest = d;
    }
    return earliest;
  }

  /// Phân loại một ngày ISO trên Lịch Streak: Streak / Đóng băng / Bỏ lỡ / Hôm nay / Khác.
  StreakCalendarDayState classifyDate(
    String isoDate, {
    DateTime? nowOverride,
  }) {
    if (activeDates.contains(isoDate)) return StreakCalendarDayState.active;
    if (frozenDates.contains(isoDate)) return StreakCalendarDayState.frozen;
    final now = nowOverride ?? DateTime.now();
    final todayIso = AppDateUtils.toIsoDate(
      DateTime(now.year, now.month, now.day),
    );
    if (isoDate == todayIso) return StreakCalendarDayState.todayPending;
    final earliest = earliestTrackedIsoDate;
    if (earliest != null &&
        isoDate.compareTo(earliest) > 0 &&
        isoDate.compareTo(todayIso) < 0) {
      return StreakCalendarDayState.missed;
    }
    return StreakCalendarDayState.inactive;
  }

  /// Tính toán 100 Cấp độ (mỗi cấp tăng bậc thang: 50 * (Lv-1)^2), Streak & Khiên Bảo Vệ Chuỗi.
  /// - Cứ mỗi 7 ngày liên tiếp hoạt động: thưởng +1 Khiên Bảo Vệ (tối đa giữ 2 khiên).
  /// - Nếu lỡ bỏ trống đúng 1 ngày giữa chuỗi khi đang có khiên: tự động tiêu 1 khiên để giữ chuỗi!
  factory GamificationSummary.compute({
    required int totalXp,
    required Set<String> activeDateSet,
    DateTime? nowOverride,
    AppSystemRulesConfig rules = AppSystemRulesConfig.defaults,
  }) {
    final daysPerFreeze = rules.streakDaysPerFreeze;
    final maxFreezes = rules.maxStreakFreezes;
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
          if (daysSinceLastAward >= daysPerFreeze) {
            daysSinceLastAward = 0;
            if (freezesAvailable < maxFreezes) {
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
          if (daysSinceLastAward >= daysPerFreeze) {
            daysSinceLastAward = 0;
            if (freezesAvailable < maxFreezes) {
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
      maxStreakFreezes: maxFreezes,
      streakDaysPerFreeze: daysPerFreeze,
      activeDates: Set<String>.unmodifiable(sorted),
      frozenDates: Set<String>.unmodifiable(frozenDates),
    );
  }

  /// Tính tổng XP thực (live XP) từ dữ liệu hiện tại trong app,
  /// đã áp dụng trần chống spam Hoạt động (`ActivityAntiSpamGuard`).
  static int computeLiveXp({
    required int completedTodosCount,
    required List<ActivityLogModel> allActivityLogs,
    required int completedGoalsCount,
    required int metricLogsCount,
    required int journalEntriesCount,
    required int momentsCount,
    required int completedLifeGoalsCount,
    AppSystemRulesConfig rules = AppSystemRulesConfig.defaults,
  }) {
    final cappedActivityUnits =
        ActivityAntiSpamGuard.computeCappedActivityXpUnits(allActivityLogs);
    return completedTodosCount * rules.xpPerTodo +
        cappedActivityUnits * rules.xpPerActivity +
        completedGoalsCount * rules.xpPerGoal +
        metricLogsCount * rules.xpPerMetricLog +
        journalEntriesCount * rules.xpPerJournal +
        momentsCount * rules.xpPerMoment +
        completedLifeGoalsCount * rules.xpPerLifeGoal;
  }

  /// Phần XP cần bảo lưu vào `bankedXp` trước khi xóa các mục đã hoàn thành
  /// (Việc cần làm hằng ngày, Mục tiêu Ma trận, Mục tiêu Cuộc đời) để không mất XP đã đạt.
  /// Ngược lại, nếu người dùng hủy/bỏ tick hoàn thành hoặc xóa Nhật ký / Hoạt động / Chỉ số / Khoảnh khắc
  /// thì không gọi bảo lưu và XP sẽ tự động trừ lại tương ứng.
  static int computeDeletedXpDelta({
    required int liveXpBefore,
    required int liveXpAfter,
  }) {
    return math.max(0, liveXpBefore - liveXpAfter);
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

/// Kết quả kiểm tra chống spam khi ghi nhận Hoạt động (`+1`).
class ActivitySpamCheckResult {
  const ActivitySpamCheckResult({
    required this.allowed,
    this.blockedReason,
    this.retryAfterSeconds = 0,
    this.todayActivityCount = 0,
    this.willGrantXp = true,
  });

  final bool allowed;
  final String? blockedReason;
  final int retryAfterSeconds;
  final int todayActivityCount;
  final bool willGrantXp;
}

/// Bộ lọc chống spam Hoạt động (`+1`):
/// 1) Giãn cách tối thiểu 60 giây giữa 2 lần `+1` cùng một hoạt động trong cùng ngày
///    (và 10 giây nếu ghi bù sang ngày khác) để chặn bấm liên tục.
/// 2) Giới hạn cứng tối đa 10 lần/ngày cho mỗi hoạt động.
/// 3) Trần cộng XP hằng ngày: tối đa 3 lần/hoạt động/ngày (+24 XP) và 12 lần toàn bộ hoạt động/ngày (+96 XP);
///    các lần vượt trần (tới mốc 10 lần/ngày) vẫn lưu lịch sử đếm nhưng không cày thêm XP.
class ActivityAntiSpamGuard {
  ActivityAntiSpamGuard._();

  static const int kCooldownSeconds = 60;
  static const int kCrossDateCooldownSeconds = 10;
  static const int kMaxLogsPerActivityPerDay = 10;
  static const int kMaxXpLogsPerActivityPerDay = 3;
  static const int kMaxTotalXpActivityLogsPerDay = 12;

  static int _safeCount(ActivityLogModel log) => log.count > 0 ? log.count : 1;

  /// Đếm số đơn vị Hoạt động hợp lệ để cộng XP sau khi áp trần mỗi ngày.
  static int computeCappedActivityXpUnits(List<ActivityLogModel> logs) {
    if (logs.isEmpty) return 0;
    final perDateActivity = <String, Map<String, int>>{};
    for (final log in logs) {
      final dateKey = log.loggedDate.trim().isEmpty
          ? '__unknown__'
          : log.loggedDate.trim();
      final actKey = log.activityId.trim().isEmpty
          ? log.id
          : log.activityId.trim();
      final dateBucket =
          perDateActivity.putIfAbsent(dateKey, () => <String, int>{});
      final prev = dateBucket[actKey] ?? 0;
      dateBucket[actKey] = math.min(
        kMaxXpLogsPerActivityPerDay,
        prev + _safeCount(log),
      );
    }

    int totalCappedUnits = 0;
    for (final dateBucket in perDateActivity.values) {
      int daySum = 0;
      for (final units in dateBucket.values) {
        daySum += units;
      }
      totalCappedUnits += math.min(kMaxTotalXpActivityLogsPerDay, daySum);
    }
    return totalCappedUnits;
  }

  /// Kiểm tra một thao tác `+1` có hợp lệ hay đang spam.
  static ActivitySpamCheckResult checkCanLog({
    required String activityId,
    required List<ActivityLogModel> existingLogs,
    required String loggedDate,
    List<DateTime> recentSessionTimesForActivity = const <DateTime>[],
    int recentSessionCountForDate = 0,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final cleanDate = loggedDate.trim();

    int existingSameDateCount = 0;
    DateTime? latestSameDateAt;
    DateTime? latestAnyDateAt;

    for (final log in existingLogs) {
      if (log.activityId != activityId) continue;
      if (log.loggedDate == cleanDate) {
        existingSameDateCount += _safeCount(log);
        if (log.createdAt != null &&
            (latestSameDateAt == null ||
                log.createdAt!.isAfter(latestSameDateAt))) {
          latestSameDateAt = log.createdAt;
        }
      }
      if (log.createdAt != null &&
          (latestAnyDateAt == null || log.createdAt!.isAfter(latestAnyDateAt))) {
        latestAnyDateAt = log.createdAt;
      }
    }

    for (final ts in recentSessionTimesForActivity) {
      if (latestAnyDateAt == null || ts.isAfter(latestAnyDateAt)) {
        latestAnyDateAt = ts;
      }
      if (AppDateUtils.toIsoDate(ts) == cleanDate &&
          (latestSameDateAt == null || ts.isAfter(latestSameDateAt))) {
        latestSameDateAt = ts;
      }
    }

    final effectiveSameDateCount =
        math.max(existingSameDateCount, recentSessionCountForDate);

    if (effectiveSameDateCount >= kMaxLogsPerActivityPerDay) {
      return ActivitySpamCheckResult(
        allowed: false,
        blockedReason:
            'Đã đạt giới hạn tối đa $kMaxLogsPerActivityPerDay lần/ngày cho hoạt động này (chống spam).',
        todayActivityCount: effectiveSameDateCount,
        willGrantXp: false,
      );
    }

    if (latestSameDateAt != null) {
      final elapsed = current.difference(latestSameDateAt).inSeconds;
      if (elapsed >= 0 && elapsed < kCooldownSeconds) {
        final remain = kCooldownSeconds - elapsed;
        return ActivitySpamCheckResult(
          allowed: false,
          blockedReason:
              'Vui lòng chờ $remain giây nữa trước khi +1 lại hoạt động này (chống spam).',
          retryAfterSeconds: remain,
          todayActivityCount: effectiveSameDateCount,
          willGrantXp: false,
        );
      }
    }

    if (latestAnyDateAt != null) {
      final elapsed = current.difference(latestAnyDateAt).inSeconds;
      if (elapsed >= 0 && elapsed < kCrossDateCooldownSeconds) {
        final remain = kCrossDateCooldownSeconds - elapsed;
        return ActivitySpamCheckResult(
          allowed: false,
          blockedReason:
              'Thao tác quá nhanh, vui lòng chờ $remain giây rồi thử lại.',
          retryAfterSeconds: remain,
          todayActivityCount: effectiveSameDateCount,
          willGrantXp: false,
        );
      }
    }

    // Kiểm tra xem lần ghi nhận mới này có còn trong hạn mức cộng XP của ngày đó không
    final dayLogs =
        existingLogs.where((l) => l.loggedDate == cleanDate).toList();
    final unitsBefore = computeCappedActivityXpUnits(dayLogs);
    final unitsAfter = computeCappedActivityXpUnits([
      ...dayLogs,
      ActivityLogModel(
        id: '__probe__',
        activityId: activityId,
        loggedDate: cleanDate,
        count: 1,
        createdAt: current,
      ),
    ]);
    final willGrantXp = unitsAfter > unitsBefore &&
        effectiveSameDateCount < kMaxXpLogsPerActivityPerDay;

    return ActivitySpamCheckResult(
      allowed: true,
      todayActivityCount: effectiveSameDateCount,
      willGrantXp: willGrantXp,
    );
  }
}
