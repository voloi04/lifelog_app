import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/lunar_calendar.dart';
import '../../models/activity_model.dart';
import '../../models/calendar_model.dart';
import '../../models/daily_todo_model.dart';
import '../../models/eisenhower_goal_model.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/premium_ui.dart';

const List<String> _kWeekdaysVn = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
const List<String> _kFullWeekdaysVn = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật',
];

const List<({String title, bool recurring})> _kEventPresets = [
  (title: 'Sinh nhật người thân', recurring: true),
  (title: 'Ngày kỷ niệm', recurring: true),
  (title: 'Họp nhóm / Thuyết trình', recurring: false),
  (title: 'Lịch thi cuối kỳ', recurring: false),
  (title: 'Đi du lịch', recurring: false),
];

/// Tab 4: Lịch LifeLog (Google Calendar Mobile + Âm lịch Việt Nam UTC+7 1900–2100+ + Ngôi sao ⭐ + Admin ngày lễ).
/// Bảng màu chuẩn đồng bộ:
/// - Ngày lễ hệ thống (Admin sửa/thêm/ẩn): Tím Violet (#7C3AED)
/// - Ngày tự chỉnh:                        Xanh Sky (#0284C7)
/// - Việc cần làm (đồng bộ 2 chiều):       Đỏ San Hô / Rose (#E11D48)
/// - Hoạt động đã ghi nhận:                Xanh Ngọc / Emerald (#059669)
/// - Hạn Ma Trận Eisenhower:               Hổ Phách / Amber (#D97706)
/// - Đánh dấu sao:                         Vàng Sao (#F59E0B)
class CalendarTab extends StatefulWidget {
  const CalendarTab({
    super.key,
    required this.initialDate,
    this.isAdmin = true,
    this.systemHolidayOverrides = const [],
    required this.customEvents,
    required this.starredDays,
    required this.allTodos,
    required this.activities,
    required this.allActivityLogs,
    required this.allGoals,
    required this.onCreateEvent,
    required this.onUpdateEvent,
    required this.onDeleteEvent,
    required this.onUpsertSystemHolidayOverride,
    required this.onCreateAdminSystemHoliday,
    required this.onDeleteCustomAdminSystemHoliday,
    required this.onResetSystemHolidayOverrides,
    required this.onToggleStar,
    required this.onAddTodo,
    required this.onToggleTodo,
    required this.onDeleteTodo,
    required this.onToggleGoal,
  });

  final String initialDate;
  final bool isAdmin;
  final List<SystemHolidayOverrideModel> systemHolidayOverrides;
  final List<CalendarEventModel> customEvents;
  final List<StarredDayModel> starredDays;
  final List<DailyTodoModel> allTodos;
  final List<ActivityModel> activities;
  final List<ActivityLogModel> allActivityLogs;
  final List<EisenhowerGoalModel> allGoals;

  final Future<void> Function({
    required String title,
    required String eventDate,
    required bool isRecurringYearly,
    String? note,
  }) onCreateEvent;

  final Future<void> Function({
    required String eventId,
    required String title,
    required bool isRecurringYearly,
    String? note,
  }) onUpdateEvent;

  final Future<void> Function(String eventId) onDeleteEvent;

  final Future<void> Function({
    required String holidayKey,
    required String title,
    required String note,
    required int month,
    required int day,
    required bool isLunar,
    bool isDeleted,
    bool isCustomSystem,
  }) onUpsertSystemHolidayOverride;

  final Future<void> Function({
    required String title,
    required String note,
    required int month,
    required int day,
    required bool isLunar,
  }) onCreateAdminSystemHoliday;

  final Future<void> Function(String holidayKey) onDeleteCustomAdminSystemHoliday;
  final Future<void> Function() onResetSystemHolidayOverrides;

  final Future<void> Function(String dateIso) onToggleStar;
  final Future<void> Function({
    required String title,
    required String targetDate,
  }) onAddTodo;
  final Future<void> Function(DailyTodoModel todo) onToggleTodo;
  final Future<void> Function(String todoId) onDeleteTodo;
  final Future<void> Function(EisenhowerGoalModel goal) onToggleGoal;

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  static const Color _systemViolet = Color(0xFF7C3AED);
  static const Color _customSky = Color(0xFF0284C7);
  static const Color _todoRose = Color(0xFFE11D48);
  static const Color _activityEmerald = Color(0xFF059669);
  static const Color _goalAmber = Color(0xFFD97706);

  static const int _kDaySectionCollapseLimit = 3;

  late int _viewYear;
  late int _viewMonth;
  late String _selectedIso;
  final Set<String> _expandedDaySections = <String>{};

  bool _isSectionExpanded(String section) =>
      _expandedDaySections.contains('${_selectedIso}_$section');

  void _toggleSectionExpanded(String section) {
    HapticFeedback.selectionClick();
    final key = '${_selectedIso}_$section';
    setState(() {
      if (_expandedDaySections.contains(key)) {
        _expandedDaySections.remove(key);
      } else {
        _expandedDaySections.add(key);
      }
    });
  }

  Widget _buildSectionCollapseButton({
    required String section,
    required int totalCount,
    required Color accent,
    required bool isDark,
  }) {
    if (totalCount <= _kDaySectionCollapseLimit) return const SizedBox.shrink();
    final expanded = _isSectionExpanded(section);
    final hiddenCount = totalCount - _kDaySectionCollapseLimit;
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () => _toggleSectionExpanded(section),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.18 : 0.10),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: accent.withValues(alpha: 0.32)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: accent,
                ),
                const SizedBox(width: 4),
                Text(
                  expanded ? 'Thu gọn bớt' : 'Xem thêm $hiddenCount mục',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _showEvents = true;
  bool _showTodos = true;
  bool _showActivities = true;
  bool _showGoals = true;

  final _quickTodoCtrl = TextEditingController();
  bool _addingTodo = false;

  @override
  void initState() {
    super.initState();
    final parsed = AppDateUtils.parseIsoDate(widget.initialDate);
    _viewYear = parsed.year;
    _viewMonth = parsed.month;
    _selectedIso = widget.initialDate;
  }

  @override
  void didUpdateWidget(covariant CalendarTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDate != widget.initialDate) {
      final parsed = AppDateUtils.parseIsoDate(widget.initialDate);
      _viewYear = parsed.year;
      _viewMonth = parsed.month;
      _selectedIso = widget.initialDate;
    }
  }

  @override
  void dispose() {
    _quickTodoCtrl.dispose();
    super.dispose();
  }

  void _goPrevMonth() {
    setState(() {
      if (_viewMonth == 1) {
        _viewMonth = 12;
        _viewYear -= 1;
      } else {
        _viewMonth -= 1;
      }
    });
  }

  void _goNextMonth() {
    setState(() {
      if (_viewMonth == 12) {
        _viewMonth = 1;
        _viewYear += 1;
      } else {
        _viewMonth += 1;
      }
    });
  }

  void _goToday() {
    final now = DateTime.now();
    setState(() {
      _viewYear = now.year;
      _viewMonth = now.month;
      _selectedIso = AppDateUtils.toIsoDate(now);
    });
  }

  void _jumpToDate(String dateIso) {
    final parsed = AppDateUtils.parseIsoDate(dateIso);
    setState(() {
      _viewYear = parsed.year;
      _viewMonth = parsed.month;
      _selectedIso = dateIso;
    });
  }

  /// Chọn ngày bất kỳ (1900–2100) để nhảy nhanh tới ngày đó trên Lịch
  Future<void> _pickAnyDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    final current = AppDateUtils.parseIsoDate(_selectedIso);
    final picked = await showCuteDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Chọn ngày bất kỳ để nhảy tới',
    );
    if (picked != null && mounted) {
      _jumpToDate(AppDateUtils.toIsoDate(picked));
    }
  }

  int _maxDayForMonth(int month, bool isLunar) {
    if (isLunar) return 30;
    const days = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return days[(month - 1).clamp(0, 11)];
  }

  Future<void> _confirmDeleteOrHideSystemHoliday(
    SystemHolidayDefinition def,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          def.isCustomSystem
              ? 'Xóa ngày lễ hệ thống?'
              : 'Ẩn ngày lễ hệ thống này?',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          def.isCustomSystem
              ? 'Ngày lễ "${def.title}" (${def.dateLabel}) sẽ bị xóa khỏi lịch hệ thống.'
              : 'Ngày lễ "${def.title}" (${def.dateLabel}) sẽ bị ẩn khỏi mọi năm trên lịch. Bạn luôn có thể bấm "Khôi phục gốc" trong mục Admin.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCoral),
            child: Text(
              def.isCustomSystem ? 'Xóa' : 'Ẩn ngày lễ',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (def.isCustomSystem) {
      await widget.onDeleteCustomAdminSystemHoliday(def.id);
    } else {
      await widget.onUpsertSystemHolidayOverride(
        holidayKey: def.id,
        title: def.title,
        note: def.note,
        month: def.month,
        day: def.day,
        isLunar: def.isLunar,
        isDeleted: true,
        isCustomSystem: false,
      );
    }
  }

  /// Bottom Sheet Admin thêm mới hoặc chỉnh sửa 1 ngày lễ hệ thống (Dương lịch hoặc Âm lịch)
  void _openAdminHolidayEditorSheet({SystemHolidayDefinition? existing}) {
    FocusManager.instance.primaryFocus?.unfocus();
    final isEdit = existing != null;
    final selectedDt = AppDateUtils.parseIsoDate(_selectedIso);
    final selectedLunar = VietnameseLunarCalendar.fromIso(_selectedIso);

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    bool isLunar = existing?.isLunar ?? false;
    int month = existing?.month ?? selectedDt.month;
    int day = existing?.day ?? selectedDt.day;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final maxDay = _maxDayForMonth(month, isLunar);
          if (day > maxDay) day = maxDay;

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.9,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form tạo/sửa sự kiện lịch cố định)
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _systemViolet,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEdit
                                    ? 'Admin: Sửa ngày lễ hệ thống'
                                    : 'Admin: Thêm ngày lễ hệ thống',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Tự động áp dụng hằng năm (1900–2100+)',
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
                    const SizedBox(height: 14),

                    // Chọn loại lịch: Dương lịch / Âm lịch
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => setModalState(() {
                              isLunar = false;
                              if (!isEdit) {
                                month = selectedDt.month;
                                day = selectedDt.day;
                              }
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              decoration: BoxDecoration(
                                color: !isLunar
                                    ? _systemViolet.withValues(
                                        alpha: isDark ? 0.24 : 0.14)
                                    : (isDark
                                        ? AppTheme.darkSubtleSurface
                                        : AppTheme.lightSubtleSurface),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: !isLunar
                                      ? _systemViolet
                                      : (isDark
                                          ? AppTheme.darkBorder
                                          : AppTheme.lightBorder),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.wb_sunny_outlined,
                                    size: 16,
                                    color: !isLunar
                                        ? _systemViolet
                                        : Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Dương lịch',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: !isLunar
                                          ? _systemViolet
                                          : Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => setModalState(() {
                              isLunar = true;
                              if (!isEdit) {
                                month = selectedLunar.month;
                                day = selectedLunar.day;
                              }
                              if (day > 30) day = 30;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              decoration: BoxDecoration(
                                color: isLunar
                                    ? AppTheme.accentWarm.withValues(
                                        alpha: isDark ? 0.24 : 0.14)
                                    : (isDark
                                        ? AppTheme.darkSubtleSurface
                                        : AppTheme.lightSubtleSurface),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isLunar
                                      ? AppTheme.accentWarm
                                      : (isDark
                                          ? AppTheme.darkBorder
                                          : AppTheme.lightBorder),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.nights_stay_rounded,
                                    size: 16,
                                    color: isLunar
                                        ? AppTheme.accentWarm
                                        : Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Âm lịch VN',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: isLunar
                                          ? AppTheme.accentWarm
                                          : Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Chọn Ngày & Tháng
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            key: ValueKey('admin-day-$isLunar-$month-$day'),
                            initialValue: day,
                            decoration: InputDecoration(
                              labelText: isLunar ? 'Ngày ÂL' : 'Ngày DL',
                            ),
                            items: List.generate(
                              maxDay,
                              (i) => DropdownMenuItem(
                                value: i + 1,
                                child: Text(
                                  'Ngày ${(i + 1).toString().padLeft(2, '0')}',
                                  style: AppTheme.monoStyle(fontSize: 13),
                                ),
                              ),
                            ),
                            onChanged: (v) {
                              if (v != null) setModalState(() => day = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            key: ValueKey('admin-month-$isLunar-$month'),
                            initialValue: month,
                            decoration: InputDecoration(
                              labelText: isLunar ? 'Tháng ÂL' : 'Tháng DL',
                            ),
                            items: List.generate(
                              12,
                              (i) => DropdownMenuItem(
                                value: i + 1,
                                child: Text(
                                  'Tháng ${(i + 1).toString().padLeft(2, '0')}',
                                  style: AppTheme.monoStyle(fontSize: 13),
                                ),
                              ),
                            ),
                            onChanged: (v) {
                              if (v != null) {
                                setModalState(() {
                                  month = v;
                                  final mMax = _maxDayForMonth(month, isLunar);
                                  if (day > mMax) day = mMax;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: titleCtrl,
                      maxLength: 100,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Tên ngày lễ *',
                        hintText: 'VD: Tết Đoan Ngọ, Ngày Gia đình VN...',
                      ),
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: noteCtrl,
                      maxLength: 300,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả / Ghi chú (tùy chọn)',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        if (isEdit) ...[
                          OutlinedButton.icon(
                            onPressed: saving
                                ? null
                                : () async {
                                    Navigator.pop(ctx);
                                    await _confirmDeleteOrHideSystemHoliday(
                                      existing,
                                    );
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.accentCoral,
                              side: BorderSide(
                                color: AppTheme.accentCoral
                                    .withValues(alpha: 0.4),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: Text(
                              existing.isCustomSystem ? 'Xóa' : 'Ẩn',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: saving || titleCtrl.text.trim().isEmpty
                                ? null
                                : () async {
                                    setModalState(() => saving = true);
                                    try {
                                      if (isEdit) {
                                        await widget
                                            .onUpsertSystemHolidayOverride(
                                          holidayKey: existing.id,
                                          title: titleCtrl.text.trim(),
                                          note: noteCtrl.text.trim(),
                                          month: month,
                                          day: day,
                                          isLunar: isLunar,
                                          isDeleted: false,
                                          isCustomSystem:
                                              existing.isCustomSystem,
                                        );
                                      } else {
                                        await widget.onCreateAdminSystemHoliday(
                                          title: titleCtrl.text.trim(),
                                          note: noteCtrl.text.trim(),
                                          month: month,
                                          day: day,
                                          isLunar: isLunar,
                                        );
                                      }
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    } finally {
                                      if (ctx.mounted) {
                                        setModalState(() => saving = false);
                                      }
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: _systemViolet,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                            ),
                            label: Text(
                              saving
                                  ? 'Đang lưu...'
                                  : (isEdit ? 'Lưu thay đổi' : 'Thêm ngày lễ'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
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
          );
        },
      ),
    );
  }

  /// Bottom Sheet Admin quản lý toàn bộ ngày lễ hệ thống (Dương lịch & Âm lịch)
  void _openAdminSystemHolidaysManagerSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final allDefs = VietnameseLunarCalendar.getEffectiveHolidayDefinitions(
      widget.systemHolidayOverrides,
    );
    final hasOverrides = widget.systemHolidayOverrides.isNotEmpty;
    String filterMode = 'all'; // 'all' | 'solar' | 'lunar'

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final filtered = allDefs.where((d) {
            if (filterMode == 'solar') return !d.isLunar;
            if (filterMode == 'lunar') return d.isLunar;
            return true;
          }).toList();

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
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
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _systemViolet.withValues(alpha: 0.14),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_rounded,
                          color: _systemViolet,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin: Ngày lễ hệ thống (${allDefs.length})',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Chỉnh sửa, thêm mới hoặc ẩn ngày lễ cho mọi năm',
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterChipDot(
                                label: 'Tất cả (${allDefs.length})',
                                color: AppTheme.primaryDeep,
                                active: filterMode == 'all',
                                onTap: () =>
                                    setModalState(() => filterMode = 'all'),
                              ),
                              const SizedBox(width: 6),
                              _FilterChipDot(
                                label: 'Dương lịch',
                                color: _systemViolet,
                                active: filterMode == 'solar',
                                onTap: () =>
                                    setModalState(() => filterMode = 'solar'),
                              ),
                              const SizedBox(width: 6),
                              _FilterChipDot(
                                label: 'Âm lịch',
                                color: AppTheme.accentWarm,
                                active: filterMode == 'lunar',
                                onTap: () =>
                                    setModalState(() => filterMode = 'lunar'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openAdminHolidayEditorSheet();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.primaryDeep,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Thêm',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(28),
                          child: Text(
                            'Chưa có ngày lễ nào trong danh mục này.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            final def = filtered[i];
                            final accent = def.isLunar
                                ? AppTheme.accentWarm
                                : _systemViolet;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      def.dateLabel,
                                      style: AppTheme.monoStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          def.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (def.note.isNotEmpty)
                                          Text(
                                            def.note,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _openAdminHolidayEditorSheet(
                                        existing: def,
                                      );
                                    },
                                    tooltip: 'Sửa ngày lễ',
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      await _confirmDeleteOrHideSystemHoliday(
                                        def,
                                      );
                                    },
                                    tooltip: def.isCustomSystem
                                        ? 'Xóa ngày lễ'
                                        : 'Ẩn ngày lễ',
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: Colors.grey.shade400,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                if (hasOverrides)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: ctx,
                          builder: (dCtx) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            title: const Text(
                              'Khôi phục toàn bộ ngày lễ gốc?',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            content: const Text(
                              'Tất cả bản chỉnh sửa, ngày lễ đã ẩn và ngày lễ hệ thống thêm mới sẽ trở về danh sách chuẩn ban đầu.',
                              style: TextStyle(fontSize: 13.5, height: 1.45),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dCtx, false),
                                child: const Text('Hủy'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(dCtx, true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.primaryDeep,
                                ),
                                child: const Text(
                                  'Khôi phục',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          if (ctx.mounted) Navigator.pop(ctx);
                          await widget.onResetSystemHolidayOverrides();
                        }
                      },
                      icon: const Icon(Icons.restore_rounded, size: 17),
                      label: const Text(
                        'Khôi phục danh sách ngày lễ gốc',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<_CalendarCellData> _buildMonthCells(String todayIso) {
    final firstDay = DateTime(_viewYear, _viewMonth, 1);
    final startOffset = firstDay.weekday - 1; // Mon=0 .. Sun=6
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;
    final totalCells = (startOffset + daysInMonth <= 35) ? 35 : 42;

    return List.generate(totalCells, (i) {
      final d = DateTime(_viewYear, _viewMonth, 1 - startOffset + i);
      final iso = AppDateUtils.toIsoDate(d);
      return _CalendarCellData(
        iso: iso,
        year: d.year,
        month: d.month,
        day: d.day,
        inCurrentMonth: d.year == _viewYear && d.month == _viewMonth,
        isWeekend: d.weekday == DateTime.saturday || d.weekday == DateTime.sunday,
        isToday: iso == todayIso,
        lunar: VietnameseLunarCalendar.convertSolarToLunar(d.day, d.month, d.year),
      );
    });
  }

  Future<void> _submitQuickTodo() async {
    final text = _quickTodoCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _addingTodo = true);
    try {
      await widget.onAddTodo(title: text, targetDate: _selectedIso);
      _quickTodoCtrl.clear();
    } finally {
      if (mounted) setState(() => _addingTodo = false);
    }
  }

  /// Bottom Sheet Thêm / Chỉnh sửa sự kiện tự chỉnh (màu Xanh Sky)
  void _openEventEditorSheet({CalendarEventModel? existing}) {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    bool recurring = existing?.isRecurringYearly ?? true;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form tạo/sửa sự kiện lịch cố định)
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: _customSky,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.event_note_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEdit
                                    ? 'Chỉnh sửa ngày tự chỉnh'
                                    : 'Đánh dấu ngày đặc biệt',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Ngày ${AppDateUtils.formatVn(existing?.eventDate ?? _selectedIso)}',
                                style: AppTheme.monoStyle(
                                  fontSize: 11.5,
                                  color: _customSky,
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
                    const SizedBox(height: 12),

                    if (!isEdit) ...[
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _kEventPresets.map((p) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () {
                              setModalState(() {
                                titleCtrl.text = p.title;
                                recurring = p.recurring;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFFF0F9FF),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: _customSky.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                p.title,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFF7DD3FC)
                                      : _customSky,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                    ],

                    TextField(
                      controller: titleCtrl,
                      maxLength: 100,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Tên sự kiện / Ngày kỷ niệm *',
                        hintText: 'VD: Sinh nhật mẹ, Lễ bảo vệ đồ án...',
                      ),
                    ),
                    const SizedBox(height: 8),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: recurring,
                      activeTrackColor: _customSky.withValues(alpha: 0.5),
                      activeThumbColor: _customSky,
                      title: const Text(
                        'Lặp lại hằng năm',
                        style: TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Tự động hiển thị lại vào đúng ngày này mỗi năm',
                        style: TextStyle(
                            fontSize: 11.5, color: Colors.grey.shade500),
                      ),
                      onChanged: (v) => setModalState(() => recurring = v),
                    ),
                    const SizedBox(height: 6),

                    TextField(
                      controller: noteCtrl,
                      maxLength: 300,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú thêm (tùy chọn)',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),

                    FilledButton.icon(
                      onPressed: saving || titleCtrl.text.trim().isEmpty
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                if (isEdit) {
                                  await widget.onUpdateEvent(
                                    eventId: existing.id,
                                    title: titleCtrl.text.trim(),
                                    isRecurringYearly: recurring,
                                    note: noteCtrl.text.trim(),
                                  );
                                } else {
                                  await widget.onCreateEvent(
                                    title: titleCtrl.text.trim(),
                                    eventDate: _selectedIso,
                                    isRecurringYearly: recurring,
                                    note: noteCtrl.text.trim(),
                                  );
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => saving = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: _customSky,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded, color: Colors.white),
                      label: Text(
                        saving
                            ? 'Đang lưu...'
                            : (isEdit ? 'Lưu thay đổi' : 'Lưu sự kiện'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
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
    );
  }

  /// Bottom Sheet xem toàn bộ các ngày đã đánh dấu sao ⭐
  void _openStarredDaysSheet() {
    final sorted = [...widget.starredDays]
      ..sort((a, b) => b.dateIso.compareTo(a.dateIso));

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.72,
        ),
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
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
                color: Colors.grey.shade400.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.accentAmber.withValues(alpha: 0.16),
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: AppTheme.accentAmber,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Các ngày đã đánh dấu sao (${sorted.length})',
                          style: const TextStyle(
                              fontSize: 15.5, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'Chạm vào ngày bất kỳ để nhảy tới xem chi tiết ngay',
                          style: TextStyle(
                              fontSize: 11.5, color: Colors.grey.shade500),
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
              child: sorted.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(
                        'Chưa có ngày nào được đánh dấu sao. Chạm nút Ngôi sao ở khung chi tiết ngày để ghim nhanh các cột mốc đáng nhớ!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade500),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: sorted.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final item = sorted[i];
                        final dt = AppDateUtils.parseIsoDate(item.dateIso);
                        final weekday = _kFullWeekdaysVn[dt.weekday - 1];
                        final lunar =
                            VietnameseLunarCalendar.fromIso(item.dateIso);
                        final isDark =
                            Theme.of(ctx).brightness == Brightness.dark;

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pop(ctx);
                            _jumpToDate(item.dateIso);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.accentAmber.withValues(
                                  alpha: isDark ? 0.12 : 0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.accentAmber
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: AppTheme.accentAmber,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$weekday, ${AppDateUtils.formatVn(item.dateIso)}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        lunar.fullLabel,
                                        style: AppTheme.monoStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.accentAmber,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    await widget.onToggleStar(item.dateIso);
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  },
                                  tooltip: 'Bỏ sao',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todayIso = AppDateUtils.todayIso();
    final cells = _buildMonthCells(todayIso);
    final midMonthLunar =
        VietnameseLunarCalendar.convertSolarToLunar(15, _viewMonth, _viewYear);
    final starredSet = widget.starredDays.map((s) => s.dateIso).toSet();

    // Map tra cứu tên hoạt động nhanh O(1)
    final activityNameById = <String, String>{
      for (final a in widget.activities) a.id: a.name,
    };

    // Dữ liệu chi tiết của ngày đang chọn
    final selectedDt = AppDateUtils.parseIsoDate(_selectedIso);
    final selectedWeekday = _kFullWeekdaysVn[selectedDt.weekday - 1];
    final selectedLunar = VietnameseLunarCalendar.fromIso(_selectedIso);
    final selectedStarred = starredSet.contains(_selectedIso);

    final selectedSysHolidays = VietnameseLunarCalendar.getSystemHolidaysForDate(
      selectedDt.year,
      selectedDt.month,
      selectedDt.day,
      overrides: widget.systemHolidayOverrides,
    );
    final selectedCustomEvents = widget.customEvents
        .where((e) =>
            e.matchesDate(selectedDt.year, selectedDt.month, selectedDt.day))
        .toList();
    final selectedTodos = widget.allTodos
        .where((t) => t.targetDate == _selectedIso)
        .toList();
    final selectedActLogs = widget.allActivityLogs
        .where((l) => l.loggedDate == _selectedIso)
        .toList();
    final selectedGoals = widget.allGoals.where((g) {
      if (g.dueDate == null) return false;
      return AppDateUtils.toIsoDate(g.dueDate!.toLocal()) == _selectedIso;
    }).toList();

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          sliver: SliverList.list(
            children: [
        // Card Lịch tháng + điều hướng + chọn ngày nhanh + Admin ngày lễ tông Baby Blue
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: AppTheme.primaryBrand,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hàng tiêu đề & nút Hôm nay
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: AppTheme.amberGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentOrange.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lịch LifeLog',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            'Năm ${midMonthLunar.canChiYear} (Âm lịch VN)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accentWarm,
                            ),
                          ),
                        ],
                      ),
                    ),
                    BouncyTap(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _goToday();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7.5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : const Color(0xFFEAF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder,
                          ),
                        ),
                        child: Text(
                          'Hôm nay',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppTheme.babyBlueMid
                                : AppTheme.primaryDeep,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Hàng thao tác nhanh: Chọn ngày bất kỳ • Đã sao ⭐ • Admin ngày lễ
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      BouncyTap(
                        onTap: _pickAnyDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppTheme.cutePinkGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.cutePinkDeep
                                    .withValues(alpha: 0.30),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.event_available_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Chọn ngày',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      BouncyTap(
                        onTap: _openStarredDaysSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentAmber.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  AppTheme.accentAmber.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: AppTheme.accentAmber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Đã sao (${widget.starredDays.length})',
                                style: AppTheme.monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.accentWarm,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (widget.isAdmin) ...[
                        const SizedBox(width: 6),
                        BouncyTap(
                          onTap: _openAdminSystemHolidaysManagerSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: _systemViolet.withValues(
                                alpha: isDark ? 0.22 : 0.10,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _systemViolet.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.admin_panel_settings_outlined,
                                  size: 15,
                                  color: isDark
                                      ? const Color(0xFFC4B5FD)
                                      : _systemViolet,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Admin ngày lễ',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? const Color(0xFFC4B5FD)
                                        : _systemViolet,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Điều hướng Tháng / Năm (bấm trực tiếp Tháng/Năm cũng mở chọn ngày nhanh)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkSubtleSurface
                        : AppTheme.lightSubtleSurface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          _goPrevMonth();
                        },
                        icon: const Icon(Icons.chevron_left_rounded),
                        visualDensity: VisualDensity.compact,
                      ),
                      InkWell(
                        onTap: _pickAnyDate,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: Text(
                                  'Tháng $_viewMonth / $_viewYear',
                                  key: ValueKey('$_viewYear-$_viewMonth'),
                                  style: AppTheme.monoStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: isDark
                                    ? AppTheme.babyBlueMid
                                    : AppTheme.primaryDeep,
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          _goNextMonth();
                        },
                        icon: const Icon(Icons.chevron_right_rounded),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 4 nút lọc màu hài hòa
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipDot(
                        label: 'Ngày lễ / Tự chỉnh',
                        color: _systemViolet,
                        active: _showEvents,
                        onTap: () => setState(() => _showEvents = !_showEvents),
                      ),
                      const SizedBox(width: 6),
                      _FilterChipDot(
                        label: 'Việc làm',
                        color: _todoRose,
                        active: _showTodos,
                        onTap: () => setState(() => _showTodos = !_showTodos),
                      ),
                      const SizedBox(width: 6),
                      _FilterChipDot(
                        label: 'Hoạt động',
                        color: _activityEmerald,
                        active: _showActivities,
                        onTap: () =>
                            setState(() => _showActivities = !_showActivities),
                      ),
                      const SizedBox(width: 6),
                      _FilterChipDot(
                        label: 'Hạn Ma trận',
                        color: _goalAmber,
                        active: _showGoals,
                        onTap: () => setState(() => _showGoals = !_showGoals),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Header T2 -> CN
                Row(
                  children: List.generate(7, (idx) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          _kWeekdaysVn[idx],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color:
                                idx >= 5 ? _todoRose : Colors.grey.shade500,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 6),

                // Lưới 7 cột (ô chọn phủ Ngọc lục bảo thanh lịch)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cells.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (context, idx) {
                    final cell = cells[idx];
                    final isSelected = cell.iso == _selectedIso;
                    final isStarred = starredSet.contains(cell.iso);
                    final isMung1 = cell.lunar.day == 1;
                    final isRam = cell.lunar.day == 15;

                    final hasSys = _showEvents &&
                        VietnameseLunarCalendar.getSystemHolidaysForDate(
                          cell.year,
                          cell.month,
                          cell.day,
                          overrides: widget.systemHolidayOverrides,
                        ).isNotEmpty;
                    final hasCustom = _showEvents &&
                        widget.customEvents.any(
                          (e) => e.matchesDate(cell.year, cell.month, cell.day),
                        );
                    final hasTodo = _showTodos &&
                        widget.allTodos.any((t) => t.targetDate == cell.iso);
                    final hasAct = _showActivities &&
                        widget.allActivityLogs
                            .any((l) => l.loggedDate == cell.iso);
                    final hasGoal = _showGoals &&
                        widget.allGoals.any(
                          (g) =>
                              g.dueDate != null &&
                              AppDateUtils.toIsoDate(g.dueDate!.toLocal()) ==
                                  cell.iso,
                        );

                    final dots = <Color>[
                      if (hasSys) _systemViolet,
                      if (hasCustom) _customSky,
                      if (hasTodo) _todoRose,
                      if (hasAct) _activityEmerald,
                      if (hasGoal) _goalAmber,
                    ];

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedIso = cell.iso);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient:
                              isSelected ? AppTheme.aquaSplashGradient : null,
                          color: isSelected
                              ? null
                              : cell.isToday
                                  ? AppTheme.aquaSplash
                                      .withValues(alpha: isDark ? 0.26 : 0.24)
                                  : isStarred
                                      ? AppTheme.accentAmber.withValues(
                                          alpha: isDark ? 0.14 : 0.08,
                                        )
                                      : (isDark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : cell.isToday
                                    ? AppTheme.primaryDeep
                                    : isStarred
                                        ? AppTheme.accentAmber
                                            .withValues(alpha: 0.55)
                                        : Colors.transparent,
                            width: cell.isToday || isSelected ? 1.4 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryBrand
                                        .withValues(alpha: 0.32),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Opacity(
                          opacity: cell.inCurrentMonth ? 1.0 : 0.38,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${cell.day}',
                                    style: AppTheme.monoStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? Colors.white
                                          : cell.isToday
                                              ? (isDark
                                                  ? AppTheme.babyBlueMid
                                                  : AppTheme.primaryDeep)
                                              : cell.isWeekend
                                                  ? _todoRose
                                                  : null,
                                    ),
                                  ),
                                  if (isStarred) ...[
                                    const SizedBox(width: 1),
                                    Icon(
                                      Icons.star_rounded,
                                      size: 10,
                                      color: isSelected
                                          ? const Color(0xFFFDE047)
                                          : AppTheme.accentAmber,
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                cell.lunar.shortLabel,
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: AppTheme.monoStyle(
                                  fontSize: 8.5,
                                  fontWeight: isMung1 || isRam
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.88)
                                      : isMung1
                                          ? _todoRose
                                          : isRam
                                              ? AppTheme.accentWarm
                                              : Colors.grey.shade500,
                                ),
                              ),
                              SizedBox(
                                height: 6,
                                child: dots.isEmpty
                                    ? const SizedBox.shrink()
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: dots
                                            .take(4)
                                            .map(
                                              (c) => Container(
                                                width: 4.5,
                                                height: 4.5,
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 1,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? Colors.white
                                                      : c,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: const [
                    _LegendDot(color: _systemViolet, label: 'Hệ thống'),
                    _LegendDot(color: _customSky, label: 'Tự chỉnh'),
                    _LegendDot(color: _todoRose, label: 'Việc làm'),
                    _LegendDot(color: _activityEmerald, label: 'Hoạt động'),
                    _LegendDot(color: _goalAmber, label: 'Hạn Ma trận'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // KHUNG CHI TIẾT NGÀY ĐANG CHỌN
        StaggeredFadeSlide(
          index: 1,
          child: DepthCard(
            accentGlow: selectedStarred ? AppTheme.accentAmber : _customSky,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$selectedWeekday, ${AppDateUtils.formatVn(_selectedIso)}',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.nights_stay_rounded,
                                size: 13,
                                color: AppTheme.accentWarm,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  selectedLunar.fullLabel,
                                  style: AppTheme.monoStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.accentWarm,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        widget.onToggleStar(_selectedIso);
                      },
                      tooltip: selectedStarred
                          ? 'Bỏ đánh dấu sao'
                          : 'Đánh dấu sao ngày này',
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: CurvedAnimation(
                            parent: anim,
                            curve: Curves.easeOutBack,
                          ),
                          child: child,
                        ),
                        child: Icon(
                          selectedStarred
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          key: ValueKey(selectedStarred),
                          color: selectedStarred
                              ? AppTheme.accentAmber
                              : Colors.grey.shade400,
                          size: 27,
                        ),
                      ),
                    ),
                    BouncyTap(
                      onTap: () => _openEventEditorSheet(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8.5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [_customSky, Color(0xFF0EA5E9)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _customSky.withValues(alpha: 0.26),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Đánh dấu',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 1. Ngày lễ (tự động thu gọn nếu có quá 3 mục trong cùng 1 ngày)
                if (selectedSysHolidays.isNotEmpty) ...[
                  ...(_isSectionExpanded('holidays')
                          ? selectedSysHolidays
                          : selectedSysHolidays.take(_kDaySectionCollapseLimit))
                      .map((h) {
                    final def = SystemHolidayDefinition(
                      id: h.baseId.isNotEmpty ? h.baseId : h.id,
                      title: h.title,
                      note: h.note,
                      month: h.month,
                      day: h.day,
                      isLunar: h.isLunarHoliday,
                      isCustomSystem: h.isCustomSystem,
                    );
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => showDetailInfoSheet(
                        context,
                        headerTitle: 'Chi tiết ngày lễ',
                        headerIcon: h.isLunarHoliday
                            ? Icons.brightness_3_rounded
                            : Icons.celebration_rounded,
                        accent: _systemViolet,
                        badgeText: h.isLunarHoliday
                            ? 'Lịch Âm (${def.dateLabel})'
                            : 'Lịch Dương (${def.dateLabel})',
                        mainTitle: h.title,
                        metaRows: [
                          (
                            icon: Icons.calendar_today_rounded,
                            label: 'Ngày',
                            value: AppDateUtils.formatVn(h.displayDate),
                            valueColor: _systemViolet,
                          ),
                          (
                            icon: Icons.repeat_rounded,
                            label: 'Chu kỳ hằng năm',
                            value: def.dateLabel,
                            valueColor: h.isLunarHoliday
                                ? AppTheme.accentWarm
                                : _systemViolet,
                          ),
                        ],
                        bodySectionTitle: h.note.trim().isNotEmpty
                            ? 'MÔ TẢ'
                            : null,
                        bodyText:
                            h.note.trim().isNotEmpty ? h.note.trim() : null,
                        extraActionsBuilder: widget.isAdmin
                            ? (sheetCtx) => [
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(sheetCtx);
                                      _openAdminHolidayEditorSheet(
                                        existing: def,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 17,
                                    ),
                                    label: const Text(
                                      'Sửa (Admin)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                  ),
                                ]
                            : null,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _systemViolet.withValues(
                            alpha: isDark ? 0.18 : 0.09,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _systemViolet.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              h.isLunarHoliday
                                  ? Icons.brightness_3_rounded
                                  : Icons.celebration_rounded,
                              size: 17,
                              color: _systemViolet,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    h.title,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? const Color(0xFFC4B5FD)
                                          : _systemViolet,
                                    ),
                                  ),
                                  if (h.note.trim().isNotEmpty)
                                    Text(
                                      h.note.trim(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (widget.isAdmin) ...[
                              IconButton(
                                onPressed: () =>
                                    _openAdminHolidayEditorSheet(existing: def),
                                tooltip: 'Admin: Sửa ngày lễ',
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                visualDensity: VisualDensity.compact,
                              ),
                              IconButton(
                                onPressed: () =>
                                    _confirmDeleteOrHideSystemHoliday(def),
                                tooltip: def.isCustomSystem
                                    ? 'Admin: Xóa ngày lễ'
                                    : 'Admin: Ẩn ngày lễ',
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: Colors.grey.shade400,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                  _buildSectionCollapseButton(
                    section: 'holidays',
                    totalCount: selectedSysHolidays.length,
                    accent: _systemViolet,
                    isDark: isDark,
                  ),
                ],

                // 2. Sự kiện tự chỉnh của người dùng (thu gọn khi > 3 mục)
                if (selectedCustomEvents.isNotEmpty) ...[
                  ...(_isSectionExpanded('events')
                          ? selectedCustomEvents
                          : selectedCustomEvents
                              .take(_kDaySectionCollapseLimit))
                      .map(
                    (ev) => InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => showDetailInfoSheet(
                        context,
                        headerTitle: 'Chi tiết sự kiện lịch',
                        headerIcon: Icons.event_rounded,
                        accent: _customSky,
                        badgeText: ev.isRecurringYearly
                            ? 'Lặp lại hằng năm'
                            : 'Sự kiện một lần',
                        mainTitle: ev.title,
                        metaRows: [
                          (
                            icon: Icons.calendar_today_rounded,
                            label: 'Ngày',
                            value: AppDateUtils.formatVn(ev.eventDate),
                            valueColor: _customSky,
                          ),
                        ],
                        bodySectionTitle: 'GHI CHÚ',
                        bodyText: ev.note,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _customSky.withValues(
                              alpha: isDark ? 0.18 : 0.09),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _customSky.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.event_rounded,
                              size: 17,
                              color: _customSky,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ev.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: isDark
                                                ? const Color(0xFF7DD3FC)
                                                : _customSky,
                                          ),
                                        ),
                                      ),
                                      if (ev.isRecurringYearly)
                                        const Icon(
                                          Icons.repeat_rounded,
                                          size: 14,
                                          color: _customSky,
                                        ),
                                    ],
                                  ),
                                  if ((ev.note ?? '').isNotEmpty)
                                    Text(
                                      ev.note!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  _openEventEditorSheet(existing: ev),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              onPressed: () => widget.onDeleteEvent(ev.id),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: Colors.grey.shade400,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildSectionCollapseButton(
                    section: 'events',
                    totalCount: selectedCustomEvents.length,
                    accent: _customSky,
                    isDark: isDark,
                  ),
                ],

                // 3. Việc cần làm trong ngày (CHỈ bấm ô tròn mới done; bấm chữ mở xem chi tiết)
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: _todoRose,
                        // unslop-anything-ignore status-dot (chấm báo sự kiện lịch)
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Việc cần làm (${selectedTodos.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _quickTodoCtrl,
                        maxLength: 140,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submitQuickTodo(),
                        decoration: InputDecoration(
                          hintText:
                              'Thêm việc cho ${AppDateUtils.formatVn(_selectedIso)}...',
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      onTap: _addingTodo ? null : _submitQuickTodo,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: const LinearGradient(
                            colors: [_todoRose, Color(0xFFF43F5E)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _todoRose.withValues(alpha: 0.26),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                if (selectedTodos.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...(_isSectionExpanded('todos')
                          ? selectedTodos
                          : selectedTodos.take(_kDaySectionCollapseLimit))
                      .map(
                    (todo) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color:
                            _todoRose.withValues(alpha: isDark ? 0.12 : 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: todo.isCompleted
                              ? AppTheme.accentEmerald.withValues(alpha: 0.35)
                              : _todoRose.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          // CHỈ bấm ô tròn mới tick hoàn thành
                          AnimatedCheckToggle(
                            isCompleted: todo.isCompleted,
                            activeColor: AppTheme.accentEmerald,
                            uncheckedColor: _todoRose.withValues(alpha: 0.7),
                            size: 21,
                            onTap: () => widget.onToggleTodo(todo),
                          ),
                          const SizedBox(width: 6),
                          // Bấm phần nội dung -> Mở popup xem chi tiết đầy đủ
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => showDetailInfoSheet(
                                context,
                                headerTitle: 'Chi tiết việc cần làm',
                                headerIcon: Icons.checklist_rounded,
                                accent: todo.isCompleted
                                    ? AppTheme.accentEmerald
                                    : _todoRose,
                                badgeText: todo.isCompleted
                                    ? 'Đã hoàn thành'
                                    : 'Chưa hoàn thành',
                                mainTitle: todo.title,
                                metaRows: [
                                  (
                                    icon: Icons.calendar_today_rounded,
                                    label: 'Ngày thực hiện',
                                    value:
                                        AppDateUtils.formatVn(todo.targetDate),
                                    valueColor: null,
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
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 13,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15),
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
                                      icon: const Icon(
                                        Icons.undo_rounded,
                                        size: 17,
                                      ),
                                      label: const Text(
                                        'Bỏ hoàn thành',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 13,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15),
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
                                      side: BorderSide(
                                        color: AppTheme.accentCoral
                                            .withValues(alpha: 0.4),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 17,
                                    ),
                                    label: const Text(
                                      'Xóa',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Text(
                                  todo.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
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
                    ),
                  ),
                  _buildSectionCollapseButton(
                    section: 'todos',
                    totalCount: selectedTodos.length,
                    accent: _todoRose,
                    isDark: isDark,
                  ),
                ],

                // 4. Hoạt động đã thực hiện trong ngày (Emerald — thu gọn khi > 3 lượt)
                if (selectedActLogs.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _activityEmerald,
                          // unslop-anything-ignore status-dot (chấm báo hoạt động trong lịch)
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Hoạt động đã ghi nhận (${selectedActLogs.length})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (selectedActLogs.length > _kDaySectionCollapseLimit)
                        TextButton(
                          onPressed: () => _toggleSectionExpanded('activities'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                          ),
                          child: Text(
                            _isSectionExpanded('activities')
                                ? 'Thu gọn'
                                : 'Tất cả (${selectedActLogs.length})',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: _activityEmerald,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...(_isSectionExpanded('activities')
                          ? selectedActLogs
                          : selectedActLogs.take(_kDaySectionCollapseLimit))
                      .map(
                    (log) => InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: () => showDetailInfoSheet(
                        context,
                        headerTitle: 'Chi tiết hoạt động',
                        headerIcon: Icons.local_fire_department_rounded,
                        accent: _activityEmerald,
                        badgeText: '+${log.count} lần',
                        mainTitle:
                            activityNameById[log.activityId] ?? 'Hoạt động',
                        metaRows: [
                          (
                            icon: Icons.calendar_today_rounded,
                            label: 'Ngày',
                            value: AppDateUtils.formatVn(log.loggedDate),
                            valueColor: null,
                          ),
                          if ((log.loggedTime ?? '').isNotEmpty)
                            (
                              icon: Icons.access_time_rounded,
                              label: 'Giờ',
                              value: log.loggedTime!,
                              valueColor: _activityEmerald,
                            ),
                        ],
                        bodySectionTitle: 'GHI CHÚ',
                        bodyText: log.note,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: _activityEmerald.withValues(
                            alpha: isDark ? 0.14 : 0.08,
                          ),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: _activityEmerald.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              size: 16,
                              color: _activityEmerald,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${activityNameById[log.activityId] ?? 'Hoạt động'} (+${log.count})',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if ((log.loggedTime ?? '').isNotEmpty ||
                                      (log.note ?? '').isNotEmpty)
                                    Text(
                                      [
                                        if ((log.loggedTime ?? '').isNotEmpty)
                                          log.loggedTime!,
                                        if ((log.note ?? '').isNotEmpty)
                                          log.note!,
                                      ].join(' · '),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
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
                      ),
                    ),
                  ),
                  _buildSectionCollapseButton(
                    section: 'activities',
                    totalCount: selectedActLogs.length,
                    accent: _activityEmerald,
                    isDark: isDark,
                  ),
                ],

                // 5. Hạn Ma Trận Eisenhower trong ngày (thu gọn khi > 3 mục)
                if (selectedGoals.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _goalAmber,
                          // unslop-anything-ignore status-dot (chấm báo mục tiêu trong lịch)
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Hạn Ma Trận Eisenhower (${selectedGoals.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...(_isSectionExpanded('goals')
                          ? selectedGoals
                          : selectedGoals.take(_kDaySectionCollapseLimit))
                      .map(
                    (g) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color:
                            _goalAmber.withValues(alpha: isDark ? 0.14 : 0.08),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: g.isCompleted
                              ? AppTheme.accentEmerald.withValues(alpha: 0.35)
                              : _goalAmber.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          AnimatedCheckToggle(
                            isCompleted: g.isCompleted,
                            activeColor: AppTheme.accentEmerald,
                            uncheckedColor: g.quadrant.color
                                .withValues(alpha: 0.7),
                            size: 20,
                            onTap: () => widget.onToggleGoal(g),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => showDetailInfoSheet(
                                context,
                                headerTitle: 'Chi tiết mục Ma Trận',
                                headerIcon: Icons.grid_view_rounded,
                                accent: g.quadrant.color,
                                badgeText:
                                    '${g.quadrant.code} · ${g.quadrant.title}',
                                mainTitle: g.title,
                                metaRows: [
                                  (
                                    icon: g.isCompleted
                                        ? Icons.check_circle_rounded
                                        : Icons.pending_outlined,
                                    label: 'Trạng thái',
                                    value: g.isCompleted
                                        ? 'Đã hoàn thành'
                                        : 'Chưa hoàn thành',
                                    valueColor: g.isCompleted
                                        ? AppTheme.accentEmerald
                                        : AppTheme.accentWarm,
                                  ),
                                  if (g.dueDate != null)
                                    (
                                      icon: Icons.schedule_rounded,
                                      label: 'Hạn',
                                      value: AppDateUtils.formatDateTimeVn(
                                        g.dueDate!,
                                      ),
                                      valueColor: g.quadrant.color,
                                    ),
                                ],
                                bodySectionTitle: 'GHI CHÚ',
                                bodyText: g.note,
                                extraActionsBuilder: (sheetCtx) => [
                                  if (!g.isCompleted)
                                    FilledButton.icon(
                                      onPressed: () {
                                        HapticFeedback.lightImpact();
                                        Navigator.pop(sheetCtx);
                                        widget.onToggleGoal(g);
                                      },
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppTheme.accentEmerald,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 13,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15),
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
                                        widget.onToggleGoal(g);
                                      },
                                      icon: const Icon(
                                        Icons.undo_rounded,
                                        size: 17,
                                      ),
                                      label: const Text(
                                        'Bỏ hoàn thành',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 13,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: g.quadrant.color,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        g.quadrant.code,
                                        style: AppTheme.monoStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        g.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          decoration: g.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: g.isCompleted
                                              ? Colors.grey.shade500
                                              : null,
                                        ),
                                      ),
                                    ),
                                    if (g.dueDate != null)
                                      Text(
                                        AppDateUtils.formatDateTimeVn(
                                          g.dueDate!,
                                        ).substring(0, 5),
                                        style: AppTheme.monoStyle(
                                          fontSize: 11,
                                          color: _goalAmber,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildSectionCollapseButton(
                    section: 'goals',
                    totalCount: selectedGoals.length,
                    accent: _goalAmber,
                    isDark: isDark,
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

class _CalendarCellData {
  const _CalendarCellData({
    required this.iso,
    required this.year,
    required this.month,
    required this.day,
    required this.inCurrentMonth,
    required this.isWeekend,
    required this.isToday,
    required this.lunar,
  });

  final String iso;
  final int year;
  final int month;
  final int day;
  final bool inCurrentMonth;
  final bool isWeekend;
  final bool isToday;
  final LunarDateInfo lunar;
}

class _FilterChipDot extends StatelessWidget {
  const _FilterChipDot({
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? color.withValues(alpha: isDark ? 0.22 : 0.12)
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : const Color(0xFFEAF6FF)),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active ? color.withValues(alpha: 0.45) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: active ? color : Colors.grey.shade400,
                // unslop-anything-ignore status-dot (chú giải màu lọc lịch)
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: active ? color : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          // unslop-anything-ignore status-dot (chú giải ký hiệu ngày trên lịch)
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10.5, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
