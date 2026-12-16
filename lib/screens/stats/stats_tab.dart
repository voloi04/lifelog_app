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
import '../../models/study_model.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/lifelog_wrapped_sheet.dart';
import '../../widgets/premium_ui.dart';

/// Kết quả tổng hợp cảm xúc chủ đạo trong 1 ngày cho Lịch nhiệt Cảm xúc.
class DayDominantMoodResult {
  const DayDominantMoodResult({
    required this.mood,
    required this.counts,
    required this.sampleEntry,
  });

  final JournalMood mood;
  final Map<JournalMood, int> counts;
  final JournalEntryModel sampleEntry;
}

/// Tìm cảm xúc xuất hiện **nhiều nhất** trong cùng một ngày (không lấy cảm xúc đầu tiên).
/// Nếu có từ 2 cảm xúc bằng nhau về số lần -> ưu tiên cảm xúc được ghi gần nhất trong ngày.
DayDominantMoodResult? resolveDominantMoodForDay(
  List<JournalEntryModel> entriesForDate,
) {
  final tagged = entriesForDate.where((e) => e.mood != null).toList();
  if (tagged.isEmpty) return null;

  // Sắp xếp mới nhất lên đầu theo writtenTime / createdAt để giải hòa ưu tiên dòng mới nhất
  tagged.sort((a, b) {
    final tCmp = b.writtenTime.compareTo(a.writtenTime);
    if (tCmp != 0) return tCmp;
    final aTs = a.createdAt?.millisecondsSinceEpoch ?? 0;
    final bTs = b.createdAt?.millisecondsSinceEpoch ?? 0;
    return bTs.compareTo(aTs);
  });

  final counts = <JournalMood, int>{};
  final latestEntryForMood = <JournalMood, JournalEntryModel>{};
  for (final e in tagged) {
    final m = e.mood!;
    counts[m] = (counts[m] ?? 0) + 1;
    latestEntryForMood.putIfAbsent(m, () => e);
  }

  JournalMood? winner;
  int maxCount = -1;
  // Duyệt theo thứ tự mới nhất -> cũ nhất để khi bằng số lần, cảm xúc mới nhất thắng
  for (final e in tagged) {
    final m = e.mood!;
    final c = counts[m] ?? 0;
    if (c > maxCount) {
      maxCount = c;
      winner = m;
    }
  }
  if (winner == null) return null;
  return DayDominantMoodResult(
    mood: winner,
    counts: counts,
    sampleEntry: latestEntryForMood[winner]!,
  );
}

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
    this.allStudySessions = const <StudyPracticeSessionModel>[],
    this.currentUid,
    this.displayName,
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
  final List<StudyPracticeSessionModel> allStudySessions;
  final String? currentUid;
  final String? displayName;

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  int _selectedYear = DateTime.now().year;
  int? _focusedMonth; // 1..12 khi người dùng chạm vào 1 cột

  /// Popup nhỏ gọn hiển thị đầy đủ 100% tiêu đề, giá trị & chi tiết khi bấm vào các ô thống kê nhỏ.
  void _showStatInfoPopup({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required List<String> details,
  }) {
    HapticFeedback.selectionClick();
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: color.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(icon, color: color, size: 21),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.14 : 0.08),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: color.withValues(alpha: 0.26)),
                  ),
                  child: Text(
                    value,
                    style: AppTheme.monoStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final line in details)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              width: 5.5,
                              height: 5.5,
                              decoration: BoxDecoration(
                                color: color,
                                // unslop-anything-ignore status-dot (chú giải màu chỉ số)
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              line,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.42,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey.shade200
                                    : const Color(0xFF334155),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Đóng',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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
    final moodCountsInYear = <JournalMood, int>{};
    final journalEntriesByDate = <String, List<JournalEntryModel>>{};
    for (final j in widget.allJournalEntries) {
      journalEntriesByDate.putIfAbsent(j.entryDate, () => []).add(j);
      if (j.entryDate.startsWith(yearPrefix)) {
        journalCountInYear += 1;
        activeDaysInYear.add(j.entryDate);
        if (j.mood != null) {
          moodCountsInYear[j.mood!] = (moodCountsInYear[j.mood!] ?? 0) + 1;
        }
      }
    }
    final dominantMoodByDate = <String, DayDominantMoodResult>{};
    journalEntriesByDate.forEach((iso, list) {
      final dom = resolveDominantMoodForDay(list);
      if (dom != null) dominantMoodByDate[iso] = dom;
    });
    final sortedYearMoods = [...JournalMood.values]
      ..sort((a, b) => (moodCountsInYear[b] ?? 0).compareTo(moodCountsInYear[a] ?? 0));
    final totalMoodTaggedInYear =
        moodCountsInYear.values.fold<int>(0, (sum, c) => sum + c);
    final nowDate = DateTime.now();
    final last30DaysIso = List<String>.generate(30, (i) {
      final d = DateTime(nowDate.year, nowDate.month, nowDate.day)
          .subtract(Duration(days: 29 - i));
      return AppDateUtils.toIsoDate(d);
    });
    int momentsCountInYear = 0;
    int photosCountInYear = 0;
    int videosCountInYear = 0;
    for (final m in widget.allMoments) {
      if (m.momentDate.startsWith(yearPrefix)) {
        momentsCountInYear += 1;
        photosCountInYear += m.photoCount;
        videosCountInYear += m.videoCount;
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
    for (final st in widget.allStudySessions) {
      if (st.isXpEligible && st.practicedDate.startsWith(yearPrefix)) {
        activeDaysInYear.add(st.practicedDate);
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

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          sliver: SliverList.list(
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
              onTap: () => _showStatInfoPopup(
                icon: Icons.military_tech_rounded,
                color: AppTheme.primaryDeep,
                title: 'Hành trình RPG & Chuỗi Streak',
                value:
                    'LV.${widget.gamification!.level} · ${widget.gamification!.rankTitle}',
                details: [
                  'Tổng điểm kinh nghiệm: ${widget.gamification!.totalXp} XP',
                  'Chuỗi kỷ luật hiện tại: ${widget.gamification!.currentStreak} ngày liên tiếp',
                  'Kỷ lục chuỗi cao nhất: ${widget.gamification!.bestStreak} ngày',
                ],
              ),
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
                        Row(
                          children: [
                            Text(
                              '${widget.gamification!.totalXp} XP · ',
                              style: AppTheme.monoStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryDeep,
                              ),
                            ),
                            const Icon(
                              Icons.local_fire_department_rounded,
                              size: 13,
                              color: AppTheme.accentWarm,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                '${widget.gamification!.currentStreak} ngày (Kỷ lục ${widget.gamification!.bestStreak})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryDeep,
                                ),
                              ),
                            ),
                          ],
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

        // Banner LifeLog Wrapped — xuất ảnh tổng kết Tháng / Năm sắc nét
        StaggeredFadeSlide(
          index: 1,
          child: DepthCard(
            accentGlow: AppTheme.aquaSplashDeep,
            onTap: () {
              HapticFeedback.selectionClick();
              showLifeLogWrappedSheet(
                context,
                displayName: widget.displayName ?? 'Bạn',
                gamification: widget.gamification,
                activities: widget.activities,
                allActivityLogs: widget.allActivityLogs,
                allTodos: widget.allTodos,
                allJournalEntries: widget.allJournalEntries,
                allMoments: widget.allMoments,
                allLifeGoals: widget.allLifeGoals,
                allGoals: widget.allGoals,
                allMetricLogs: widget.allMetricLogs,
                disciplineGroups: widget.disciplineGroups,
                allStudySessions: widget.allStudySessions,
                currentUid: widget.currentUid,
                initialYear: _selectedYear,
                initialMonth: _focusedMonth ?? DateTime.now().month,
              );
            },
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.aquaSplash.withValues(
                      alpha: isDark ? 0.24 : 0.22,
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppTheme.aquaSplashDeep,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LifeLog Wrapped · Tổng kết Tháng / Năm',
                        style: TextStyle(
                          fontSize: 13.8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tạo thẻ ảnh tổng kết hành trình đẹp mắt để lưu hoặc chia sẻ',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.aquaSplashDeep,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Text(
                    'Xem thẻ',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
                onTap: () => _showStatInfoPopup(
                  icon: Icons.local_fire_department_rounded,
                  color: AppTheme.accentCoral,
                  title: 'Tổng số lần hoạt động năm $_selectedYear',
                  value: '$totalLogsInYear lần',
                  details: [
                    'Số hoạt động đang theo dõi: ${activeActivities.length}',
                    'Tổng tích lũy toàn thời gian: $allTimeActivityTotal lần',
                  ],
                ),
              ),
              _KpiCard(
                icon: Icons.event_available_rounded,
                color: AppTheme.accentEmerald,
                label: 'Ngày tích cực',
                value: activeDaysInYear.length,
                suffix: 'ngày',
                onTap: () => _showStatInfoPopup(
                  icon: Icons.event_available_rounded,
                  color: AppTheme.accentEmerald,
                  title: 'Ngày tích cực năm $_selectedYear',
                  value: '${activeDaysInYear.length} ngày',
                  details: [
                    'Tính mọi ngày bạn có ít nhất 1 hoạt động, việc xong, nhật ký, khoảnh khắc, chỉ số, mục tiêu hoặc check-in nhóm.',
                  ],
                ),
              ),
              _KpiCard(
                icon: Icons.emoji_events_rounded,
                color: AppTheme.accentWarm,
                label: 'Tổng tích lũy',
                value: allTimeActivityTotal,
                suffix: 'lần',
                onTap: () => _showStatInfoPopup(
                  icon: Icons.emoji_events_rounded,
                  color: AppTheme.accentWarm,
                  title: 'Tổng tích lũy hoạt động toàn thời gian',
                  value: '$allTimeActivityTotal lần',
                  details: [
                    'Riêng năm $_selectedYear: $totalLogsInYear lần',
                    'Tổng số mục hoạt động: ${widget.activities.length}',
                  ],
                ),
              ),
              _KpiCard(
                icon: Icons.check_circle_rounded,
                color: AppTheme.primaryDeep,
                label: 'Việc đã xong',
                value: completedTodosInYear,
                suffix: 'việc',
                onTap: () => _showStatInfoPopup(
                  icon: Icons.check_circle_rounded,
                  color: AppTheme.primaryDeep,
                  title: 'Việc cần làm đã hoàn thành ($_selectedYear)',
                  value: '$completedTodosInYear việc',
                  details: [
                    'Tổng việc cần làm mọi thời điểm: ${widget.allTodos.where((t) => t.isCompleted).length}/${widget.allTodos.length} việc đã xong.',
                  ],
                ),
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

        // Lịch nhiệt Cảm xúc (30 ngày gần nhất + Phân bố năm)
        StaggeredFadeSlide(
          index: 3,
          child: DepthCard(
            accentGlow: AppTheme.accentLavender,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accentLavender.withValues(
                          alpha: isDark ? 0.24 : 0.14,
                        ),
                      ),
                      child: const Icon(
                        Icons.mood_rounded,
                        size: 18,
                        color: AppTheme.accentLavender,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lịch nhiệt Cảm xúc (30 ngày)',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            totalMoodTaggedInYear > 0
                                ? 'Hiện cảm xúc xuất hiện nhiều nhất mỗi ngày · $totalMoodTaggedInYear dòng năm $_selectedYear'
                                : 'Chọn cảm xúc khi viết Nhật ký — ô mỗi ngày hiện cảm xúc nhiều nhất trong ngày đó',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Lưới 30 ô ngày (mỗi hàng 10 ô)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: last30DaysIso.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 10,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (ctx, idx) {
                    final iso = last30DaysIso[idx];
                    final dom = dominantMoodByDate[iso];
                    final mood = dom?.mood;
                    final entry = dom?.sampleEntry;
                    final dayNum = iso.substring(8, 10);
                    final dayBreakdown = dom == null
                        ? ''
                        : (dom.counts.entries.toList()
                              ..sort((a, b) => b.value.compareTo(a.value)))
                            .map((e) => '${e.key.emoji} ${e.key.label} (${e.value})')
                            .join(' · ');
                    return Tooltip(
                      message: mood != null
                          ? '${AppDateUtils.formatVn(iso)}: ${mood.emoji} ${mood.label} (chủ đạo)'
                          : '${AppDateUtils.formatVn(iso)}: Chưa gắn cảm xúc',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _showStatInfoPopup(
                          icon: mood?.icon ?? Icons.menu_book_rounded,
                          color: mood?.color ?? AppTheme.accentLavender,
                          title: 'Tâm trạng ngày ${AppDateUtils.formatVn(iso)}',
                          value: mood != null
                              ? '${mood.emoji} ${mood.label}'
                              : 'Chưa ghi cảm xúc',
                          details: [
                            if (dom != null) ...[
                              'Cảm xúc nổi bật nhất trong ngày (${dom.counts[dom.mood]} lần)',
                              if (dom.counts.length > 1)
                                'Phân bố trong ngày: $dayBreakdown',
                              if (entry != null) 'Nhật ký: "${entry.content}"',
                            ] else
                              'Hãy chọn biểu tượng cảm xúc khi viết Nhật ký để vẽ bản đồ tâm trạng ngày này.',
                          ],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: mood != null
                                ? mood.color.withValues(
                                    alpha: isDark ? 0.78 : 0.85,
                                  )
                                : (isDark
                                    ? AppTheme.darkSubtleSurface
                                    : const Color(0xFFEAF3F9)),
                            borderRadius: BorderRadius.circular(8),
                            border: mood != null
                                ? null
                                : Border.all(
                                    color: isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder,
                                  ),
                          ),
                          child: Text(
                            mood != null ? mood.emoji : dayNum,
                            style: TextStyle(
                              fontSize: mood != null ? 13 : 9.5,
                              fontWeight: FontWeight.w700,
                              color: mood != null
                                  ? Colors.white
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                // Tổng kết cảm xúc trong năm (sắp xếp theo cảm xúc nhiều nhất lên đầu)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in sortedYearMoods)
                      if (totalMoodTaggedInYear == 0 ||
                          (moodCountsInYear[m] ?? 0) > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: m.color.withValues(
                              alpha: isDark ? 0.16 : 0.11,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: m.color.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            '${m.emoji} ${m.label}: ${moodCountsInYear[m] ?? 0}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : m.color,
                            ),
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
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activeActivities.length,
                    itemBuilder: (ctx, idx) {
                      final act = activeActivities[idx];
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
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.local_fire_department_rounded,
                          color: color,
                          title: act.name,
                          value: '${stats.yearCount} lần ($_selectedYear)',
                          details: [
                            'Chiếm ${(share * 100).round()}% tổng số lần hoạt động năm $_selectedYear',
                            'Tổng tích lũy toàn thời gian: ${stats.allTimeCount} lần',
                          ],
                        ),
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
                                    // unslop-anything-ignore status-dot (chú giải màu hoạt động)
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
                      ),
                    );
                    },
                  ),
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
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _showStatInfoPopup(
                            icon: Icons.grid_view_rounded,
                            color: q.color,
                            title: '${q.code} · ${q.title}',
                            value: '$qDone / ${qGoals.length} hoàn thành',
                            details: [
                              'Khuyến nghị hành động: ${q.actionLabel}',
                              'Đang chờ xử lý: ${qGoals.length - qDone} mục',
                            ],
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  q.color.withValues(alpha: isDark ? 0.14 : 0.08),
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
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activeMetrics.length,
                    itemBuilder: (ctx, idx) {
                      final m = activeMetrics[idx];
                    final accent = colorFromHex(m.metric.colorHex);
                    final latestStr = m.latestValue != null
                        ? '${MetricWithLogs.formatValue(m.latestValue!, m.metric.unit)} ${m.metric.unit}'
                        : '-- ${m.metric.unit}';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.monitor_heart_rounded,
                          color: accent,
                          title: m.metric.name,
                          value: latestStr,
                          details: [
                            'Đơn vị đo: ${m.metric.unit}',
                            'Tổng số lần ghi nhận: ${m.logs.length} mốc',
                          ],
                        ),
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
                                  // unslop-anything-ignore status-dot (chú giải màu biểu đồ)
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
                                latestStr,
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
                      ),
                    );
                    },
                  ),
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
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.menu_book_rounded,
                          color: AppTheme.accentLavender,
                          title: 'Nhật ký mỗi ngày ($_selectedYear)',
                          value: '$journalCountInYear dòng',
                          details: [
                            'Tổng dòng nhật ký toàn thời gian: ${widget.allJournalEntries.length} dòng',
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.photo_library_rounded,
                        color: AppTheme.accentPink,
                        value: '$momentsCountInYear',
                        label: videosCountInYear > 0
                            ? '$photosCountInYear ảnh · $videosCountInYear video'
                            : '$photosCountInYear ảnh lưu',
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.photo_library_rounded,
                          color: AppTheme.accentPink,
                          title: 'Khoảnh khắc đã lưu ($_selectedYear)',
                          value: '$momentsCountInYear khoảnh khắc',
                          details: [
                            'Ảnh gốc HD trong năm: $photosCountInYear ảnh',
                            'Video trong năm: $videosCountInYear video',
                            'Tổng khoảnh khắc toàn thời gian: ${widget.allMoments.length}',
                          ],
                        ),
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
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.emoji_events_rounded,
                          color: AppTheme.accentWarm,
                          title: 'Mục tiêu',
                          value:
                              '$completedLifeGoalsCount / ${widget.allLifeGoals.length} đã chinh phục',
                          details: [
                            'Đang thực hiện: ${widget.allLifeGoals.length - completedLifeGoalsCount} mục tiêu',
                            'Đã lưu trữ: $archivedLifeGoalsCount mục tiêu',
                          ],
                        ),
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
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.mail_lock_rounded,
                          color: AppTheme.primaryDeep,
                          title: 'Thư gửi Tương lai',
                          value:
                              '$deliveredLettersCount đã mở · $sealedLettersCount đang chờ',
                          details: [
                            'Tổng số thư tương lai: ${widget.allFutureLetters.length} bức thư',
                            'Thư đã đưa vào kho lưu trữ: $archivedLettersCount thư',
                          ],
                        ),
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
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.push_pin_rounded,
                          color: AppTheme.accentTeal,
                          title: 'Ghi chú Vĩnh viễn',
                          value: '${widget.allPermanentNotes.length} ghi chú',
                          details: [
                            'Số phần tự tạo: ${widget.allPermanentNoteSections.length} phần',
                            'Tổng ảnh/video đính kèm trong ghi chú: $noteMediaCount tệp',
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.checklist_rounded,
                        color: AppTheme.accentEmerald,
                        value: '$doneLifeSteps/$totalLifeSteps',
                        label: 'Bước ($archivedLifeGoalsCount lưu)',
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.checklist_rounded,
                          color: AppTheme.accentEmerald,
                          title: 'Lộ trình Mục tiêu',
                          value: '$doneLifeSteps / $totalLifeSteps bước xong',
                          details: [
                            'Số bước còn lại: ${totalLifeSteps - doneLifeSteps} bước',
                            'Mục tiêu đã lưu trữ: $archivedLifeGoalsCount mục tiêu',
                          ],
                        ),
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
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.hourglass_bottom_rounded,
                          color: AppTheme.accentOrange,
                          title: 'Cột mốc Đếm ngày',
                          value: '$activeCountersCount mốc đang chạy',
                          details: [
                            'Mốc đã lưu trữ: $archivedCountersCount mốc',
                            'Tổng cộng: ${widget.allCounters.length} cột mốc',
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.star_rounded,
                        color: AppTheme.accentAmber,
                        value: '$starredInYearCount/${widget.allStarredDays.length}',
                        label: 'Ngày gắn sao',
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.star_rounded,
                          color: AppTheme.accentAmber,
                          title: 'Ngày gắn sao trên Lịch',
                          value:
                              '$starredInYearCount ngày ($_selectedYear) · ${widget.allStarredDays.length} tổng',
                          details: [
                            'Các ngày đặc biệt bạn đã đánh dấu sao vàng trên Lịch LifeLog.',
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.event_note_rounded,
                        color: AppTheme.primaryDeep,
                        value: '${widget.allCalendarEvents.length}',
                        label: 'Sự kiện Lịch',
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.event_note_rounded,
                          color: AppTheme.primaryDeep,
                          title: 'Sự kiện cá nhân trên Lịch',
                          value: '${widget.allCalendarEvents.length} sự kiện',
                          details: [
                            'Bao gồm các sự kiện ngày dương và ngày âm bạn đã tự tạo trên Lịch.',
                          ],
                        ),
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
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.people_rounded,
                          color: const Color(0xFF6366F1),
                          title: 'Kết nối Bạn bè LifeLog',
                          value: '$acceptedFriendsCount người bạn',
                          details: [
                            'Số bạn bè đã xác nhận kết nối qua @username trên LifeLog.',
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.groups_rounded,
                        color: AppTheme.accentEmerald,
                        value: '${widget.disciplineGroups.length}',
                        label: '$myGroupCheckInsInYear check-in · 🔥$myGroupBestStreak',
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.groups_rounded,
                          color: AppTheme.accentEmerald,
                          title: 'Thử thách Nhóm Kỷ luật',
                          value: '${widget.disciplineGroups.length} nhóm đang tham gia',
                          details: [
                            'Số lần Check-in trong năm $_selectedYear: $myGroupCheckInsInYear lần',
                            'Tổng tích lũy Check-in mọi thời điểm: $myGroupTotalCheckIns lần',
                            'Kỷ lục chuỗi liên tiếp cao nhất: 🔥 $myGroupBestStreak ngày',
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MiniYearStatTile(
                        icon: Icons.forum_rounded,
                        color: AppTheme.accentPink,
                        value: '$receivedFriendMsgsCount/$sentFriendMsgsCount',
                        label: 'Thư bạn ($archivedFriendMsgsCount lưu)',
                        onTap: () => _showStatInfoPopup(
                          icon: Icons.forum_rounded,
                          color: AppTheme.accentPink,
                          title: 'Thư & Gợi ý Bạn bè',
                          value:
                              '$receivedFriendMsgsCount đã nhận · $sentFriendMsgsCount đã gửi',
                          details: [
                            'Thư & gợi ý trong kho lưu trữ: $archivedFriendMsgsCount tin',
                            'Tổng trao đổi hiện có: ${widget.friendMessages.length} tin',
                          ],
                        ),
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
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            color:
                isDark ? AppTheme.darkSubtleSurface : AppTheme.lightSubtleSurface,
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
        ),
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
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int value;
  final String suffix;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DepthCard(
      accentGlow: color,
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: color),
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
