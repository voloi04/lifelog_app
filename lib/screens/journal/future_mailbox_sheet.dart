import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/future_letter_model.dart';
import '../../models/permanent_note_model.dart';
import '../../models/social_model.dart';
import '../../services/notification_service.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/media_attachment_widgets.dart';
import '../../widgets/premium_ui.dart';
import '../../widgets/rich_text_editor.dart';

/// Mở trình soạn thảo viết mới hoặc chỉnh sửa (chỉ khi còn trong hạn sửa) Thư gửi Tương lai.
/// Hỗ trợ đính kèm Ảnh / Chụp ảnh / Video (tùy chọn).
Future<void> showFutureLetterComposerSheet(
  BuildContext context, {
  FutureLetterModel? existing,
  Future<Uint8List?> Function(String mediaId)? loadLetterMediaBytes,
  required Future<void> Function({
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  }) onCreateLetter,
  required Future<void> Function({
    required FutureLetterModel existing,
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment>? mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
    List<String> removedMediaIds,
  }) onUpdateLetter,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final isEdit = existing != null;
  final now = DateTime.now();
  final todayOnly = DateTime(now.year, now.month, now.day);
  final minDeliver = todayOnly.add(const Duration(days: 1));
  final defaultDeliver = isEdit
      ? AppDateUtils.parseIsoDate(existing.deliverDate)
      : DateTime(now.year + 1, now.month, now.day);

  // Khi chỉnh sửa thư đã gửi: KHÔNG cho rút ngắn ngày nhận sớm hơn ngày nhận gốc!
  final effectiveMinDeliver = (isEdit && defaultDeliver.isAfter(minDeliver))
      ? defaultDeliver
      : minDeliver;

  final titleCtrl = WysiwygRichTextController(
    richText: existing?.title,
    accent: AppTheme.accentPink,
  );
  final contentCtrl = WysiwygRichTextController(
    richText: existing?.content,
    accent: AppTheme.accentPink,
  );
  final titleFocus = FocusNode();
  final contentFocus = FocusNode();
  bool editingTitle = true;
  DateTime deliverDt = defaultDeliver.isBefore(effectiveMinDeliver)
      ? effectiveMinDeliver
      : defaultDeliver;
  final mediaItems = <NoteMediaAttachment>[
    if (existing != null) ...existing.mediaItems,
  ];
  final stagedMediaBytes = <String, Uint8List>{};
  final removedMediaIds = <String>[];
  bool saving = false;

  final baseWrittenDay = isEdit
      ? AppDateUtils.parseIsoDate(existing.writtenDate)
      : todayOnly;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final waitDays = DateTime(deliverDt.year, deliverDt.month, deliverDt.day)
            .difference(
              DateTime(
                baseWrittenDay.year,
                baseWrittenDay.month,
                baseWrittenDay.day,
              ),
            )
            .inDays;

        final String ruleHint;
        final Color ruleColor;
        if (waitDays > 365) {
          ruleHint =
              'Gửi tương lai trên 1 năm ($waitDays ngày): được chỉnh sửa trong 30 ngày đầu từ ngày viết; sau 30 ngày niêm phong tuyệt đối (không sửa, không xem, không xóa).';
          ruleColor = AppTheme.primaryDeep;
        } else if (waitDays >= 7) {
          ruleHint =
              'Gửi tương lai dưới 1 năm ($waitDays ngày): được chỉnh sửa trong 7 ngày đầu từ ngày viết; sau 7 ngày niêm phong tuyệt đối (không sửa, không xem, không xóa).';
          ruleColor = AppTheme.accentWarm;
        } else {
          ruleHint =
              'Gửi tương lai dưới 7 ngày ($waitDays ngày): niêm phong ngay sau khi gửi — không thể chỉnh sửa, không xem trước và không xóa cho tới ngày nhận.';
          ruleColor = AppTheme.accentCoral;
        }

        final presets = <({String label, DateTime target})>[
          (label: '+3 ngày', target: todayOnly.add(const Duration(days: 3))),
          (label: '+1 tháng', target: DateTime(now.year, now.month + 1, now.day)),
          (label: '+6 tháng', target: DateTime(now.year, now.month + 6, now.day)),
          (label: '+1 năm', target: DateTime(now.year + 1, now.month, now.day)),
          (label: '+2 năm', target: DateTime(now.year + 2, now.month, now.day)),
          (label: '+5 năm', target: DateTime(now.year + 5, now.month, now.day)),
        ];

        final canSubmit = !saving &&
            titleCtrl.text.trim().isNotEmpty &&
            contentCtrl.text.trim().isNotEmpty;

        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.92,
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
                          gradient: AppTheme.cutePinkGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.mail_lock_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEdit
                                  ? 'Chỉnh sửa thư tương lai'
                                  : 'Viết thư gửi tương lai',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              isEdit
                                  ? 'Còn ${existing.remainingEditDays()} ngày trong thời hạn sửa'
                                  : 'Nội dung sẽ tự ẩn ngay sau khi niêm phong',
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: WysiwygFormattingToolbar(
                    controller: editingTitle ? titleCtrl : contentCtrl,
                    accent: AppTheme.accentPink,
                    activeFieldLabel:
                        editingTitle ? 'Tiêu đề bức thư' : 'Nội dung bức thư',
                    onFormatApplied: () => setModalState(() {}),
                  ),
                ),
                Flexible(
                  // unslop-anything-ignore unvirtualized-list (form soạn thư tương lai với 6 mốc ngày cố định)
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: titleCtrl,
                          focusNode: titleFocus,
                          maxLength: 150,
                          minLines: 1,
                          maxLines: 3,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          onTap: () {
                            if (!editingTitle) {
                              setModalState(() => editingTitle = true);
                            }
                          },
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Tiêu đề bức thư *',
                            hintText: 'VD: Gửi chính mình tuổi 25...',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Ngày tháng năm nhận thư *',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showCuteDatePicker(
                              context: ctx,
                              initialDate: deliverDt,
                              firstDate: effectiveMinDeliver,
                              lastDate: DateTime(2100, 12, 31),
                              helpText: isEdit
                                  ? 'Chỉ có thể giữ nguyên hoặc lùi ngày nhận xa hơn'
                                  : 'Chọn ngày nhận thư trong tương lai',
                            );
                            if (picked != null) {
                              setModalState(() => deliverDt = picked);
                              if (ctx.mounted) {
                                await NotificationService.instance
                                    .ensurePermissionForTimedFeature(
                                  ctx,
                                  featureName: 'Thư gửi Tương lai',
                                );
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.event_available_rounded,
                            size: 18,
                            color: AppTheme.primaryDeep,
                          ),
                          label: Text(
                            'Mở thư vào ngày: ${AppDateUtils.formatVn(AppDateUtils.toIsoDate(deliverDt))}',
                            style: AppTheme.monoStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppTheme.babyBlueMid
                                  : AppTheme.primaryDeep,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            side: BorderSide(
                              color:
                                  AppTheme.primaryBrand.withValues(alpha: 0.45),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: presets
                              .where((p) => !p.target.isBefore(effectiveMinDeliver))
                              .map((p) {
                            final selected =
                                AppDateUtils.toIsoDate(p.target) ==
                                    AppDateUtils.toIsoDate(deliverDt);
                            return InkWell(
                              borderRadius: BorderRadius.circular(99),
                              onTap: () =>
                                  setModalState(() => deliverDt = p.target),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5.5,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppTheme.primaryDeep
                                      : (isDark
                                          ? AppTheme.darkSubtleSurface
                                          : const Color(0xFFEAF6FF)),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: selected
                                        ? AppTheme.primaryDeep
                                        : (isDark
                                            ? AppTheme.darkBorder
                                            : AppTheme.lightBorder),
                                  ),
                                ),
                                child: Text(
                                  p.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? Colors.white
                                        : (isDark
                                            ? AppTheme.babyBlueMid
                                            : AppTheme.primaryDeep),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: ruleColor.withValues(
                              alpha: isDark ? 0.16 : 0.08,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: ruleColor.withValues(alpha: 0.32),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 16,
                                color: ruleColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  ruleHint,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.grey.shade200
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: contentCtrl,
                          focusNode: contentFocus,
                          maxLength: 20000,
                          minLines: 5,
                          maxLines: 10,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          onTap: () {
                            if (editingTitle) {
                              setModalState(() => editingTitle = false);
                            }
                          },
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Nội dung gửi tương lai *',
                            hintText:
                                'Viết những tâm sự, lời hứa hoặc kỳ vọng cho chính mình trong tương lai...',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        MediaAttachmentPickerBar(
                          items: mediaItems,
                          stagedBytes: stagedMediaBytes,
                          existingLoader: loadLetterMediaBytes,
                          onRemoveExistingId: removedMediaIds.add,
                          onChanged: () => setModalState(() {}),
                          label: 'Đính kèm Ảnh / Video kỷ niệm (tùy chọn)',
                          idPrefix: 'fl',
                          accent: AppTheme.accentPink,
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: canSubmit
                              ? () async {
                                  setModalState(() => saving = true);
                                  HapticFeedback.mediumImpact();
                                  try {
                                    final isoDeliver =
                                        AppDateUtils.toIsoDate(deliverDt);
                                    final richTitle = titleCtrl.toRichText();
                                    final richContent =
                                        contentCtrl.toRichText();
                                    if (isEdit) {
                                      await onUpdateLetter(
                                        existing: existing,
                                        title: richTitle,
                                        content: richContent,
                                        deliverDate: isoDeliver,
                                        mediaItems: List<NoteMediaAttachment>.from(
                                          mediaItems,
                                        ),
                                        mediaBytesToSave:
                                            Map<String, Uint8List>.from(
                                          stagedMediaBytes,
                                        ),
                                        removedMediaIds:
                                            List<String>.from(removedMediaIds),
                                      );
                                    } else {
                                      await onCreateLetter(
                                        title: richTitle,
                                        content: richContent,
                                        deliverDate: isoDeliver,
                                        mediaItems: List<NoteMediaAttachment>.from(
                                          mediaItems,
                                        ),
                                        mediaBytesToSave:
                                            Map<String, Uint8List>.from(
                                          stagedMediaBytes,
                                        ),
                                      );
                                    }
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  } finally {
                                    if (ctx.mounted) {
                                      setModalState(() => saving = false);
                                    }
                                  }
                                }
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryDeep,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: Text(
                            saving
                                ? 'Đang niêm phong...'
                                : (isEdit
                                    ? 'Lưu chỉnh sửa thư'
                                    : 'Niêm phong & Gửi tới tương lai'),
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

/// Mở popup thông tin cho bức thư ĐANG NIÊM PHONG (TUYỆT ĐỐI KHÔNG lộ nội dung).
Future<void> showSealedLetterInfoSheet(
  BuildContext context, {
  required FutureLetterModel letter,
  required VoidCallback? onEdit,
  required VoidCallback? onDelete,
}) {
  final canEdit = letter.canEdit();
  final daysLeft = letter.daysUntilDelivery();

  return showDetailInfoSheet(
    context,
    minHeightFactor: 0.56,
    headerTitle: 'Bức thư đang niêm phong',
    headerIcon: Icons.lock_clock_rounded,
    accent: canEdit ? AppTheme.primaryDeep : AppTheme.accentWarm,
    badgeText: canEdit
        ? 'Còn ${letter.remainingEditDays()} ngày được chỉnh sửa'
        : 'Đã niêm phong tuyệt đối',
    mainTitle: letter.title,
    renderRichMainTitle: true,
    metaRows: [
      (
        icon: Icons.edit_calendar_rounded,
        label: 'Ngày gửi (viết)',
        value: letter.writtenTime.isNotEmpty
            ? '${AppDateUtils.formatVn(letter.writtenDate)} · ${letter.writtenTime}'
            : AppDateUtils.formatVn(letter.writtenDate),
        valueColor: null,
      ),
      (
        icon: Icons.mark_email_read_outlined,
        label: 'Ngày mở thư',
        value: '${AppDateUtils.formatVn(letter.deliverDate)} (còn $daysLeft ngày)',
        valueColor: AppTheme.primaryDeep,
      ),
      (
        icon: Icons.shield_outlined,
        label: 'Quy tắc niêm phong',
        value: letter.lockRuleLabel,
        valueColor: AppTheme.accentWarm,
      ),
    ],
    bodySectionTitle: 'TRẠNG THÁI NỘI DUNG',
    bodyText: canEdit
        ? 'Nội dung bức thư đã được ẩn kín cho tới ngày ${AppDateUtils.formatVn(letter.deliverDate)}. Bạn vẫn có thể chỉnh sửa trong ${letter.remainingEditDays()} ngày tới.'
        : 'Nội dung bức thư đang được niêm phong tuyệt đối (không thể xem, không chỉnh sửa và không xóa) cho tới đúng ngày ${AppDateUtils.formatVn(letter.deliverDate)}.',
    extraActionsBuilder: (sheetCtx) => [
      if (canEdit && onEdit != null)
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            onEdit();
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryDeep,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          icon: const Icon(Icons.edit_outlined, size: 17, color: Colors.white),
          label: const Text(
            'Chỉnh sửa',
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ),
      if (letter.canDelete() && onDelete != null)
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            onDelete();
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

/// Mở bức thư ĐÃ TỚI NGÀY NHẬN để đọc trọn vẹn nội dung, xem ảnh/video đính kèm, lưu trữ hoặc xóa.
Future<void> showDeliveredLetterReaderSheet(
  BuildContext context, {
  required FutureLetterModel letter,
  Future<Uint8List?> Function(String mediaId)? loadLetterMediaBytes,
  required Future<void> Function(String letterId) onMarkRead,
  required Future<void> Function(FutureLetterModel letter, bool archived)
      onArchive,
  required Future<void> Function(FutureLetterModel letter) onDelete,
}) {
  if (!letter.isRead) {
    onMarkRead(letter.id);
  }
  return showDetailInfoSheet(
    context,
    minHeightFactor: 0.56,
    headerTitle: 'Thư từ Quá khứ',
    headerIcon: Icons.drafts_rounded,
    accent: AppTheme.accentEmerald,
    badgeText: letter.isArchived
        ? 'Đã lưu trữ · Nhận ngày ${AppDateUtils.formatVn(letter.deliverDate)}'
        : 'Đã đến ngày nhận thư',
    mainTitle: letter.title,
    renderRichMainTitle: true,
    metaRows: [
      (
        icon: Icons.edit_calendar_rounded,
        label: 'Ngày gửi (viết)',
        value: letter.writtenTime.isNotEmpty
            ? '${AppDateUtils.formatVn(letter.writtenDate)} · ${letter.writtenTime}'
            : AppDateUtils.formatVn(letter.writtenDate),
        valueColor: null,
      ),
      (
        icon: Icons.event_available_rounded,
        label: 'Ngày nhận thư',
        value: AppDateUtils.formatVn(letter.deliverDate),
        valueColor: AppTheme.accentEmerald,
      ),
    ],
    bodySectionTitle: 'NỘI DUNG BỨC THƯ',
    bodyText: letter.content,
    renderRichBody: true,
    extraBodyWidget: letter.hasMedia
        ? MediaAttachmentViewerSection(
            mediaItems: letter.mediaItems,
            loader: loadLetterMediaBytes,
            titlePrefix: 'TRONG THƯ',
            fallbackTitle: RichTextFormatter.stripFormatting(letter.title),
          )
        : null,
    extraActionsBuilder: (sheetCtx) => [
      OutlinedButton.icon(
        onPressed: () async {
          Navigator.pop(sheetCtx);
          await onArchive(letter, !letter.isArchived);
        },
        icon: Icon(
          letter.isArchived
              ? Icons.unarchive_rounded
              : Icons.archive_outlined,
          size: 17,
        ),
        label: Text(
          letter.isArchived ? 'Khôi phục' : 'Lưu trữ',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
      OutlinedButton.icon(
        onPressed: () async {
          Navigator.pop(sheetCtx);
          await confirmDeleteFutureLetter(context, letter, onDelete);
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

/// Popup để Người dùng gửi thư / góp ý / báo lỗi tới **toàn bộ Admin** (+ xem trạng thái xử lý của Admin).
Future<void> showSendToAdminSheet(
  BuildContext context, {
  required Future<void> Function({
    required String title,
    required String content,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  }) onSendMessageToAdmins,
  List<AdminSupportMessageModel> mySentMessages =
      const <AdminSupportMessageModel>[],
  Future<Uint8List?> Function(String mediaId)? loadSharedMediaBytes,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final titleCtrl = TextEditingController();
  final contentCtrl = TextEditingController();
  final mediaItems = <NoteMediaAttachment>[];
  final stagedBytes = <String, Uint8List>{};
  bool sending = false;
  const adminAccent = Color(0xFFDC2626);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final canSend = !sending &&
            titleCtrl.text.trim().isNotEmpty &&
            contentCtrl.text.trim().isNotEmpty;

        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(ctx).size.height * 0.58,
              maxHeight: MediaQuery.of(ctx).size.height * 0.90,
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
                          gradient: const LinearGradient(
                            colors: [Color(0xFFDC2626), Color(0xFFEA580C)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.support_agent_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gửi thư tới toàn bộ Admin',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Góp ý, báo lỗi hoặc yêu cầu hỗ trợ trực tiếp',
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
                  // unslop-anything-ignore unvirtualized-list (form gửi thư hỗ trợ tới Admin)
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: titleCtrl,
                          maxLength: 100,
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Tiêu đề thư *',
                            hintText: 'VD: Góp ý tính năng / Báo lỗi đồng bộ...',
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: contentCtrl,
                          maxLength: 2000,
                          minLines: 3,
                          maxLines: 6,
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Nội dung gửi tới đội ngũ Admin *',
                            hintText: 'Mô tả chi tiết điều bạn muốn gửi tới Admin...',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        MediaAttachmentPickerBar(
                          items: mediaItems,
                          stagedBytes: stagedBytes,
                          onChanged: () => setModalState(() {}),
                          label: 'Đính kèm Ảnh / Video minh họa (tùy chọn)',
                          maxItems: 4,
                          maxBytesPerFile: kMaxSharedMediaBytes,
                          idPrefix: 'adm',
                          accent: adminAccent,
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: !canSend
                              ? null
                              : () async {
                                  setModalState(() => sending = true);
                                  HapticFeedback.mediumImpact();
                                  try {
                                    await onSendMessageToAdmins(
                                      title: titleCtrl.text.trim(),
                                      content: contentCtrl.text.trim(),
                                      mediaItems:
                                          List<NoteMediaAttachment>.from(
                                        mediaItems,
                                      ),
                                      mediaBytesToSave:
                                          Map<String, Uint8List>.from(
                                        stagedBytes,
                                      ),
                                    );
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  } finally {
                                    if (ctx.mounted) {
                                      setModalState(() => sending = false);
                                    }
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: adminAccent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: Text(
                            sending
                                ? 'Đang gửi tới Admin...'
                                : 'Gửi thư tới toàn bộ Admin',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (mySentMessages.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            'THƯ BẠN ĐÃ GỬI ADMIN (${mySentMessages.length})',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final m in mySentMessages) ...[
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                final readers = m.sortedReaders
                                    .map((r) => r.adminName)
                                    .join(', ');
                                showDetailInfoSheet(
                                  ctx,
                                  minHeightFactor: 0.56,
                                  headerTitle: 'Thư bạn đã gửi Admin',
                                  headerIcon: Icons.support_agent_rounded,
                                  accent: m.isDone
                                      ? AppTheme.accentEmerald
                                      : adminAccent,
                                  badgeText: m.isDone
                                      ? 'Đã xử lý xong (Done)'
                                      : (m.sortedReaders.isNotEmpty
                                          ? 'Admin đã đọc'
                                          : 'Đang chờ Admin tiếp nhận'),
                                  mainTitle: m.title,
                                  metaRows: [
                                    if (m.createdAt != null)
                                      (
                                        icon: Icons.schedule_rounded,
                                        label: 'Gửi lúc',
                                        value: AppDateUtils.formatDateTimeVn(
                                          m.createdAt!,
                                        ),
                                        valueColor: null,
                                      ),
                                    if (readers.isNotEmpty)
                                      (
                                        icon: Icons.visibility_rounded,
                                        label: 'Admin đã đọc',
                                        value: readers,
                                        valueColor: AppTheme.primaryDeep,
                                      ),
                                    if (m.isDone)
                                      (
                                        icon: Icons.task_alt_rounded,
                                        label: 'Đã Done bởi',
                                        value:
                                            '${m.doneByName ?? 'Admin'}${m.doneAt != null ? ' · ${AppDateUtils.formatDateTimeVn(m.doneAt!)}' : ''}',
                                        valueColor: AppTheme.accentEmerald,
                                      ),
                                  ],
                                  bodySectionTitle: 'NỘI DUNG',
                                  bodyText: m.content,
                                  extraBodyWidget: m.hasMedia
                                      ? MediaAttachmentViewerSection(
                                          mediaItems: m.mediaItems,
                                          loader: loadSharedMediaBytes,
                                          titlePrefix: 'ĐÍNH KÈM',
                                          fallbackTitle: m.title,
                                        )
                                      : null,
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 7),
                                padding: const EdgeInsets.all(11),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: m.isDone
                                        ? AppTheme.accentEmerald
                                            .withValues(alpha: 0.42)
                                        : (isDark
                                            ? AppTheme.darkBorder
                                            : AppTheme.lightBorder),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      m.isDone
                                          ? Icons.check_circle_rounded
                                          : (m.sortedReaders.isNotEmpty
                                              ? Icons.mark_email_read_rounded
                                              : Icons.schedule_send_rounded),
                                      size: 19,
                                      color: m.isDone
                                          ? AppTheme.accentEmerald
                                          : (m.sortedReaders.isNotEmpty
                                              ? AppTheme.primaryDeep
                                              : AppTheme.accentWarm),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            m.isDone
                                                ? 'Đã Done bởi ${m.doneByName ?? 'Admin'}'
                                                : (m.sortedReaders.isNotEmpty
                                                    ? 'Đã đọc: ${m.sortedReaders.map((r) => r.adminName).join(', ')}'
                                                    : 'Đang chờ Admin xem'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: m.isDone
                                                  ? AppTheme.accentEmerald
                                                  : Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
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

Future<void> confirmDeleteFutureLetter(
  BuildContext context,
  FutureLetterModel letter,
  Future<void> Function(FutureLetterModel letter) onDelete,
) async {
  if (!letter.canDelete()) return;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Xóa bức thư này?',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: Text(
        'Bức thư "${RichTextFormatter.stripFormatting(letter.title)}" sẽ bị xóa vĩnh viễn và không thể khôi phục.',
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
          child: const Text('Xóa', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await onDelete(letter);
  }
}

/// Mở popup đọc chi tiết Thư từ Bạn bè / Gợi ý Hoạt động (dùng chung cho Hộp thư & bấm từ thông báo OS).
Future<void> showFriendMessageDetailSheet(
  BuildContext context, {
  required FriendMessageModel msg,
  required bool isArchived,
  Future<Uint8List?> Function(String mediaId)? loadSharedMediaBytes,
  Future<void> Function({
    required String name,
    required String colorHex,
    String? iconKey,
  })? onAdoptSuggestedActivity,
  Future<void> Function(String messageId, bool archived)? onArchiveFriendMessage,
  Future<void> Function(String messageId)? onDeleteFriendMessage,
}) {
  final accent = msg.isActivityNudge
      ? colorFromHex(msg.suggestedActivityColor ?? '#10B981')
      : (isArchived ? AppTheme.accentWarm : AppTheme.accentEmerald);

  return showDetailInfoSheet(
    context,
    minHeightFactor: 0.56,
    headerTitle: msg.isActivityNudge
        ? 'Gợi ý Hoạt động từ Bạn bè'
        : 'Thư từ Bạn bè',
    headerIcon: msg.isActivityNudge
        ? Icons.local_fire_department_rounded
        : Icons.forum_rounded,
    accent: accent,
    badgeText:
        'Từ ${msg.fromName}${msg.fromUsername != null ? ' (@${msg.fromUsername})' : ''}${isArchived ? ' · Đã lưu trữ' : ''}',
    mainTitle: msg.title,
    metaRows: [
      if ((msg.suggestedActivityName ?? '').isNotEmpty)
        (
          icon: Icons.bolt_rounded,
          label: 'Hoạt động gợi ý',
          value: msg.suggestedActivityName!,
          valueColor: accent,
        ),
      if (msg.createdAt != null)
        (
          icon: Icons.schedule_rounded,
          label: 'Thời gian gửi',
          value: AppDateUtils.formatDateTimeVn(msg.createdAt!),
          valueColor: null,
        ),
    ],
    bodySectionTitle: 'NỘI DUNG',
    bodyText: msg.content,
    extraBodyWidget: msg.hasMedia
        ? MediaAttachmentViewerSection(
            mediaItems: msg.mediaItems,
            loader: loadSharedMediaBytes,
            titlePrefix: 'TRONG THƯ',
            fallbackTitle: msg.title,
          )
        : null,
    extraActionsBuilder: (sheetCtx) => [
      if (msg.isActivityNudge &&
          (msg.suggestedActivityName ?? '').isNotEmpty &&
          onAdoptSuggestedActivity != null)
        FilledButton.icon(
          onPressed: () async {
            Navigator.pop(sheetCtx);
            await onAdoptSuggestedActivity(
              name: msg.suggestedActivityName!,
              colorHex: msg.suggestedActivityColor ?? '#10B981',
              iconKey: msg.suggestedActivityIcon,
            );
          },
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          icon: const Icon(
            Icons.add_task_rounded,
            size: 17,
            color: Colors.white,
          ),
          label: const Text(
            'Thêm vào Hoạt động',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      if (onArchiveFriendMessage != null)
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            onArchiveFriendMessage(msg.id, !isArchived);
          },
          icon: Icon(
            isArchived ? Icons.unarchive_rounded : Icons.archive_outlined,
            size: 17,
          ),
          label: Text(
            isArchived ? 'Khôi phục' : 'Lưu trữ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      if (onDeleteFriendMessage != null)
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            onDeleteFriendMessage(msg.id);
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.accentCoral,
            side: BorderSide(
              color: AppTheme.accentCoral.withValues(alpha: 0.4),
            ),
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

/// Trung tâm Hộp thư & Thông báo mở từ thanh Header.
/// Thiết kế tách biệt hoàn toàn với phần "Thư gửi Tương lai" trong tab Nhật ký:
/// - Mang cấu trúc Hộp thư thông báo đa kênh sẵn sàng mở rộng (Thư tương lai, Hệ thống, Tin nhắn bạn bè / MXH, Lưu trữ).
/// - CHỈ hiển thị những bức thư ĐÃ TỚI NGÀY NHẬN (không lộ thư đang niêm phong).
/// - Khi bấm vào từng loại thư, tự động di chuyển sang đúng trang nguồn (Nhật ký / Bạn bè / Admin) và mở đọc thư.
void showFutureMailboxSheet(
  BuildContext context, {
  required Stream<List<FutureLetterModel>> lettersStream,
  required List<FutureLetterModel> initialLetters,
  required Future<void> Function({
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  }) onCreateLetter,
  required Future<void> Function({
    required FutureLetterModel existing,
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment>? mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
    List<String> removedMediaIds,
  }) onUpdateLetter,
  required Future<void> Function(String letterId) onMarkRead,
  required Future<void> Function(FutureLetterModel letter, bool archived)
      onArchiveLetter,
  required Future<void> Function(FutureLetterModel letter) onDeleteLetter,
  Future<Uint8List?> Function(String mediaId)? loadFutureLetterMediaBytes,
  Future<Uint8List?> Function(String mediaId)? loadSharedMediaBytes,
  List<SystemAnnouncementModel> systemAnnouncements =
      const <SystemAnnouncementModel>[],
  Set<String> readAnnouncementIds = const <String>{},
  Set<String> dismissedAnnouncementIds = const <String>{},
  Future<void> Function(String announcementId)? onMarkSystemAnnouncementRead,
  Future<void> Function(String announcementId)? onDismissSystemAnnouncement,
  List<FriendMessageModel> friendMessages = const <FriendMessageModel>[],
  String? currentUid,
  Future<void> Function(String messageId)? onMarkFriendMessageRead,
  Future<void> Function(String messageId, bool archived)?
      onArchiveFriendMessage,
  Future<void> Function(String messageId)? onDeleteFriendMessage,
  Future<void> Function({
    required String name,
    required String colorHex,
    String? iconKey,
  })? onAdoptSuggestedActivity,
  Future<void> Function()? onMarkAllRead,
  int pendingFriendRequestCount = 0,
  int pendingGroupInviteCount = 0,
  VoidCallback? onOpenFriendsTab,
  VoidCallback? onOpenJournalTab,
  VoidCallback? onOpenAdminTab,
  int initialChannel = 0,
  Future<void> Function({
    required String title,
    required String content,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  })? onSendMessageToAdmins,
  List<AdminSupportMessageModel> mySentAdminMessages =
      const <AdminSupportMessageModel>[],
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  // 0: Tất cả | 1: Thư tương lai | 2: Hệ thống (Đỏ) | 3: Tin nhắn bạn bè | 4: Lưu trữ
  int activeChannel = initialChannel.clamp(0, 4);
  final localReadAnnIds = Set<String>.from(readAnnouncementIds);
  final localDismissedAnnIds = Set<String>.from(dismissedAnnouncementIds);
  final localReadMsgIds = <String>{};
  final localDeletedMsgIds = <String>{};
  final localArchivedMsgOverride = <String, bool>{};
  final localReadLetterIds = <String>{};
  final localDeletedLetterIds = <String>{};
  const systemRed = Color(0xFFDC2626);

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(ctx).size.height * 0.58,
            maxHeight: MediaQuery.of(ctx).size.height * 0.88,
          ),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: StreamBuilder<List<FutureLetterModel>>(
            stream: lettersStream,
            initialData: initialLetters,
            builder: (ctx, snap) {
              final all = snap.data ?? const <FutureLetterModel>[];
              // QUAN TRỌNG: Chỉ thư ĐÃ TỚI NGÀY NHẬN mới xuất hiện trong Hộp thư thông báo!
              final arrivedActive = all
                  .where(
                    (l) =>
                        !localDeletedLetterIds.contains(l.id) &&
                        l.isDelivered() &&
                        !l.isArchived,
                  )
                  .toList()
                ..sort((a, b) => b.deliverDate.compareTo(a.deliverDate));
              final arrivedArchived = all
                  .where(
                    (l) =>
                        !localDeletedLetterIds.contains(l.id) &&
                        l.isDelivered() &&
                        l.isArchived,
                  )
                  .toList()
                ..sort((a, b) => b.deliverDate.compareTo(a.deliverDate));

              final visibleSystemAnnouncements = systemAnnouncements
                  .where((a) => !localDismissedAnnIds.contains(a.id))
                  .toList();

              bool isMsgArchived(FriendMessageModel m) {
                if (localArchivedMsgOverride.containsKey(m.id)) {
                  return localArchivedMsgOverride[m.id]!;
                }
                return currentUid != null && m.isArchivedFor(currentUid);
              }

              // Thư hẹn ngày từ bạn bè chỉ hiện trong Hộp thư Header khi ĐÃ TỚI NGÀY MỞ!
              final allDeliveredFriendMsgs = friendMessages
                  .where(
                    (m) =>
                        !localDeletedMsgIds.contains(m.id) &&
                        m.isDelivered() &&
                        (currentUid == null || m.isIncomingFor(currentUid)),
                  )
                  .toList();
              final incomingFriendMsgs = allDeliveredFriendMsgs
                  .where((m) => !isMsgArchived(m))
                  .toList();
              final archivedFriendMsgs = allDeliveredFriendMsgs
                  .where(isMsgArchived)
                  .toList();

              final unreadLetters = arrivedActive
                  .where((l) => !l.isRead && !localReadLetterIds.contains(l.id))
                  .length;
              final unreadSys = visibleSystemAnnouncements
                  .where((a) => !localReadAnnIds.contains(a.id))
                  .length;
              final unreadMsgs = incomingFriendMsgs
                  .where((m) => !m.isRead && !localReadMsgIds.contains(m.id))
                  .length;
              final totalUnread = unreadLetters +
                  unreadSys +
                  unreadMsgs +
                  pendingFriendRequestCount +
                  pendingGroupInviteCount;
              final allActiveCount = arrivedActive.length +
                  visibleSystemAnnouncements.length +
                  incomingFriendMsgs.length;
              final totalArchivedCount =
                  arrivedArchived.length + archivedFriendMsgs.length;

              final showSys = activeChannel == 0 || activeChannel == 2;
              final showFriendMsgs = activeChannel == 0 || activeChannel == 3;
              final showFutureActive = activeChannel == 0 || activeChannel == 1;
              final showArchived = activeChannel == 4;

              final entries = <Widget>[];

              if (showFriendMsgs &&
                  pendingFriendRequestCount > 0 &&
                  onOpenFriendsTab != null) {
                entries.add(
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.pop(ctx);
                      onOpenFriendsTab();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: AppTheme.accentWarm.withValues(
                          alpha: isDark ? 0.16 : 0.09,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.accentWarm.withValues(alpha: 0.42),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_add_alt_1_rounded,
                            color: AppTheme.accentWarm,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Bạn có $pendingFriendRequestCount lời mời kết bạn đang chờ xác nhận — chạm để mở Bạn bè.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 19),
                        ],
                      ),
                    ),
                  ),
                );
              }

              if (showFriendMsgs &&
                  pendingGroupInviteCount > 0 &&
                  onOpenFriendsTab != null) {
                entries.add(
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.pop(ctx);
                      onOpenFriendsTab();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: AppTheme.accentLavender.withValues(
                          alpha: isDark ? 0.18 : 0.09,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              AppTheme.accentLavender.withValues(alpha: 0.42),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.groups_rounded,
                            color: AppTheme.accentLavender,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Bạn có $pendingGroupInviteCount lời mời tham gia Nhóm Kỷ luật đang chờ chấp nhận — chạm để xem trong Bạn bè.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 19),
                        ],
                      ),
                    ),
                  ),
                );
              }

              // 1. Thông báo Hệ thống (MÀU ĐỎ từ Admin — người dùng có thể tick đã xem hoặc xóa khỏi hộp thư riêng)
              if (showSys) {
                for (final ann in visibleSystemAnnouncements) {
                  final unread = !localReadAnnIds.contains(ann.id);
                  entries.add(
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        if (unread) {
                          setModalState(() => localReadAnnIds.add(ann.id));
                          onMarkSystemAnnouncementRead?.call(ann.id);
                        }
                        showDetailInfoSheet(
                          ctx,
                          minHeightFactor: 0.56,
                          headerTitle: 'Thông báo Hệ thống',
                          headerIcon: Icons.campaign_rounded,
                          accent: systemRed,
                          badgeText: 'THÔNG BÁO HỆ THỐNG · ADMIN',
                          mainTitle: ann.title,
                          metaRows: [
                            (
                              icon: Icons.admin_panel_settings_rounded,
                              label: 'Gửi bởi',
                              value: ann.senderName,
                              valueColor: systemRed,
                            ),
                            if (ann.createdAt != null)
                              (
                                icon: Icons.schedule_rounded,
                                label: 'Thời gian',
                                value:
                                    AppDateUtils.formatDateTimeVn(ann.createdAt!),
                                valueColor: null,
                              ),
                          ],
                          bodySectionTitle: 'NỘI DUNG THÔNG BÁO',
                          bodyText: ann.content,
                          extraActionsBuilder: (sheetCtx) => [
                            if (onOpenAdminTab != null)
                              FilledButton.icon(
                                onPressed: () {
                                  Navigator.pop(sheetCtx);
                                  Navigator.pop(ctx);
                                  onOpenAdminTab();
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: systemRed,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.admin_panel_settings_rounded,
                                  size: 17,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Mở trang Admin',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            if (onDismissSystemAnnouncement != null)
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(sheetCtx);
                                  setModalState(
                                    () => localDismissedAnnIds.add(ann.id),
                                  );
                                  onDismissSystemAnnouncement(ann.id);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: systemRed,
                                  side: BorderSide(
                                    color: systemRed.withValues(alpha: 0.45),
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
                                  'Xóa khỏi hộp thư',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                          ],
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: systemRed.withValues(
                            alpha: unread
                                ? (isDark ? 0.22 : 0.11)
                                : (isDark ? 0.12 : 0.05),
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: systemRed.withValues(
                              alpha: unread ? 0.65 : 0.30,
                            ),
                            width: unread ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: systemRed,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.campaign_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: systemRed,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'HỆ THỐNG',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      if (unread)
                                        _QuickMailAction(
                                          icon: Icons.done_rounded,
                                          tooltip: 'Đánh dấu đã xem',
                                          color: systemRed,
                                          onTap: () {
                                            setModalState(
                                              () => localReadAnnIds.add(ann.id),
                                            );
                                            onMarkSystemAnnouncementRead
                                                ?.call(ann.id);
                                          },
                                        ),
                                      if (onDismissSystemAnnouncement != null)
                                        _QuickMailAction(
                                          icon: Icons.delete_outline_rounded,
                                          tooltip: 'Xóa khỏi hộp thư',
                                          color: Colors.grey.shade500,
                                          onTap: () {
                                            setModalState(
                                              () => localDismissedAnnIds
                                                  .add(ann.id),
                                            );
                                            onDismissSystemAnnouncement(ann.id);
                                          },
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    ann.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: systemRed,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    ann.content,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.35,
                                      color: isDark
                                          ? Colors.grey.shade300
                                          : const Color(0xFF334155),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
              }

              // 2. Thư & Gợi ý hoạt động từ Bạn bè (đang hoạt động HOẶC đã lưu trữ)
              final friendListToRender = showArchived
                  ? archivedFriendMsgs
                  : (showFriendMsgs
                      ? incomingFriendMsgs
                      : const <FriendMessageModel>[]);
              for (final msg in friendListToRender) {
                final unread = !msg.isRead && !localReadMsgIds.contains(msg.id);
                final isMsgArch = isMsgArchived(msg);
                final accent = msg.isActivityNudge
                    ? colorFromHex(msg.suggestedActivityColor ?? '#10B981')
                    : (isMsgArch
                        ? AppTheme.accentWarm
                        : AppTheme.accentEmerald);
                entries.add(
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      if (unread) {
                        onMarkFriendMessageRead?.call(msg.id);
                      }
                      Navigator.pop(ctx);
                      onOpenFriendsTab?.call();
                      showFriendMessageDetailSheet(
                        context,
                        msg: msg,
                        isArchived: isMsgArch,
                        loadSharedMediaBytes: loadSharedMediaBytes,
                        onAdoptSuggestedActivity: onAdoptSuggestedActivity,
                        onArchiveFriendMessage: onArchiveFriendMessage,
                        onDeleteFriendMessage: onDeleteFriendMessage,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: unread
                            ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
                            : (isDark
                                ? AppTheme.darkSubtleSurface
                                : AppTheme.lightSubtleSurface),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: unread
                              ? accent.withValues(alpha: 0.45)
                              : (isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder),
                          width: unread ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent.withValues(alpha: 0.14),
                            ),
                            child: Icon(
                              msg.isActivityNudge
                                  ? Icons.local_fire_department_rounded
                                  : Icons.forum_rounded,
                              color: accent,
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isMsgArch
                                            ? 'Đã lưu trữ · Bạn bè'
                                            : (msg.isActivityNudge
                                                ? 'Gợi ý hoạt động'
                                                : 'Tin nhắn bạn bè'),
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                    if (msg.hasMedia) ...[
                                      const SizedBox(width: 5),
                                      Icon(
                                        Icons.perm_media_rounded,
                                        size: 13,
                                        color: accent,
                                      ),
                                    ],
                                    const Spacer(),
                                    if (unread && !isMsgArch)
                                      _QuickMailAction(
                                        icon: Icons.done_rounded,
                                        tooltip: 'Đánh dấu đã xem',
                                        color: accent,
                                        onTap: () {
                                          setModalState(
                                            () => localReadMsgIds.add(msg.id),
                                          );
                                          onMarkFriendMessageRead?.call(msg.id);
                                        },
                                      ),
                                    if (onArchiveFriendMessage != null)
                                      _QuickMailAction(
                                        icon: isMsgArch
                                            ? Icons.unarchive_outlined
                                            : Icons.archive_outlined,
                                        tooltip: isMsgArch
                                            ? 'Khôi phục tin nhắn'
                                            : 'Lưu trữ tin nhắn',
                                        color: AppTheme.accentWarm,
                                        onTap: () {
                                          setModalState(() {
                                            localArchivedMsgOverride[msg.id] =
                                                !isMsgArch;
                                            localReadMsgIds.add(msg.id);
                                          });
                                          onArchiveFriendMessage(
                                            msg.id,
                                            !isMsgArch,
                                          );
                                        },
                                      ),
                                    if (onDeleteFriendMessage != null)
                                      _QuickMailAction(
                                        icon: Icons.delete_outline_rounded,
                                        tooltip: 'Xóa tin nhắn',
                                        color: Colors.grey.shade500,
                                        onTap: () {
                                          setModalState(
                                            () => localDeletedMsgIds
                                                .add(msg.id),
                                          );
                                          onDeleteFriendMessage(msg.id);
                                        },
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${msg.fromName} · ${msg.title}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: unread
                                        ? FontWeight.w800
                                        : FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  msg.content,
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
                );
              }

              // 3. Thư gửi Tương lai đã đến (hoặc đã lưu trữ)
              final letterList = showArchived
                  ? arrivedArchived
                  : (showFutureActive ? arrivedActive : const <FutureLetterModel>[]);
              for (final letter in letterList) {
                final unread =
                    !letter.isRead && !localReadLetterIds.contains(letter.id);
                final isArch = letter.isArchived;
                entries.add(
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.pop(ctx);
                      onOpenJournalTab?.call();
                      showDeliveredLetterReaderSheet(
                        context,
                        letter: letter,
                        loadLetterMediaBytes: loadFutureLetterMediaBytes,
                        onMarkRead: onMarkRead,
                        onArchive: onArchiveLetter,
                        onDelete: onDeleteLetter,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: unread
                            ? AppTheme.accentPink.withValues(
                                alpha: isDark ? 0.14 : 0.06,
                              )
                            : (isDark
                                ? AppTheme.darkSubtleSurface
                                : AppTheme.lightSubtleSurface),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: unread
                              ? AppTheme.accentPink.withValues(alpha: 0.45)
                              : (isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder),
                          width: unread ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  gradient: isArch
                                      ? AppTheme.amberGradient
                                      : AppTheme.pinkGradient,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  unread
                                      ? Icons.mark_email_unread_rounded
                                      : Icons.drafts_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              if (unread)
                                Positioned(
                                  right: -3,
                                  top: -3,
                                  child: Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentCoral,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isDark
                                            ? AppTheme.darkCardSurface
                                            : Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: (isArch
                                                ? AppTheme.accentWarm
                                                : AppTheme.accentPink)
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isArch
                                            ? 'Đã lưu trữ'
                                            : 'Thư từ quá khứ',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: isArch
                                              ? AppTheme.accentWarm
                                              : AppTheme.accentPink,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (unread)
                                      _QuickMailAction(
                                        icon: Icons.done_rounded,
                                        tooltip: 'Đánh dấu đã xem',
                                        color: AppTheme.accentPink,
                                        onTap: () {
                                          setModalState(
                                            () => localReadLetterIds
                                                .add(letter.id),
                                          );
                                          onMarkRead(letter.id);
                                        },
                                      ),
                                    if (letter.canDelete())
                                      _QuickMailAction(
                                        icon: Icons.delete_outline_rounded,
                                        tooltip: 'Xóa thư này',
                                        color: Colors.grey.shade500,
                                        onTap: () async {
                                          await confirmDeleteFutureLetter(
                                            ctx,
                                            letter,
                                            (l) async {
                                              setModalState(
                                                () => localDeletedLetterIds
                                                    .add(l.id),
                                              );
                                              await onDeleteLetter(l);
                                            },
                                          );
                                        },
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text.rich(
                                  RichTextFormatter.buildCompactPreviewSpan(
                                    letter.title,
                                    baseStyle: TextStyle(
                                      fontSize: 14,
                                      fontWeight: unread
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                      height: 1.3,
                                    ),
                                    isDark: isDark,
                                    accent: AppTheme.accentPink,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Bức thư gửi từ ngày ${AppDateUtils.formatVn(letter.writtenDate)} đã đến — chạm để mở đọc.',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.35,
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
                );
              }

              return Column(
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
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: AppTheme.brandButtonGradient,
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.notifications_active_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hộp thư & Thông báo',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                totalUnread > 0
                                    ? '$totalUnread thông báo mới chưa đọc'
                                    : 'Thư đến, thông báo hệ thống & tin nhắn',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: totalUnread > 0
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: totalUnread > 0
                                      ? systemRed
                                      : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (totalUnread > 0)
                          TextButton.icon(
                            onPressed: () {
                              setModalState(() {
                                for (final a in visibleSystemAnnouncements) {
                                  localReadAnnIds.add(a.id);
                                }
                                for (final m in incomingFriendMsgs) {
                                  localReadMsgIds.add(m.id);
                                }
                                for (final l in arrivedActive) {
                                  localReadLetterIds.add(l.id);
                                }
                              });
                              if (onMarkAllRead != null) {
                                onMarkAllRead();
                              } else {
                                for (final l in arrivedActive) {
                                  if (!l.isRead) onMarkRead(l.id);
                                }
                                for (final m in incomingFriendMsgs) {
                                  if (!m.isRead) {
                                    onMarkFriendMessageRead?.call(m.id);
                                  }
                                }
                                for (final a in visibleSystemAnnouncements) {
                                  onMarkSystemAnnouncementRead?.call(a.id);
                                }
                              }
                            },
                            style: TextButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(
                              Icons.done_all_rounded,
                              size: 16,
                              color: AppTheme.primaryDeep,
                            ),
                            label: const Text(
                              'Đã xem hết',
                              style: TextStyle(
                                fontSize: 11,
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

                  // Thanh kênh thông báo: Tất cả • Thư tương lai • Hệ thống (ĐỎ) • Tin nhắn • Lưu trữ
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        _InboxChannelChip(
                          icon: Icons.all_inbox_rounded,
                          label: 'Tất cả ($allActiveCount)',
                          active: activeChannel == 0,
                          accent: AppTheme.primaryDeep,
                          onTap: () => setModalState(() => activeChannel = 0),
                        ),
                        const SizedBox(width: 6),
                        _InboxChannelChip(
                          icon: Icons.drafts_rounded,
                          label: 'Thư tương lai (${arrivedActive.length})',
                          active: activeChannel == 1,
                          accent: AppTheme.accentPink,
                          onTap: () => setModalState(() => activeChannel = 1),
                        ),
                        const SizedBox(width: 6),
                        _InboxChannelChip(
                          icon: Icons.campaign_rounded,
                          label:
                              'Hệ thống (${visibleSystemAnnouncements.length})',
                          active: activeChannel == 2,
                          accent: systemRed,
                          onTap: () => setModalState(() => activeChannel = 2),
                        ),
                        const SizedBox(width: 6),
                        _InboxChannelChip(
                          icon: Icons.forum_rounded,
                          label: 'Tin nhắn (${incomingFriendMsgs.length})',
                          active: activeChannel == 3,
                          accent: AppTheme.accentEmerald,
                          onTap: () => setModalState(() => activeChannel = 3),
                        ),
                        const SizedBox(width: 6),
                        _InboxChannelChip(
                          icon: Icons.archive_outlined,
                          label: 'Lưu trữ ($totalArchivedCount)',
                          active: activeChannel == 4,
                          accent: AppTheme.accentWarm,
                          onTap: () => setModalState(() => activeChannel = 4),
                        ),
                        if (onSendMessageToAdmins != null) ...[
                          const SizedBox(width: 6),
                          _InboxChannelChip(
                            icon: Icons.support_agent_rounded,
                            label: 'Gửi thư Admin',
                            active: false,
                            accent: systemRed,
                            onTap: () {
                              Navigator.pop(ctx);
                              showSendToAdminSheet(
                                context,
                                onSendMessageToAdmins: onSendMessageToAdmins,
                                mySentMessages: mySentAdminMessages,
                                loadSharedMediaBytes: loadSharedMediaBytes,
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  Flexible(
                    child: entries.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 36,
                              horizontal: 24,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: (activeChannel == 2
                                            ? systemRed
                                            : activeChannel == 3
                                                ? AppTheme.accentEmerald
                                                : activeChannel == 4
                                                    ? AppTheme.accentWarm
                                                    : AppTheme.primaryBrand)
                                        .withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    activeChannel == 2
                                        ? Icons.campaign_outlined
                                        : activeChannel == 3
                                            ? Icons.forum_outlined
                                            : activeChannel == 4
                                                ? Icons.archive_outlined
                                                : Icons
                                                    .notifications_none_rounded,
                                    size: 28,
                                    color: activeChannel == 2
                                        ? systemRed
                                        : activeChannel == 3
                                            ? AppTheme.accentEmerald
                                            : activeChannel == 4
                                                ? AppTheme.accentWarm
                                                : AppTheme.primaryDeep,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  activeChannel == 2
                                      ? 'Chưa có thông báo hệ thống'
                                      : activeChannel == 3
                                          ? 'Chưa có tin nhắn từ bạn bè'
                                          : activeChannel == 4
                                              ? 'Kho lưu trữ hộp thư đang trống'
                                              : 'Chưa có thư hoặc thông báo mới',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  activeChannel == 2
                                      ? 'Thông báo màu đỏ từ Admin về cập nhật và sự kiện LifeLog sẽ hiện tại đây.'
                                      : activeChannel == 3
                                          ? 'Thư gửi từ bạn bè và gợi ý hoạt động sẽ hiện ngay tại đây.'
                                          : activeChannel == 4
                                              ? 'Những bức thư bạn chọn lưu trữ sau khi đọc sẽ được giữ gọn gàng tại đây.'
                                              : 'Khi có thư tương lai đến ngày, tin nhắn bạn bè hoặc thông báo hệ thống, hộp thư sẽ tự động báo cho bạn.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.45,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.all(16),
                            itemCount: entries.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => entries[i],
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    ),
  );
}

class _QuickMailAction extends StatelessWidget {
  const _QuickMailAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 17, color: color),
        ),
      ),
    );
  }
}

class _InboxChannelChip extends StatelessWidget {
  const _InboxChannelChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? accent
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : AppTheme.lightSubtleSurface),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active
                ? accent
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? Colors.white : accent,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: active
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
