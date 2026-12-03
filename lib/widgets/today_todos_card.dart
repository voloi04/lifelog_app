import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/daily_todo_model.dart';
import 'premium_ui.dart';

/// Phần 2: Việc cần làm hôm nay — nhập nhanh (giới hạn 140 ký tự), vòng tiến độ %.
/// - Chỉ bấm vào ô tròn mới tick hoàn thành.
/// - Bấm vào nội dung mở Popup xem chi tiết đầy đủ kèm nút Hoàn thành & Đóng.
class TodayTodosCard extends StatefulWidget {
  const TodayTodosCard({
    super.key,
    required this.selectedDate,
    required this.todos,
    this.yesterdayPendingTodos = const <DailyTodoModel>[],
    this.recurringRules = const <RecurringTodoRuleModel>[],
    required this.onAddTodo,
    required this.onToggleTodo,
    required this.onDeleteTodo,
    this.onCarryOverYesterdayTodos,
    this.onCreateRecurringRule,
    this.onToggleRecurringRuleActive,
    this.onDeleteRecurringRule,
  });

  final String selectedDate;
  final List<DailyTodoModel> todos;
  final List<DailyTodoModel> yesterdayPendingTodos;
  final List<RecurringTodoRuleModel> recurringRules;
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

  @override
  State<TodayTodosCard> createState() => _TodayTodosCardState();
}

class _TodayTodosCardState extends State<TodayTodosCard> {
  final _ctrl = TextEditingController();
  bool _submitting = false;
  bool _carryingOver = false;
  bool _carryOverDismissed = false;
  TodoRecurrenceKind _recurrenceKind = TodoRecurrenceKind.none;
  late int _weeklyDay;
  late int _monthlyDay;

  @override
  void initState() {
    super.initState();
    final dt = AppDateUtils.parseIsoDate(widget.selectedDate);
    _weeklyDay = dt.weekday;
    _monthlyDay = dt.day;
  }

  @override
  void didUpdateWidget(covariant TodayTodosCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      final dt = AppDateUtils.parseIsoDate(widget.selectedDate);
      _weeklyDay = dt.weekday;
      _monthlyDay = dt.day;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() => _submitting = true);
    try {
      if (_recurrenceKind != TodoRecurrenceKind.none &&
          widget.onCreateRecurringRule != null) {
        await widget.onCreateRecurringRule!(
          title: text,
          kind: _recurrenceKind,
          weekday:
              _recurrenceKind == TodoRecurrenceKind.weekly ? _weeklyDay : null,
          dayOfMonth: _recurrenceKind == TodoRecurrenceKind.monthly
              ? _monthlyDay
              : null,
        );
        if (mounted) {
          setState(() => _recurrenceKind = TodoRecurrenceKind.none);
        }
      } else {
        await widget.onAddTodo(text);
      }
      _ctrl.clear();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _openRecurringRulesSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final rules = widget.recurringRules;
        return Material(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.78,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 10, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.aquaSplash.withValues(
                            alpha: isDark ? 0.24 : 0.26,
                          ),
                        ),
                        child: const Icon(
                          Icons.repeat_rounded,
                          color: AppTheme.aquaSplashDeep,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Thói quen lặp tự động (${rules.length})',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'App tự sinh việc đúng ngày theo lịch lặp của bạn',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: rules.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_mode_rounded,
                                size: 32,
                                color: AppTheme.aquaSplashDeep,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Chưa có việc lặp tự động nào',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Chọn chu kỳ (Mỗi ngày / T2–T6 / Cuối tuần / Hằng tuần / Hằng tháng) ngay dưới ô thêm việc để app tự sinh việc mà không cần gõ tay lại!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.45,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
                          itemCount: rules.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            final r = rules[i];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: r.isActive
                                      ? AppTheme.aquaSplash
                                          .withValues(alpha: 0.55)
                                      : (isDark
                                          ? AppTheme.darkBorder
                                          : AppTheme.lightBorder),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: (r.isActive
                                              ? AppTheme.aquaSplashDeep
                                              : Colors.grey)
                                          .withValues(alpha: 0.14),
                                    ),
                                    child: Icon(
                                      Icons.repeat_rounded,
                                      size: 17,
                                      color: r.isActive
                                          ? AppTheme.aquaSplashDeep
                                          : Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.2,
                                            fontWeight: FontWeight.w800,
                                            color: r.isActive
                                                ? null
                                                : Colors.grey.shade500,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          r.isActive
                                              ? r.scheduleLabel
                                              : '${r.scheduleLabel} · Đang tạm dừng',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: r.isActive
                                                ? AppTheme.aquaSplashDeep
                                                : Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (widget.onToggleRecurringRuleActive !=
                                      null)
                                    Switch(
                                      value: r.isActive,
                                      activeThumbColor: AppTheme.aquaSplashDeep,
                                      onChanged: (v) async {
                                        HapticFeedback.selectionClick();
                                        await widget
                                            .onToggleRecurringRuleActive!(
                                          r.id,
                                          v,
                                        );
                                        if (ctx.mounted) Navigator.pop(ctx);
                                      },
                                    ),
                                  if (widget.onDeleteRecurringRule != null)
                                    IconButton(
                                      tooltip: 'Xóa lịch lặp',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () async {
                                        await widget
                                            .onDeleteRecurringRule!(r.id);
                                        if (ctx.mounted) Navigator.pop(ctx);
                                      },
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        size: 19,
                                        color: AppTheme.accentCoral
                                            .withValues(alpha: 0.8),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openTodoDetail(DailyTodoModel todo) {
    FocusManager.instance.primaryFocus?.unfocus();
    showDetailInfoSheet(
      context,
      headerTitle: 'Chi tiết việc cần làm',
      headerIcon: Icons.checklist_rounded,
      accent: todo.isCompleted ? AppTheme.accentEmerald : AppTheme.accentCoral,
      badgeText: todo.isCompleted ? 'Đã hoàn thành' : 'Chưa hoàn thành',
      mainTitle: todo.title,
      metaRows: [
        (
          icon: Icons.calendar_today_rounded,
          label: 'Ngày thực hiện',
          value: AppDateUtils.formatVn(todo.targetDate),
          valueColor: null,
        ),
        (
          icon: todo.isCompleted
              ? Icons.check_circle_rounded
              : Icons.pending_outlined,
          label: 'Trạng thái',
          value: todo.isCompleted ? 'Đã hoàn thành' : 'Đang chờ làm',
          valueColor:
              todo.isCompleted ? AppTheme.accentEmerald : AppTheme.accentWarm,
        ),
        if (todo.isRecurringInstance &&
            (todo.recurrenceLabel ?? '').isNotEmpty)
          (
            icon: Icons.repeat_rounded,
            label: 'Chu kỳ lặp tự động',
            value: todo.recurrenceLabel!,
            valueColor: AppTheme.aquaSplashDeep,
          ),
        if (todo.completedAt != null)
          (
            icon: Icons.schedule_rounded,
            label: 'Hoàn thành lúc',
            value: AppDateUtils.formatDateTimeVn(todo.completedAt!),
            valueColor: AppTheme.accentEmerald,
          ),
      ],
      extraActionsBuilder: (sheetCtx) => [
        if (!todo.isCompleted)
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(sheetCtx);
              widget.onToggleTodo(todo);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentEmerald,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: const Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: Colors.white,
            ),
            label: const Text(
              'Hoàn thành',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          )
        else
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(sheetCtx);
              widget.onToggleTodo(todo);
            },
            icon: const Icon(Icons.undo_rounded, size: 17),
            label: const Text(
              'Bỏ hoàn thành',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            widget.onDeleteTodo(todo.id);
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.accentCoral,
            side: BorderSide(color: AppTheme.accentCoral.withValues(alpha: 0.4)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: const Text(
            'Xóa',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completed = widget.todos.where((t) => t.isCompleted).length;
    final total = widget.todos.length;
    final pct = total > 0 ? completed / total : 0.0;

    final sorted = [...widget.todos]
      ..sort((a, b) {
        if (a.isCompleted == b.isCompleted) return 0;
        return a.isCompleted ? 1 : -1;
      });

    return DepthCard(
      accentGlow: AppTheme.accentCoral,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: AppTheme.coralGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentCoral.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.checklist_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Việc cần làm hôm nay',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      'Ngày ${AppDateUtils.formatVn(widget.selectedDate)} • $completed/$total xong',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onCreateRecurringRule != null) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: 'Quản lý việc lặp tự động',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _openRecurringRulesSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.aquaSplash.withValues(
                          alpha: isDark ? 0.22 : 0.26,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.aquaSplash.withValues(alpha: 0.65),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.repeat_rounded,
                            size: 14,
                            color: isDark
                                ? AppTheme.aquaSplash
                                : AppTheme.aquaSplashDeep,
                          ),
                          if (widget.recurringRules.isNotEmpty) ...[
                            const SizedBox(width: 3),
                            Text(
                              '${widget.recurringRules.where((r) => r.isActive).length}',
                              style: AppTheme.monoStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppTheme.aquaSplash
                                    : AppTheme.aquaSplashDeep,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: pct),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder: (context, val, _) {
                  final allDone = total > 0 && completed == total;
                  final ringColor = allDone
                      ? AppTheme.accentEmerald
                      : AppTheme.accentCoral;
                  return SizedBox(
                    width: 42,
                    height: 42,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: val,
                          strokeWidth: 3.6,
                          backgroundColor: isDark
                              ? const Color(0xFF281B22)
                              : const Color(0xFFFFE4E6),
                          valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                        ),
                        Text(
                          '${(val * 100).round()}%',
                          style: AppTheme.monoStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: ringColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 6,
              color: isDark
                  ? const Color(0xFF281B22)
                  : const Color(0xFFFFE4E6),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: pct),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: value,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: AppTheme.coralGradient,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (widget.selectedDate == AppDateUtils.todayIso() &&
              widget.yesterdayPendingTodos.isNotEmpty &&
              widget.onCarryOverYesterdayTodos != null &&
              !_carryOverDismissed) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.aquaSplash.withValues(alpha: 0.14)
                    : AppTheme.aquaSplashSoft,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: AppTheme.aquaSplash.withValues(alpha: 0.65),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 17,
                    color: AppTheme.aquaSplashDeep,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Hôm qua còn ${widget.yesterdayPendingTodos.length} việc chưa xong',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.white
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  BouncyTap(
                    scaleDown: 0.94,
                    onTap: _carryingOver
                        ? null
                        : () async {
                            setState(() => _carryingOver = true);
                            try {
                              await widget.onCarryOverYesterdayTodos!(
                                widget.yesterdayPendingTodos,
                              );
                            } finally {
                              if (mounted) {
                                setState(() => _carryingOver = false);
                              }
                            }
                          },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5.5,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppTheme.aquaSplashGradient,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        _carryingOver ? 'Đang chuyển...' : 'Chuyển sang nay',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ẩn gợi ý này',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    onPressed: () =>
                        setState(() => _carryOverDismissed = true),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 11),
          ],

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  maxLength: 140,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: _recurrenceKind == TodoRecurrenceKind.none
                        ? 'Thêm việc cần làm...'
                        : 'Tên việc lặp (${_recurrenceKind.shortLabel})...',
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              BouncyTap(
                onTap: _submitting ? null : _submit,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: _recurrenceKind == TodoRecurrenceKind.none
                        ? AppTheme.coralGradient
                        : AppTheme.aquaSplashGradient,
                    boxShadow: [
                      BoxShadow(
                        color: (_recurrenceKind == TodoRecurrenceKind.none
                                ? AppTheme.accentCoral
                                : AppTheme.aquaSplashDeep)
                            .withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _submitting
                      ? const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : Icon(
                          _recurrenceKind == TodoRecurrenceKind.none
                              ? Icons.add_rounded
                              : Icons.repeat_rounded,
                          color: Colors.white,
                        ),
                ),
              ),
            ],
          ),
          // Thanh chọn nhanh chu kỳ lặp tự động (Một lần / Mỗi ngày / T2–T6 / Cuối tuần / Hằng tuần / Hằng tháng)
          if (widget.onCreateRecurringRule != null) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TodoRecurrenceKind.values.map((kind) {
                  final active = _recurrenceKind == kind;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _recurrenceKind = kind);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9.5,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: active
                              ? (kind == TodoRecurrenceKind.none
                                  ? AppTheme.accentCoral
                                  : AppTheme.aquaSplashDeep)
                              : (isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface),
                          border: Border.all(
                            color: active
                                ? Colors.transparent
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (kind != TodoRecurrenceKind.none) ...[
                              Icon(
                                Icons.repeat_rounded,
                                size: 11.5,
                                color: active
                                    ? Colors.white
                                    : AppTheme.aquaSplashDeep,
                              ),
                              const SizedBox(width: 3.5),
                            ],
                            Text(
                              kind.shortLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: active
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: active
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.grey.shade300
                                        : const Color(0xFF334155)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (_recurrenceKind == TodoRecurrenceKind.weekly) ...[
              const SizedBox(height: 7),
              Row(
                children: List.generate(7, (idx) {
                  final day = idx + 1;
                  final active = _weeklyDay == day;
                  const shortDays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _weeklyDay = day);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 5.5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            color: active
                                ? AppTheme.aquaSplashDeep
                                : (isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface),
                            border: Border.all(
                              color: active
                                  ? AppTheme.aquaSplashDeep
                                  : (isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder),
                            ),
                          ),
                          child: Text(
                            shortDays[idx],
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: active
                                  ? Colors.white
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ] else if (_recurrenceKind == TodoRecurrenceKind.monthly) ...[
              const SizedBox(height: 7),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.aquaSplash.withValues(
                    alpha: isDark ? 0.14 : 0.18,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.aquaSplash.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_repeat_rounded,
                      size: 16,
                      color: AppTheme.aquaSplashDeep,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Tự sinh vào ngày $_monthlyDay hằng tháng',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppTheme.aquaSplash
                              : AppTheme.aquaSplashDeep,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(
                          () => _monthlyDay = _monthlyDay > 1 ? _monthlyDay - 1 : 31,
                        );
                      },
                      icon: const Icon(Icons.remove_circle_outline_rounded, size: 19),
                    ),
                    Text(
                      '$_monthlyDay',
                      style: AppTheme.monoStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.aquaSplashDeep,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(
                          () => _monthlyDay = _monthlyDay < 31 ? _monthlyDay + 1 : 1,
                        );
                      },
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                    ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 12),

          if (sorted.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: isDark
                    ? AppTheme.darkSubtleSurface
                    : AppTheme.lightSubtleSurface,
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    size: 26,
                    color: AppTheme.accentCoral.withValues(alpha: 0.55),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Chưa có việc nào cho ngày này.\nHãy ghi 1–3 đầu việc quan trọng nhất nhé!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                primary: false,
                shrinkWrap: true,
                physics: sorted.length <= 5
                    ? const NeverScrollableScrollPhysics()
                    : const ClampingScrollPhysics(),
                itemCount: sorted.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final todo = sorted[index];
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: todo.isCompleted
                          ? AppTheme.accentEmerald
                              .withValues(alpha: isDark ? 0.10 : 0.06)
                          : (isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: todo.isCompleted
                            ? AppTheme.accentEmerald.withValues(alpha: 0.35)
                            : (isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder),
                      ),
                    ),
                    child: Row(
                      children: [
                        // CHỈ bấm ô tròn này mới tick hoàn thành
                        AnimatedCheckToggle(
                          isCompleted: todo.isCompleted,
                          uncheckedColor:
                              AppTheme.accentCoral.withValues(alpha: 0.65),
                          onTap: () => widget.onToggleTodo(todo),
                        ),
                        const SizedBox(width: 8),
                        // Bấm phần chữ / nội dung -> Mở popup xem chi tiết (Hoàn thành / Xóa / Đóng)
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _openTodoDetail(todo),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 2,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    todo.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: todo.isCompleted
                                          ? FontWeight.w500
                                          : FontWeight.w600,
                                      decoration: todo.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: todo.isCompleted
                                          ? Colors.grey.shade500
                                          : null,
                                    ),
                                  ),
                                  if (todo.isRecurringInstance &&
                                      (todo.recurrenceLabel ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.repeat_rounded,
                                          size: 11,
                                          color: isDark
                                              ? AppTheme.aquaSplash
                                              : AppTheme.aquaSplashDeep,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          todo.recurrenceLabel!,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? AppTheme.aquaSplash
                                                : AppTheme.aquaSplashDeep,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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
