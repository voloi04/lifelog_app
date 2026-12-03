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
    required this.onAddTodo,
    required this.onToggleTodo,
    required this.onDeleteTodo,
    this.onCarryOverYesterdayTodos,
  });

  final String selectedDate;
  final List<DailyTodoModel> todos;
  final List<DailyTodoModel> yesterdayPendingTodos;
  final Future<void> Function(String title) onAddTodo;
  final Future<void> Function(DailyTodoModel todo) onToggleTodo;
  final Future<void> Function(String todoId) onDeleteTodo;
  final Future<void> Function(List<DailyTodoModel> todos)?
      onCarryOverYesterdayTodos;

  @override
  State<TodayTodosCard> createState() => _TodayTodosCardState();
}

class _TodayTodosCardState extends State<TodayTodosCard> {
  final _ctrl = TextEditingController();
  bool _submitting = false;
  bool _carryingOver = false;
  bool _carryOverDismissed = false;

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
      await widget.onAddTodo(text);
      _ctrl.clear();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
                  decoration: const InputDecoration(
                    hintText: 'Thêm việc cần làm...',
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(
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
                    gradient: AppTheme.coralGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentCoral.withValues(alpha: 0.28),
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
                      : const Icon(Icons.add_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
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
                shrinkWrap: true,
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
                              child: Text(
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
