import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/eisenhower_goal_model.dart';
import '../../services/notification_service.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/premium_ui.dart';

const List<({int minutes, String label})> _kRemindPresets = [
  (minutes: 0, label: 'Đúng giờ'),
  (minutes: 5, label: '5 phút'),
  (minutes: 15, label: '15 phút'),
  (minutes: 30, label: '30 phút'),
  (minutes: 60, label: '1 giờ'),
  (minutes: 1440, label: '1 ngày'),
];

/// Tab 2: Ma Trận Eisenhower chuẩn 4 màu:
/// - Q1 (Đỏ):          Khẩn cấp và Quan trọng
/// - Q2 (Vàng):        Không gấp mà Quan trọng
/// - Q3 (Xanh dương):  Khẩn cấp nhưng Không quan trọng
/// - Q4 (Xanh lá cây): Không quan trọng & Không khẩn cấp
/// Hạn ngày giờ chỉ cho phép chọn từ thời điểm hiện tại trở về tương lai.
class EisenhowerTab extends StatefulWidget {
  const EisenhowerTab({
    super.key,
    required this.goals,
    required this.onCreateGoal,
    required this.onUpdateGoal,
    required this.onToggleComplete,
    required this.onDeleteGoal,
  });

  final List<EisenhowerGoalModel> goals;
  final Future<void> Function({
    required String title,
    String? note,
    required EisenhowerQuadrant quadrant,
    DateTime? dueDate,
    int? remindBeforeMinutes,
  }) onCreateGoal;
  final Future<void> Function({
    required String goalId,
    required String title,
    String? note,
    required EisenhowerQuadrant quadrant,
    DateTime? dueDate,
    int? remindBeforeMinutes,
  }) onUpdateGoal;
  final Future<void> Function(EisenhowerGoalModel goal) onToggleComplete;
  final Future<void> Function(String goalId) onDeleteGoal;

  @override
  State<EisenhowerTab> createState() => _EisenhowerTabState();
}

class _EisenhowerTabState extends State<EisenhowerTab> {
  EisenhowerQuadrant? _filterQuadrant;

  Future<DateTime?> _pickFutureDateTime(
    BuildContext context, {
    DateTime? initial,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initDate = (initial != null && !initial.isBefore(today))
        ? initial
        : now;

    final pickedDate = await showCuteDatePicker(
      context: context,
      initialDate: initDate,
      firstDate: today,
      lastDate: DateTime(2100),
      helpText: 'Chọn ngày hạn hoàn thành',
    );
    if (pickedDate == null || !context.mounted) return null;

    final initTime = initial != null
        ? TimeOfDay.fromDateTime(initial)
        : TimeOfDay.fromDateTime(now.add(const Duration(hours: 1)));

    final pickedTime = await showCuteTimePicker(
      context: context,
      initialTime: initTime,
      helpText: 'Chọn giờ hạn hoàn thành',
    );
    if (pickedTime == null) return null;

    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }

  Future<void> _confirmDelete(EisenhowerGoalModel goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa mục này khỏi Ma Trận?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Nội dung "${goal.title}" sẽ bị xóa vĩnh viễn.',
          style: const TextStyle(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentRose),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onDeleteGoal(goal.id);
    }
  }

  /// Bottom Sheet Thêm mới hoặc Xem/Chỉnh sửa chi tiết 1 đầu mục Ma Trận Eisenhower
  void _openGoalSheet({
    EisenhowerGoalModel? existing,
    EisenhowerQuadrant initialQuadrant = EisenhowerQuadrant.doFirst,
  }) {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    EisenhowerQuadrant quadrant = existing?.quadrant ?? initialQuadrant;
    DateTime? dueDate = existing?.dueDate;
    final DateTime? originalDue = existing?.dueDate;
    const presetValues = {-1, 0, 5, 15, 30, 60, 1440};
    int remindBeforeMinutes = existing?.remindBeforeMinutes ?? 0;
    bool customRemindMode = existing?.remindBeforeMinutes != null &&
        !presetValues.contains(existing!.remindBeforeMinutes);
    final customMinCtrl = TextEditingController(
      text: customRemindMode ? '${existing.remindBeforeMinutes}' : '',
    );
    String? errorMsg;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final qColor = quadrant.color;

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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: qColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            quadrant.code,
                            style: AppTheme.monoStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEdit
                                    ? 'Chi tiết Ma Trận Eisenhower'
                                    : 'Thêm vào Ma Trận Eisenhower',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (isEdit && existing.isCompleted)
                                const Text(
                                  'Đã hoàn thành',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accentEmerald,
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
                    // unslop-anything-ignore unvirtualized-list (form tạo mục tiêu Q1-Q4 cố định)
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: titleCtrl,
                            maxLength: 140,
                            onChanged: (_) => setModalState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Nội dung *',
                              hintText:
                                  'VD: Hoàn thành bài tập lớn trước hạn',
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Chọn nhóm Q1 - Q4 trực quan theo màu
                          Text(
                            'Nhóm Eisenhower:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Column(
                            children: EisenhowerQuadrant.values.map((q) {
                              final picked = quadrant == q;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: InkWell(
                                  onTap: () =>
                                      setModalState(() => quadrant = q),
                                  borderRadius: BorderRadius.circular(14),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: picked
                                          ? q.color.withValues(
                                              alpha: isDark ? 0.22 : 0.12)
                                          : (isDark
                                              ? AppTheme.darkSubtleSurface
                                              : AppTheme.lightSubtleSurface),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: picked
                                            ? q.color
                                            : (isDark
                                                ? AppTheme.darkBorder
                                                : AppTheme.lightBorder),
                                        width: picked ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: q.color,
                                            borderRadius:
                                                BorderRadius.circular(7),
                                          ),
                                          child: Text(
                                            q.code,
                                            style: AppTheme.monoStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            q.title,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: picked
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        if (picked)
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color: q.color,
                                            size: 18,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),

                          // Hạn ngày giờ (từ hiện tại -> tương lai)
                          Text(
                            'Hạn ngày giờ (chỉ chọn từ hôm nay → tương lai):',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final picked = await _pickFutureDateTime(
                                      ctx,
                                      initial: dueDate,
                                    );
                                    if (picked != null) {
                                      setModalState(() {
                                        dueDate = picked;
                                        errorMsg = null;
                                      });
                                      if (ctx.mounted) {
                                        await NotificationService.instance
                                            .ensurePermissionForTimedFeature(
                                          ctx,
                                          featureName:
                                              'Hẹn giờ Ma Trận Eisenhower',
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.schedule_rounded,
                                      size: 17),
                                  label: Text(
                                    dueDate != null
                                        ? AppDateUtils.formatDateTimeVn(dueDate!)
                                        : 'Chọn hạn ngày giờ (tùy chọn)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: dueDate != null
                                        ? AppTheme.monoStyle(fontSize: 12.5)
                                        : const TextStyle(fontSize: 12.5),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                      horizontal: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                              if (dueDate != null) ...[
                                const SizedBox(width: 6),
                                IconButton(
                                  onPressed: () => setModalState(() {
                                    dueDate = null;
                                    errorMsg = null;
                                  }),
                                  tooltip: 'Bỏ hạn ngày giờ',
                                  icon: const Icon(Icons.clear_rounded),
                                ),
                              ],
                            ],
                          ),

                          // Tùy chọn thông báo nhắc trước hạn (nhiều mốc sẵn + tự nhập số phút)
                          if (dueDate != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Thông báo nhắc trước hạn:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.grey.shade300
                                    : Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                ..._kRemindPresets.map((p) {
                                  final selected = !customRemindMode &&
                                      remindBeforeMinutes == p.minutes;
                                  return _RemindChip(
                                    label: p.label,
                                    selected: selected,
                                    accent: qColor,
                                    isDark: isDark,
                                    onTap: () => setModalState(() {
                                      customRemindMode = false;
                                      remindBeforeMinutes = p.minutes;
                                    }),
                                  );
                                }),
                                _RemindChip(
                                  label: 'Tự nhập phút',
                                  selected: customRemindMode,
                                  accent: qColor,
                                  isDark: isDark,
                                  onTap: () => setModalState(() {
                                    customRemindMode = true;
                                    final parsed = int.tryParse(
                                      customMinCtrl.text.trim(),
                                    );
                                    remindBeforeMinutes =
                                        (parsed != null && parsed >= 0)
                                            ? parsed
                                            : 15;
                                    if (customMinCtrl.text.trim().isEmpty) {
                                      customMinCtrl.text = '15';
                                    }
                                  }),
                                ),
                                _RemindChip(
                                  label: 'Tắt',
                                  selected: !customRemindMode &&
                                      remindBeforeMinutes < 0,
                                  accent: Colors.grey,
                                  isDark: isDark,
                                  onTap: () => setModalState(() {
                                    customRemindMode = false;
                                    remindBeforeMinutes = -1;
                                  }),
                                ),
                              ],
                            ),
                            if (customRemindMode) ...[
                              const SizedBox(height: 8),
                              TextField(
                                controller: customMinCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (val) {
                                  final parsed = int.tryParse(val.trim());
                                  setModalState(() {
                                    remindBeforeMinutes =
                                        (parsed != null && parsed >= 0)
                                            ? parsed.clamp(0, 43200)
                                            : 0;
                                  });
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Số phút thông báo trước hạn',
                                  hintText: 'VD: 16',
                                  suffixText: 'phút',
                                  isDense: true,
                                ),
                              ),
                            ],
                            if (remindBeforeMinutes >= 0) ...[
                              const SizedBox(height: 8),
                              Builder(
                                builder: (_) {
                                  final fireTime = dueDate!.subtract(
                                    Duration(minutes: remindBeforeMinutes),
                                  );
                                  final isPast =
                                      fireTime.isBefore(DateTime.now());
                                  final accentTip =
                                      isPast ? AppTheme.accentWarm : qColor;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 8.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accentTip.withValues(
                                        alpha: isDark ? 0.16 : 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: accentTip.withValues(alpha: 0.34),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isPast
                                              ? Icons.info_outline_rounded
                                              : Icons
                                                  .notifications_active_outlined,
                                          size: 16,
                                          color: accentTip,
                                        ),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: Text(
                                            isPast
                                                ? 'Giờ nhắc ${AppDateUtils.formatDateTimeVn(fireTime)} đã qua — hãy giảm số phút hoặc chọn hạn xa hơn.'
                                                : 'Sẽ thông báo lúc: ${AppDateUtils.formatDateTimeVn(fireTime)} (${EisenhowerGoalModel.formatRemindBeforeLabel(remindBeforeMinutes)})',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: accentTip,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                          const SizedBox(height: 14),

                          // Ghi chú chi tiết (tối đa 2000 ký tự)
                          TextField(
                            controller: noteCtrl,
                            maxLength: 2000,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Ghi chú chi tiết / Kế hoạch thực hiện',
                              hintText:
                                  'Viết các bước nhỏ, tài liệu tham khảo hoặc lý do thực hiện...',
                              alignLabelWithHint: true,
                            ),
                          ),

                          if (errorMsg != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.accentRose.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppTheme.accentRose
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppTheme.accentRose,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      errorMsg!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.accentRose,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),
                          Row(
                            children: [
                              if (isEdit) ...[
                                OutlinedButton.icon(
                                  onPressed: saving
                                      ? null
                                      : () async {
                                          Navigator.pop(ctx);
                                          await _confirmDelete(existing);
                                        },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.accentRose,
                                    side: BorderSide(
                                      color: AppTheme.accentRose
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
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      size: 18),
                                  label: const Text(
                                    'Xóa',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: saving ||
                                          titleCtrl.text.trim().isEmpty
                                      ? null
                                      : () async {
                                          // Kiểm tra ràng buộc hạn tương lai
                                          if (dueDate != null) {
                                            final minAllowed = DateTime.now()
                                                .subtract(
                                                    const Duration(minutes: 1));
                                            final dueChanged = !isEdit ||
                                                dueDate != originalDue;
                                            if (dueChanged &&
                                                dueDate!.isBefore(minAllowed)) {
                                              setModalState(() {
                                                errorMsg = isEdit
                                                    ? 'Không thể chỉnh ngày giờ lùi về quá khứ. Hãy chọn từ hôm nay tới tương lai.'
                                                    : 'Thời hạn chỉ được chọn từ ngày giờ hiện tại trở về tương lai.';
                                              });
                                              return;
                                            }
                                          }

                                          setModalState(() {
                                            saving = true;
                                            errorMsg = null;
                                          });
                                          try {
                                            if (isEdit) {
                                              await widget.onUpdateGoal(
                                                goalId: existing.id,
                                                title: titleCtrl.text.trim(),
                                                note: noteCtrl.text.trim(),
                                                quadrant: quadrant,
                                                dueDate: dueDate,
                                                remindBeforeMinutes:
                                                    dueDate != null
                                                        ? remindBeforeMinutes
                                                        : null,
                                              );
                                            } else {
                                              await widget.onCreateGoal(
                                                title: titleCtrl.text.trim(),
                                                note: noteCtrl.text.trim(),
                                                quadrant: quadrant,
                                                dueDate: dueDate,
                                                remindBeforeMinutes:
                                                    dueDate != null
                                                        ? remindBeforeMinutes
                                                        : null,
                                              );
                                            }
                                            if (ctx.mounted) Navigator.pop(ctx);
                                          } finally {
                                            if (ctx.mounted) {
                                              setModalState(
                                                  () => saving = false);
                                            }
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: qColor,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: Icon(
                                    isEdit
                                        ? Icons.save_rounded
                                        : Icons.check_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  label: Text(
                                    saving
                                        ? 'Đang lưu...'
                                        : (isEdit ? 'Lưu thay đổi' : 'Lưu lại'),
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Popup xem chi tiết nội dung Ma Trận Eisenhower (CHỈ ĐỌC — không mở form chỉnh sửa).
  /// Có nút xác nhận Hoàn thành (hoặc Bỏ hoàn thành), nút Chỉnh sửa và nút Đóng.
  void _openGoalDetailSheet(EisenhowerGoalModel goal) {
    FocusManager.instance.primaryFocus?.unfocus();
    final q = goal.quadrant;
    showDetailInfoSheet(
      context,
      headerTitle: 'Chi tiết mục Ma Trận',
      headerIcon: Icons.grid_view_rounded,
      accent: q.color,
      badgeText: '${q.code} · ${q.title}',
      mainTitle: goal.title,
      metaRows: [
        (
          icon: Icons.flag_outlined,
          label: 'Phân loại',
          value: '${q.code} — ${q.actionLabel}',
          valueColor: q.color,
        ),
        (
          icon: goal.isCompleted
              ? Icons.check_circle_rounded
              : Icons.pending_outlined,
          label: 'Trạng thái',
          value: goal.isCompleted ? 'Đã hoàn thành' : 'Chưa hoàn thành',
          valueColor:
              goal.isCompleted ? AppTheme.accentEmerald : AppTheme.accentWarm,
        ),
        if (goal.dueDate != null)
          (
            icon: Icons.schedule_rounded,
            label: 'Thời hạn',
            value: AppDateUtils.formatDateTimeVn(goal.dueDate!),
            valueColor: q.color,
          ),
        if (goal.scheduledReminderTime != null)
          (
            icon: Icons.notifications_active_outlined,
            label: 'Thông báo',
            value:
                '${AppDateUtils.formatDateTimeVn(goal.scheduledReminderTime!)} (${EisenhowerGoalModel.formatRemindBeforeLabel(goal.effectiveRemindBeforeMinutes)})',
            valueColor: AppTheme.primaryDeep,
          ),
        if (goal.completedAt != null)
          (
            icon: Icons.verified_outlined,
            label: 'Hoàn thành lúc',
            value: AppDateUtils.formatDateTimeVn(goal.completedAt!),
            valueColor: AppTheme.accentEmerald,
          ),
      ],
      bodySectionTitle: 'GHI CHÚ CHI TIẾT',
      bodyText: (goal.note ?? '').trim().isEmpty
          ? 'Chưa có ghi chú chi tiết cho mục này.'
          : goal.note,
      extraActionsBuilder: (sheetCtx) => [
        if (!goal.isCompleted)
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(sheetCtx);
              widget.onToggleComplete(goal);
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
              widget.onToggleComplete(goal);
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
            _openGoalSheet(existing: goal);
          },
          icon: const Icon(Icons.edit_outlined, size: 17),
          label: const Text(
            'Chỉnh sửa',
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
            _confirmDelete(goal);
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
    final visibleQuadrants = _filterQuadrant != null
        ? <EisenhowerQuadrant>[_filterQuadrant!]
        : EisenhowerQuadrant.values;
    final completedTotal = widget.goals.where((g) => g.isCompleted).length;
    final totalGoals = widget.goals.length;
    final doneRatio = totalGoals > 0 ? completedTotal / totalGoals : 0.0;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
        // Header Card có chiều sâu ánh sáng & thanh tiến độ tổng thể
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: AppTheme.primaryBrand,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFEF4444),
                            Color(0xFFF59E0B),
                            Color(0xFF10B981),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ma Trận Eisenhower',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            '$completedTotal/$totalGoals mục hoàn thành',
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
                    const SizedBox(width: 8),
                    BouncyTap(
                      onTap: () => _openGoalSheet(
                        initialQuadrant:
                            _filterQuadrant ?? EisenhowerQuadrant.doFirst,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: AppTheme.aquaSplashGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.aquaSplashDeep
                                  .withValues(alpha: 0.30),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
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
                            SizedBox(width: 4),
                            Text(
                              'Thêm',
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
                if (totalGoals > 0) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      height: 5.5,
                      color: isDark
                          ? const Color(0xFF1A2937)
                          : const Color(0xFFE0F2FE),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: doneRatio),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, val, _) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: val,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: AppTheme.brandButtonGradient,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // Bộ lọc nhanh Q1-Q4 một tay
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _QuadrantFilterPill(
                        label: 'Tất cả ($totalGoals)',
                        color: AppTheme.primaryDeep,
                        selected: _filterQuadrant == null,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _filterQuadrant = null);
                        },
                      ),
                      const SizedBox(width: 6),
                      ...EisenhowerQuadrant.values.map((q) {
                        final count =
                            widget.goals.where((g) => g.quadrant == q).length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _QuadrantFilterPill(
                            label: '${q.code} ($count)',
                            color: q.color,
                            showDot: true,
                            selected: _filterQuadrant == q,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(
                                () => _filterQuadrant =
                                    _filterQuadrant == q ? null : q,
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
              ],
            ),
          ),
        ),

        // 4 góc phần tư chuẩn màu Đỏ - Vàng - Xanh dương - Xanh lá (ảo hóa SliverList.builder)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.builder(
            itemCount: visibleQuadrants.length,
            itemBuilder: (ctx, qIndex) {
              final q = visibleQuadrants[qIndex];
          final items = widget.goals.where((g) => g.quadrant == q).toList()
            ..sort((a, b) {
              if (a.isCompleted == b.isCompleted) return 0;
              return a.isCompleted ? 1 : -1;
            });

          return StaggeredFadeSlide(
            index: qIndex + 1,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      q.color.withValues(alpha: isDark ? 0.14 : 0.08),
                      isDark ? AppTheme.darkCardSurface : Colors.white,
                    ],
                  ),
                  border: Border.all(
                    color: q.color.withValues(alpha: isDark ? 0.36 : 0.30),
                  ),
                  boxShadow: AppTheme.cardShadows(
                    isDark: isDark,
                    tint: q.color,
                    intensity: 0.85,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [q.color, q.color.withValues(alpha: 0.45)],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: q.color,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: q.color.withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    q.code,
                                    style: AppTheme.monoStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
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
                                        q.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        '${q.actionLabel} · ${items.length} mục',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                BouncyTap(
                                  onTap: () =>
                                      _openGoalSheet(initialQuadrant: q),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: q.color.withValues(alpha: 0.13),
                                      border: Border.all(
                                        color: q.color.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add_rounded,
                                      color: q.color,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            if (items.isEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: q.color.withValues(alpha: 0.22),
                                  ),
                                  color: isDark
                                      ? AppTheme.darkSubtleSurface
                                          .withValues(alpha: 0.72)
                                      : Colors.white.withValues(alpha: 0.78),
                                ),
                                child: Text(
                                  'Chưa có nội dung ở ${q.code}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: items.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, idx) {
                                  final goal = items[idx];
                                  return Material(
                                    color: isDark
                                        ? AppTheme.darkSubtleSurface
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    child: InkWell(
                                      // Bấm phần nội dung -> Mở popup XEM CHI TIẾT (không chỉnh sửa!)
                                      onTap: () => _openGoalDetailSheet(goal),
                                      borderRadius: BorderRadius.circular(16),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 220),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: goal.isCompleted
                                                ? AppTheme.accentEmerald
                                                    .withValues(alpha: 0.35)
                                                : (isDark
                                                    ? AppTheme.darkBorder
                                                    : AppTheme.lightBorder),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // CHỈ bấm ô tròn này mới hoàn thành!
                                            AnimatedCheckToggle(
                                              isCompleted: goal.isCompleted,
                                              activeColor:
                                                  AppTheme.accentEmerald,
                                              uncheckedColor: q.color
                                                  .withValues(alpha: 0.65),
                                              onTap: () =>
                                                  widget.onToggleComplete(goal),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    goal.title,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          goal.isCompleted
                                                              ? FontWeight.w500
                                                              : FontWeight.w700,
                                                      decoration:
                                                          goal.isCompleted
                                                              ? TextDecoration
                                                                  .lineThrough
                                                              : null,
                                                      color: goal.isCompleted
                                                          ? Colors.grey.shade500
                                                          : null,
                                                    ),
                                                  ),
                                                  if ((goal.note ?? '')
                                                          .isNotEmpty ||
                                                      goal.dueDate != null) ...[
                                                    const SizedBox(height: 6),
                                                    Wrap(
                                                      spacing: 6,
                                                      runSpacing: 4,
                                                      children: [
                                                        if ((goal.note ?? '')
                                                            .isNotEmpty)
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 7,
                                                              vertical: 2.5,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: isDark
                                                                  ? const Color(
                                                                      0xFF172534)
                                                                  : const Color(
                                                                      0xFFEAF6FF),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          7),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .description_outlined,
                                                                  size: 12,
                                                                  color: Colors
                                                                      .grey
                                                                      .shade500,
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                Text(
                                                                  'Có ghi chú',
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize:
                                                                        10.5,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: isDark
                                                                        ? Colors
                                                                            .grey
                                                                            .shade300
                                                                        : Colors
                                                                            .grey
                                                                            .shade700,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        if (goal.dueDate !=
                                                            null)
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 7,
                                                              vertical: 2.5,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: q.color
                                                                  .withValues(
                                                                      alpha:
                                                                          0.12),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          7),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .schedule_rounded,
                                                                  size: 12,
                                                                  color:
                                                                      q.color,
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                Text(
                                                                  AppDateUtils
                                                                      .formatDateTimeVn(
                                                                          goal
                                                                              .dueDate!),
                                                                  style: AppTheme
                                                                      .monoStyle(
                                                                    fontSize:
                                                                        10.5,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                    color:
                                                                        q.color,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
            },
          ),
        ),
      ],
    );
  }
}

class _QuadrantFilterPill extends StatelessWidget {
  const _QuadrantFilterPill({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.showDot = false,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BouncyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7.5),
        decoration: BoxDecoration(
          color: selected
              ? color
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : const Color(0xFFEAF6FF)),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? color
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.30),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDot) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  // unslop-anything-ignore status-dot (màu mã góc phần tư Q1-Q4)
                  shape: BoxShape.circle,
                  color: selected ? Colors.white : color,
                ),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemindChip extends StatelessWidget {
  const _RemindChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? accent
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : AppTheme.lightSubtleSurface),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? accent
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: selected
                ? Colors.white
                : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
          ),
        ),
      ),
    );
  }
}
