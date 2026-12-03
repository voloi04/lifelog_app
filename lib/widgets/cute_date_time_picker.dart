import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'premium_ui.dart';

/// Bộ chọn Ngày kiểu LifeLog Cute:
/// - Chọn nhanh 1 chạm (Hôm nay, Ngày mai, +7 ngày, +1 tháng hoặc mốc tuổi khi chọn ngày sinh)
/// - Nhấn thanh "Tháng · Năm" để chọn nhanh Tháng/Năm trong 2 chạm (không phải vuốt hàng chục tháng)
/// - Tông màu hài hòa Baby Blue + PANTONE 2027 Aqua Splash (#85CED1) + Hồng Pastel
Future<DateTime?> showCuteDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? helpText,
  Color? accentColor,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  HapticFeedback.selectionClick();

  final minDay = DateTime(firstDate.year, firstDate.month, firstDate.day);
  final maxDay = DateTime(lastDate.year, lastDate.month, lastDate.day);
  var startDay = DateTime(initialDate.year, initialDate.month, initialDate.day);
  if (startDay.isBefore(minDay)) startDay = minDay;
  if (startDay.isAfter(maxDay)) startDay = maxDay;

  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CuteDatePickerSheet(
      initialDate: startDay,
      firstDate: minDay,
      lastDate: maxDay,
      helpText: helpText ?? 'Chọn ngày',
      accentColor: accentColor,
    ),
  );
}

/// Bộ chọn Giờ kiểu LifeLog Cute:
/// - Mốc giờ gợi ý 1 chạm (Bây giờ, 07:00, 08:30, 12:00, 18:00, 20:00, 22:30)
/// - 2 cột bánh xe chọn Giờ (00–23) & Phút (00–59) kèm nút tăng/giảm tiện dùng trên cả điện thoại và máy tính
Future<TimeOfDay?> showCuteTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String? helpText,
  Color? accentColor,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  HapticFeedback.selectionClick();

  return showModalBottomSheet<TimeOfDay>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CuteTimePickerSheet(
      initialTime: initialTime,
      helpText: helpText ?? 'Chọn giờ',
      accentColor: accentColor,
    ),
  );
}

enum _CalendarPickerMode { days, months, years }

class _CuteDatePickerSheet extends StatefulWidget {
  const _CuteDatePickerSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.helpText,
    this.accentColor,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String helpText;
  final Color? accentColor;

  @override
  State<_CuteDatePickerSheet> createState() => _CuteDatePickerSheetState();
}

class _CuteDatePickerSheetState extends State<_CuteDatePickerSheet> {
  static const List<String> _weekdayLabels = <String>[
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN',
  ];

  static const List<String> _fullWeekdays = <String>[
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];

  late DateTime _selectedDate;
  late int _viewYear;
  late int _viewMonth;
  _CalendarPickerMode _mode = _CalendarPickerMode.days;
  late final ScrollController _yearScrollCtrl;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _viewYear = widget.initialDate.year;
    _viewMonth = widget.initialDate.month;
    _yearScrollCtrl = ScrollController();
  }

  @override
  void dispose() {
    _yearScrollCtrl.dispose();
    super.dispose();
  }

  bool _isInRange(DateTime day) {
    return !day.isBefore(widget.firstDate) && !day.isAfter(widget.lastDate);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatFullVn(DateTime d) {
    final wd = _fullWeekdays[(d.weekday - 1).clamp(0, 6)];
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$wd, $dd/$mm/${d.year}';
  }

  void _selectDate(DateTime d, {bool jumpToMonth = true}) {
    final normalized = DateTime(d.year, d.month, d.day);
    if (!_isInRange(normalized)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDate = normalized;
      if (jumpToMonth) {
        _viewYear = normalized.year;
        _viewMonth = normalized.month;
        _mode = _CalendarPickerMode.days;
      }
    });
  }

  void _changeMonth(int delta) {
    final target = DateTime(_viewYear, _viewMonth + delta, 1);
    final firstMonth = DateTime(widget.firstDate.year, widget.firstDate.month, 1);
    final lastMonth = DateTime(widget.lastDate.year, widget.lastDate.month, 1);
    if (target.isBefore(firstMonth) || target.isAfter(lastMonth)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _viewYear = target.year;
      _viewMonth = target.month;
    });
  }

  void _openYearPicker() {
    HapticFeedback.selectionClick();
    setState(() {
      _mode = _mode == _CalendarPickerMode.years
          ? _CalendarPickerMode.days
          : _CalendarPickerMode.years;
    });
    if (_mode == _CalendarPickerMode.years) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_yearScrollCtrl.hasClients) return;
        final totalYears = widget.lastDate.year - widget.firstDate.year + 1;
        final idx = (_viewYear - widget.firstDate.year).clamp(0, totalYears - 1);
        final row = idx ~/ 4;
        final targetOffset = ((row - 1) * 52.0).clamp(
          0.0,
          _yearScrollCtrl.position.maxScrollExtent,
        );
        _yearScrollCtrl.jumpTo(targetOffset);
      });
    }
  }

  List<({String label, DateTime date, bool pink})> _buildQuickShortcuts() {
    final today = _today;
    final tomorrow = today.add(const Duration(days: 1));
    final inWeek = today.add(const Duration(days: 7));
    final inMonth = DateTime(today.year, today.month + 1, today.day);
    final inYear = DateTime(today.year + 1, today.month, today.day);

    final candidates = <({String label, DateTime date, bool pink})>[];
    final isPastOnlyPicker = !widget.lastDate.isAfter(today);

    if (isPastOnlyPicker) {
      candidates.add((label: 'Hôm nay', date: today, pink: false));
      candidates.add((
        label: '18 tuổi',
        date: DateTime(today.year - 18, today.month, today.day),
        pink: true,
      ));
      candidates.add((
        label: '22 tuổi',
        date: DateTime(today.year - 22, today.month, today.day),
        pink: false,
      ));
      candidates.add((
        label: '25 tuổi',
        date: DateTime(today.year - 25, today.month, today.day),
        pink: true,
      ));
    } else {
      candidates.add((label: 'Hôm nay', date: today, pink: false));
      candidates.add((label: 'Ngày mai', date: tomorrow, pink: true));
      candidates.add((label: '+7 ngày', date: inWeek, pink: false));
      candidates.add((label: '+1 tháng', date: inMonth, pink: true));
      if (widget.firstDate.isAfter(today)) {
        candidates.add((label: '+1 năm', date: inYear, pink: false));
      }
    }

    return candidates.where((c) => _isInRange(c.date)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenH = MediaQuery.of(context).size.height;
    final shortcuts = _buildQuickShortcuts();
    final primaryAccent = widget.accentColor ?? AppTheme.aquaSplashDeep;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: screenH * 0.88,
        ),
        child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCardSurface : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isDark
                  ? AppTheme.darkBorder
                  : AppTheme.aquaSplash.withValues(alpha: 0.55),
              width: 1.3,
            ),
            boxShadow: AppTheme.cardShadows(isDark: isDark, intensity: 1.25),
          ),
          // unslop-anything-ignore unvirtualized-list (bộ chọn giờ cố định gồm 6 mốc gợi ý nhanh)
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: AppTheme.aquaSplash.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Header dễ thương hiển thị ngày đang chọn rõ ràng
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              const Color(0xFF172734),
                              const Color(0xFF231B2A),
                            ]
                          : [
                              AppTheme.aquaSplashSoft,
                              AppTheme.cutePinkSoft.withValues(alpha: 0.72),
                            ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: AppTheme.aquaSplashGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.aquaSplashDeep
                                  .withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.helpText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppTheme.aquaSplash
                                    : AppTheme.aquaSplashDeep,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatFullVn(_selectedDate),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: isDark ? Colors.white70 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                // Hàng chip chọn nhanh 1 chạm
                if (shortcuts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: shortcuts.map((item) {
                        final selected = _isSameDay(_selectedDate, item.date);
                        final chipAccent = item.pink
                            ? AppTheme.cutePinkDeep
                            : AppTheme.aquaSplashDeep;
                        final chipSoft = item.pink
                            ? AppTheme.cutePinkSoft
                            : AppTheme.aquaSplashSoft;
                        return Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: BouncyTap(
                            scaleDown: 0.94,
                            onTap: () => _selectDate(item.date),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6.5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                gradient: selected
                                    ? (item.pink
                                        ? AppTheme.cutePinkGradient
                                        : AppTheme.aquaSplashGradient)
                                    : null,
                                color: selected
                                    ? null
                                    : (isDark
                                        ? chipAccent.withValues(alpha: 0.16)
                                        : chipSoft),
                                border: Border.all(
                                  color: selected
                                      ? Colors.transparent
                                      : chipAccent.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : (isDark
                                          ? Color.lerp(
                                              chipAccent,
                                              Colors.white,
                                              0.45,
                                            )
                                          : chipAccent),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // Thanh điều hướng Tháng & Năm — bấm vào Tháng hoặc Năm để nhảy siêu nhanh
                Row(
                  children: [
                    _NavCircleBtn(
                      icon: Icons.chevron_left_rounded,
                      isDark: isDark,
                      onTap: _mode == _CalendarPickerMode.days
                          ? () => _changeMonth(-1)
                          : () => setState(() {
                                _viewYear = (_viewYear - 1).clamp(
                                  widget.firstDate.year,
                                  widget.lastDate.year,
                                );
                              }),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BouncyTap(
                            scaleDown: 0.95,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _mode = _mode == _CalendarPickerMode.months
                                    ? _CalendarPickerMode.days
                                    : _CalendarPickerMode.months;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: _mode == _CalendarPickerMode.months
                                    ? AppTheme.aquaSplash
                                        .withValues(alpha: isDark ? 0.30 : 0.32)
                                    : (isDark
                                        ? AppTheme.darkSubtleSurface
                                        : AppTheme.aquaSplashSoft),
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: AppTheme.aquaSplash
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Tháng $_viewMonth',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(
                                    _mode == _CalendarPickerMode.months
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: AppTheme.aquaSplashDeep,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          BouncyTap(
                            scaleDown: 0.95,
                            onTap: _openYearPicker,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: _mode == _CalendarPickerMode.years
                                    ? AppTheme.cutePink
                                        .withValues(alpha: isDark ? 0.30 : 0.28)
                                    : (isDark
                                        ? AppTheme.darkSubtleSurface
                                        : AppTheme.cutePinkSoft),
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: AppTheme.cutePink
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$_viewYear',
                                    style: AppTheme.monoStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(
                                    _mode == _CalendarPickerMode.years
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: AppTheme.cutePinkDeep,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _NavCircleBtn(
                      icon: Icons.chevron_right_rounded,
                      isDark: isDark,
                      onTap: _mode == _CalendarPickerMode.days
                          ? () => _changeMonth(1)
                          : () => setState(() {
                                _viewYear = (_viewYear + 1).clamp(
                                  widget.firstDate.year,
                                  widget.lastDate.year,
                                );
                              }),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _mode == _CalendarPickerMode.days
                      ? _buildDaysGrid(isDark, primaryAccent)
                      : _mode == _CalendarPickerMode.months
                          ? _buildMonthsGrid(isDark)
                          : _buildYearsGrid(isDark),
                ),

                const SizedBox(height: 16),

                // Thanh nút Hủy & Chọn ngày (Aqua Splash 2027)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          side: BorderSide(
                            color: isDark
                                ? AppTheme.darkBorder
                                : const Color(0xFFCBD5E1),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Hủy',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: BouncyTap(
                        scaleDown: 0.96,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context, _selectedDate);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13.5),
                          decoration: BoxDecoration(
                            gradient: AppTheme.aquaSplashGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.aquaSplashDeep
                                    .withValues(alpha: 0.30),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Chọn ngày',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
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
      ),
    );
  }

  Widget _buildDaysGrid(bool isDark, Color primaryAccent) {
    final firstOfMonth = DateTime(_viewYear, _viewMonth, 1);
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1; // T2 = 0 .. CN = 6
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final today = _today;

    return Column(
      key: ValueKey('days_${_viewYear}_$_viewMonth'),
      children: [
        // Hàng thứ trong tuần (CN tô hồng dễ thương, T7 tô Aqua)
        Row(
          children: List.generate(7, (i) {
            final isSun = i == 6;
            final isSat = i == 5;
            return Expanded(
              child: Center(
                child: Text(
                  _weekdayLabels[i],
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: isSun
                        ? AppTheme.cutePinkDeep
                        : isSat
                            ? AppTheme.aquaSplashDeep
                            : (isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade500),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        ...List.generate(rowCount, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: List.generate(7, (col) {
                final cellIdx = row * 7 + col;
                final dayNum = cellIdx - leadingBlanks + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 40));
                }
                final date = DateTime(_viewYear, _viewMonth, dayNum);
                final enabled = _isInRange(date);
                final isSelected = _isSameDay(date, _selectedDate);
                final isToday = _isSameDay(date, today);
                final isSun = col == 6;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.5),
                    child: GestureDetector(
                      onTap: enabled
                          ? () => _selectDate(date, jumpToMonth: false)
                          : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 170),
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: isSelected
                              ? AppTheme.aquaSplashGradient
                              : null,
                          color: isSelected
                              ? null
                              : isToday
                                  ? (isDark
                                      ? AppTheme.cutePink
                                          .withValues(alpha: 0.20)
                                      : AppTheme.cutePinkSoft)
                                  : Colors.transparent,
                          border: !isSelected && isToday
                              ? Border.all(
                                  color: AppTheme.cutePink,
                                  width: 1.5,
                                )
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: primaryAccent
                                        .withValues(alpha: 0.30),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNum',
                              style: AppTheme.monoStyle(
                                fontSize: 13.5,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: !enabled
                                    ? (isDark
                                        ? Colors.grey.shade700
                                        : Colors.grey.shade300)
                                    : isSelected
                                        ? Colors.white
                                        : isToday
                                            ? AppTheme.cutePinkDeep
                                            : isSun
                                                ? AppTheme.cutePinkDeep
                                                    .withValues(alpha: 0.85)
                                                : (isDark
                                                    ? Colors.white
                                                    : const Color(0xFF0F172A)),
                              ),
                            ),
                            if (isToday && !isSelected)
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.only(top: 1),
                                decoration: const BoxDecoration(
                                  // unslop-anything-ignore status-dot (dấu chấm nhỏ đánh dấu hôm nay trong lịch)
                                  color: AppTheme.cutePinkDeep,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMonthsGrid(bool isDark) {
    return GridView.builder(
      key: const ValueKey('months_grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 12,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final month = index + 1;
        final isSelected = month == _viewMonth;
        final firstDay = DateTime(_viewYear, month, 1);
        final lastDay = DateTime(_viewYear, month + 1, 0);
        final enabled = !lastDay.isBefore(widget.firstDate) &&
            !firstDay.isAfter(widget.lastDate);

        return BouncyTap(
          scaleDown: 0.94,
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _viewMonth = month;
                    _mode = _CalendarPickerMode.days;
                  });
                }
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: isSelected ? AppTheme.aquaSplashGradient : null,
              color: isSelected
                  ? null
                  : (isDark
                      ? AppTheme.darkSubtleSurface
                      : AppTheme.lightSubtleSurface),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              ),
            ),
            child: Center(
              child: Text(
                'Tháng $month',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: !enabled
                      ? Colors.grey.shade400
                      : isSelected
                          ? Colors.white
                          : (isDark ? Colors.white : const Color(0xFF0F172A)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildYearsGrid(bool isDark) {
    final startY = widget.firstDate.year;
    final endY = widget.lastDate.year;
    final total = (endY - startY + 1).clamp(1, 300);

    return SizedBox(
      key: const ValueKey('years_grid'),
      height: 230,
      child: GridView.builder(
        controller: _yearScrollCtrl,
        itemCount: total,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.9,
        ),
        itemBuilder: (context, index) {
          final year = startY + index;
          final isSelected = year == _viewYear;
          final isThisYear = year == _today.year;

          return BouncyTap(
            scaleDown: 0.94,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _viewYear = year;
                // Đảm bảo ngày được chọn vẫn nằm trong firstDate..lastDate
                final maxDay = DateTime(year, _viewMonth + 1, 0).day;
                var candidate = DateTime(
                  year,
                  _viewMonth,
                  _selectedDate.day.clamp(1, maxDay),
                );
                if (candidate.isBefore(widget.firstDate)) {
                  candidate = widget.firstDate;
                  _viewMonth = candidate.month;
                } else if (candidate.isAfter(widget.lastDate)) {
                  candidate = widget.lastDate;
                  _viewMonth = candidate.month;
                }
                _selectedDate = candidate;
                _mode = _CalendarPickerMode.months;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 170),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: isSelected ? AppTheme.cutePinkGradient : null,
                color: isSelected
                    ? null
                    : isThisYear
                        ? AppTheme.aquaSplashSoft
                            .withValues(alpha: isDark ? 0.16 : 1.0)
                        : (isDark
                            ? AppTheme.darkSubtleSurface
                            : AppTheme.lightSubtleSurface),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : isThisYear
                          ? AppTheme.aquaSplash
                          : (isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder),
                ),
              ),
              child: Center(
                child: Text(
                  '$year',
                  style: AppTheme.monoStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white : const Color(0xFF0F172A)),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavCircleBtn extends StatelessWidget {
  const _NavCircleBtn({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      scaleDown: 0.90,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? AppTheme.darkSubtleSurface : AppTheme.lightSubtleSurface,
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white70 : const Color(0xFF334155),
        ),
      ),
    );
  }
}

class _CuteTimePickerSheet extends StatefulWidget {
  const _CuteTimePickerSheet({
    required this.initialTime,
    required this.helpText,
    this.accentColor,
  });

  final TimeOfDay initialTime;
  final String helpText;
  final Color? accentColor;

  @override
  State<_CuteTimePickerSheet> createState() => _CuteTimePickerSheetState();
}

class _CuteTimePickerSheetState extends State<_CuteTimePickerSheet> {
  static const List<({String label, int hour, int minute, bool pink})>
      _presets = [
    (label: '07:00', hour: 7, minute: 0, pink: false),
    (label: '08:30', hour: 8, minute: 30, pink: true),
    (label: '12:00', hour: 12, minute: 0, pink: false),
    (label: '18:00', hour: 18, minute: 0, pink: true),
    (label: '20:00', hour: 20, minute: 0, pink: false),
    (label: '22:30', hour: 22, minute: 30, pink: true),
  ];

  late int _hour;
  late int _minute;
  late final FixedExtentScrollController _hourCtrl;
  late final FixedExtentScrollController _minuteCtrl;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
    _hourCtrl = FixedExtentScrollController(initialItem: _hour);
    _minuteCtrl = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minuteCtrl.dispose();
    super.dispose();
  }

  void _jumpToTime(int h, int m) {
    final safeH = h % 24;
    final safeM = m % 60;
    HapticFeedback.selectionClick();
    setState(() {
      _hour = safeH;
      _minute = safeM;
    });
    if (_hourCtrl.hasClients) {
      _hourCtrl.animateToItem(
        safeH,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
    if (_minuteCtrl.hasClients) {
      _minuteCtrl.animateToItem(
        safeM,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hh = _hour.toString().padLeft(2, '0');
    final mm = _minute.toString().padLeft(2, '0');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCardSurface : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isDark
                  ? AppTheme.darkBorder
                  : AppTheme.cutePink.withValues(alpha: 0.45),
              width: 1.3,
            ),
            boxShadow: AppTheme.cardShadows(isDark: isDark, intensity: 1.25),
          ),
          // unslop-anything-ignore unvirtualized-list (bộ chọn giờ cố định gồm 6 mốc gợi ý nhanh)
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: AppTheme.cutePink.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Header hiển thị giờ đã chọn nổi bật
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [const Color(0xFF231A2B), const Color(0xFF172734)]
                          : [
                              AppTheme.cutePinkSoft.withValues(alpha: 0.85),
                              AppTheme.aquaSplashSoft,
                            ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: AppTheme.cutePinkGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.schedule_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.helpText,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppTheme.cutePink
                                    : AppTheme.cutePinkDeep,
                              ),
                            ),
                            Text(
                              '$hh : $mm',
                              style: AppTheme.monoStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      BouncyTap(
                        scaleDown: 0.94,
                        onTap: () {
                          final now = TimeOfDay.now();
                          _jumpToTime(now.hour, now.minute);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'Bây giờ',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.aquaSplashDeep,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Chip giờ gợi ý nhanh 1 chạm (hiển thị đủ cả 6 mốc không cần cuộn ngang)
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: _presets.map((p) {
                    final active = _hour == p.hour && _minute == p.minute;
                    final chipColor = p.pink
                        ? AppTheme.cutePinkDeep
                        : AppTheme.aquaSplashDeep;
                    final chipBg = p.pink
                        ? AppTheme.cutePinkSoft
                        : AppTheme.aquaSplashSoft;
                    return BouncyTap(
                      scaleDown: 0.94,
                      onTap: () => _jumpToTime(p.hour, p.minute),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 170),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6.5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: active
                              ? (p.pink
                                  ? AppTheme.cutePinkGradient
                                  : AppTheme.aquaSplashGradient)
                              : null,
                          color: active
                              ? null
                              : (isDark
                                  ? chipColor.withValues(alpha: 0.16)
                                  : chipBg),
                        ),
                        child: Text(
                          p.label,
                          style: AppTheme.monoStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: active
                                ? Colors.white
                                : (isDark
                                    ? Color.lerp(
                                        chipColor,
                                        Colors.white,
                                        0.45,
                                      )
                                    : chipColor),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),

                // 2 cột cuộn Giờ & Phút kèm nút +/-
                Container(
                  height: 178,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkSubtleSurface
                        : AppTheme.lightSubtleSurface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Thanh nổi highlight hàng đang chọn
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: isDark
                              ? AppTheme.aquaSplash.withValues(alpha: 0.16)
                              : AppTheme.aquaSplashSoft,
                          border: Border.all(
                            color: AppTheme.aquaSplash.withValues(alpha: 0.70),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _TimeWheelColumn(
                              label: 'Giờ',
                              count: 24,
                              selected: _hour,
                              controller: _hourCtrl,
                              isDark: isDark,
                              onChanged: (v) => setState(() => _hour = v),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              ':',
                              style: AppTheme.monoStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.cutePinkDeep,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _TimeWheelColumn(
                              label: 'Phút',
                              count: 60,
                              selected: _minute,
                              controller: _minuteCtrl,
                              isDark: isDark,
                              onChanged: (v) => setState(() => _minute = v),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          side: BorderSide(
                            color: isDark
                                ? AppTheme.darkBorder
                                : const Color(0xFFCBD5E1),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Hủy',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: BouncyTap(
                        scaleDown: 0.96,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(
                            context,
                            TimeOfDay(hour: _hour, minute: _minute),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13.5),
                          decoration: BoxDecoration(
                            gradient: AppTheme.aquaSplashGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.aquaSplashDeep
                                    .withValues(alpha: 0.30),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Chọn giờ',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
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
      ),
    );
  }
}

class _TimeWheelColumn extends StatelessWidget {
  const _TimeWheelColumn({
    required this.label,
    required this.count,
    required this.selected,
    required this.controller,
    required this.isDark,
    required this.onChanged,
  });

  final String label;
  final int count;
  final int selected;
  final FixedExtentScrollController controller;
  final bool isDark;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade500,
            ),
          ),
        ),
        Expanded(
          child: ListWheelScrollView.useDelegate(
            controller: controller,
            itemExtent: 40,
            perspective: 0.003,
            diameterRatio: 1.5,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (idx) {
              HapticFeedback.selectionClick();
              onChanged(idx);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: count,
              builder: (context, index) {
                final isSelected = index == selected;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    controller.animateToItem(
                      index,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                    );
                  },
                  child: Center(
                    child: Text(
                      index.toString().padLeft(2, '0'),
                      style: AppTheme.monoStyle(
                        fontSize: isSelected ? 22 : 16,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected
                            ? (isDark
                                ? Colors.white
                                : AppTheme.aquaSplashDeep)
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
