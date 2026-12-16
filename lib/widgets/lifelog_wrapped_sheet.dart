import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/activity_model.dart';
import '../models/daily_todo_model.dart';
import '../models/eisenhower_goal_model.dart';
import '../models/gamification_model.dart';
import '../models/journal_entry_model.dart';
import '../models/life_goal_model.dart';
import '../models/metric_model.dart';
import '../models/moment_model.dart';
import '../models/social_model.dart';
import '../models/study_model.dart';
import '../services/device_bridge_service.dart';
import '../services/sound_feedback_service.dart';
import 'premium_ui.dart';
import 'xp_streak_card.dart';

enum WrappedPeriodMode { month, year }

/// Tổng hợp dữ liệu thống kê cho thẻ **LifeLog Wrapped** theo Tháng hoặc cả Năm.
class LifeLogWrappedStats {
  const LifeLogWrappedStats({
    required this.year,
    required this.month,
    required this.periodLabel,
    required this.activeDaysCount,
    required this.activityCount,
    required this.topActivityName,
    required this.topActivityCount,
    required this.completedTodosCount,
    required this.journalCount,
    required this.dominantMood,
    required this.moodCounts,
    required this.momentsCount,
    required this.photosCount,
    required this.completedLifeGoalsCount,
    required this.estimatedPeriodXp,
  });

  final int year;
  final int? month;
  final String periodLabel;
  final int activeDaysCount;
  final int activityCount;
  final String? topActivityName;
  final int topActivityCount;
  final int completedTodosCount;
  final int journalCount;
  final JournalMood? dominantMood;
  final Map<JournalMood, int> moodCounts;
  final int momentsCount;
  final int photosCount;
  final int completedLifeGoalsCount;
  final int estimatedPeriodXp;

  bool get hasAnyActivity =>
      activeDaysCount > 0 ||
      activityCount > 0 ||
      completedTodosCount > 0 ||
      journalCount > 0 ||
      momentsCount > 0 ||
      completedLifeGoalsCount > 0;

  List<MapEntry<JournalMood, int>> get topMoods {
    final entries = moodCounts.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(3).toList();
  }

  String get highlightTagline {
    if (activeDaysCount >= 25) {
      return 'Nhịp kỷ luật cực đỉnh — gần như trọn vẹn từng ngày!';
    }
    if (activeDaysCount >= 12) {
      return 'Đều đặn & vững vàng — hành trình đáng tự hào!';
    }
    if (hasAnyActivity) {
      return 'Mỗi bước nhỏ đều tạo nên phiên bản tốt hơn của bạn.';
    }
    return 'Sẵn sàng viết nên những dấu ấn đầu tiên cho kỳ này!';
  }

  static LifeLogWrappedStats compute({
    required int year,
    int? month,
    required List<ActivityModel> activities,
    required List<ActivityLogModel> allActivityLogs,
    required List<DailyTodoModel> allTodos,
    required List<JournalEntryModel> allJournalEntries,
    required List<MomentModel> allMoments,
    required List<LifeGoalModel> allLifeGoals,
    List<EisenhowerGoalModel> allGoals = const <EisenhowerGoalModel>[],
    List<MetricLogModel> allMetricLogs = const <MetricLogModel>[],
    List<DisciplineGroupModel> disciplineGroups =
        const <DisciplineGroupModel>[],
    List<StudyPracticeSessionModel> allStudySessions =
        const <StudyPracticeSessionModel>[],
    String? currentUid,
  }) {
    final prefix = month != null
        ? '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-'
        : '${year.toString().padLeft(4, '0')}-';
    final periodLabel = month != null ? 'Tháng $month / $year' : 'Năm $year';

    final activeDays = <String>{};
    final nameByActivityId = <String, String>{
      for (final a in activities) a.id: a.name,
    };

    int activityTotal = 0;
    final periodActivityLogs = <ActivityLogModel>[];
    final perActivityCount = <String, int>{};
    for (final log in allActivityLogs) {
      if (!log.loggedDate.startsWith(prefix)) continue;
      final c = log.count > 0 ? log.count : 1;
      activityTotal += c;
      periodActivityLogs.add(log);
      activeDays.add(log.loggedDate);
      perActivityCount[log.activityId] =
          (perActivityCount[log.activityId] ?? 0) + c;
    }

    String? topActName;
    int topActCount = 0;
    perActivityCount.forEach((actId, count) {
      if (count > topActCount) {
        topActCount = count;
        topActName = nameByActivityId[actId] ?? 'Hoạt động';
      }
    });

    int completedTodos = 0;
    for (final t in allTodos) {
      if (t.isCompleted && t.targetDate.startsWith(prefix)) {
        completedTodos += 1;
        activeDays.add(t.targetDate);
      }
    }

    int completedGoals = 0;
    for (final g in allGoals) {
      if (g.isCompleted && g.completedAt != null) {
        final iso = AppDateUtils.toIsoDate(g.completedAt!);
        if (iso.startsWith(prefix)) {
          completedGoals += 1;
          activeDays.add(iso);
        }
      }
    }

    int metricLogsInPeriod = 0;
    for (final ml in allMetricLogs) {
      if (ml.recordedDate.startsWith(prefix)) {
        metricLogsInPeriod += 1;
        activeDays.add(ml.recordedDate);
      }
    }

    int journalCount = 0;
    final moodCounts = <JournalMood, int>{};
    for (final j in allJournalEntries) {
      if (!j.entryDate.startsWith(prefix)) continue;
      journalCount += 1;
      activeDays.add(j.entryDate);
      if (j.mood != null) {
        moodCounts[j.mood!] = (moodCounts[j.mood!] ?? 0) + 1;
      }
    }

    JournalMood? dominantMood;
    int dominantMoodCount = 0;
    for (final m in JournalMood.values) {
      final c = moodCounts[m] ?? 0;
      if (c > dominantMoodCount) {
        dominantMoodCount = c;
        dominantMood = m;
      }
    }

    int momentsCount = 0;
    int photosCount = 0;
    for (final m in allMoments) {
      if (!m.momentDate.startsWith(prefix)) continue;
      momentsCount += 1;
      photosCount += m.photoCount + m.videoCount;
      activeDays.add(m.momentDate);
    }

    int completedLifeGoals = 0;
    for (final lg in allLifeGoals) {
      if (lg.isCompleted && lg.completedAt != null) {
        final iso = AppDateUtils.toIsoDate(lg.completedAt!);
        if (iso.startsWith(prefix)) {
          completedLifeGoals += 1;
          activeDays.add(iso);
        }
      }
    }

    if (currentUid != null && currentUid.isNotEmpty) {
      for (final g in disciplineGroups) {
        final dates = (g.memberCheckIns[currentUid] ?? const <String>[]).toSet();
        for (final d in dates) {
          if (d.startsWith(prefix)) {
            activeDays.add(d);
          }
        }
      }
    }

    final periodStudySessions = <StudyPracticeSessionModel>[];
    for (final st in allStudySessions) {
      if (st.isXpEligible && st.practicedDate.startsWith(prefix)) {
        periodStudySessions.add(st);
        activeDays.add(st.practicedDate);
      }
    }

    final estimatedXp = GamificationSummary.computeLiveXp(
      completedTodosCount: completedTodos,
      allActivityLogs: periodActivityLogs,
      completedGoalsCount: completedGoals,
      metricLogsCount: metricLogsInPeriod,
      journalEntriesCount: journalCount,
      momentsCount: momentsCount,
      completedLifeGoalsCount: completedLifeGoals,
      allStudySessions: periodStudySessions,
    );

    return LifeLogWrappedStats(
      year: year,
      month: month,
      periodLabel: periodLabel,
      activeDaysCount: activeDays.length,
      activityCount: activityTotal,
      topActivityName: topActName,
      topActivityCount: topActCount,
      completedTodosCount: completedTodos,
      journalCount: journalCount,
      dominantMood: dominantMood,
      moodCounts: moodCounts,
      momentsCount: momentsCount,
      photosCount: photosCount,
      completedLifeGoalsCount: completedLifeGoals,
      estimatedPeriodXp: estimatedXp,
    );
  }
}

/// Mở hộp thoại **LifeLog Wrapped** tổng kết hành trình theo Tháng hoặc Năm,
/// hỗ trợ cả **Phiên bản Sáng (Pearl Aqua-Sakura)** & **Phiên bản Tối (Cosmic Aurora)**
/// kèm hiệu ứng ánh sáng chuyển động và xuất ảnh 3x HD sắc nét.
Future<void> showLifeLogWrappedSheet(
  BuildContext context, {
  required String displayName,
  required GamificationSummary? gamification,
  required List<ActivityModel> activities,
  required List<ActivityLogModel> allActivityLogs,
  required List<DailyTodoModel> allTodos,
  required List<JournalEntryModel> allJournalEntries,
  required List<MomentModel> allMoments,
  required List<LifeGoalModel> allLifeGoals,
  List<EisenhowerGoalModel> allGoals = const <EisenhowerGoalModel>[],
  List<MetricLogModel> allMetricLogs = const <MetricLogModel>[],
  List<DisciplineGroupModel> disciplineGroups = const <DisciplineGroupModel>[],
  List<StudyPracticeSessionModel> allStudySessions =
      const <StudyPracticeSessionModel>[],
  String? currentUid,
  int? initialYear,
  int? initialMonth,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _LifeLogWrappedSheetBody(
      displayName: displayName,
      gamification: gamification,
      activities: activities,
      allActivityLogs: allActivityLogs,
      allTodos: allTodos,
      allJournalEntries: allJournalEntries,
      allMoments: allMoments,
      allLifeGoals: allLifeGoals,
      allGoals: allGoals,
      allMetricLogs: allMetricLogs,
      disciplineGroups: disciplineGroups,
      allStudySessions: allStudySessions,
      currentUid: currentUid,
      initialYear: initialYear ?? DateTime.now().year,
      initialMonth: initialMonth ?? DateTime.now().month,
    ),
  );
}

class _LifeLogWrappedSheetBody extends StatefulWidget {
  const _LifeLogWrappedSheetBody({
    required this.displayName,
    required this.gamification,
    required this.activities,
    required this.allActivityLogs,
    required this.allTodos,
    required this.allJournalEntries,
    required this.allMoments,
    required this.allLifeGoals,
    this.allGoals = const <EisenhowerGoalModel>[],
    this.allMetricLogs = const <MetricLogModel>[],
    this.disciplineGroups = const <DisciplineGroupModel>[],
    this.allStudySessions = const <StudyPracticeSessionModel>[],
    this.currentUid,
    required this.initialYear,
    required this.initialMonth,
  });

  final String displayName;
  final GamificationSummary? gamification;
  final List<ActivityModel> activities;
  final List<ActivityLogModel> allActivityLogs;
  final List<DailyTodoModel> allTodos;
  final List<JournalEntryModel> allJournalEntries;
  final List<MomentModel> allMoments;
  final List<LifeGoalModel> allLifeGoals;
  final List<EisenhowerGoalModel> allGoals;
  final List<MetricLogModel> allMetricLogs;
  final List<DisciplineGroupModel> disciplineGroups;
  final List<StudyPracticeSessionModel> allStudySessions;
  final String? currentUid;
  final int initialYear;
  final int initialMonth;

  @override
  State<_LifeLogWrappedSheetBody> createState() =>
      _LifeLogWrappedSheetBodyState();
}

class _LifeLogWrappedSheetBodyState extends State<_LifeLogWrappedSheetBody>
    with SingleTickerProviderStateMixin {
  final GlobalKey _posterKey = GlobalKey();
  late final AnimationController _ambientCtrl;
  WrappedPeriodMode _mode = WrappedPeriodMode.month;
  late int _year;
  late int _month;
  bool _posterDarkMode = true;
  bool _themeSeeded = false;
  bool _saving = false;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear;
    _month = widget.initialMonth;
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest) {
      _ambientCtrl.repeat();
    } else {
      _ambientCtrl.value = 0.35;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_themeSeeded) {
      _themeSeeded = true;
      _posterDarkMode = Theme.of(context).brightness == Brightness.dark;
    }
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    super.dispose();
  }

  void _stepPeriod(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_mode == WrappedPeriodMode.year) {
        _year += delta;
      } else {
        final nextMonth = _month + delta;
        if (nextMonth < 1) {
          _month = 12;
          _year -= 1;
        } else if (nextMonth > 12) {
          _month = 1;
          _year += 1;
        } else {
          _month = nextMonth;
        }
      }
    });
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

  Future<void> _saveImage(LifeLogWrappedStats stats) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final bytes = await _capturePosterPng();
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) {
        XpCelebrationOverlay.show(
          context,
          message: 'Không thể xuất ảnh Wrapped lúc này.',
          accent: AppTheme.accentCoral,
        );
        return;
      }
      final modeSuffix = _posterDarkMode ? 'dark' : 'light';
      final tag = stats.month != null
          ? 'lifelog_wrapped_${stats.year}_${stats.month!.toString().padLeft(2, '0')}_$modeSuffix'
          : 'lifelog_wrapped_${stats.year}_$modeSuffix';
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
            ? 'Đã lưu thẻ LifeLog Wrapped vào $saved!'
            : 'Đã lưu ảnh LifeLog Wrapped!',
        accent: AppTheme.aquaSplashDeep,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _shareImage(LifeLogWrappedStats stats) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await _capturePosterPng();
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'lifelog_wrapped.png',
            ),
          ],
          text:
              'LifeLog Wrapped · ${stats.periodLabel}: ${stats.activeDaysCount} tổng ngày hoạt động, +${stats.estimatedPeriodXp} XP!',
        ),
      );
    } catch (_) {
      if (mounted) {
        XpCelebrationOverlay.show(
          context,
          message: 'Hãy bấm Lưu ảnh Wrapped để giữ thẻ tổng kết này nhé!',
          accent: AppTheme.aquaSplashDeep,
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkSheet = Theme.of(context).brightness == Brightness.dark;
    final stats = LifeLogWrappedStats.compute(
      year: _year,
      month: _mode == WrappedPeriodMode.month ? _month : null,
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
    );
    final level = widget.gamification?.level ?? 1;
    final tier = RankTierVisual.forLevel(level);
    final cleanName = widget.displayName.trim().isEmpty
        ? 'Bạn'
        : widget.displayName.trim();

    // Bảng màu riêng cho phiên bản Sáng (Pearl Aqua-Sakura) & Tối (Cosmic Aurora)
    final pDark = _posterDarkMode;
    final Color primaryFg = pDark ? Colors.white : const Color(0xFF0F172A);
    final Color secondaryFg = pDark
        ? Colors.white.withValues(alpha: 0.78)
        : const Color(0xFF475569);
    final Color glassBg = pDark
        ? Colors.white.withValues(alpha: 0.09)
        : Colors.white.withValues(alpha: 0.78);
    final Color glassBorder = pDark
        ? Colors.white.withValues(alpha: 0.16)
        : AppTheme.aquaSplash.withValues(alpha: 0.50);
    final Color accentHero =
        pDark ? AppTheme.aquaSplash : AppTheme.aquaSplashDeep;
    final Color xpHero = pDark ? AppTheme.cutePink : AppTheme.cutePinkDeep;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.93,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 12, 6),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.accentLavender.withValues(
                        alpha: isDarkSheet ? 0.24 : 0.14,
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 19,
                      color: AppTheme.accentLavender,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LifeLog Wrapped',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Chuyển bản Sáng / Tối & lưu thẻ HD',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Công tắc chuyển nhanh Phiên bản Sáng / Tối cho thẻ Wrapped
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDarkSheet
                          ? AppTheme.darkSubtleSurface
                          : AppTheme.lightSubtleSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDarkSheet
                            ? AppTheme.darkBorder
                            : AppTheme.lightBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _WrappedThemeToggleBtn(
                          icon: Icons.wb_sunny_rounded,
                          label: 'Sáng',
                          active: !_posterDarkMode,
                          activeColor: AppTheme.aquaSplashDeep,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _posterDarkMode = false);
                          },
                        ),
                        _WrappedThemeToggleBtn(
                          icon: Icons.nights_stay_rounded,
                          label: 'Tối',
                          active: _posterDarkMode,
                          activeColor: const Color(0xFF7C3AED),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _posterDarkMode = true);
                          },
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded, size: 21),
                  ),
                ],
              ),
            ),

            // Bộ chuyển Tháng / Năm + mũi tên lùi/tiến
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDarkSheet
                          ? AppTheme.darkSubtleSurface
                          : AppTheme.lightSubtleSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDarkSheet
                            ? AppTheme.darkBorder
                            : AppTheme.lightBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _WrappedModeChip(
                          label: 'Theo Tháng',
                          active: _mode == WrappedPeriodMode.month,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _mode = WrappedPeriodMode.month);
                          },
                        ),
                        _WrappedModeChip(
                          label: 'Cả Năm',
                          active: _mode == WrappedPeriodMode.year,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _mode = WrappedPeriodMode.year);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _stepPeriod(-1),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                  ),
                  Text(
                    stats.periodLabel,
                    style: AppTheme.monoStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isDarkSheet
                          ? AppTheme.aquaSplash
                          : AppTheme.aquaSplashDeep,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _stepPeriod(1),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_right_rounded, size: 20),
                  ),
                ],
              ),
            ),

            Flexible(
              // unslop-anything-ignore unvirtualized-list (single RepaintBoundary Wrapped poster card with at most 3 mood badges)
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
                child: Column(
                  children: [
                    // Poster chụp ảnh 3x HD có nền hiệu ứng sống động (Sáng & Tối)
                    RepaintBoundary(
                      key: _posterKey,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          // unslop-anything-ignore slop-gradient (Intentional Wrapped editorial poster with Light & Dark editions requested by user)
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: pDark
                                ? const [
                                    Color(0xFF100C2A),
                                    Color(0xFF23134E),
                                    Color(0xFF0E293B),
                                  ]
                                : const [
                                    Color(0xFFE7FBFC),
                                    Color(0xFFFDF3F8),
                                    Color(0xFFEEF5FF),
                                  ],
                          ),
                          border: Border.all(
                            color: pDark
                                ? AppTheme.aquaSplash.withValues(alpha: 0.62)
                                : AppTheme.cutePink.withValues(alpha: 0.55),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (pDark
                                      ? const Color(0xFF7C3AED)
                                      : AppTheme.aquaSplashDeep)
                                  .withValues(alpha: pDark ? 0.30 : 0.16),
                              blurRadius: 22,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Lớp hiệu ứng hào quang, tinh vân & vệt sáng quét chéo chuyển động
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _ambientCtrl,
                                builder: (_, _) => CustomPaint(
                                  painter: _WrappedEffectsPainter(
                                    phase: _ambientCtrl.value,
                                    isDark: pDark,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Header poster
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: pDark
                                              ? AppTheme.aquaSplash
                                                  .withValues(alpha: 0.20)
                                              : Colors.white
                                                  .withValues(alpha: 0.85),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: AppTheme.aquaSplash
                                                .withValues(alpha: 0.65),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 12,
                                              color: accentHero,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'LifeLog Wrapped',
                                              style: AppTheme.monoStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: accentHero,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: glassBg,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border:
                                              Border.all(color: glassBorder),
                                        ),
                                        child: Text(
                                          stats.periodLabel,
                                          style: AppTheme.monoStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: primaryFg,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),

                                  // Hồ sơ người dùng, Bậc Danh hiệu & Streak
                                  Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          // unslop-anything-ignore slop-gradient (Intentional rank crest emblem)
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: tier.badgeColors,
                                          ),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                            width: 2.2,
                                          ),
                                        ),
                                        child: Icon(
                                          tier.badgeIcon,
                                          color: Colors.white,
                                          size: 23,
                                        ),
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              cleanName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 16.5,
                                                fontWeight: FontWeight.w900,
                                                color: primaryFg,
                                              ),
                                            ),
                                            Text(
                                              'LV.$level · ${tier.title}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.8,
                                                fontWeight: FontWeight.w800,
                                                color: pDark
                                                    ? tier.accentLightText
                                                    : tier.accentColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (widget.gamification != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5.5,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient:
                                                AppTheme.streakDuoGradient,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons
                                                    .local_fire_department_rounded,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${widget.gamification!.currentStreak} ngày',
                                                style: AppTheme.monoStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  // Khối tâm điểm Hero: Số ngày sống kỷ luật & XP
                                  Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      15,
                                      16,
                                      14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: glassBg,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: glassBorder,
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${stats.activeDaysCount}',
                                                    style: AppTheme.monoStyle(
                                                      fontSize: 36,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: accentHero,
                                                    ),
                                                  ),
                                                  Text(
                                                    'Tổng ngày hoạt động',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: primaryFg,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              width: 1.2,
                                              height: 48,
                                              color: glassBorder,
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '+${stats.estimatedPeriodXp}',
                                                    style: AppTheme.monoStyle(
                                                      fontSize: 28,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: xpHero,
                                                    ),
                                                  ),
                                                  Text(
                                                    'XP kiếm được kỳ này',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: primaryFg,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          stats.highlightTagline,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            height: 1.35,
                                            fontWeight: FontWeight.w600,
                                            color: secondaryFg,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 11),

                                  // Lưới 2x2 chỉ số sắc nét (Sáng & Tối)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _WrappedMiniStat(
                                          icon: Icons.bolt_rounded,
                                          color: AppTheme.streakDuoOrange,
                                          label: 'Hoạt động',
                                          value: '${stats.activityCount} lần',
                                          sub: stats.topActivityName != null
                                              ? 'Top: ${stats.topActivityName}'
                                              : 'Chưa ghi nhận',
                                          isDark: pDark,
                                          glassBg: glassBg,
                                          glassBorder: glassBorder,
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: _WrappedMiniStat(
                                          icon: Icons.check_circle_rounded,
                                          color: AppTheme.accentEmerald,
                                          label: 'Việc hoàn thành',
                                          value:
                                              '${stats.completedTodosCount} việc',
                                          sub: stats.completedLifeGoalsCount > 0
                                              ? '+${stats.completedLifeGoalsCount} mục tiêu lớn'
                                              : 'Bền bỉ mỗi ngày',
                                          isDark: pDark,
                                          glassBg: glassBg,
                                          glassBorder: glassBorder,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 9),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _WrappedMiniStat(
                                          icon: Icons.menu_book_rounded,
                                          color: AppTheme.accentLavender,
                                          label: 'Nhật ký',
                                          value: '${stats.journalCount} dòng',
                                          sub: stats.dominantMood != null
                                              ? '${stats.dominantMood!.emoji} ${stats.dominantMood!.label}'
                                              : 'Lưu giữ cảm xúc',
                                          isDark: pDark,
                                          glassBg: glassBg,
                                          glassBorder: glassBorder,
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: _WrappedMiniStat(
                                          icon: Icons.photo_library_rounded,
                                          color: AppTheme.cutePinkDeep,
                                          label: 'Khoảnh khắc',
                                          value:
                                              '${stats.momentsCount} kỷ niệm',
                                          sub: stats.photosCount > 0
                                              ? '${stats.photosCount} ảnh/video'
                                              : 'Ký ức đáng nhớ',
                                          isDark: pDark,
                                          glassBg: glassBg,
                                          glassBorder: glassBorder,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (stats.topMoods.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    // Dải Top Cảm xúc (chỉ hiện khi có dữ liệu cảm xúc, gọn gàng không chèn chữ thừa)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: glassBg,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: glassBorder),
                                      ),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          for (final entry in stats.topMoods)
                                            Text(
                                              '${entry.key.emoji} ${entry.key.label} (${entry.value})',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: primaryFg,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Nút Lưu ảnh + Chia sẻ
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed:
                                _saving ? null : () => _saveImage(stats),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.aquaSplashDeep,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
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
                              'Lưu ảnh Wrapped',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                _sharing ? null : () => _shareImage(stats),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDarkSheet
                                  ? Colors.white
                                  : AppTheme.primaryDeep,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.share_rounded, size: 17),
                            label: const Text(
                              'Chia sẻ',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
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
      ),
    );
  }
}

class _WrappedThemeToggleBtn extends StatelessWidget {
  const _WrappedThemeToggleBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: active ? Colors.white : Colors.grey.shade500,
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.8,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WrappedModeChip extends StatelessWidget {
  const _WrappedModeChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.aquaSplashDeep : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : Colors.grey.shade500,
          ),
        ),
      ),
    );
  }
}

class _WrappedMiniStat extends StatelessWidget {
  const _WrappedMiniStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.sub,
    required this.isDark,
    required this.glassBg,
    required this.glassBorder,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String sub;
  final bool isDark;
  final Color glassBg;
  final Color glassBorder;

  @override
  Widget build(BuildContext context) {
    final primaryFg = isDark ? Colors.white : const Color(0xFF0F172A);
    final secondaryFg =
        isDark ? Colors.white.withValues(alpha: 0.72) : const Color(0xFF475569);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: glassBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: isDark ? 0.24 : 0.16),
                ),
                child: Icon(icon, size: 13.5, color: color),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: secondaryFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.monoStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w900,
              color: primaryFg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.8,
              fontWeight: FontWeight.w600,
              color: secondaryFg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Hiệu ứng hào quang chuyển động, đốm sáng aurora, vòng quỹ đạo & dải lấp lánh trên thẻ Wrapped.
class _WrappedEffectsPainter extends CustomPainter {
  const _WrappedEffectsPainter({
    required this.phase,
    required this.isDark,
  });

  final double phase;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = phase * math.pi * 2;

    // 1. Ba quầng sáng aurora chuyển động mềm mại
    void drawOrb(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      Offset(
        size.width * (0.16 + 0.08 * math.cos(angle)),
        size.height * (0.14 + 0.05 * math.sin(angle)),
      ),
      size.width * 0.44,
      (isDark ? AppTheme.aquaSplash : AppTheme.aquaSplash)
          .withValues(alpha: isDark ? 0.24 : 0.34),
    );
    drawOrb(
      Offset(
        size.width * (0.86 + 0.06 * math.sin(angle)),
        size.height * (0.34 + 0.06 * math.cos(angle)),
      ),
      size.width * 0.42,
      (isDark ? AppTheme.cutePink : AppTheme.cutePink)
          .withValues(alpha: isDark ? 0.22 : 0.26),
    );
    drawOrb(
      Offset(
        size.width * (0.48 + 0.09 * math.sin(angle + 1.2)),
        size.height * (0.88 + 0.04 * math.cos(angle)),
      ),
      size.width * 0.46,
      (isDark ? const Color(0xFF9333EA) : const Color(0xFF38BDF8))
          .withValues(alpha: isDark ? 0.26 : 0.22),
    );

    // 2. Đường vòng cung trang trí góc trên-phải & dưới-trái
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = (isDark ? Colors.white : AppTheme.aquaSplashDeep)
          .withValues(alpha: isDark ? 0.10 : 0.16);
    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.08),
      size.width * 0.26,
      arcPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.06, size.height * 0.94),
      size.width * 0.22,
      arcPaint,
    );

    // 3. Dải ánh sáng gương quét chéo mềm qua bề mặt poster
    final sheenX = -size.width * 0.4 + size.width * 1.8 * phase;
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: isDark ? 0.07 : 0.26),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromLTWH(sheenX, 0, size.width * 0.36, size.height),
      );
    canvas.save();
    canvas.skew(-0.22, 0);
    canvas.drawRect(
      Rect.fromLTWH(sheenX, 0, size.width * 0.36, size.height),
      sheenPaint,
    );
    canvas.restore();

    // 4. Các ngôi sao 4 cánh lấp lánh
    final sparklePaint = Paint()..style = PaintingStyle.fill;
    const stars = <Offset>[
      Offset(0.86, 0.12),
      Offset(0.12, 0.44),
      Offset(0.90, 0.62),
      Offset(0.24, 0.86),
      Offset(0.74, 0.88),
    ];
    for (int i = 0; i < stars.length; i++) {
      final twinkle = 0.45 + 0.55 * math.sin(angle + i * 1.35).abs();
      final pos = Offset(stars[i].dx * size.width, stars[i].dy * size.height);
      final r = (4.0 + (i % 2) * 2.2) * (0.75 + 0.35 * twinkle);
      sparklePaint.color = (isDark
              ? (i.isEven ? AppTheme.aquaSplash : AppTheme.cutePink)
              : (i.isEven ? AppTheme.aquaSplashDeep : AppTheme.cutePinkDeep))
          .withValues(alpha: (isDark ? 0.72 : 0.50) * twinkle);
      final path = Path()
        ..moveTo(pos.dx, pos.dy - r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx + r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy + r)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx - r, pos.dy)
        ..quadraticBezierTo(pos.dx, pos.dy, pos.dx, pos.dy - r)
        ..close();
      canvas.drawPath(path, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WrappedEffectsPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.isDark != isDark;
}
