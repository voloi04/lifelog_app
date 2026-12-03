import 'package:material_ui/material_ui.dart';

import '../../models/activity_model.dart';
import '../../models/daily_todo_model.dart';
import '../../models/day_counter_model.dart';
import '../../models/gamification_model.dart';
import '../../models/journal_entry_model.dart';
import '../../models/moment_model.dart';
import '../../models/quote_model.dart';
import '../../widgets/activities_card.dart';
import '../../widgets/daily_ritual_card.dart';
import '../../widgets/day_counters_card.dart';
import '../../widgets/on_this_day_card.dart';
import '../../widgets/premium_ui.dart';
import '../../widgets/quote_banner_card.dart';
import '../../widgets/today_todos_card.dart';
import '../../widgets/xp_streak_card.dart';

/// Tab 1 (Tổng quan): Thanh XP & Streak RPG, Câu truyền cảm hứng,
/// Việc cần làm hôm nay, Hoạt động (+1) và Đếm ngược & Đếm ngày trôi qua.
class DashboardTab extends StatelessWidget {
  const DashboardTab({
    super.key,
    required this.selectedDate,
    required this.gamification,
    required this.personalQuotes,
    this.dismissedSystemQuoteIds = const <String>{},
    required this.todosForDay,
    this.yesterdayPendingTodos = const <DailyTodoModel>[],
    this.journalEntries = const <JournalEntryModel>[],
    this.moments = const <MomentModel>[],
    required this.activities,
    required this.allActivityLogs,
    required this.counters,
    required this.activitiesStream,
    required this.activityLogsStream,
    required this.countersStream,
    this.quotesStream,
    required this.onAddQuote,
    required this.onDeleteQuote,
    this.onDismissSystemQuote,
    this.onRestoreSystemQuotes,
    required this.onAddTodo,
    required this.onToggleTodo,
    required this.onDeleteTodo,
    this.onCarryOverYesterdayTodos,
    this.onSaveQuickJournal,
    this.onOpenTab,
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
  final Set<String> dismissedSystemQuoteIds;
  final List<DailyTodoModel> todosForDay;
  final List<DailyTodoModel> yesterdayPendingTodos;
  final List<JournalEntryModel> journalEntries;
  final List<MomentModel> moments;
  final List<ActivityModel> activities;
  final List<ActivityLogModel> allActivityLogs;
  final List<DayCounterModel> counters;
  final Stream<List<ActivityModel>> activitiesStream;
  final Stream<List<ActivityLogModel>> activityLogsStream;
  final Stream<List<DayCounterModel>> countersStream;
  final Stream<List<QuoteModel>>? quotesStream;

  final Future<void> Function(String content, String? author) onAddQuote;
  final Future<void> Function(String quoteId) onDeleteQuote;
  final Future<void> Function(String quoteId)? onDismissSystemQuote;
  final Future<void> Function()? onRestoreSystemQuotes;
  final Future<void> Function(String title) onAddTodo;
  final Future<void> Function(DailyTodoModel todo) onToggleTodo;
  final Future<void> Function(String todoId) onDeleteTodo;
  final Future<void> Function(List<DailyTodoModel> todos)?
      onCarryOverYesterdayTodos;
  final Future<void> Function(String content, JournalMood? mood)?
      onSaveQuickJournal;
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

  @override
  Widget build(BuildContext context) {
    final todosDoneToday = todosForDay.where((t) => t.isCompleted).length;
    final journalCountForDay =
        journalEntries.where((j) => j.entryDate == selectedDate).length;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        StaggeredFadeSlide(
          index: 0,
          child: XpStreakCard(summary: gamification),
        ),
        const SizedBox(height: 14),
        if (onSaveQuickJournal != null)
          DailyRitualCard(
            selectedDate: selectedDate,
            todosTotalToday: todosForDay.length,
            todosDoneToday: todosDoneToday,
            journalCountToday: journalCountForDay,
            onAddPriorityTodo: onAddTodo,
            onSaveQuickJournal: onSaveQuickJournal!,
          ),
        if (journalEntries.isNotEmpty || moments.isNotEmpty)
          OnThisDayCard(
            selectedDate: selectedDate,
            journalEntries: journalEntries,
            moments: moments,
            onOpenTab: onOpenTab,
          ),
        StaggeredFadeSlide(
          index: 1,
          child: QuoteBannerCard(
            selectedDate: selectedDate,
            personalQuotes: personalQuotes,
            dismissedSystemQuoteIds: dismissedSystemQuoteIds,
            quotesStream: quotesStream,
            onAddQuote: onAddQuote,
            onDeleteQuote: onDeleteQuote,
            onDismissSystemQuote: onDismissSystemQuote,
            onRestoreSystemQuotes: onRestoreSystemQuotes,
          ),
        ),
        const SizedBox(height: 14),
        StaggeredFadeSlide(
          index: 2,
          child: TodayTodosCard(
            selectedDate: selectedDate,
            todos: todosForDay,
            yesterdayPendingTodos: yesterdayPendingTodos,
            onAddTodo: onAddTodo,
            onToggleTodo: onToggleTodo,
            onDeleteTodo: onDeleteTodo,
            onCarryOverYesterdayTodos: onCarryOverYesterdayTodos,
          ),
        ),
        const SizedBox(height: 14),
        StaggeredFadeSlide(
          index: 3,
          child: ActivitiesCard(
            selectedDate: selectedDate,
            activities: activities,
            allLogs: allActivityLogs,
            activitiesStream: activitiesStream,
            logsStream: activityLogsStream,
            onCreateActivity: onCreateActivity,
            onUpdateActivity: onUpdateActivity,
            onArchiveActivity: onArchiveActivity,
            onDeleteActivity: onDeleteActivity,
            onLogActivity: onLogActivity,
            onDeleteLog: onDeleteActivityLog,
          ),
        ),
        const SizedBox(height: 14),
        StaggeredFadeSlide(
          index: 4,
          child: DayCountersCard(
            counters: counters,
            countersStream: countersStream,
            onCreateCounter: onCreateCounter,
            onArchiveCounter: onArchiveCounter,
            onDeleteCounter: onDeleteCounter,
          ),
        ),
      ],
    );
  }
}
