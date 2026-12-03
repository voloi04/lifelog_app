import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/visual_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/activity_model.dart';
import 'color_picker_row.dart';
import 'cute_date_time_picker.dart';
import 'premium_ui.dart';

const List<({String name, String color})> _kActivitySuggestions = [
  (name: 'Chạy bộ', color: '#10B981'),
  (name: 'Tập Gym', color: '#EF4444'),
  (name: 'Học Code', color: '#0284C7'),
  (name: 'Đọc sách', color: '#F59E0B'),
  (name: 'Học Tiếng Anh', color: '#0EA5E9'),
  (name: 'Thiền định', color: '#14B8A6'),
  (name: 'Bơi lội', color: '#06B6D4'),
  (name: 'Đi bộ 10k bước', color: '#10B981'),
  (name: 'Viết nhật ký', color: '#EC4899'),
  (name: 'Ngủ sớm trước 23h', color: '#F97316'),
  (name: 'Uống đủ 2L nước', color: '#38BDF8'),
  (name: 'Tự nấu ăn', color: '#84CC16'),
];

/// Phần 3: Hoạt động (+1) — Đề xuất nhanh, giới hạn tên 30 ký tự,
/// tách rõ nút "Xem / +1" (xem chi tiết không chỉnh sửa + ghi nhận +1 kèm giờ/ghi chú)
/// và nút "Sửa" riêng lẻ, kèm Lịch sử & Kho lưu trữ / Khôi phục.
class ActivitiesCard extends StatefulWidget {
  const ActivitiesCard({
    super.key,
    required this.selectedDate,
    required this.activities,
    required this.allLogs,
    required this.activitiesStream,
    required this.logsStream,
    required this.onCreateActivity,
    required this.onUpdateActivity,
    required this.onArchiveActivity,
    required this.onDeleteActivity,
    required this.onLogActivity,
    required this.onDeleteLog,
  });

  final String selectedDate;
  final List<ActivityModel> activities;
  final List<ActivityLogModel> allLogs;
  final Stream<List<ActivityModel>> activitiesStream;
  final Stream<List<ActivityLogModel>> logsStream;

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
  final Future<void> Function(String logId) onDeleteLog;

  @override
  State<ActivitiesCard> createState() => _ActivitiesCardState();
}

class _ActivitiesCardState extends State<ActivitiesCard> {
  String? _busyId;

  Future<void> _quickPlusOne(ActivityModel act) async {
    setState(() => _busyId = act.id);
    HapticFeedback.lightImpact();
    try {
      await widget.onLogActivity(
        activityId: act.id,
        activityName: act.name,
        loggedDate: widget.selectedDate,
        loggedTime: AppDateUtils.nowTimeHm(),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _confirmDeleteActivity(ActivityModel act) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa vĩnh viễn hoạt động?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Hoạt động "${act.name}" và toàn bộ lịch sử +1 của nó sẽ bị xóa vĩnh viễn. Bạn cũng có thể chọn "Lưu trữ" để ẩn tạm mà không mất lịch sử.',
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
            child: const Text(
              'Xóa vĩnh viễn',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onDeleteActivity(act.id);
    }
  }

  void _openCreateSheet() {
    final nameCtrl = TextEditingController();
    String selectedHex = '#10B981';
    String selectedIconKey = 'run';
    bool showWeek = false;
    bool showMonth = true;
    bool showYear = true;
    bool showTotal = true;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final accent = colorFromHex(selectedHex);
          final iconPreset = VisualIcons.resolve(
            iconKey: selectedIconKey,
            defaultKey: 'run',
          );
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.88,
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
                        VisualIconBadge(
                          preset: iconPreset,
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Tạo hoạt động mới',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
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
                    // unslop-anything-ignore unvirtualized-list (form tạo hoạt động với vài chip gợi ý cố định)
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: AppTheme.accentEmerald,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Đề xuất nhanh:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFF6EE7B7)
                                      : const Color(0xFF047857),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _kActivitySuggestions.map((s) {
                              final picked =
                                  nameCtrl.text.trim().toLowerCase() ==
                                      s.name.toLowerCase();
                              final sColor = colorFromHex(s.color);
                              return InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () {
                                  setModalState(() {
                                    nameCtrl.text = s.name;
                                    selectedHex = s.color;
                                    selectedIconKey = VisualIcons.resolve(
                                      fallbackText: s.name,
                                      defaultKey: 'flame',
                                    ).key;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: picked
                                        ? sColor
                                        : (isDark
                                            ? AppTheme.darkSubtleSurface
                                            : AppTheme.lightSubtleSurface),
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: picked
                                          ? Colors.transparent
                                          : (isDark
                                              ? AppTheme.darkBorder
                                              : AppTheme.lightBorder),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: picked ? Colors.white : sColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        s.name,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: picked ? Colors.white : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          // Giới hạn 30 ký tự cho tên hoạt động
                          TextField(
                            controller: nameCtrl,
                            maxLength: 30,
                            onChanged: (_) => setModalState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Tên hoạt động * (tối đa 30 ký tự)',
                              hintText: 'VD: Chạy bộ, Học Code, Đọc sách...',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Chọn biểu tượng sinh động:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          VisualIconPicker(
                            selectedKey: selectedIconKey,
                            onSelected: (preset) => setModalState(() {
                              selectedIconKey = preset.key;
                            }),
                          ),
                          const SizedBox(height: 14),
                          ColorPickerRow(
                            selectedHex: selectedHex,
                            label: 'Chọn màu sắc:',
                            onChanged: (hex) =>
                                setModalState(() => selectedHex = hex),
                          ),
                          const SizedBox(height: 22),
                          FilledButton.icon(
                            onPressed: saving || nameCtrl.text.trim().isEmpty
                                ? null
                                : () async {
                                    setModalState(() => saving = true);
                                    try {
                                      await widget.onCreateActivity(
                                        name: nameCtrl.text.trim(),
                                        colorHex: selectedHex,
                                        iconKey: selectedIconKey,
                                        showWeek: showWeek,
                                        showMonth: showMonth,
                                        showYear: showYear,
                                        showTotal: showTotal,
                                      );
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    } finally {
                                      if (ctx.mounted) {
                                        setModalState(() => saving = false);
                                      }
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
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
                              saving ? 'Đang lưu...' : 'Lưu hoạt động',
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Bottom Sheet XEM CHI TIẾT (không chỉnh sửa) + GHI NHẬN +1 (kèm ngày, giờ & ghi chú).
  void _openViewAndLogSheet(ActivityModel act, ActivityWithStats stats) {
    final noteCtrl = TextEditingController();
    String logDate = widget.selectedDate;
    String logTime = AppDateUtils.nowTimeHm();
    bool saving = false;
    final accent = colorFromHex(act.colorHex);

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
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.9,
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
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.visibility_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chi tiết & Ghi nhận +1',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Xem thông tin đầy đủ & ghi nhận lần thực hiện mới',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey,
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Khối XEM CHI TIẾT (chỉ đọc, không có ô chỉnh sửa)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    VisualIconBadge(
                                      preset: VisualIcons.resolve(
                                        iconKey: act.iconKey,
                                        fallbackText: act.name,
                                        defaultKey: 'flame',
                                      ),
                                      size: 38,
                                      overrideColor: accent,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: SelectableText(
                                        act.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                GridView.count(
                                  crossAxisCount: 4,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisSpacing: 6,
                                  mainAxisSpacing: 6,
                                  childAspectRatio: 1.05,
                                  children: [
                                    _DetailStatBox(
                                      label: 'Tuần',
                                      value: stats.weekCount,
                                      accent: accent,
                                      isDark: isDark,
                                    ),
                                    _DetailStatBox(
                                      label: 'Tháng ${stats.monthNumber}',
                                      value: stats.monthCount,
                                      accent: accent,
                                      isDark: isDark,
                                    ),
                                    _DetailStatBox(
                                      label: '${stats.yearNumber}',
                                      value: stats.yearCount,
                                      accent: accent,
                                      isDark: isDark,
                                    ),
                                    _DetailStatBox(
                                      label: 'Tổng',
                                      value: stats.allTimeCount,
                                      accent: accent,
                                      isDark: isDark,
                                      highlight: true,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 2. Khối GHI NHẬN +1 KÈM NGÀY, GIỜ & GHI CHÚ
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color:
                                  accent.withValues(alpha: isDark ? 0.10 : 0.06),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'GHI NHẬN HOẠT ĐỘNG (+1)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () async {
                                          final picked =
                                              await showCuteDatePicker(
                                            context: ctx,
                                            initialDate:
                                                AppDateUtils.parseIsoDate(
                                                    logDate),
                                            firstDate: DateTime(2020),
                                            lastDate: DateTime(2100),
                                            helpText: 'Chọn ngày ghi nhận',
                                          );
                                          if (picked != null) {
                                            setModalState(() => logDate =
                                                AppDateUtils.toIsoDate(picked));
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.calendar_today_rounded,
                                          size: 15,
                                        ),
                                        label: Text(
                                          AppDateUtils.formatVn(logDate),
                                          style:
                                              AppTheme.monoStyle(fontSize: 12),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () async {
                                          final parts = logTime.split(':');
                                          final initTime = TimeOfDay(
                                            hour: int.tryParse(
                                                    parts.firstOrNull ?? '') ??
                                                DateTime.now().hour,
                                            minute: int.tryParse(
                                                    parts.length > 1
                                                        ? parts[1]
                                                        : '') ??
                                                DateTime.now().minute,
                                          );
                                          final picked =
                                              await showCuteTimePicker(
                                            context: ctx,
                                            initialTime: initTime,
                                            helpText: 'Chọn giờ ghi nhận',
                                          );
                                          if (picked != null) {
                                            final hh = picked.hour
                                                .toString()
                                                .padLeft(2, '0');
                                            final mm = picked.minute
                                                .toString()
                                                .padLeft(2, '0');
                                            setModalState(
                                                () => logTime = '$hh:$mm');
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.access_time_rounded,
                                          size: 16,
                                        ),
                                        label: Text(
                                          logTime,
                                          style:
                                              AppTheme.monoStyle(fontSize: 12),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: noteCtrl,
                                  maxLength: 200,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Ghi chú cho lần này (VD: Chạy 5km công viên)...',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed: saving
                                      ? null
                                      : () async {
                                          setModalState(() => saving = true);
                                          HapticFeedback.mediumImpact();
                                          try {
                                            await widget.onLogActivity(
                                              activityId: act.id,
                                              activityName: act.name,
                                              loggedDate: logDate,
                                              loggedTime: logTime,
                                              note: noteCtrl.text.trim(),
                                            );
                                            if (ctx.mounted) Navigator.pop(ctx);
                                          } finally {
                                            if (ctx.mounted) {
                                              setModalState(
                                                  () => saving = false);
                                            }
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: accent,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.add_rounded,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    saving
                                        ? 'Đang ghi nhận...'
                                        : '+1 Ghi nhận hoạt động',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 3. Hàng thao tác (chạm nút nào lập tức đóng popup xem để mở popup thao tác tương ứng)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _openEditSheet(act);
                                },
                                icon: const Icon(Icons.edit_outlined, size: 17),
                                label: const Text(
                                  'Sửa',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _openHistorySheet(act);
                                },
                                icon: const Icon(
                                  Icons.history_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Lịch sử',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  widget.onArchiveActivity(act.id, true);
                                },
                                icon: const Icon(
                                  Icons.archive_outlined,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Lưu trữ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _confirmDeleteActivity(act);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.accentCoral,
                                  side: BorderSide(
                                    color: AppTheme.accentCoral
                                        .withValues(alpha: 0.4),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Xóa',
                                  style: TextStyle(fontWeight: FontWeight.w700),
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
        },
      ),
    );
  }

  /// Bottom Sheet SỬA RIÊNG LẺ: Chỉ chỉnh sửa tên (tối đa 30 ký tự), biểu tượng & màu sắc.
  void _openEditSheet(ActivityModel act) {
    final nameCtrl = TextEditingController(text: act.name);
    String editColorHex = act.colorHex;
    String editIconKey = VisualIcons.resolve(
      iconKey: act.iconKey,
      fallbackText: act.name,
      defaultKey: 'flame',
    ).key;
    final bool editWeek = act.showWeek;
    final bool editMonth = act.showMonth;
    final bool editYear = act.showYear;
    final bool editTotal = act.showTotal;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final accent = colorFromHex(editColorHex);
          final iconPreset = VisualIcons.resolve(
            iconKey: editIconKey,
            fallbackText: act.name,
            defaultKey: 'flame',
          );

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.86,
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
                        VisualIconBadge(
                          preset: iconPreset,
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Chỉnh sửa hoạt động',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: nameCtrl,
                            maxLength: 30,
                            onChanged: (_) => setModalState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Tên hoạt động * (tối đa 30 ký tự)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Chọn biểu tượng sinh động:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          VisualIconPicker(
                            selectedKey: editIconKey,
                            onSelected: (preset) => setModalState(() {
                              editIconKey = preset.key;
                            }),
                          ),
                          const SizedBox(height: 14),
                          ColorPickerRow(
                            selectedHex: editColorHex,
                            label: 'Chọn màu sắc:',
                            onChanged: (hex) =>
                                setModalState(() => editColorHex = hex),
                          ),
                          const SizedBox(height: 22),
                          FilledButton.icon(
                            onPressed: saving || nameCtrl.text.trim().isEmpty
                                ? null
                                : () async {
                                    setModalState(() => saving = true);
                                    try {
                                      await widget.onUpdateActivity(
                                        activityId: act.id,
                                        name: nameCtrl.text.trim(),
                                        colorHex: editColorHex,
                                        iconKey: editIconKey,
                                        showWeek: editWeek,
                                        showMonth: editMonth,
                                        showYear: editYear,
                                        showTotal: editTotal,
                                      );
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    } finally {
                                      if (ctx.mounted) {
                                        setModalState(() => saving = false);
                                      }
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(
                              Icons.save_rounded,
                              color: Colors.white,
                            ),
                            label: Text(
                              saving ? 'Đang lưu...' : 'Lưu thay đổi',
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Bottom Sheet Lịch sử tương tác thực tế (cập nhật real-time, bấm vào dòng xem đầy đủ ghi chú)
  void _openHistorySheet(ActivityModel act) {
    final accent = colorFromHex(act.colorHex);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (ctx, scrollCtrl) => Container(
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: StreamBuilder<List<ActivityLogModel>>(
              stream: widget.logsStream,
              initialData: widget.allLogs,
              builder: (ctx, snap) {
                final logs = (snap.data ?? const <ActivityLogModel>[])
                    .where((l) => l.activityId == act.id)
                    .toList()
                  ..sort((a, b) {
                    final cmp = b.loggedDate.compareTo(a.loggedDate);
                    if (cmp != 0) return cmp;
                    return (b.loggedTime ?? '').compareTo(a.loggedTime ?? '');
                  });

                return Column(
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
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Lịch sử: ${act.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Tổng ${logs.length} lần đã ghi nhận',
                                  style: TextStyle(
                                    fontSize: 12,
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
                    Expanded(
                      child: logs.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  'Chưa có lần ghi nhận nào cho "${act.name}". Hãy bấm +1 hoặc nút "Xem / +1" để ghi nhận ngay!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollCtrl,
                              padding: const EdgeInsets.all(16),
                              itemCount: logs.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (ctx, i) {
                                final log = logs[i];
                                final isDark =
                                    Theme.of(ctx).brightness == Brightness.dark;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => showDetailInfoSheet(
                                    ctx,
                                    headerTitle: 'Chi tiết lần ghi nhận',
                                    headerIcon:
                                        Icons.local_fire_department_rounded,
                                    accent: accent,
                                    badgeText: '+${log.count} lần',
                                    mainTitle: act.name,
                                    metaRows: [
                                      (
                                        icon: Icons.calendar_today_rounded,
                                        label: 'Ngày',
                                        value: AppDateUtils.formatVn(
                                            log.loggedDate),
                                        valueColor: null,
                                      ),
                                      if ((log.loggedTime ?? '').isNotEmpty)
                                        (
                                          icon: Icons.access_time_rounded,
                                          label: 'Thời gian',
                                          value: log.loggedTime!,
                                          valueColor: accent,
                                        ),
                                    ],
                                    bodySectionTitle: 'GHI CHÚ',
                                    bodyText: log.note,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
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
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                accent.withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '+${log.count}',
                                            style: AppTheme.monoStyle(
                                              fontSize: 12,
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
                                                log.loggedTime != null &&
                                                        log.loggedTime!
                                                            .isNotEmpty
                                                    ? '${AppDateUtils.formatVn(log.loggedDate)} · ${log.loggedTime}'
                                                    : AppDateUtils.formatVn(
                                                        log.loggedDate),
                                                style: AppTheme.monoStyle(
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                              if ((log.note ?? '')
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 4),
                                                Text(
                                                  log.note!,
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color: isDark
                                                        ? Colors.grey.shade300
                                                        : Colors.grey.shade700,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              widget.onDeleteLog(log.id),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            size: 19,
                                            color: Colors.grey.shade400,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Xóa lần ghi này',
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// Bottom Sheet Kho lưu trữ Hoạt động (Khôi phục / Xóa vĩnh viễn)
  void _openArchiveSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollCtrl) => Container(
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: StreamBuilder<List<ActivityModel>>(
            stream: widget.activitiesStream,
            initialData: widget.activities,
            builder: (ctx, snap) {
              final archived = (snap.data ?? const <ActivityModel>[])
                  .where((a) => a.isArchived)
                  .toList();

              return Column(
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
                        const Icon(
                          Icons.archive_rounded,
                          color: AppTheme.accentWarm,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hoạt động đã lưu trữ',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Khôi phục lại bất kỳ lúc nào mà vẫn giữ nguyên lịch sử +1',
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
                  Expanded(
                    child: archived.isEmpty
                        ? Center(
                            child: Text(
                              'Chưa có hoạt động nào trong kho lưu trữ.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollCtrl,
                            padding: const EdgeInsets.all(16),
                            itemCount: archived.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (ctx, i) {
                              final act = archived[i];
                              final stats = ActivityWithStats.compute(
                                activity: act,
                                allLogs: widget.allLogs,
                                selectedDate: widget.selectedDate,
                              );
                              final color = colorFromHex(act.colorHex);
                              final isDark =
                                  Theme.of(ctx).brightness == Brightness.dark;
                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            act.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            'Tổng lịch sử: ${stats.allTimeCount} lần',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    FilledButton.icon(
                                      onPressed: () => widget.onArchiveActivity(
                                          act.id, false),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppTheme.accentEmerald,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.unarchive_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                      label: const Text(
                                        'Khôi phục',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          _confirmDeleteActivity(act),
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        size: 19,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeActivities =
        widget.activities.where((a) => !a.isArchived).toList();
    final archivedCount =
        widget.activities.where((a) => a.isArchived).length;

    return DepthCard(
      accentGlow: AppTheme.accentEmerald,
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
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF0D9488)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hoạt động',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      AppDateUtils.formatVn(widget.selectedDate),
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
              IconButton(
                onPressed: _openArchiveSheet,
                tooltip: 'Kho lưu trữ hoạt động',
                icon: Badge(
                  isLabelVisible: archivedCount > 0,
                  label: Text('$archivedCount'),
                  child: const Icon(Icons.archive_outlined, size: 20),
                ),
              ),
              BouncyTap(
                onTap: _openCreateSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8.5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.26),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Tạo mới',
                        style: TextStyle(
                          fontSize: 12,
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

          if (activeActivities.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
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
                    Icons.bolt_rounded,
                    size: 28,
                    color: AppTheme.accentEmerald.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Chưa có hoạt động nào. Bấm "Tạo mới" để chọn từ 12 gợi ý hoặc tự tạo thói quen của bạn!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 440),
              child: ListView.separated(
                primary: false,
                shrinkWrap: true,
                physics: activeActivities.length <= 5
                    ? const NeverScrollableScrollPhysics()
                    : const ClampingScrollPhysics(),
                itemCount: activeActivities.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final act = activeActivities[index];
                  final stats = ActivityWithStats.compute(
                    activity: act,
                    allLogs: widget.allLogs,
                    selectedDate: widget.selectedDate,
                  );
                  final accent = colorFromHex(act.colorHex);
                  final isBusy = _busyId == act.id;
                  final iconPreset = VisualIcons.resolve(
                    iconKey: act.iconKey,
                    fallbackText: act.name,
                    defaultKey: 'flame',
                  );

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: accent.withValues(alpha: isDark ? 0.36 : 0.28),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accent.withValues(alpha: isDark ? 0.16 : 0.09),
                            isDark ? AppTheme.darkCardSurface : Colors.white,
                          ],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: 54,
                            bottom: -14,
                            child: IgnorePointer(
                              child: Icon(
                                iconPreset.icon,
                                size: 62,
                                color: accent.withValues(
                                  alpha: isDark ? 0.08 : 0.06,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () =>
                                        _openViewAndLogSheet(act, stats),
                                    child: Row(
                                      children: [
                                        VisualIconBadge(
                                          preset: iconPreset,
                                          size: 42,
                                          overrideColor: accent,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            act.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.1,
                                              height: 1.25,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                PlusOneBurstButton(
                                  accent: accent,
                                  isBusy: isBusy,
                                  onPressed: () => _quickPlusOne(act),
                                ),
                              ],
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
    );
  }
}

class _DetailStatBox extends StatelessWidget {
  const _DetailStatBox({
    required this.label,
    required this.value,
    required this.accent,
    required this.isDark,
    this.highlight = false,
  });

  final String label;
  final int value;
  final Color accent;
  final bool isDark;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: highlight
            ? accent.withValues(alpha: isDark ? 0.22 : 0.12)
            : (isDark ? AppTheme.darkCardSurface : Colors.white),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight
              ? accent.withValues(alpha: 0.4)
              : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$value',
                    style: AppTheme.monoStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  TextSpan(
                    text: ' lần',
                    style: TextStyle(
                      fontFamily: AppTheme.sansFontFamily,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: accent.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
