import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/activity_model.dart';
import '../../models/calendar_model.dart';
import '../../models/daily_todo_model.dart';
import '../../models/day_counter_model.dart';
import '../../models/eisenhower_goal_model.dart';
import '../../models/future_letter_model.dart';
import '../../models/gamification_model.dart';
import '../../models/journal_entry_model.dart';
import '../../models/life_goal_model.dart';
import '../../models/metric_model.dart';
import '../../models/moment_model.dart';
import '../../models/permanent_note_model.dart';
import '../../models/social_model.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/premium_ui.dart';

/// Tab cuối: Thống kê All — Tổng quan toàn bộ tính năng LifeLog:
/// RPG Cấp độ & Streak, Hoạt động 12 tháng, Việc cần làm, Ma trận Eisenhower Q1–Q4,
/// Hồ sơ Chỉ số, Nhật ký, Thư tương lai, Ghi chú Vĩnh viễn, Mục tiêu Cuộc đời,
/// Khoảnh khắc, Đếm ngày, Lịch, Bạn bè & Thử thách Nhóm Kỷ luật.
class StatsTab extends StatefulWidget {
  const StatsTab({
    super.key,
    required this.activities,
    required this.allActivityLogs,
    required this.allTodos,
    required this.allGoals,
    required this.metrics,
    required this.allMetricLogs,
    this.gamification,
    this.allJournalEntries = const <JournalEntryModel>[],
    this.allFutureLetters = const <FutureLetterModel>[],
    this.allPermanentNotes = const <PermanentNoteModel>[],
    this.allPermanentNoteSections = const <PermanentNoteSectionModel>[],
    this.allMoments = const <MomentModel>[],
    this.allLifeGoals = const <LifeGoalModel>[],
    this.allCounters = const <DayCounterModel>[],
    this.allCalendarEvents = const <CalendarEventModel>[],
    this.allStarredDays = const <StarredDayModel>[],
    this.friendships = const <FriendshipModel>[],
    this.friendMessages = const <FriendMessageModel>[],
    this.disciplineGroups = const <DisciplineGroupModel>[],
    this.currentUid,
  });

  final List<ActivityModel> activities;
  final List<ActivityLogModel> allActivityLogs;
  final List<DailyTodoModel> allTodos;
  final List<EisenhowerGoalModel> allGoals;
  final List<MetricModel> metrics;
  final List<MetricLogModel> allMetricLogs;
  final GamificationSummary? gamification;
  final List<JournalEntryModel> allJournalEntries;
  final List<FutureLetterModel> allFutureLetters;
  final List<PermanentNoteModel> allPermanentNotes;
  final List<PermanentNoteSectionModel> allPermanentNoteSections;
  final List<MomentModel> allMoments;
  final List<LifeGoalModel> allLifeGoals;
  final List<DayCounterModel> allCounters;
  final List<CalendarEventModel> allCalendarEvents;
  final List<StarredDayModel> allStarredDays;
  final List<FriendshipModel> friendships;
  final List<FriendMessageModel> friendMessages;
  final List<DisciplineGroupModel> disciplineGroups;
  final String? currentUid;

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  int _selectedYear = DateTime.now().year;
  int? _focusedMonth; // 1..12 khi người dùng chạm vào 1 cột

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final yearPrefix = _selectedYear.toString().padLeft(4, '0');

    final monthlyTotals = List<int>.filled(12, 0);
    final activeDaysInYear = <String>{};
    int totalLogsInYear = 0;
    int allTimeActivityTotal = 0;

    for (final log in widget.allActivityLogs) {
      final count = log.count > 0 ? log.count : 1;
      allTimeActivityTotal += count;
      if (log.loggedDate.startsWith(yearPrefix)) {
        totalLogsInYear += count;
        activeDaysInYear.add(log.loggedDate);
        final parts = log.loggedDate.split('-');
        if (parts.length >= 2) {
          final m = int.tryParse(parts[1]);
          if (m != null && m >= 1 && m <= 12) {
            monthlyTotals[m - 1] += count;
          }
        }
      }
    }

    int completedTodosInYear = 0;
    for (final t in widget.allTodos) {
      if (t.isCompleted && t.targetDate.startsWith(yearPrefix)) {
        completedTodosInYear += 1;
        activeDaysInYear.add(t.targetDate);
      }
    }

    // Đồng bộ thêm 5 nguồn còn lại (Ma trận, Chỉ số, Nhật ký, Khoảnh khắc, Mục tiêu Cuộc đời)
    // để "Ngày tích cực" khớp 100% với chuỗi Streak ở Tổng quan!
    for (final g in widget.allGoals) {
      if (g.isCompleted && g.completedAt != null) {
        final iso = AppDateUtils.toIsoDate(g.completedAt!);
        if (iso.startsWith(yearPrefix)) activeDaysInYear.add(iso);
      }
    }
    for (final ml in widget.allMetricLogs) {
      if (ml.recordedDate.startsWith(yearPrefix)) {
        activeDaysInYear.add(ml.recordedDate);
      }
    }
    int journalCountInYear = 0;
    for (final j in widget.allJournalEntries) {
      if (j.entryDate.startsWith(yearPrefix)) {
        journalCountInYear += 1;
        activeDaysInYear.add(j.entryDate);
      }
    }
    int momentsCountInYear = 0;
    int photosCountInYear = 0;
    for (final m in widget.allMoments) {
      if (m.momentDate.startsWith(yearPrefix)) {
        momentsCountInYear += 1;
        photosCountInYear += m.photoCount;
        activeDaysInYear.add(m.momentDate);
      }
    }
    for (final lg in widget.allLifeGoals) {
      if (lg.isCompleted && lg.completedAt != null) {
        final iso = AppDateUtils.toIsoDate(lg.completedAt!);
        if (iso.startsWith(yearPrefix)) activeDaysInYear.add(iso);
      }
    }
    final completedLifeGoalsCount =
        widget.allLifeGoals.where((g) => g.isCompleted).length;
    final archivedLifeGoalsCount =
        widget.allLifeGoals.where((g) => g.isArchived).length;
    int totalLifeSteps = 0;
    int doneLifeSteps = 0;
    for (final lg in widget.allLifeGoals) {
      totalLifeSteps += lg.steps.length;
      doneLifeSteps += lg.completedStepsCount;
    }

    // Đồng bộ check-in Nhóm Thử thách Kỷ luật của người dùng vào Ngày tích cực
    int myGroupCheckInsInYear = 0;
    int myGroupTotalCheckIns = 0;
    int myGroupBestStreak = 0;
    if (widget.currentUid != null) {
      for (final g in widget.disciplineGroups) {
        final dates = (g.memberCheckIns[widget.currentUid!] ?? const <String>[])
            .toSet();
        myGroupTotalCheckIns += dates.length;
        for (final d in dates) {
          if (d.startsWith(yearPrefix)) {
            myGroupCheckInsInYear += 1;
            activeDaysInYear.add(d);
          }
        }
        final b = g.memberBestStreak(widget.currentUid!);
        if (b > myGroupBestStreak) myGroupBestStreak = b;
      }
    }

    // Thư tương lai, Ghi chú Vĩnh viễn, Đếm ngày, Lịch, Bạn bè
    final deliveredLettersCount =
        widget.allFutureLetters.where((l) => l.isDelivered()).length;
    final sealedLettersCount =
        widget.allFutureLetters.where((l) => !l.isDelivered()).length;
    final archivedLettersCount = widget.allFutureLetters
        .where((l) => l.isDelivered() && l.isArchived)
        .length;

    final noteMediaCount = widget.allPermanentNotes
        .fold<int>(0, (sum, n) => sum + n.mediaItems.length);
    final activeCountersCount =
        widget.allCounters.where((c) => !c.isArchived).length;
    final archivedCountersCount =
        widget.allCounters.where((c) => c.isArchived).length;
    final starredInYearCount = widget.allStarredDays
        .where((s) => s.dateIso.startsWith(yearPrefix))
        .length;
    final acceptedFriendsCount =
        widget.friendships.where((f) => f.isAccepted).length;
    final receivedFriendMsgsCount = widget.currentUid == null
        ? widget.friendMessages.length
        : widget.friendMessages
            .where((m) => m.isIncomingFor(widget.currentUid!))
            .length;
    final sentFriendMsgsCount = widget.currentUid == null
        ? 0
        : widget.friendMessages
            .where((m) => !m.isIncomingFor(widget.currentUid!))
            .length;
    final archivedFriendMsgsCount = widget.currentUid == null
        ? 0
        : widget.friendMessages
            .where((m) => m.isArchivedFor(widget.currentUid!))
            .length;

    final maxMonthly = monthlyTotals.fold<int>(0, math.max);
    final activeActivities =
        widget.activities.where((a) => !a.isArchived).toList();
    final activeMetrics = widget.metrics
        .where((m) => !m.isArchived)
        .map((m) =>
            MetricWithLogs.compute(metric: m, allLogs: widget.allMetricLogs))
        .toList();

    final completedGoalsCount =
        widget.allGoals.where((g) => g.isCompleted).length;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: AppTheme.accentEmerald,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: AppTheme.emeraldGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Thống kê All',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkSubtleSurface
                        : const Color(0xFFEAF6FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedYear -= 1;
                            _focusedMonth = null;
                          });
                        },
                        icon: const Icon(Icons.chevron_left_rounded, size: 19),
                        visualDensity: VisualDensity.compact,
                      ),
                      Text(
                        '$_selectedYear',
                        style: AppTheme.monoStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppTheme.babyBlueMid
                              : AppTheme.primaryDeep,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedYear += 1;
                            _focusedMonth = null;
                          });
                        },
                        icon: const Icon(Icons.chevron_right_rounded, size: 19),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.gamification != null) ...[
          const SizedBox(height: 12),
          StaggeredFadeSlide(
            index: 1,
            child: DepthCard(
              accentGlow: AppTheme.primaryBrand,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.brandButtonGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.gamification!.level}',
                        style: AppTheme.monoStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LV.${widget.gamification!.level} · ${widget.gamification!.rankTitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${widget.gamification!.totalXp} XP · 🔥 ${widget.gamification!.currentStreak} ngày (Kỷ lục ${widget.gamification!.bestStreak})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.monoStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),

        StaggeredFadeSlide(
          index: 1,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.56,
            children: [
              _KpiCard(
                icon: Icons.local_fire_department_rounded,
                color: AppTheme.accentCoral,
                label: 'Hoạt động $_selectedYear',
                value: totalLogsInYear,
                suffix: 'lần',
              ),
              _KpiCard(
                icon: Icons.event_available_rounded,
                color: AppTheme.accentEmerald,
                label: 'Ngày tích cực',
                value: activeDaysInYear.length,
                suffix: 'ngày',
              ),
              _KpiCard(
                icon: Icons.emoji_events_rounded,
                color: AppTheme.accentWarm,
                label: 'Tổng tích lũy',
                value: allTimeActivityTotal,
                suffix: 'lần',
              ),
              _KpiCard(
                icon: Icons.check_circle_rounded,
                color: AppTheme.primaryDeep,
                label: 'Việc đã xong',
                value: completedTodosInYear,
                suffix: 'việc',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        StaggeredFadeSlide(
          index: 2,
          child: DepthCard(
            accentGlow: AppTheme.primaryBrand,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tần suất hoạt động 12 tháng ($_selectedYear)',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (_focusedMonth != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentWarm,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'T$_focusedMonth: ${monthlyTotals[_focusedMonth! - 1]} lần',
                          style: AppTheme.monoStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Chạm vào từng cột tháng để xem chi tiết số lần thực hiện',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 180,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(12, (idx) {
                      final count = monthlyTotals[idx];
                      final ratio =
                          maxMonthly > 0 ? (count / maxMonthly) : 0.0;
                      final isFocused = _focusedMonth == idx + 1;
                      final isCurrentMonth =
                          _selectedYear == DateTime.now().year &&
                              idx + 1 == DateTime.now().month;

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _focusedMonth =
                                  _focusedMonth == idx + 1 ? null : idx + 1;
                            });
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (count > 0)
                                Text(
                                  '$count',
                                  style: AppTheme.monoStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: isFocused
                                        ? AppTheme.accentWarm
                                        : Colors.grey.shade500,
                                  ),
                                ),
                              const SizedBox(height: 5),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 360),
                                    curve: Curves.easeOutCubic,
                                    width: isFocused ? 18 : 15,
                                    height: count == 0
                                        ? 6
                                        : math.max(12, ratio * 126),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(7),
                                      gradient: count > 0
                                          ? LinearGradient(
                                              begin: Alignment.bottomCenter,
                                              end: Alignment.topCenter,
                                              colors: isFocused
                                                  ? const [
                                                      Color(0xFFF43F5E),
                                                      Color(0xFFFBBF24),
                                                    ]
                                                  : const [
                                                      Color(0xFF0EA5E9),
                                                      Color(0xFF34D399),
                                                    ],
                                            )
                                          : null,
                                      color: count == 0
                                          ? (isDark
                                              ? const Color(0xFF1A2937)
                                              : const Color(0xFFE0F2FE))
                                          : null,
                                      boxShadow: count > 0 && isFocused
                                          ? [
                                              BoxShadow(
                                                color: AppTheme.accentAmber
                                                    .withValues(alpha: 0.42),
                                                blurRadius: 10,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'T${idx + 1}',
                                style: AppTheme.monoStyle(
                                  fontSize: 10,
                                  fontWeight: isFocused || isCurrentMonth
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isFocused
                                      ? AppTheme.accentWarm
                                      : isCurrentMonth
                                          ? (isDark
                                              ? AppTheme.babyBlueMid
                                              : AppTheme.primaryDeep)
                                          : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        StaggeredFadeSlide(
          index: 3,
          child: DepthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Bảng tổng kết Hoạt động ($_selectedYear)',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                if (activeActivities.isEmpty)
                  Text(
                    'Chưa có hoạt động nào để thống kê.',
                    style:
                        TextStyle(fontSize: 12.5, color: Colors.grey.shade500),
                  )
                else
                  ...activeActivities.map((act) {
                    final stats = ActivityWithStats.compute(
                      activity: act,
                      allLogs: widget.allActivityLogs,
                      selectedDate: '$yearPrefix-01-01',
                    );
                    final color = colorFromHex(act.colorHex);
                    final share = totalLogsInYear > 0
                        ? (stats.yearCount / totalLogsInYear).clamp(0.0, 1.0)
                        : 0.0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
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
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    act.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${stats.yearCount} lần (${(share * 100).round()}%)',
                                  style: AppTheme.monoStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBrand
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Tổng: ${stats.allTimeCount} lần',
                                    style: AppTheme.monoStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppTheme.babyBlueMid
                                          : AppTheme.primaryDeep,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: Container(
                                height: 6,
                                color: isDark
                                    ? const Color(0xFF1A2937)
                                    : const Color(0xFFE0F2FE),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 0, end: share),
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, val, _) {
                                    return FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: val,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          gradient: LinearGradient(
                                            colors: [
                                              color,
                                              color.withValues(alpha: 0.65),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        StaggeredFadeSlide(
          index: 4,
          child: DepthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'Tổng quan Chỉ số & Ma trận',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBrand.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'Ma trận: $completedGoalsCount/${widget.allGoals.length} xong',
                        style: AppTheme.monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppTheme.babyBlueMid
                              : AppTheme.primaryDeep,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: EisenhowerQuadrant.values.map((q) {
                    final qGoals =
                        widget.allGoals.where((g) => g.quadrant == q).toList();
                    final qDone = qGoals.where((g) => g.isCompleted).length;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: q == EisenhowerQuadrant.eliminate ? 0 : 6,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: q.color.withValues(alpha: isDark ? 0.14 : 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: q.color.withValues(alpha: 0.30),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                q.code,
                                style: AppTheme.monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: q.color,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$qDone/${qGoals.length}',
                                style: AppTheme.monoStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                if (activeMetrics.isEmpty)
                  Text(
                    'Chưa có chỉ số nào đang theo dõi.',
                    style:
                        TextStyle(fontSize: 12.5, color: Colors.grey.shade500),
                  )
                else
                  ...activeMetrics.map((m) {
                    final accent = colorFromHex(m.metric.colorHex);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                m.metric.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              m.latestValue != null
                                  ? '${MetricWithLogs.formatValue(m.latestValue!, m.metric.unit)} ${m.metric.unit}'
                                  : '-- ${m.metric.unit}',
                              style: AppTheme.monoStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${m.logs.length} mốc)',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        StaggeredFadeSlide(
          index: 5,
          child: DepthCard(
            accentGlow: AppTheme.accentLavender,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Nhật ký, Khoảnh khắc & Mục tiêu ($_selectedYear)',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.menu_book_rounded,
                        color: AppTheme.accentLavender,
                        value: '$journalCountInYear',
                        label: 'Dòng nhật ký',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.photo_library_rounded,
                        color: AppTheme.accentPink,
                        value: '$momentsCountInYear',
                        label: '$photosCountInYear ảnh lưu',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.emoji_events_rounded,
                        color: AppTheme.accentWarm,
                        value:
                            '$completedLifeGoalsCount/${widget.allLifeGoals.length}',
                        label: 'Mục tiêu đời',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.mail_lock_rounded,
                        color: AppTheme.primaryDeep,
                        value: '$deliveredLettersCount/$sealedLettersCount',
                        label: 'Thư mở/chờ ($archivedLettersCount lưu)',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.push_pin_rounded,
                        color: AppTheme.accentTeal,
                        value: '${widget.allPermanentNotes.length}',
                        label:
                            '${widget.allPermanentNoteSections.length} phần · $noteMediaCount tệp',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.checklist_rounded,
                        color: AppTheme.accentEmerald,
                        value: '$doneLifeSteps/$totalLifeSteps',
                        label: 'Bước ($archivedLifeGoalsCount lưu)',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        StaggeredFadeSlide(
          index: 6,
          child: DepthCard(
            accentGlow: AppTheme.accentOrange,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Đếm ngày & Lịch LifeLog',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.hourglass_bottom_rounded,
                        color: AppTheme.accentOrange,
                        value: '$activeCountersCount',
                        label: 'Đếm ngày ($archivedCountersCount lưu)',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.star_rounded,
                        color: AppTheme.accentAmber,
                        value: '$starredInYearCount/${widget.allStarredDays.length}',
                        label: 'Ngày gắn sao',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.event_note_rounded,
                        color: AppTheme.primaryDeep,
                        value: '${widget.allCalendarEvents.length}',
                        label: 'Sự kiện Lịch',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        StaggeredFadeSlide(
          index: 7,
          child: DepthCard(
            accentGlow: const Color(0xFF6366F1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Bạn bè & Thử thách Nhóm Kỷ luật',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.people_rounded,
                        color: const Color(0xFF6366F1),
                        value: '$acceptedFriendsCount',
                        label: 'Bạn bè',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.groups_rounded,
                        color: AppTheme.accentEmerald,
                        value: '${widget.disciplineGroups.length}',
                        label: '$myGroupCheckInsInYear check-in · 🔥$myGroupBestStreak',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.forum_rounded,
                        color: AppTheme.accentPink,
                        value: '$receivedFriendMsgsCount/$sentFriendMsgsCount',
                        label: 'Thư bạn ($archivedFriendMsgsCount lưu)',
                      ),
                    ),
                  ],
                ),
                if (myGroupTotalCheckIns > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Tổng tích lũy check-in nhóm kỷ luật: $myGroupTotalCheckIns lần · Kỷ lục liên tiếp: $myGroupBestStreak ngày',
                    textAlign: TextAlign.center,
                    style: AppTheme.monoStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniYearStatTile extends StatelessWidget {
  const _MiniYearStatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSubtleSurface : AppTheme.lightSubtleSurface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.monoStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.suffix,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return DepthCard(
      accentGlow: color,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: AnimatedCountText(
                  value: value,
                  style: AppTheme.monoStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Text(
                suffix,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
