import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/metric_model.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/premium_ui.dart';

const List<({String name, String unit, String color})> _kMetricSuggestions = [
  (name: 'Cân nặng', unit: 'kg', color: '#0EA5E9'),
  (name: 'Chiều cao', unit: 'cm', color: '#0284C7'),
  (name: 'Vòng eo', unit: 'cm', color: '#EC4899'),
  (name: 'Giờ ngủ', unit: 'giờ', color: '#38BDF8'),
  (name: 'Lượng nước uống', unit: 'lít', color: '#06B6D4'),
  (name: 'Tỷ lệ mỡ cơ thể', unit: '%', color: '#F59E0B'),
  (name: 'Nhịp tim nghỉ', unit: 'bpm', color: '#EF4444'),
  (name: 'Quãng đường chạy', unit: 'km', color: '#10B981'),
  (name: 'Thời gian học mỗi ngày', unit: 'giờ', color: '#29B6F6'),
  (name: 'Tiền tiết kiệm', unit: 'VND', color: '#10B981'),
  (name: 'Chi tiêu tháng', unit: 'VND', color: '#F97316'),
];

const List<String> _kUnitPresets = [
  'kg',
  'cm',
  'm',
  'giờ',
  'phút',
  'lít',
  'ml',
  '%',
  'km',
  'bước',
  'kcal',
  'bpm',
  'VND',
  'USD',
  'trang',
  'điểm',
  'lần',
];

const String _kOtherUnitKey = '__OTHER__';

/// Tab 3: Hồ sơ Chỉ số & Lịch sử thay đổi.
/// Hỗ trợ Chiều cao, Cân nặng, tự tính BMI, đề xuất tên/đơn vị (VND/USD/Khác),
/// giá trị ban đầu khi tạo, biểu đồ xu hướng mượt, Kho lưu trữ & Xóa vĩnh viễn.
class MetricsTab extends StatefulWidget {
  const MetricsTab({
    super.key,
    required this.selectedDate,
    required this.metrics,
    required this.allMetricLogs,
    required this.onCreateMetric,
    required this.onAddMetricLog,
    required this.onDeleteMetricLog,
    required this.onArchiveMetric,
    required this.onDeleteMetric,
  });

  final String selectedDate;
  final List<MetricModel> metrics;
  final List<MetricLogModel> allMetricLogs;

  final Future<void> Function({
    required String name,
    required String unit,
    required String colorHex,
    double? initialValue,
    required String recordedDate,
    String? initialNote,
  }) onCreateMetric;

  final Future<void> Function({
    required String metricId,
    required String metricName,
    required double value,
    required String recordedDate,
    String? note,
  }) onAddMetricLog;

  final Future<void> Function(String logId) onDeleteMetricLog;
  final Future<void> Function(String metricId, bool archived) onArchiveMetric;
  final Future<void> Function(String metricId) onDeleteMetric;

  @override
  State<MetricsTab> createState() => _MetricsTabState();
}

class _MetricsTabState extends State<MetricsTab> {
  String? _activeMetricId;

  Future<void> _confirmDeleteMetric(MetricModel m) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa vĩnh viễn chỉ số?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Chỉ số "${m.name}" và toàn bộ lịch sử đo của nó sẽ bị xóa vĩnh viễn. Bạn có thể chọn "Lưu trữ" nếu chỉ muốn ẩn tạm.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentRose),
            child: const Text('Xóa vĩnh viễn',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onDeleteMetric(m.id);
    }
  }

  void _openCreateMetricSheet() {
    final nameCtrl = TextEditingController();
    final customUnitCtrl = TextEditingController();
    final initValCtrl = TextEditingController();
    final initNoteCtrl = TextEditingController();

    String unitPreset = 'kg';
    String colorHex = '#0EA5E9';
    String recordedDate = widget.selectedDate;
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
          final accent = colorFromHex(colorHex);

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
                            Icons.monitor_weight_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Thêm chỉ số theo dõi',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800),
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
                    // unslop-anything-ignore unvirtualized-list (form tạo chỉ số với vài gợi ý cố định)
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
                                color: AppTheme.accentSky,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Đề xuất nhanh:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? const Color(0xFF7DD3FC)
                                      : const Color(0xFF0369A1),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _kMetricSuggestions.map((s) {
                              final picked = nameCtrl.text.trim().toLowerCase() ==
                                  s.name.toLowerCase();
                              final sColor = colorFromHex(s.color);
                              return InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () {
                                  setModalState(() {
                                    nameCtrl.text = s.name;
                                    unitPreset = _kUnitPresets.contains(s.unit)
                                        ? s.unit
                                        : _kOtherUnitKey;
                                    if (unitPreset == _kOtherUnitKey) {
                                      customUnitCtrl.text = s.unit;
                                    }
                                    colorHex = s.color;
                                    errorMsg = null;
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
                                        '${s.name} (${s.unit})',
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

                          TextField(
                            controller: nameCtrl,
                            maxLength: 60,
                            onChanged: (_) =>
                                setModalState(() => errorMsg = null),
                            decoration: const InputDecoration(
                              labelText: 'Tên chỉ số *',
                              hintText: 'VD: Cân nặng, Tiền tiết kiệm, GPA...',
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Chọn đơn vị (có VND, USD & Khác)
                          Text(
                            'Đơn vị đo *',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              ..._kUnitPresets.map((u) {
                                final active = unitPreset == u;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () =>
                                      setModalState(() => unitPreset = u),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? accent
                                          : (isDark
                                              ? AppTheme.darkSubtleSurface
                                              : const Color(0xFFEAF6FF)),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      u,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: active ? Colors.white : null,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => setModalState(
                                    () => unitPreset = _kOtherUnitKey),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: unitPreset == _kOtherUnitKey
                                        ? accent
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: unitPreset == _kOtherUnitKey
                                          ? accent
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                  child: Text(
                                    '+ Khác',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: unitPreset == _kOtherUnitKey
                                          ? Colors.white
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (unitPreset == _kOtherUnitKey) ...[
                            const SizedBox(height: 10),
                            TextField(
                              controller: customUnitCtrl,
                              maxLength: 20,
                              decoration: const InputDecoration(
                                labelText: 'Nhập đơn vị khác *',
                                hintText: 'VD: điểm, triệu, cal...',
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),

                          // Giá trị ban đầu + Ngày ghi nhận
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: initValCtrl,
                                  maxLength: 15,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Giá trị hiện tại',
                                    hintText: 'VD: 64.5',
                                    counterText: '',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final picked = await showCuteDatePicker(
                                      context: ctx,
                                      initialDate: AppDateUtils.parseIsoDate(
                                          recordedDate),
                                      firstDate: DateTime(2015),
                                      lastDate: DateTime(2100),
                                      helpText: 'Chọn ngày ghi nhận chỉ số',
                                    );
                                    if (picked != null) {
                                      setModalState(() => recordedDate =
                                          AppDateUtils.toIsoDate(picked));
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 15,
                                  ),
                                  label: Text(
                                    AppDateUtils.formatVn(recordedDate),
                                    style: AppTheme.monoStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: initNoteCtrl,
                            maxLength: 160,
                            decoration: const InputDecoration(
                              labelText: 'Ghi chú khởi điểm (tùy chọn)',
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 14),
                          ColorPickerRow(
                            selectedHex: colorHex,
                            label: 'Màu sắc hiển thị:',
                            onChanged: (hex) =>
                                setModalState(() => colorHex = hex),
                          ),

                          if (errorMsg != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              errorMsg!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accentRose,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),

                          FilledButton.icon(
                            onPressed: saving
                                ? null
                                : () async {
                                    final finalName = nameCtrl.text.trim();
                                    final finalUnit =
                                        (unitPreset == _kOtherUnitKey
                                                ? customUnitCtrl.text
                                                : unitPreset)
                                            .trim();
                                    if (finalName.isEmpty) {
                                      setModalState(() => errorMsg =
                                          'Vui lòng nhập tên chỉ số.');
                                      return;
                                    }
                                    if (finalUnit.isEmpty) {
                                      setModalState(() => errorMsg =
                                          'Vui lòng nhập đơn vị đo.');
                                      return;
                                    }
                                    double? parsedInit;
                                    if (initValCtrl.text.trim().isNotEmpty) {
                                      parsedInit = double.tryParse(initValCtrl
                                          .text
                                          .trim()
                                          .replaceAll(',', '.'));
                                      if (parsedInit == null) {
                                        setModalState(() => errorMsg =
                                            'Giá trị ban đầu phải là số hợp lệ.');
                                        return;
                                      }
                                    }

                                    setModalState(() {
                                      saving = true;
                                      errorMsg = null;
                                    });
                                    try {
                                      await widget.onCreateMetric(
                                        name: finalName,
                                        unit: finalUnit,
                                        colorHex: colorHex,
                                        initialValue: parsedInit,
                                        recordedDate: recordedDate,
                                        initialNote: initNoteCtrl.text.trim(),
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
                            icon: const Icon(Icons.check_rounded,
                                color: Colors.white),
                            label: Text(
                              saving ? 'Đang tạo...' : 'Tạo chỉ số',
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

  void _openAddLogSheet(MetricModel metric) {
    final valCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String recDate = widget.selectedDate;
    String? errorMsg;
    bool saving = false;
    final accent = colorFromHex(metric.colorHex);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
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
                Text(
                  'Cập nhật ${metric.name} (${metric.unit})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: valCtrl,
                  autofocus: true,
                  maxLength: 15,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Giá trị mới (${metric.unit}) *',
                    hintText: 'Nhập số đo...',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCuteDatePicker(
                      context: ctx,
                      initialDate: AppDateUtils.parseIsoDate(recDate),
                      firstDate: DateTime(2015),
                      lastDate: DateTime(2100),
                      helpText: 'Chọn ngày đo chỉ số',
                    );
                    if (picked != null) {
                      setModalState(
                          () => recDate = AppDateUtils.toIsoDate(picked));
                    }
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    'Ngày đo: ${AppDateUtils.formatVn(recDate)}',
                    style: AppTheme.monoStyle(fontSize: 12.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  maxLength: 160,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú (tùy chọn)',
                    counterText: '',
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentRose,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: saving
                      ? null
                      : () async {
                          final parsed = double.tryParse(
                              valCtrl.text.trim().replaceAll(',', '.'));
                          if (parsed == null) {
                            setModalState(() =>
                                errorMsg = 'Vui lòng nhập giá trị số hợp lệ.');
                            return;
                          }
                          setModalState(() {
                            saving = true;
                            errorMsg = null;
                          });
                          try {
                            await widget.onAddMetricLog(
                              metricId: metric.id,
                              metricName: metric.name,
                              value: parsed,
                              recordedDate: recDate,
                              note: noteCtrl.text.trim(),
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
                  icon: const Icon(Icons.save_rounded, color: Colors.white),
                  label: Text(
                    saving ? 'Đang lưu...' : 'Lưu mốc đo',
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
      ),
    );
  }

  void _openArchiveSheet(List<MetricWithLogs> archived) {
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
                  const Icon(
                    Icons.archive_rounded,
                    color: AppTheme.accentSky,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Chỉ số đã lưu trữ',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
              child: archived.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'Chưa có chỉ số nào trong kho lưu trữ.',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade500),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: archived.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final item = archived[i];
                        final color = colorFromHex(item.metric.colorHex);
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
                                  // unslop-anything-ignore status-dot (chú giải màu chỉ số)
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.metric.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      item.latestValue != null
                                          ? '${MetricWithLogs.formatValue(item.latestValue!, item.metric.unit)} ${item.metric.unit} · ${item.logs.length} mốc đo'
                                          : '${item.logs.length} mốc đo',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: () async {
                                  await widget.onArchiveMetric(
                                      item.metric.id, false);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.accentSky,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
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
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await _confirmDeleteMetric(item.metric);
                                },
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
        ),
      ),
    );
  }

  void _openMetricDetailSheet(MetricWithLogs item) {
    FocusManager.instance.primaryFocus?.unfocus();
    final accent = colorFromHex(item.metric.colorHex);
    double? minV;
    double? maxV;
    if (item.logs.isNotEmpty) {
      minV = item.logs.map((e) => e.value).reduce(math.min);
      maxV = item.logs.map((e) => e.value).reduce(math.max);
    }

    showDetailInfoSheet(
      context,
      headerTitle: 'Chi tiết chỉ số',
      headerIcon: Icons.monitor_weight_rounded,
      accent: accent,
      badgeText: 'Đơn vị: ${item.metric.unit}',
      mainTitle: item.metric.name,
      metaRows: [
        (
          icon: Icons.speed_rounded,
          label: 'Giá trị mới nhất',
          value: item.latestValue != null
              ? '${MetricWithLogs.formatValue(item.latestValue!, item.metric.unit)} ${item.metric.unit}'
              : 'Chưa có số đo',
          valueColor: accent,
        ),
        if (item.latestDate != null)
          (
            icon: Icons.calendar_today_rounded,
            label: 'Ngày đo gần nhất',
            value: AppDateUtils.formatVn(item.latestDate!),
            valueColor: null,
          ),
        (
          icon: Icons.history_rounded,
          label: 'Tổng số lần đo',
          value: '${item.logs.length} mốc đo',
          valueColor: null,
        ),
        if (minV != null && maxV != null)
          (
            icon: Icons.show_chart_rounded,
            label: 'Biên độ thấp – cao',
            value:
                '${MetricWithLogs.formatValue(minV, item.metric.unit)} → ${MetricWithLogs.formatValue(maxV, item.metric.unit)} ${item.metric.unit}',
            valueColor: null,
          ),
      ],
    );
  }

  void _openMetricLogDetailSheet(
    MetricWithLogs item,
    MetricLogModel log,
    double? diff,
  ) {
    FocusManager.instance.primaryFocus?.unfocus();
    final accent = colorFromHex(item.metric.colorHex);
    showDetailInfoSheet(
      context,
      headerTitle: 'Chi tiết mốc đo',
      headerIcon: Icons.analytics_outlined,
      accent: accent,
      badgeText: item.metric.name,
      mainTitle:
          '${MetricWithLogs.formatValue(log.value, item.metric.unit)} ${item.metric.unit}',
      metaRows: [
        (
          icon: Icons.calendar_today_rounded,
          label: 'Ngày ghi nhận',
          value: AppDateUtils.formatVn(log.recordedDate),
          valueColor: accent,
        ),
        if (diff != null && diff != 0)
          (
            icon: diff > 0
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            label: 'Biến động',
            value: diff > 0
                ? '+${MetricWithLogs.formatValue(diff, item.metric.unit)} ${item.metric.unit}'
                : '${MetricWithLogs.formatValue(diff, item.metric.unit)} ${item.metric.unit}',
            valueColor:
                diff < 0 ? AppTheme.accentEmerald : AppTheme.accentWarm,
          ),
      ],
      bodySectionTitle: 'GHI CHÚ',
      bodyText: (log.note ?? '').trim().isEmpty
          ? 'Không có ghi chú cho mốc đo này.'
          : log.note,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeList = widget.metrics
        .where((m) => !m.isArchived)
        .map((m) =>
            MetricWithLogs.compute(metric: m, allLogs: widget.allMetricLogs))
        .toList();
    final archivedList = widget.metrics
        .where((m) => m.isArchived)
        .map((m) =>
            MetricWithLogs.compute(metric: m, allLogs: widget.allMetricLogs))
        .toList();

    MetricWithLogs? activeMetric;
    if (activeList.isNotEmpty) {
      activeMetric = activeList.firstWhere(
        (m) => m.metric.id == _activeMetricId,
        orElse: () => activeList.first,
      );
    }

    // Tự tìm Cân nặng & Chiều cao để tính BMI
    MetricWithLogs? weightMetric;
    MetricWithLogs? heightMetric;
    for (final m in activeList) {
      final lowerName = m.metric.name.toLowerCase();
      final lowerUnit = m.metric.unit.toLowerCase();
      if (weightMetric == null &&
          (lowerName.contains('cân nặng') || lowerUnit == 'kg')) {
        weightMetric = m;
      }
      if (heightMetric == null &&
          (lowerName.contains('chiều cao') ||
              lowerUnit == 'cm' ||
              lowerUnit == 'm')) {
        heightMetric = m;
      }
    }
    final bmiInfo = BmiInfo.compute(
      weightKg: weightMetric?.latestValue,
      heightCm: heightMetric?.latestValue,
      heightUnit: heightMetric?.metric.unit,
    );

    final activeAccent = activeMetric != null
        ? colorFromHex(activeMetric.metric.colorHex)
        : AppTheme.accentSky;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Header Card + Thanh phổ BMI trực quan
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: AppTheme.accentTeal,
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
                        gradient: AppTheme.emeraldGradient,
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppTheme.accentEmerald.withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.monitor_weight_rounded,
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
                            'Hồ sơ Chỉ số',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            'Chỉ số cá nhân',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openArchiveSheet(archivedList),
                      tooltip: 'Chỉ số đã lưu trữ',
                      icon: Badge(
                        isLabelVisible: archivedList.isNotEmpty,
                        label: Text('${archivedList.length}'),
                        child: const Icon(Icons.archive_outlined, size: 20),
                      ),
                    ),
                    BouncyTap(
                      onTap: _openCreateMetricSheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8.5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: AppTheme.emeraldGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentEmerald
                                  .withValues(alpha: 0.28),
                              blurRadius: 10,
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

                if (bmiInfo != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        colors: [
                          bmiInfo.color.withValues(alpha: isDark ? 0.18 : 0.10),
                          AppTheme.accentSky
                              .withValues(alpha: isDark ? 0.10 : 0.05),
                        ],
                      ),
                      border: Border.all(
                        color: bmiInfo.color.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: bmiInfo.color.withValues(alpha: 0.14),
                              ),
                              child: Icon(
                                Icons.favorite_rounded,
                                color: bmiInfo.color,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        'Chỉ số BMI:',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${bmiInfo.bmi}',
                                        style: AppTheme.monoStyle(
                                          fontSize: 18.5,
                                          fontWeight: FontWeight.w800,
                                          color: bmiInfo.color,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: bmiInfo.color,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                        child: Text(
                                          bmiInfo.label,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tự tính từ ${weightMetric!.latestValue} ${weightMetric.metric.unit} & ${heightMetric!.latestValue} ${heightMetric.metric.unit}',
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
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final norm =
                                ((bmiInfo.bmi - 15.0) / 15.0).clamp(0.03, 0.97);
                            final markerX = constraints.maxWidth * norm;
                            return Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.centerLeft,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: SizedBox(
                                    height: 6,
                                    child: Row(
                                      children: const [
                                        Expanded(
                                          flex: 23,
                                          child: ColoredBox(
                                            color: Color(0xFF0EA5E9),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 30,
                                          child: ColoredBox(
                                            color: Color(0xFF10B981),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 14,
                                          child: ColoredBox(
                                            color: Color(0xFFF59E0B),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 33,
                                          child: ColoredBox(
                                            color: Color(0xFFE11D48),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 450),
                                  curve: Curves.easeOutCubic,
                                  left: (markerX - 6).clamp(
                                    0.0,
                                    math.max(0.0, constraints.maxWidth - 12),
                                  ),
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: bmiInfo.color,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Lưới thẻ chỉ số chạm để chọn (menu 3 chấm có thêm Xem chi tiết)
        if (activeList.isEmpty)
          DepthCard(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Chưa có chỉ số nào. Bấm "Thêm" để theo dõi Cân nặng, Chiều cao, Tiền tiết kiệm (VND/USD) hoặc bất kỳ chỉ số nào!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
          )
        else ...[
          StaggeredFadeSlide(
            index: 1,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeList.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.38,
              ),
              itemBuilder: (context, idx) {
                final item = activeList[idx];
                final isSelected = activeMetric?.metric.id == item.metric.id;
                final accent = colorFromHex(item.metric.colorHex);

                return BouncyTap(
                  scaleDown: 0.96,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _activeMetricId = item.metric.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: isDark ? AppTheme.darkCardSurface : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? accent
                            : accent.withValues(alpha: 0.25),
                        width: isSelected ? 2 : 1,
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent.withValues(
                            alpha: isSelected
                                ? (isDark ? 0.20 : 0.12)
                                : (isDark ? 0.08 : 0.04),
                          ),
                          isDark ? AppTheme.darkCardSurface : Colors.white,
                        ],
                      ),
                      boxShadow: AppTheme.cardShadows(
                        isDark: isDark,
                        tint: isSelected ? accent : null,
                        intensity: isSelected ? 1.1 : 0.75,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(21),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 3.5,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [accent, accent.withValues(alpha: 0.4)],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.metric.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        padding: EdgeInsets.zero,
                                        iconSize: 17,
                                        icon: Icon(
                                          Icons.more_vert_rounded,
                                          color: Colors.grey.shade500,
                                        ),
                                        onSelected: (val) {
                                          if (val == 'view') {
                                            _openMetricDetailSheet(item);
                                          } else if (val == 'archive') {
                                            widget.onArchiveMetric(
                                              item.metric.id,
                                              true,
                                            );
                                          } else if (val == 'delete') {
                                            _confirmDeleteMetric(item.metric);
                                          }
                                        },
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(
                                            value: 'view',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.visibility_outlined,
                                                  size: 17,
                                                ),
                                                SizedBox(width: 8),
                                                Text('Xem chi tiết'),
                                              ],
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'archive',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.archive_outlined,
                                                  size: 17,
                                                ),
                                                SizedBox(width: 8),
                                                Text('Lưu trữ'),
                                              ],
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.delete_outline_rounded,
                                                  size: 17,
                                                  color: AppTheme.accentCoral,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Xóa vĩnh viễn',
                                                  style: TextStyle(
                                                    color: AppTheme.accentCoral,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.latestValue != null
                                              ? MetricWithLogs.formatValue(
                                                  item.latestValue!,
                                                  item.metric.unit,
                                                )
                                              : '--',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTheme.monoStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: accent,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item.metric.unit,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        item.latestDate != null
                                            ? AppDateUtils.formatVn(
                                                item.latestDate!,
                                              )
                                            : 'Chưa đo',
                                        style: AppTheme.monoStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                      if (item.delta != null && item.delta != 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: (item.delta! < 0
                                                    ? AppTheme.accentEmerald
                                                    : AppTheme.accentAmber)
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            item.delta! > 0
                                                ? '+${MetricWithLogs.formatValue(item.delta!, item.metric.unit)}'
                                                : MetricWithLogs.formatValue(
                                                    item.delta!,
                                                    item.metric.unit,
                                                  ),
                                            style: AppTheme.monoStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w800,
                                              color: item.delta! < 0
                                                  ? AppTheme.accentEmerald
                                                  : AppTheme.accentAmber,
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
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Chi tiết biểu đồ + Lịch sử của chỉ số đang chọn (có nút Xem chi tiết chỉ số & chạm dòng xem ghi chú đầy đủ)
          if (activeMetric != null)
            StaggeredFadeSlide(
              index: 2,
              child: DepthCard(
                accentGlow: activeAccent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: activeAccent,
                            // unslop-anything-ignore status-dot (chấm chú giải màu biểu đồ)
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _openMetricDetailSheet(activeMetric!),
                            child: Text(
                              '${activeMetric.metric.name} (${activeMetric.metric.unit})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _openMetricDetailSheet(activeMetric!),
                          tooltip: 'Xem chi tiết chỉ số',
                          icon: Icon(
                            Icons.visibility_outlined,
                            size: 19,
                            color: activeAccent,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        BouncyTap(
                          onTap: () => _openAddLogSheet(activeMetric!.metric),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: activeAccent,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: activeAccent.withValues(alpha: 0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  size: 15,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Cập nhật',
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

                    if (activeMetric.logs.length < 2)
                      Container(
                        height: 130,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(16),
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
                        child: Text(
                          'Ghi nhận ít nhất 2 mốc đo để vẽ biểu đồ xu hướng thay đổi của ${activeMetric.metric.name}.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 185,
                        padding: const EdgeInsets.fromLTRB(10, 14, 14, 10),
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
                        child: _MetricTrendChart(
                          key: ValueKey(
                            '${activeMetric.metric.id}_${activeMetric.logs.length}',
                          ),
                          logsChronological:
                              activeMetric.logs.reversed.toList(),
                          unit: activeMetric.metric.unit,
                          accent: activeAccent,
                          isDark: isDark,
                        ),
                      ),

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 16,
                          color: activeAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Lịch sử thay đổi (${activeMetric.logs.length} mốc)',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (activeMetric.logs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Chưa có bản ghi lịch sử nào.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 280),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: activeMetric.logs.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, idx) {
                            final log = activeMetric!.logs[idx];
                            final prev = idx + 1 < activeMetric.logs.length
                                ? activeMetric.logs[idx + 1]
                                : null;
                            final diff = prev != null
                                ? double.parse(
                                    (log.value - prev.value).toStringAsFixed(2),
                                  )
                                : null;

                            return InkWell(
                              borderRadius: BorderRadius.circular(15),
                              onTap: () => _openMetricLogDetailSheet(
                                activeMetric!,
                                log,
                                diff,
                              ),
                              child: Container(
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
                                    color: isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Text(
                                                '${MetricWithLogs.formatValue(log.value, activeMetric.metric.unit)} ${activeMetric.metric.unit}',
                                                style: AppTheme.monoStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              Text(
                                                AppDateUtils.formatVn(
                                                  log.recordedDate,
                                                ),
                                                style: AppTheme.monoStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: activeAccent,
                                                ),
                                              ),
                                              if (diff != null && diff != 0)
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: (diff < 0
                                                            ? AppTheme
                                                                .accentEmerald
                                                            : AppTheme
                                                                .accentAmber)
                                                        .withValues(
                                                            alpha: 0.14),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    diff > 0
                                                        ? '+${MetricWithLogs.formatValue(diff, activeMetric.metric.unit)}'
                                                        : MetricWithLogs
                                                            .formatValue(
                                                            diff,
                                                            activeMetric
                                                                .metric.unit,
                                                          ),
                                                    style: AppTheme.monoStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: diff < 0
                                                          ? AppTheme
                                                              .accentEmerald
                                                          : AppTheme
                                                              .accentAmber,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          if ((log.note ?? '').isNotEmpty) ...[
                                            const SizedBox(height: 3),
                                            Text(
                                              log.note!,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          widget.onDeleteMetricLog(log.id),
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
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _MetricTrendChart extends StatelessWidget {
  const _MetricTrendChart({
    super.key,
    required this.logsChronological,
    required this.unit,
    required this.accent,
    required this.isDark,
  });

  final List<MetricLogModel> logsChronological;
  final String unit;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final values = logsChronological.map((l) => l.value).toList();
    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final firstDate = AppDateUtils.formatVn(
      logsChronological.first.recordedDate,
    ).substring(0, 5);
    final lastDate = AppDateUtils.formatVn(
      logsChronological.last.recordedDate,
    ).substring(0, 5);

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MetricWithLogs.formatValue(maxVal, unit),
                    style: AppTheme.monoStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    MetricWithLogs.formatValue(minVal, unit),
                    style: AppTheme.monoStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 620),
                  curve: Curves.easeOutCubic,
                  builder: (context, reveal, _) {
                    return CustomPaint(
                      size: Size.infinite,
                      painter: _AreaLinePainter(
                        values: values,
                        accent: accent,
                        reveal: reveal,
                        gridColor: isDark
                            ? Colors.white.withValues(alpha: 0.07)
                            : Colors.black.withValues(alpha: 0.06),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 42),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                firstDate,
                style: AppTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
              ),
              Text(
                '${logsChronological.length} điểm đo',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
              Text(
                lastDate,
                style: AppTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AreaLinePainter extends CustomPainter {
  _AreaLinePainter({
    required this.values,
    required this.accent,
    required this.gridColor,
    required this.reveal,
  });

  final List<double> values;
  final Color accent;
  final Color gridColor;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) return;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < 1e-9 ? 1.0 : (maxV - minV);
    const padY = 10.0;
    final usableH = math.max(1.0, size.height - padY * 2);

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final norm = (values[i] - minV) / span;
      final y = size.height - padY - norm * usableH;
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(-8, -8, (size.width + 16) * reveal, size.height + 16),
    );

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accent.withValues(alpha: 0.34),
          accent.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    // Đường hào quang mềm phía dưới nét chính
    final glowPaint = Paint()
      ..color = accent.withValues(alpha: 0.25)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, glowPaint);

    final strokePaint = Paint()
      ..color = accent
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    final dotFill = Paint()..color = accent;
    final dotRing = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      if (i == points.length - 1) {
        final haloPaint = Paint()
          ..color = accent.withValues(alpha: 0.24)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(p, 9.5, haloPaint);
      }
      canvas.drawCircle(p, 4.2, dotFill);
      canvas.drawCircle(p, 4.2, dotRing);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AreaLinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.accent != accent ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.reveal != reveal;
  }
}
