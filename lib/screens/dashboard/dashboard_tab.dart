import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../models/achievement_model.dart';
import '../../models/activity_model.dart';
import '../../models/daily_todo_model.dart';
import '../../models/day_counter_model.dart';
import '../../models/gamification_model.dart';
import '../../models/journal_entry_model.dart';
import '../../models/moment_model.dart';
import '../../models/quote_model.dart';
import '../../services/backup_service.dart';
import '../../widgets/activities_card.dart';
import '../../widgets/daily_ritual_card.dart';
import '../../widgets/day_counters_card.dart';
import '../../widgets/on_this_day_card.dart';
import '../../widgets/premium_ui.dart';
import '../../widgets/quote_banner_card.dart';
import '../../widgets/today_todos_card.dart';
import '../../widgets/xp_streak_card.dart';

/// Tab 1 (Tổng quan): Thanh XP & Streak RPG, Nghi thức 30s, Ngày này năm xưa,
/// Câu truyền cảm hứng, Việc cần làm hôm nay, Hoạt động (+1) và Đếm ngược & Đếm ngày trôi qua.
class DashboardTab extends StatefulWidget {
  const DashboardTab({
    super.key,
    required this.selectedDate,
    required this.gamification,
    required this.personalQuotes,
    this.quoteCycleScopeKey,
    this.deletedPersonalQuotes = const <QuoteModel>[],
    this.dismissedSystemQuoteIds = const <String>{},
    this.permanentlyDeletedSystemQuoteIds = const <String>{},
    this.systemQuoteExplanations = const <String, String>{},
    this.starredSystemQuoteIds = const <String>{},
    required this.todosForDay,
    this.yesterdayPendingTodos = const <DailyTodoModel>[],
    this.recurringRules = const <RecurringTodoRuleModel>[],
    this.achievements = const <AchievementStatus>[],
    this.equippedAchievementId,
    this.journalEntries = const <JournalEntryModel>[],
    this.moments = const <MomentModel>[],
    required this.activities,
    required this.allActivityLogs,
    required this.counters,
    required this.activitiesStream,
    required this.activityLogsStream,
    required this.countersStream,
    this.quotesStream,
    this.allQuotesStream,
    required this.onAddQuote,
    this.onAddQuoteWithExplanation,
    this.onUpdatePersonalQuote,
    this.onUpdateQuoteExplanation,
    this.onToggleQuoteStarred,
    required this.onDeleteQuote,
    this.onRestorePersonalQuote,
    this.onPermanentlyDeletePersonalQuote,
    this.onDismissSystemQuote,
    this.onRestoreSingleSystemQuote,
    this.onPermanentlyDeleteSystemQuote,
    this.onRestoreSystemQuotes,
    this.onPermanentlyDeleteAllTrashed,
    required this.onAddTodo,
    required this.onToggleTodo,
    required this.onDeleteTodo,
    this.onCarryOverYesterdayTodos,
    this.onCreateRecurringRule,
    this.onToggleRecurringRuleActive,
    this.onDeleteRecurringRule,
    this.onEquipAchievement,
    this.onSaveQuickJournal,
    this.xpPerJournal = GamificationSummary.kXpPerJournal,
    this.onOpenTab,
    this.backupReminder,
    this.onOpenBackupSettings,
    this.onSnoozeBackupReminder,
    required this.onCreateActivity,
    required this.onUpdateActivity,
    required this.onArchiveActivity,
    required this.onDeleteActivity,
    required this.onLogActivity,
    required this.onDeleteActivityLog,
    required this.onCreateCounter,
    required this.onArchiveCounter,
    required this.onDeleteCounter,
  });

  final String selectedDate;
  final GamificationSummary gamification;
  final List<QuoteModel> personalQuotes;
  final String? quoteCycleScopeKey;
  final List<QuoteModel> deletedPersonalQuotes;
  final Set<String> dismissedSystemQuoteIds;
  final Set<String> permanentlyDeletedSystemQuoteIds;
  final Map<String, String> systemQuoteExplanations;
  final Set<String> starredSystemQuoteIds;
  final List<DailyTodoModel> todosForDay;
  final List<DailyTodoModel> yesterdayPendingTodos;
  final List<RecurringTodoRuleModel> recurringRules;
  final List<AchievementStatus> achievements;
  final String? equippedAchievementId;
  final List<JournalEntryModel> journalEntries;
  final List<MomentModel> moments;
  final List<ActivityModel> activities;
  final List<ActivityLogModel> allActivityLogs;
  final List<DayCounterModel> counters;
  final Stream<List<ActivityModel>> activitiesStream;
  final Stream<List<ActivityLogModel>> activityLogsStream;
  final Stream<List<DayCounterModel>> countersStream;
  final Stream<List<QuoteModel>>? quotesStream;
  final Stream<List<QuoteModel>>? allQuotesStream;

  final Future<void> Function(String content, String? author) onAddQuote;
  final Future<void> Function(
    String content,
    String? author,
    String? explanation,
  )? onAddQuoteWithExplanation;
  final Future<void> Function(
    String quoteId,
    String content,
    String? author,
    String? explanation,
  )? onUpdatePersonalQuote;
  final Future<void> Function(
    QuoteModel quote,
    String? explanation, {
    bool resetToDefault,
  })? onUpdateQuoteExplanation;
  final Future<void> Function(QuoteModel quote, bool starred)?
      onToggleQuoteStarred;
  final Future<void> Function(String quoteId) onDeleteQuote;
  final Future<void> Function(String quoteId)? onRestorePersonalQuote;
  final Future<void> Function(String quoteId)? onPermanentlyDeletePersonalQuote;
  final Future<void> Function(String quoteId)? onDismissSystemQuote;
  final Future<void> Function(String quoteId)? onRestoreSingleSystemQuote;
  final Future<void> Function(String quoteId)? onPermanentlyDeleteSystemQuote;
  final Future<void> Function()? onRestoreSystemQuotes;
  final Future<void> Function()? onPermanentlyDeleteAllTrashed;
  final Future<void> Function(String title) onAddTodo;
  final Future<void> Function(DailyTodoModel todo) onToggleTodo;
  final Future<void> Function(String todoId) onDeleteTodo;
  final Future<void> Function(List<DailyTodoModel> todos)?
      onCarryOverYesterdayTodos;
  final Future<void> Function({
    required String title,
    required TodoRecurrenceKind kind,
    int? weekday,
    int? dayOfMonth,
  })? onCreateRecurringRule;
  final Future<void> Function(String ruleId, bool active)?
      onToggleRecurringRuleActive;
  final Future<void> Function(String ruleId)? onDeleteRecurringRule;
  final Future<void> Function(String? achievementId)? onEquipAchievement;
  final Future<void> Function(String content, JournalMood? mood)?
      onSaveQuickJournal;
  final int xpPerJournal;
  final void Function(int tabIndex, {String? isoDate})? onOpenTab;

  final Future<void> Function({
    required String name,
    required String colorHex,
    String? iconKey,
    required bool showWeek,
    required bool showMonth,
    required bool showYear,
    required bool showTotal,
  }) onCreateActivity;
  final Future<void> Function({
    required String activityId,
    required String name,
    required String colorHex,
    String? iconKey,
    required bool showWeek,
    required bool showMonth,
    required bool showYear,
    required bool showTotal,
  }) onUpdateActivity;
  final Future<void> Function(String activityId, bool archived) onArchiveActivity;
  final Future<void> Function(String activityId) onDeleteActivity;
  final Future<void> Function({
    required String activityId,
    required String activityName,
    required String loggedDate,
    String? loggedTime,
    String? note,
  }) onLogActivity;
  final Future<void> Function(String logId) onDeleteActivityLog;

  final Future<void> Function({
    required String title,
    required String referenceDate,
    required CounterMode mode,
    required String colorHex,
    String? iconKey,
  }) onCreateCounter;
  final Future<void> Function(String counterId, bool archived) onArchiveCounter;
  final Future<void> Function(String counterId) onDeleteCounter;

  final BackupReminderStatus? backupReminder;
  final VoidCallback? onOpenBackupSettings;
  final VoidCallback? onSnoozeBackupReminder;

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todosDoneToday = widget.todosForDay.where((t) => t.isCompleted).length;
    final journalCountForDay = widget.journalEntries
        .where((j) => j.entryDate == widget.selectedDate)
        .length;

    // Dùng CustomScrollView + ScrollController riêng + SliverToBoxAdapter
    // để giữ nguyên toàn bộ 5–7 thẻ đầu trang luôn mounted (không bị gỡ/dựng lại
    // hay xung đột PrimaryScrollController gây giật lên đầu trang khi lướt ngược từ cuối!).
    return CustomScrollView(
      controller: _scrollController,
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StaggeredFadeSlide(
                  index: 0,
                  child: XpStreakCard(
                    summary: widget.gamification,
                    achievements: widget.achievements,
                    equippedAchievementId: widget.equippedAchievementId,
                    onEquipAchievement: widget.onEquipAchievement,
                  ),
                ),
                const SizedBox(height: 14),
                if (widget.onSaveQuickJournal != null)
                  DailyRitualCard(
                    selectedDate: widget.selectedDate,
                    todosTotalToday: widget.todosForDay.length,
                    todosDoneToday: todosDoneToday,
                    journalCountToday: journalCountForDay,
                    xpPerJournal: widget.xpPerJournal,
                    onAddPriorityTodo: widget.onAddTodo,
                    onSaveQuickJournal: widget.onSaveQuickJournal!,
                  ),
                if (widget.journalEntries.isNotEmpty ||
                    widget.moments.isNotEmpty)
                  OnThisDayCard(
                    selectedDate: widget.selectedDate,
                    journalEntries: widget.journalEntries,
                    moments: widget.moments,
                    onOpenTab: widget.onOpenTab,
                  ),
                StaggeredFadeSlide(
                  index: 1,
                  child: QuoteBannerCard(
                    selectedDate: widget.selectedDate,
                    cycleScopeKey: widget.quoteCycleScopeKey,
                    personalQuotes: widget.personalQuotes,
                    deletedPersonalQuotes: widget.deletedPersonalQuotes,
                    dismissedSystemQuoteIds: widget.dismissedSystemQuoteIds,
                    permanentlyDeletedSystemQuoteIds:
                        widget.permanentlyDeletedSystemQuoteIds,
                    systemQuoteExplanations: widget.systemQuoteExplanations,
                    starredSystemQuoteIds: widget.starredSystemQuoteIds,
                    quotesStream: widget.quotesStream,
                    allQuotesStream: widget.allQuotesStream,
                    onAddQuote: widget.onAddQuote,
                    onAddQuoteWithExplanation: widget.onAddQuoteWithExplanation,
                    onUpdatePersonalQuote: widget.onUpdatePersonalQuote,
                    onUpdateQuoteExplanation: widget.onUpdateQuoteExplanation,
                    onToggleQuoteStarred: widget.onToggleQuoteStarred,
                    onDeleteQuote: widget.onDeleteQuote,
                    onRestorePersonalQuote: widget.onRestorePersonalQuote,
                    onPermanentlyDeletePersonalQuote:
                        widget.onPermanentlyDeletePersonalQuote,
                    onDismissSystemQuote: widget.onDismissSystemQuote,
                    onRestoreSingleSystemQuote:
                        widget.onRestoreSingleSystemQuote,
                    onPermanentlyDeleteSystemQuote:
                        widget.onPermanentlyDeleteSystemQuote,
                    onRestoreSystemQuotes: widget.onRestoreSystemQuotes,
                    onPermanentlyDeleteAllTrashed:
                        widget.onPermanentlyDeleteAllTrashed,
                  ),
                ),
                if (widget.backupReminder?.shouldShowBanner == true) ...[
                  const SizedBox(height: 12),
                  _BackupReminderBannerCard(
                    status: widget.backupReminder!,
                    onBackupNow: widget.onOpenBackupSettings,
                    onSnooze: widget.onSnoozeBackupReminder,
                  ),
                ],
                const SizedBox(height: 14),
                StaggeredFadeSlide(
                  index: 2,
                  child: TodayTodosCard(
                    selectedDate: widget.selectedDate,
                    todos: widget.todosForDay,
                    yesterdayPendingTodos: widget.yesterdayPendingTodos,
                    recurringRules: widget.recurringRules,
                    onAddTodo: widget.onAddTodo,
                    onToggleTodo: widget.onToggleTodo,
                    onDeleteTodo: widget.onDeleteTodo,
                    onCarryOverYesterdayTodos: widget.onCarryOverYesterdayTodos,
                    onCreateRecurringRule: widget.onCreateRecurringRule,
                    onToggleRecurringRuleActive:
                        widget.onToggleRecurringRuleActive,
                    onDeleteRecurringRule: widget.onDeleteRecurringRule,
                  ),
                ),
                const SizedBox(height: 14),
                StaggeredFadeSlide(
                  index: 3,
                  child: ActivitiesCard(
                    selectedDate: widget.selectedDate,
                    activities: widget.activities,
                    allLogs: widget.allActivityLogs,
                    activitiesStream: widget.activitiesStream,
                    logsStream: widget.activityLogsStream,
                    onCreateActivity: widget.onCreateActivity,
                    onUpdateActivity: widget.onUpdateActivity,
                    onArchiveActivity: widget.onArchiveActivity,
                    onDeleteActivity: widget.onDeleteActivity,
                    onLogActivity: widget.onLogActivity,
                    onDeleteLog: widget.onDeleteActivityLog,
                  ),
                ),
                const SizedBox(height: 14),
                StaggeredFadeSlide(
                  index: 4,
                  child: DayCountersCard(
                    counters: widget.counters,
                    countersStream: widget.countersStream,
                    onCreateCounter: widget.onCreateCounter,
                    onArchiveCounter: widget.onArchiveCounter,
                    onDeleteCounter: widget.onDeleteCounter,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Thẻ nhắc nhẹ sao lưu JSON định kỳ mỗi 30 ngày trên Trang Tổng quan.
class _BackupReminderBannerCard extends StatelessWidget {
  const _BackupReminderBannerCard({
    required this.status,
    this.onBackupNow,
    this.onSnooze,
  });

  final BackupReminderStatus status;
  final VoidCallback? onBackupNow;
  final VoidCallback? onSnooze;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final message = status.hasNeverBackedUp
        ? 'Đã ${status.daysSinceBackup} ngày bạn chưa tạo bản sao lưu đầu tiên — nên xuất 1 file JSON để giữ trọn ảnh Khoảnh khắc & Ghi chú trên máy.'
        : 'Đã ${status.daysSinceBackup} ngày kể từ lần sao lưu gần nhất — nên xuất 1 file JSON để giữ trọn ảnh trên máy.';

    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 10),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.accentWarm.withValues(alpha: 0.14)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.accentWarm.withValues(alpha: isDark ? 0.45 : 0.40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accentWarm
                      .withValues(alpha: isDark ? 0.24 : 0.16),
                ),
                child: const Icon(
                  Icons.backup_rounded,
                  size: 18,
                  color: AppTheme.accentWarm,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nhắc nhẹ sao lưu JSON (30 ngày)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.accentWarm,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.38,
                        color: isDark
                            ? Colors.grey.shade200
                            : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onSnooze != null)
                TextButton(
                  onPressed: onSnooze,
                  style: TextButton.styleFrom(
                    foregroundColor:
                        isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    '7 ngày nữa',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(width: 6),
              if (onBackupNow != null)
                FilledButton.icon(
                  onPressed: onBackupNow,
                  icon: const Icon(
                    Icons.download_done_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Sao lưu ngay',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accentWarm,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
