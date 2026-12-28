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
                          child: const Center(
                            child: CustomPaint(
                              size: Size(26, 30),
                              painter: _DuolingoFlamePainter(
                                highlightWhite: true,
                              ),
                            ),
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
                                    ? 'Đã đủ tối đa ${summary.maxStreakFreezes}/${summary.maxStreakFreezes} Khiên băng bảo vệ!'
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
                            label: 'Tổng hoạt động',
                            value: '${summary.activeDates.length} ngày',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HeroMiniPill(
                            icon: Icons.ac_unit_rounded,
                            label: 'Khiên băng',
                            value:
                                '${summary.streakFreezesAvailable}/${summary.maxStreakFreezes}',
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

                    // Lưới ngày kiểu Duolingo (biểu tượng ngọn lửa + dải nối chuỗi vàng cam)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : const Color(0xFFFFFBF5),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : const Color(0xFFFDE68A).withValues(alpha: 0.65),
                        ),
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: totalCells,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 0,
                          childAspectRatio: 0.90,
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
                                  ? const Color(0xFF38BDF8).withValues(
                                      alpha: isDark ? 0.26 : 0.24,
                                    )
                                  : const Color(0xFFFF9600).withValues(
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
                                // Dải nối liền chuỗi Streak bo tròn hai đầu kiểu Duolingo
                                if (inChain && (prevInChain || nextInChain))
                                  Positioned.fill(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 7),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Container(
                                          height: 28,
                                          margin: EdgeInsets.only(
                                            left: prevInChain ? 0 : 6,
                                            right: nextInChain ? 0 : 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: ribbonColor,
                                            borderRadius:
                                                BorderRadius.horizontal(
                                              left: prevInChain
                                                  ? Radius.zero
                                                  : const Radius.circular(99),
                                              right: nextInChain
                                                  ? Radius.zero
                                                  : const Radius.circular(99),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Biểu tượng ngày (Ngọn lửa Duolingo / Khiên băng / Bỏ lỡ)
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
                          label: 'Có hoạt động',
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
                            icon: Icons.event_available_rounded,
                            color: AppTheme.streakDuoRedOrange,
                            count: monthActive,
                            label: 'Ngày hoạt động',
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
    // 1. NGÀY CÓ HOẠT ĐỘNG: Biểu tượng Ngọn lửa 2 tầng rực rỡ kiểu Duolingo
    if (state == StreakCalendarDayState.active) {
      return SizedBox(
        width: 40,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (isToday || isSelected)
              Positioned(
                bottom: 0,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isToday
                                ? const Color(0xFFFFB703)
                                : const Color(0xFFFF6B00))
                            .withValues(alpha: isDark ? 0.58 : 0.48),
                        blurRadius: isToday ? 11 : 8,
                        spreadRadius: isToday ? 1.5 : 0.5,
                      ),
                    ],
                  ),
                ),
              ),
            CustomPaint(
              size: const Size(34, 40),
              painter: _DuolingoFlamePainter(
                isSelected: isSelected,
                isToday: isToday,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text(
                '$dayNum',
                style: AppTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ).copyWith(
                  shadows: const [
                    Shadow(
                      color: Color(0xAA7C2D12),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
            if (isToday)
              const Positioned(
                top: -1,
                right: 1,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 11,
                  color: Color(0xFFFFD000),
                ),
              ),
          ],
        ),
      );
    }

    // 2. HÔM NAY CHƯA TICK: Viền ngọn lửa rỗng màu cam ấm kêu gọi giữ lửa
    if (state == StreakCalendarDayState.todayPending) {
      return SizedBox(
        width: 40,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(34, 40),
              painter: _DuolingoFlamePainter(
                outlineOnly: true,
                isSelected: isSelected,
                isToday: true,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text(
                '$dayNum',
                style: AppTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFFF7A00),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 3. CÁC TRẠNG THÁI CÒN LẠI (Đóng băng / Bỏ lỡ / Chưa có dữ liệu)
    Gradient? gradient;
    Color? bgColor;
    Color textColor;
    Border? border;

    switch (state) {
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
          width: isSelected ? 2.2 : 1.5,
        );
        break;
      case StreakCalendarDayState.missed:
        bgColor = isDark
            ? AppTheme.accentCoral.withValues(alpha: 0.14)
            : const Color(0xFFFFF1F2);
        textColor =
            isDark ? const Color(0xFFFDA4AF) : const Color(0xFFE11D48);
        border = Border.all(
          color: isSelected
              ? AppTheme.accentCoral
              : AppTheme.accentCoral.withValues(alpha: isDark ? 0.35 : 0.26),
          width: isSelected ? 1.8 : 1.0,
        );
        break;
      case StreakCalendarDayState.inactive:
      case StreakCalendarDayState.active:
      case StreakCalendarDayState.todayPending:
        bgColor = isSelected
            ? AppTheme.primaryDeep.withValues(alpha: 0.14)
            : Colors.transparent;
        textColor = isDark ? Colors.grey.shade500 : Colors.grey.shade400;
        border = isSelected
            ? Border.all(color: AppTheme.primaryDeep, width: 1.5)
            : null;
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          color: bgColor,
          border: border,
          boxShadow: (state == StreakCalendarDayState.frozen || isSelected)
              ? [
                  BoxShadow(
                    color: (state == StreakCalendarDayState.frozen
                            ? const Color(0xFF0EA5E9)
                            : Colors.black)
                        .withValues(alpha: 0.22),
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
                right: 1.5,
                top: 1.5,
                child: Icon(
                  Icons.ac_unit_rounded,
                  size: 9.5,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Vẽ biểu tượng **Ngọn lửa 2 tầng kiểu Duolingo** sắc nét cho từng ngày Streak trên lịch.
class _DuolingoFlamePainter extends CustomPainter {
  const _DuolingoFlamePainter({
    this.isSelected = false,
    this.isToday = false,
    this.outlineOnly = false,
    this.highlightWhite = false,
  });

  final bool isSelected;
  final bool isToday;
  final bool outlineOnly;
  final bool highlightWhite;

  Path _buildOuterFlame(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.52, h * 0.03)
      // Nhánh lửa chính uốn cong phải xuống bụng tròn
      ..cubicTo(w * 0.72, h * 0.22, w * 0.96, h * 0.44, w * 0.92, h * 0.68)
      ..cubicTo(w * 0.88, h * 0.88, w * 0.71, h * 0.98, w * 0.50, h * 0.98)
      ..cubicTo(w * 0.27, h * 0.98, w * 0.10, h * 0.87, w * 0.08, h * 0.66)
      // Nhánh lửa nhỏ bên trái tạo dáng tự nhiên kiểu Duolingo
      ..cubicTo(w * 0.06, h * 0.50, w * 0.16, h * 0.36, w * 0.25, h * 0.28)
      ..cubicTo(w * 0.24, h * 0.39, w * 0.31, h * 0.44, w * 0.36, h * 0.38)
      ..cubicTo(w * 0.41, h * 0.24, w * 0.43, h * 0.11, w * 0.52, h * 0.03)
      ..close();
  }

  Path _buildInnerFlame(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.51, h * 0.34)
      ..cubicTo(w * 0.65, h * 0.48, w * 0.76, h * 0.60, w * 0.73, h * 0.75)
      ..cubicTo(w * 0.70, h * 0.87, w * 0.61, h * 0.92, w * 0.50, h * 0.92)
      ..cubicTo(w * 0.38, h * 0.92, w * 0.29, h * 0.86, w * 0.28, h * 0.74)
      ..cubicTo(w * 0.27, h * 0.61, w * 0.39, h * 0.46, w * 0.51, h * 0.34)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outer = _buildOuterFlame(size);
    final rect = Offset.zero & size;

    if (highlightWhite) {
      final whitePaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFF3C4)],
        ).createShader(rect);
      canvas.drawPath(outer, whitePaint);
      return;
    }

    if (outlineOnly) {
      final fill = Paint()
        ..color = const Color(0xFFFF9600).withValues(alpha: 0.12)
        ..style = PaintingStyle.fill;
      final stroke = Paint()
        ..color = const Color(0xFFFF7A00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 2.2 : 1.7
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(outer, fill);
      canvas.drawPath(outer, stroke);
      return;
    }

    // Đổ bóng mềm ấm phía dưới ngọn lửa
    canvas.drawShadow(
      outer,
      const Color(0xFFFF5A00).withValues(alpha: 0.45),
      4.0,
      false,
    );

    // Lớp lửa ngoài cam-vàng rực rỡ kiểu Duolingo
    final outerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFD000), // Vàng nắng đỉnh lửa
          Color(0xFFFF9600), // Cam Duolingo đặc trưng
          Color(0xFFFF4D00), // Đỏ cam rực đáy lửa
        ],
        stops: [0.0, 0.48, 1.0],
      ).createShader(rect);
    canvas.drawPath(outer, outerPaint);

    // Lõi lửa vàng sáng bên trong tạo chiều sâu 3D
    final inner = _buildInnerFlame(size);
    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x88FFF6B7),
          Color(0xAAFFC800),
          Color(0x55FF8800),
        ],
      ).createShader(rect);
    canvas.drawPath(inner, innerPaint);

    // Viền nhấn sáng khi chọn ngày hoặc là Hôm nay
    if (isSelected || isToday) {
      final ringPaint = Paint()
        ..color = isSelected
            ? Colors.white.withValues(alpha: 0.95)
            : const Color(0xFFFFE047)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 2.0 : 1.6
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(outer, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DuolingoFlamePainter oldDelegate) =>
      oldDelegate.isSelected != isSelected ||
      oldDelegate.isToday != isToday ||
      oldDelegate.outlineOnly != outlineOnly ||
      oldDelegate.highlightWhite != highlightWhite;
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
