import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/gamification_model.dart';

/// Mở Lịch Streak nâng cao kiểu Duolingo khi người dùng chạm vào biểu tượng / thanh Streak:
/// - Hiển thị rực rỡ các **Ngày Streak** (có dải lửa nối liền chuỗi liên tiếp),
///   **Ngày Đóng băng** (Khiên băng tự cứu chuỗi) và **Ngày Bỏ lỡ**.
/// - Cho phép chuyển tháng tự do, chạm từng ngày để xem trạng thái chi tiết & thống kê tháng.
Future<void> showStreakCalendarSheet(
  BuildContext context, {
  required GamificationSummary summary,
  DateTime? initialMonth,
  DateTime? nowOverride,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StreakCalendarSheetBody(
      summary: summary,
      initialMonth: initialMonth,
      nowOverride: nowOverride,
    ),
  );
}

class _StreakCalendarSheetBody extends StatefulWidget {
  const _StreakCalendarSheetBody({
    required this.summary,
    this.initialMonth,
    this.nowOverride,
  });

  final GamificationSummary summary;
  final DateTime? initialMonth;
  final DateTime? nowOverride;

  @override
  State<_StreakCalendarSheetBody> createState() =>
      _StreakCalendarSheetBodyState();
}

class _StreakCalendarSheetBodyState extends State<_StreakCalendarSheetBody> {
  static const List<String> _kWeekdays = <String>[
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
    'T7',
    'CN',
  ];

  late DateTime _nowDate;
  late DateTime _viewingMonth;
  late String _selectedIso;

  @override
  void initState() {
    super.initState();
    final now = widget.nowOverride ?? DateTime.now();
    _nowDate = DateTime(now.year, now.month, now.day);
    final init = widget.initialMonth ?? _nowDate;
    _viewingMonth = DateTime(init.year, init.month, 1);
    _selectedIso = AppDateUtils.toIsoDate(_nowDate);
  }

  void _shiftMonth(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _viewingMonth = DateTime(_viewingMonth.year, _viewingMonth.month + delta, 1);
    });
  }

  void _jumpToToday() {
    HapticFeedback.selectionClick();
    setState(() {
      _viewingMonth = DateTime(_nowDate.year, _nowDate.month, 1);
      _selectedIso = AppDateUtils.toIsoDate(_nowDate);
    });
  }

  bool _isStreakChainState(StreakCalendarDayState s) =>
      s == StreakCalendarDayState.active || s == StreakCalendarDayState.frozen;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final summary = widget.summary;
    final todayIso = AppDateUtils.toIsoDate(_nowDate);
    final isViewingCurrentMonth = _viewingMonth.year == _nowDate.year &&
        _viewingMonth.month == _nowDate.month;
    final canGoNextMonth = _viewingMonth.year < _nowDate.year ||
        (_viewingMonth.year == _nowDate.year &&
            _viewingMonth.month < _nowDate.month);

    final daysInMonth =
        DateUtils.getDaysInMonth(_viewingMonth.year, _viewingMonth.month);
    final firstWeekday = _viewingMonth.weekday; // 1 = Mon .. 7 = Sun
    final leadingBlanks = firstWeekday - 1;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    int monthActive = 0;
    int monthFrozen = 0;
    int monthMissed = 0;
    final dayStates = <int, StreakCalendarDayState>{};
    for (int d = 1; d <= daysInMonth; d++) {
      final iso = AppDateUtils.toIsoDate(
        DateTime(_viewingMonth.year, _viewingMonth.month, d),
      );
      final st = summary.classifyDate(iso, nowOverride: _nowDate);
      dayStates[d] = st;
      switch (st) {
        case StreakCalendarDayState.active:
          monthActive += 1;
          break;
        case StreakCalendarDayState.frozen:
          monthFrozen += 1;
          break;
        case StreakCalendarDayState.missed:
          monthMissed += 1;
          break;
        case StreakCalendarDayState.todayPending:
        case StreakCalendarDayState.inactive:
          break;
      }
    }

    final selectedState =
        summary.classifyDate(_selectedIso, nowOverride: _nowDate);
    final selectedDateObj = AppDateUtils.parseIsoDate(_selectedIso);
    const weekdayNames = <String>[
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ nhật',
    ];
    final selectedDayLabel =
        '${weekdayNames[selectedDateObj.weekday - 1]}, ${AppDateUtils.formatVn(_selectedIso)}';

    final hasActiveStreak = summary.currentStreak > 0;
    final nextFreezeDays = summary.daysUntilNextFreeze;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.90,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 12),

            // Header rực lửa kiểu Duolingo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: hasActiveStreak
                      ? AppTheme.streakDuoGradient
                      : LinearGradient(
                          colors: isDark
                              ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
                              : const [Color(0xFF475569), Color(0xFF334155)],
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: (hasActiveStreak
                              ? AppTheme.streakDuoRedOrange
                              : Colors.black)
                          .withValues(alpha: 0.24),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.42),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${summary.currentStreak} ngày Streak',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                nextFreezeDays == 0
                                    ? 'Đã đủ tối đa 2/2 Khiên băng bảo vệ!'
                                    : 'Còn $nextFreezeDays ngày liên tiếp nhận +1 Khiên băng',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.90),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Đóng lịch Streak',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroMiniPill(
                            icon: Icons.emoji_events_rounded,
                            label: 'Kỷ lục',
                            value: '${summary.bestStreak} ngày',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HeroMiniPill(
                            icon: Icons.event_available_rounded,
                            label: 'Tổng tích cực',
                            value: '${summary.activeDates.length} ngày',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HeroMiniPill(
                            icon: Icons.ac_unit_rounded,
                            label: 'Khiên băng',
                            value:
                                '${summary.streakFreezesAvailable}/${GamificationSummary.kMaxStreakFreezes}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            Flexible(
              // unslop-anything-ignore unvirtualized-list (bảng lịch cố định 1 tháng tối đa 42 ô ngày)
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Điều hướng tháng
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Tháng trước',
                          onPressed: () => _shiftMonth(-1),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Tháng ${_viewingMonth.month} / ${_viewingMonth.year}',
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (!isViewingCurrentMonth) ...[
                                  const SizedBox(width: 8),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(99),
                                    onTap: _jumpToToday,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryDeep
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: const Text(
                                        'Hôm nay',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primaryDeep,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Tháng sau',
                          onPressed:
                              canGoNextMonth ? () => _shiftMonth(1) : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Hàng thứ trong tuần (T2 .. CN)
                    Row(
                      children: [
                        for (final wd in _kWeekdays)
                          Expanded(
                            child: Center(
                              child: Text(
                                wd,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Lưới ngày kiểu Duolingo (dải lửa nối liền chuỗi liên tiếp)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                        ),
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: totalCells,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 0,
                          childAspectRatio: 1.05,
                        ),
                        itemBuilder: (ctx, index) {
                          final dayNum = index - leadingBlanks + 1;
                          if (dayNum < 1 || dayNum > daysInMonth) {
                            return const SizedBox.shrink();
                          }
                          final iso = AppDateUtils.toIsoDate(
                            DateTime(
                              _viewingMonth.year,
                              _viewingMonth.month,
                              dayNum,
                            ),
                          );
                          final state =
                              dayStates[dayNum] ?? StreakCalendarDayState.inactive;
                          final isSelected = iso == _selectedIso;
                          final isToday = iso == todayIso;
                          final colIdx = index % 7;

                          final inChain = _isStreakChainState(state);
                          final prevInChain = colIdx > 0 &&
                              dayNum > 1 &&
                              _isStreakChainState(
                                dayStates[dayNum - 1] ??
                                    StreakCalendarDayState.inactive,
                              );
                          final nextInChain = colIdx < 6 &&
                              dayNum < daysInMonth &&
                              _isStreakChainState(
                                dayStates[dayNum + 1] ??
                                    StreakCalendarDayState.inactive,
                              );

                          final ribbonColor =
                              state == StreakCalendarDayState.frozen
                                  ? AppTheme.aquaSplash.withValues(
                                      alpha: isDark ? 0.28 : 0.34,
                                    )
                                  : AppTheme.streakDuoRedOrange.withValues(
                                      alpha: isDark ? 0.26 : 0.20,
                                    );

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedIso = iso);
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Dải nối liền chuỗi Streak giữa các ngày liên tiếp
                                if (inChain && (prevInChain || nextInChain))
                                  Positioned.fill(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 30,
                                            color: prevInChain
                                                ? ribbonColor
                                                : Colors.transparent,
                                          ),
                                        ),
                                        Expanded(
                                          child: Container(
                                            height: 30,
                                            color: nextInChain
                                                ? ribbonColor
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                // Viên tròn ngày
                                _StreakDayCellBadge(
                                  dayNum: dayNum,
                                  state: state,
                                  isToday: isToday,
                                  isSelected: isSelected,
                                  isDark: isDark,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Chú giải 4 trạng thái (dùng icon rõ nét)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        const _StreakLegendChip(
                          icon: Icons.local_fire_department_rounded,
                          color: AppTheme.streakDuoRedOrange,
                          label: 'Ngày streak',
                        ),
                        const _StreakLegendChip(
                          icon: Icons.ac_unit_rounded,
                          color: Color(0xFF0EA5E9),
                          label: 'Đóng băng',
                        ),
                        const _StreakLegendChip(
                          icon: Icons.cancel_outlined,
                          color: AppTheme.accentCoral,
                          label: 'Bỏ lỡ',
                        ),
                        _StreakLegendChip(
                          icon: Icons.radio_button_checked_rounded,
                          color: isDark
                              ? AppTheme.babyBlueMid
                              : AppTheme.primaryDeep,
                          label: 'Hôm nay',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Thống kê nhanh tháng đang xem
                    Row(
                      children: [
                        Expanded(
                          child: _MonthCountTile(
                            icon: Icons.local_fire_department_rounded,
                            color: AppTheme.streakDuoRedOrange,
                            count: monthActive,
                            label: 'Ngày streak',
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MonthCountTile(
                            icon: Icons.ac_unit_rounded,
                            color: const Color(0xFF0EA5E9),
                            count: monthFrozen,
                            label: 'Đóng băng',
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MonthCountTile(
                            icon: Icons.cancel_outlined,
                            color: AppTheme.accentCoral,
                            count: monthMissed,
                            label: 'Bỏ lỡ',
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Thẻ chi tiết ngày đang chạm
                    _SelectedDayStatusCard(
                      dateLabel: selectedDayLabel,
                      state: selectedState,
                      isDark: isDark,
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

class _HeroMiniPill extends StatelessWidget {
  const _HeroMiniPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12.5, color: Colors.white),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.monoStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakDayCellBadge extends StatelessWidget {
  const _StreakDayCellBadge({
    required this.dayNum,
    required this.state,
    required this.isToday,
    required this.isSelected,
    required this.isDark,
  });

  final int dayNum;
  final StreakCalendarDayState state;
  final bool isToday;
  final bool isSelected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    Gradient? gradient;
    Color? bgColor;
    Color textColor;
    Border? border;

    switch (state) {
      case StreakCalendarDayState.active:
        gradient = AppTheme.streakDuoGradient;
        textColor = Colors.white;
        border = isSelected
            ? Border.all(color: Colors.white, width: 2.2)
            : (isToday
                ? Border.all(color: AppTheme.streakDuoYellow, width: 2)
                : null);
        break;
      case StreakCalendarDayState.frozen:
        gradient = const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        textColor = Colors.white;
        border = Border.all(
          color: isSelected
              ? Colors.white
              : const Color(0xFFBAE6FD).withValues(alpha: 0.9),
          width: isSelected ? 2.2 : 1.4,
        );
        break;
      case StreakCalendarDayState.missed:
        bgColor = isDark
            ? AppTheme.accentCoral.withValues(alpha: 0.22)
            : const Color(0xFFFFE4E6);
        textColor =
            isDark ? const Color(0xFFFDA4AF) : const Color(0xFFBE123C);
        border = Border.all(
          color: isSelected
              ? AppTheme.accentCoral
              : AppTheme.accentCoral.withValues(alpha: isDark ? 0.55 : 0.40),
          width: isSelected ? 2 : 1.1,
        );
        break;
      case StreakCalendarDayState.todayPending:
        bgColor = isDark
            ? AppTheme.streakDuoRedOrange.withValues(alpha: 0.16)
            : const Color(0xFFFFF7ED);
        textColor = AppTheme.streakDuoRedOrange;
        border = Border.all(
          color: AppTheme.streakDuoRedOrange,
          width: isSelected ? 2.2 : 1.7,
        );
        break;
      case StreakCalendarDayState.inactive:
        bgColor = isSelected
            ? AppTheme.primaryDeep.withValues(alpha: 0.14)
            : Colors.transparent;
        textColor = isDark ? Colors.grey.shade500 : Colors.grey.shade400;
        border = isSelected
            ? Border.all(color: AppTheme.primaryDeep, width: 1.5)
            : null;
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
        color: bgColor,
        border: border,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            '$dayNum',
            style: AppTheme.monoStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          if (state == StreakCalendarDayState.frozen)
            const Positioned(
              right: 2,
              bottom: 1,
              child: Icon(
                Icons.ac_unit_rounded,
                size: 9,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }
}

class _StreakLegendChip extends StatelessWidget {
  const _StreakLegendChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _MonthCountTile extends StatelessWidget {
  const _MonthCountTile({
    required this.icon,
    required this.color,
    required this.count,
    required this.label,
    required this.isDark,
  });

  final IconData icon;
  final Color color;
  final int count;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: AppTheme.monoStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedDayStatusCard extends StatelessWidget {
  const _SelectedDayStatusCard({
    required this.dateLabel,
    required this.state,
    required this.isDark,
  });

  final String dateLabel;
  final StreakCalendarDayState state;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final Color color;
    late final String title;
    late final String desc;

    switch (state) {
      case StreakCalendarDayState.active:
        icon = Icons.local_fire_department_rounded;
        color = AppTheme.streakDuoRedOrange;
        title = 'Đã giữ Streak thành công';
        desc = 'Bạn đã hoàn thành ít nhất 1 hoạt động kỷ luật trong ngày này.';
        break;
      case StreakCalendarDayState.frozen:
        icon = Icons.ac_unit_rounded;
        color = const Color(0xFF0EA5E9);
        title = 'Đã đóng băng bằng Khiên băng';
        desc =
            'Khiên băng tự động kích hoạt để bảo vệ chuỗi Streak không bị đứt.';
        break;
      case StreakCalendarDayState.missed:
        icon = Icons.cancel_outlined;
        color = AppTheme.accentCoral;
        title = 'Ngày bỏ lỡ';
        desc = 'Không có hoạt động kỷ luật hoặc khiên băng trong ngày này.';
        break;
      case StreakCalendarDayState.todayPending:
        icon = Icons.bolt_rounded;
        color = AppTheme.accentAmber;
        title = 'Hôm nay — Giữ lửa Streak nào!';
        desc =
            'Hoàn thành 1 việc làm, bấm +1 hoạt động hoặc viết 1 dòng nhật ký để thắp sáng hôm nay.';
        break;
      case StreakCalendarDayState.inactive:
        icon = Icons.calendar_today_rounded;
        color = Colors.grey;
        title = 'Chưa có dữ liệu Streak';
        desc = 'Ngày này nằm trước khi bắt đầu chuỗi hoặc ở tương lai.';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.18),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$dateLabel · $title',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    color:
                        isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
