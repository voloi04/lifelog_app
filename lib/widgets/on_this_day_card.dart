import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/journal_entry_model.dart';
import '../models/moment_model.dart';
import 'premium_ui.dart';
import 'rich_text_editor.dart';

/// Một kỷ niệm được khơi gợi lại theo "Ngày này năm xưa" hoặc "1 tháng trước".
class OnThisDayMemory {
  const OnThisDayMemory({
    required this.id,
    required this.isoDate,
    required this.timeAgoLabel,
    required this.title,
    required this.body,
    required this.isMoment,
    this.mood,
    this.mediaCount = 0,
  });

  final String id;
  final String isoDate;
  final String timeAgoLabel;
  final String title;
  final String body;
  final bool isMoment;
  final JournalMood? mood;
  final int mediaCount;
}

/// Tìm toàn bộ kỷ niệm "Ngày này năm xưa" (cùng ngày/tháng các năm trước)
/// hoặc "Ngày này tháng trước" (nếu chưa có kỷ niệm năm trước) cho ngày đang chọn.
List<OnThisDayMemory> findOnThisDayMemories({
  required String selectedIso,
  required List<JournalEntryModel> journalEntries,
  required List<MomentModel> moments,
}) {
  final ref = AppDateUtils.parseIsoDate(selectedIso);
  final prevMonthDate = DateTime(ref.year, ref.month - 1, ref.day);
  final hasExactPrevMonth = prevMonthDate.day == ref.day;
  final prevMonthIso =
      hasExactPrevMonth ? AppDateUtils.toIsoDate(prevMonthDate) : '';

  final yearMemories = <OnThisDayMemory>[];
  final monthMemories = <OnThisDayMemory>[];

  for (final m in moments) {
    if (m.momentDate.length < 10) continue;
    final dt = AppDateUtils.parseIsoDate(m.momentDate);
    final yearsDiff = ref.year - dt.year;
    final caption = m.caption.trim().isNotEmpty
        ? m.caption.trim()
        : 'Khoảnh khắc ngày ${AppDateUtils.formatVn(m.momentDate)}';
    if (yearsDiff >= 1 && dt.month == ref.month && dt.day == ref.day) {
      yearMemories.add(
        OnThisDayMemory(
          id: 'm_${m.id}',
          isoDate: m.momentDate,
          timeAgoLabel: '$yearsDiff năm trước',
          title: caption,
          body: caption,
          isMoment: true,
          mediaCount: m.effectiveMediaItems.length,
        ),
      );
    } else if (hasExactPrevMonth && m.momentDate == prevMonthIso) {
      monthMemories.add(
        OnThisDayMemory(
          id: 'm_${m.id}',
          isoDate: m.momentDate,
          timeAgoLabel: '1 tháng trước',
          title: caption,
          body: caption,
          isMoment: true,
          mediaCount: m.effectiveMediaItems.length,
        ),
      );
    }
  }

  for (final j in journalEntries) {
    if (j.entryDate.length < 10) continue;
    final dt = AppDateUtils.parseIsoDate(j.entryDate);
    final yearsDiff = ref.year - dt.year;
    final plainFirst = RichTextFormatter.stripFormatting(j.content)
        .split('\n')
        .map((l) => l.trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => 'Nhật ký');
    if (yearsDiff >= 1 && dt.month == ref.month && dt.day == ref.day) {
      yearMemories.add(
        OnThisDayMemory(
          id: 'j_${j.id}',
          isoDate: j.entryDate,
          timeAgoLabel: '$yearsDiff năm trước',
          title: plainFirst,
          body: j.content.trim(),
          isMoment: false,
          mood: j.mood,
        ),
      );
    } else if (hasExactPrevMonth && j.entryDate == prevMonthIso) {
      monthMemories.add(
        OnThisDayMemory(
          id: 'j_${j.id}',
          isoDate: j.entryDate,
          timeAgoLabel: '1 tháng trước',
          title: plainFirst,
          body: j.content.trim(),
          isMoment: false,
          mood: j.mood,
        ),
      );
    }
  }

  final picked = yearMemories.isNotEmpty ? yearMemories : monthMemories;
  picked.sort((a, b) => b.isoDate.compareTo(a.isoDate));
  return picked;
}

/// Thẻ "Ngày này năm xưa" (On This Day) xuất hiện tinh tế trên Trang tổng quan
/// mỗi khi đúng ngày này các năm trước (hoặc 1 tháng trước) có Nhật ký / Khoảnh khắc.
class OnThisDayCard extends StatelessWidget {
  const OnThisDayCard({
    super.key,
    required this.selectedDate,
    required this.journalEntries,
    required this.moments,
    this.onOpenTab,
  });

  final String selectedDate;
  final List<JournalEntryModel> journalEntries;
  final List<MomentModel> moments;
  final void Function(int tabIndex, {String? isoDate})? onOpenTab;

  void _openMemoryDetail(BuildContext context, OnThisDayMemory mem) {
    HapticFeedback.selectionClick();
    showDetailInfoSheet(
      context,
      headerTitle: 'Kỷ niệm · ${mem.timeAgoLabel}',
      headerIcon: mem.isMoment
          ? Icons.photo_library_rounded
          : Icons.menu_book_rounded,
      accent: mem.isMoment ? AppTheme.cutePinkDeep : AppTheme.accentWarm,
      badgeText: AppDateUtils.formatVn(mem.isoDate),
      mainTitle: mem.title,
      bodySectionTitle: mem.isMoment ? 'Khoảnh khắc kỷ niệm' : 'Dòng Nhật ký',
      bodyText: mem.body,
      renderRichBody: !mem.isMoment,
      metaRows: [
        (
          icon: Icons.history_rounded,
          label: 'Mốc thời gian',
          value: '${mem.timeAgoLabel} (${AppDateUtils.formatVn(mem.isoDate)})',
          valueColor: AppTheme.cutePinkDeep,
        ),
        if (mem.mood != null)
          (
            icon: mem.mood!.icon,
            label: 'Cảm xúc lúc đó',
            value: '${mem.mood!.emoji} ${mem.mood!.label}',
            valueColor: mem.mood!.color,
          ),
        if (mem.isMoment && mem.mediaCount > 0)
          (
            icon: Icons.perm_media_rounded,
            label: 'Số tệp đính kèm',
            value: '${mem.mediaCount} ảnh/video',
            valueColor: null,
          ),
      ],
      extraActionsBuilder: onOpenTab == null
          ? null
          : (sheetCtx) => [
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetCtx);
                    onOpenTab!(mem.isMoment ? 4 : 2, isoDate: mem.isoDate);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.cutePinkDeep,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    mem.isMoment ? 'Mở Khoảnh khắc' : 'Mở trang Nhật ký',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final memories = findOnThisDayMemories(
      selectedIso: selectedDate,
      journalEntries: journalEntries,
      moments: moments,
    );
    if (memories.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final first = memories.first;
    final headerLabel = first.timeAgoLabel.contains('năm')
        ? 'Ngày này năm xưa'
        : 'Nhìn lại 1 tháng trước';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF261822), Color(0xFF221D14)]
                : const [Color(0xFFFFF1F7), Color(0xFFFFFBEB)],
          ),
          border: Border.all(
            color: AppTheme.cutePink.withValues(alpha: isDark ? 0.42 : 0.45),
          ),
          boxShadow: AppTheme.cardShadows(isDark: isDark, intensity: 0.78),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.cutePinkGradient,
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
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
                        headerLabel,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${memories.length} kỷ niệm đúng ngày ${AppDateUtils.formatVn(selectedDate).substring(0, 5)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final mem in memories.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: BouncyTap(
                  scaleDown: 0.98,
                  onTap: () => _openMemoryDetail(context, mem),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: AppTheme.cutePink.withValues(alpha: 0.24),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          mem.isMoment
                              ? Icons.photo_camera_rounded
                              : Icons.menu_book_rounded,
                          size: 17,
                          color: mem.isMoment
                              ? AppTheme.cutePinkDeep
                              : AppTheme.accentWarm,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${mem.timeAgoLabel} · ${AppDateUtils.formatVn(mem.isoDate)}'
                                '${mem.mood != null ? ' ${mem.mood!.emoji}' : ''}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: mem.isMoment
                                      ? AppTheme.cutePinkDeep
                                      : AppTheme.accentWarm,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mem.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.32,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
