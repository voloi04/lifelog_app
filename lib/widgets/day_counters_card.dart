import 'package:material_ui/material_ui.dart';

import '../core/constants/visual_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/day_counter_model.dart';
import '../services/notification_service.dart';
import 'color_picker_row.dart';
import 'cute_date_time_picker.dart';
import 'premium_ui.dart';

const List<({String title, CounterMode mode, String color})>
    _kCounterSuggestions = [
  (title: 'Đếm ngược tốt nghiệp', mode: CounterMode.until, color: '#F59E0B'),
  (
    title: 'Ngày bắt đầu học FullStack',
    mode: CounterMode.since,
    color: '#0284C7',
  ),
  (title: 'Kỳ thi TOEIC / IELTS', mode: CounterMode.until, color: '#EC4899'),
  (title: 'Chuỗi sống kỷ luật', mode: CounterMode.since, color: '#10B981'),
  (title: 'Chuyến du lịch tiếp theo', mode: CounterMode.until, color: '#29B6F6'),
];

/// Phần 5: Đếm ngược (UNTIL) & Đếm ngày trôi qua (SINCE).
/// Hỗ trợ 16 màu rực rỡ, gợi ý nhanh, Lưu trữ (Archive), Khôi phục & Xóa vĩnh viễn.
class DayCountersCard extends StatelessWidget {
  const DayCountersCard({
    super.key,
    required this.counters,
    required this.countersStream,
    required this.onCreateCounter,
    required this.onArchiveCounter,
    required this.onDeleteCounter,
  });

  final List<DayCounterModel> counters;
  final Stream<List<DayCounterModel>> countersStream;
  final Future<void> Function({
    required String title,
    required String referenceDate,
    required CounterMode mode,
    required String colorHex,
    String? iconKey,
  }) onCreateCounter;
  final Future<void> Function(String counterId, bool archived) onArchiveCounter;
  final Future<void> Function(String counterId) onDeleteCounter;

  Future<void> _confirmDelete(BuildContext context, DayCounterModel c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa vĩnh viễn cột mốc?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Cột mốc "${c.title}" sẽ bị xóa vĩnh viễn.',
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
      await onDeleteCounter(c.id);
    }
  }

  void _openCreateSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    String refDate = AppDateUtils.todayIso();
    CounterMode mode = CounterMode.until;
    String colorHex = '#29B6F6';
    String iconKey = 'star';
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
          final iconPreset = VisualIcons.resolve(
            iconKey: iconKey,
            defaultKey: 'star',
          );

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.88,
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
                        VisualIconBadge(
                          preset: iconPreset,
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Thêm cột mốc đếm ngày',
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
                    // unslop-anything-ignore unvirtualized-list (form tạo mốc đếm ngày cố định)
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
                                color: AppTheme.primaryDeep,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Gợi ý nhanh:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppTheme.babyBlueMid
                                      : AppTheme.primaryDeep,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _kCounterSuggestions.map((s) {
                              final sColor = colorFromHex(s.color);
                              return InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () {
                                  setModalState(() {
                                    titleCtrl.text = s.title;
                                    mode = s.mode;
                                    colorHex = s.color;
                                    iconKey = VisualIcons.resolve(
                                      fallbackText: s.title,
                                      defaultKey: 'star',
                                    ).key;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppTheme.darkSubtleSurface
                                        : AppTheme.lightSubtleSurface,
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: isDark
                                          ? AppTheme.darkBorder
                                          : AppTheme.lightBorder,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: sColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        s.title,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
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
                            controller: titleCtrl,
                            maxLength: 80,
                            onChanged: (_) => setModalState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Tên cột mốc *',
                              hintText: 'VD: Đếm ngược tốt nghiệp...',
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Chế độ Đếm ngược / Đã trôi qua
                          Row(
                            children: [
                              Expanded(
                                child: _ModeChoiceButton(
                                  icon: Icons.hourglass_bottom_rounded,
                                  label: 'Đếm ngược',
                                  selected: mode == CounterMode.until,
                                  accent: accent,
                                  onTap: () => setModalState(
                                      () => mode = CounterMode.until),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _ModeChoiceButton(
                                  icon: Icons.history_rounded,
                                  label: 'Đã trôi qua',
                                  selected: mode == CounterMode.since,
                                  accent: accent,
                                  onTap: () => setModalState(
                                      () => mode = CounterMode.since),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Chọn ngày mốc
                          OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showCuteDatePicker(
                                context: ctx,
                                initialDate: AppDateUtils.parseIsoDate(refDate),
                                firstDate: DateTime(1970),
                                lastDate: DateTime(2100),
                                helpText: 'Chọn mốc ngày đếm',
                              );
                              if (picked != null) {
                                setModalState(() =>
                                    refDate = AppDateUtils.toIsoDate(picked));
                                if (mode == CounterMode.until && ctx.mounted) {
                                  await NotificationService.instance
                                      .ensurePermissionForTimedFeature(
                                    ctx,
                                    featureName: 'Đếm ngược ngày',
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.event_rounded, size: 18),
                            label: Text(
                              'Ngày mốc: ${AppDateUtils.formatVn(refDate)}',
                              style: AppTheme.monoStyle(fontSize: 13),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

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
                            selectedKey: iconKey,
                            onSelected: (preset) => setModalState(() {
                              iconKey = preset.key;
                            }),
                          ),
                          const SizedBox(height: 14),

                          ColorPickerRow(
                            selectedHex: colorHex,
                            label: 'Chọn màu sắc cho thẻ mốc:',
                            onChanged: (hex) =>
                                setModalState(() => colorHex = hex),
                          ),
                          const SizedBox(height: 22),

                          FilledButton.icon(
                            onPressed: saving || titleCtrl.text.trim().isEmpty
                                ? null
                                : () async {
                                    setModalState(() => saving = true);
                                    try {
                                      await onCreateCounter(
                                        title: titleCtrl.text.trim(),
                                        referenceDate: refDate,
                                        mode: mode,
                                        colorHex: colorHex,
                                        iconKey: iconKey,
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
                              saving ? 'Đang lưu...' : 'Lưu cột mốc',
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

  void _openArchiveSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.62,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollCtrl) => Container(
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: StreamBuilder<List<DayCounterModel>>(
            stream: countersStream,
            initialData: counters,
            builder: (ctx, snap) {
              final archived = (snap.data ?? const <DayCounterModel>[])
                  .where((c) => c.isArchived)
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
                          color: AppTheme.accentAmber,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Mốc đếm ngày đã lưu trữ',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Khôi phục lại lên Tổng quan hoặc xóa vĩnh viễn',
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
                              'Chưa có cột mốc nào trong kho lưu trữ.',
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
                              final c = archived[i];
                              final accent = colorFromHex(c.colorHex);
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
                                        color: accent,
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
                                            c.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${c.mode.label}: ${c.displayDays} ngày · Mốc ${AppDateUtils.formatVn(c.referenceDate)}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    FilledButton.icon(
                                      onPressed: () =>
                                          onArchiveCounter(c.id, false),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppTheme.accentAmber,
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
                                      onPressed: () => _confirmDelete(ctx, c),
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

  void _openCounterDetail(BuildContext context, DayCounterModel c) {
    final accent = colorFromHex(c.colorHex);
    final isSince = c.mode == CounterMode.since;
    final daySummary = c.rawDiff == 0
        ? 'Hôm nay là ngày mốc!'
        : (isSince
            ? '${c.displayDays} ngày đã trôi qua'
            : '${c.displayDays} ngày còn lại');

    showDetailInfoSheet(
      context,
      headerTitle: 'Chi tiết cột mốc đếm ngày',
      headerIcon:
          isSince ? Icons.history_rounded : Icons.hourglass_bottom_rounded,
      accent: accent,
      badgeText: c.mode.label,
      mainTitle: c.title,
      metaRows: [
        (
          icon: Icons.label_outline_rounded,
          label: 'Chế độ',
          value: c.mode.label,
          valueColor: accent,
        ),
        (
          icon: Icons.event_rounded,
          label: 'Mốc thời gian',
          value: AppDateUtils.formatVn(c.referenceDate),
          valueColor: null,
        ),
        (
          icon: Icons.timelapse_rounded,
          label: 'Thời gian',
          value: daySummary,
          valueColor: accent,
        ),
      ],
      extraActionsBuilder: (sheetCtx) => [
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            onArchiveCounter(c.id, true);
          },
          icon: const Icon(Icons.archive_outlined, size: 17),
          label: const Text(
            'Lưu trữ',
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
            _confirmDelete(context, c);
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
    final activeCounters = counters.where((c) => !c.isArchived).toList();
    final archivedCount = counters.where((c) => c.isArchived).length;

    return DepthCard(
      accentGlow: const Color(0xFFF59E0B),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header gọn sạch (đã bỏ dòng phụ bị khuất chữ)
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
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
                  Icons.hourglass_top_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'Đếm ngày',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _openArchiveSheet(context),
                tooltip: 'Mốc đã lưu trữ',
                icon: Badge(
                  isLabelVisible: archivedCount > 0,
                  label: Text('$archivedCount'),
                  child: const Icon(Icons.archive_outlined, size: 20),
                ),
              ),
              BouncyTap(
                onTap: () => _openCreateSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8.5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 8,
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
                        'Thêm mốc',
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

          if (activeCounters.isEmpty)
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
                    Icons.hourglass_empty_rounded,
                    size: 26,
                    color: AppTheme.accentWarm.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Chưa có cột mốc nào. Bấm "Thêm mốc" để bắt đầu đếm ngày!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.separated(
                primary: false,
                shrinkWrap: true,
                physics: activeCounters.length <= 4
                    ? const NeverScrollableScrollPhysics()
                    : const ClampingScrollPhysics(),
                itemCount: activeCounters.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final c = activeCounters[index];
                  final accent = colorFromHex(c.colorHex);
                  final isSince = c.mode == CounterMode.since;
                  final iconPreset = VisualIcons.resolve(
                    iconKey: c.iconKey,
                    fallbackText: c.title,
                    defaultKey: isSince ? 'flag' : 'star',
                  );
                  final dayUnitLabel = c.rawDiff == 0
                      ? 'Hôm nay'
                      : (isSince ? 'ngày đã qua' : 'ngày còn lại');

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: accent.withValues(alpha: isDark ? 0.4 : 0.30),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accent.withValues(alpha: isDark ? 0.17 : 0.10),
                            isDark ? AppTheme.darkCardSurface : Colors.white,
                          ],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: 68,
                            bottom: -16,
                            child: IgnorePointer(
                              child: Icon(
                                iconPreset.icon,
                                size: 68,
                                color: accent.withValues(
                                  alpha: isDark ? 0.09 : 0.07,
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _openCounterDetail(context, c),
                            child: Column(
                              children: [
                                Container(
                                  height: 3.5,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        accent,
                                        accent.withValues(alpha: 0.35),
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      VisualIconBadge(
                                        preset: iconPreset,
                                        size: 42,
                                        overrideColor: accent,
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Text(
                                          c.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            height: 1.3,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          AnimatedCountText(
                                            value: c.displayDays,
                                            style: AppTheme.monoStyle(
                                              fontSize: 26,
                                              fontWeight: FontWeight.w800,
                                              color: accent,
                                              height: 1.05,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            dayUnitLabel,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: accent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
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

class _ModeChoiceButton extends StatelessWidget {
  const _ModeChoiceButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: isDark ? 0.24 : 0.14)
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : AppTheme.lightSubtleSurface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? accent
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? accent : Colors.grey.shade500,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: selected ? accent : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
