import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/activity_model.dart';
import '../models/calendar_model.dart';
import '../models/daily_todo_model.dart';
import '../models/day_counter_model.dart';
import '../models/eisenhower_goal_model.dart';
import '../models/future_letter_model.dart';
import '../models/journal_entry_model.dart';
import '../models/life_goal_model.dart';
import '../models/metric_model.dart';
import '../models/moment_model.dart';
import '../models/permanent_note_model.dart';
import 'premium_ui.dart';
import 'rich_text_editor.dart';

enum SearchResultCategory {
  all('Tất cả', Icons.search_rounded, AppTheme.aquaSplashDeep),
  journal('Nhật ký', Icons.menu_book_rounded, AppTheme.accentLavender),
  notes('Ghi chú', Icons.push_pin_rounded, AppTheme.accentAmber),
  moments('Khoảnh khắc', Icons.photo_library_rounded, AppTheme.cutePinkDeep),
  goals('Mục tiêu', Icons.flag_rounded, AppTheme.accentCoral),
  letters('Thư', Icons.mail_rounded, AppTheme.accentPink),
  tasksAndCalendar(
    'Việc & Lịch',
    Icons.event_note_rounded,
    AppTheme.accentEmerald,
  );

  const SearchResultCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class GlobalSearchHit {
  const GlobalSearchHit({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.fullText,
    required this.dateLabel,
    required this.icon,
    required this.accent,
    required this.targetTabIndex,
    this.targetIsoDate,
    this.isFutureLetter = false,
  });

  final String id;
  final SearchResultCategory category;
  final String title;
  final String subtitle;
  final String fullText;
  final String dateLabel;
  final IconData icon;
  final Color accent;
  final int targetTabIndex;
  final String? targetIsoDate;
  final bool isFutureLetter;
}

/// Chuẩn hóa chuỗi tiếng Việt không dấu để tìm kiếm linh hoạt ("nhat ky" vẫn khớp "Nhật ký").
String foldVietnameseSearch(String input) {
  final lower = input.toLowerCase();
  const pairs = <List<String>>[
    ['áàảãạăắằẳẵặâấầẩẫậ', 'a'],
    ['éèẻẽẹêếềểễệ', 'e'],
    ['íìỉĩị', 'i'],
    ['óòỏõọôốồổỗộơớờởỡợ', 'o'],
    ['úùủũụưứừửữự', 'u'],
    ['ýỳỷỹỵ', 'y'],
    ['đ', 'd'],
  ];
  final sb = StringBuffer();
  for (int i = 0; i < lower.length; i++) {
    final ch = lower[i];
    String mapped = ch;
    for (final p in pairs) {
      if (p[0].contains(ch)) {
        mapped = p[1];
        break;
      }
    }
    sb.write(mapped);
  }
  return sb.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Công cụ tìm kiếm toàn app (dùng chung cho UI & kiểm thử unit test).
List<GlobalSearchHit> runGlobalAppSearch({
  required String query,
  required List<JournalEntryModel> journalEntries,
  required List<PermanentNoteModel> permanentNotes,
  required List<PermanentNoteSectionModel> permanentNoteSections,
  required List<MomentModel> moments,
  required List<LifeGoalModel> lifeGoals,
  required List<FutureLetterModel> futureLetters,
  required List<EisenhowerGoalModel> goals,
  required List<DailyTodoModel> todos,
  required List<ActivityModel> activities,
  required List<DayCounterModel> counters,
  required List<MetricModel> metrics,
  required List<CalendarEventModel> calendarEvents,
}) {
  final foldedQuery = foldVietnameseSearch(query);
  if (foldedQuery.isEmpty) return const <GlobalSearchHit>[];
  final tokens =
      foldedQuery.split(' ').where((t) => t.trim().isNotEmpty).toList();
  if (tokens.isEmpty) return const <GlobalSearchHit>[];

  bool matchesAll(String haystack) {
    final folded = foldVietnameseSearch(haystack);
    for (final t in tokens) {
      if (!folded.contains(t)) return false;
    }
    return true;
  }

  final sectionNameById = <String, String>{
    for (final s in permanentNoteSections) s.id: s.title,
  };
  final hits = <GlobalSearchHit>[];

  // 1. Nhật ký (Tab 2)
  for (final j in journalEntries) {
    final vnDate = AppDateUtils.formatVn(j.entryDate);
    final plain = RichTextFormatter.stripFormatting(j.content);
    final hay = '$plain $vnDate ${j.entryDate}';
    if (matchesAll(hay)) {
      final firstLine = plain
          .split('\n')
          .map((l) => l.trim())
          .firstWhere((l) => l.isNotEmpty, orElse: () => 'Nhật ký $vnDate');
      hits.add(
        GlobalSearchHit(
          id: 'journal_${j.id}',
          category: SearchResultCategory.journal,
          title: firstLine,
          subtitle: 'Nhật ký · $vnDate',
          fullText: j.content,
          dateLabel: vnDate,
          icon: Icons.menu_book_rounded,
          accent: AppTheme.accentLavender,
          targetTabIndex: 2,
          targetIsoDate: j.entryDate,
        ),
      );
    }
  }

  // 2. Ghi chú Vĩnh viễn (Tab 2)
  for (final n in permanentNotes) {
    final secName = sectionNameById[n.sectionId ?? ''] ?? 'Ghi chú chung';
    final plainContent = RichTextFormatter.stripFormatting(n.content);
    final plainExtra = RichTextFormatter.stripFormatting(n.trimmedExtraContent);
    final hay = '${n.title} $plainContent $plainExtra $secName';
    if (matchesAll(hay)) {
      final combinedFull = [
        if (n.content.trim().isNotEmpty) n.content.trim(),
        if (n.hasExtraContent) '## Nội dung bổ sung\n${n.trimmedExtraContent}',
      ].join('\n\n');
      hits.add(
        GlobalSearchHit(
          id: 'note_${n.id}',
          category: SearchResultCategory.notes,
          title: n.title.trim().isNotEmpty ? n.title : 'Ghi chú không tiêu đề',
          subtitle: 'Ghi chú Vĩnh viễn · $secName',
          fullText: combinedFull.isNotEmpty ? combinedFull : n.title,
          dateLabel: secName,
          icon: Icons.push_pin_rounded,
          accent: AppTheme.accentAmber,
          targetTabIndex: 2,
        ),
      );
    }
  }

  // 3. Khoảnh khắc (Tab 4)
  for (final m in moments) {
    final vnDate = AppDateUtils.formatVn(m.momentDate);
    final hay = '${m.caption} $vnDate ${m.momentDate}';
    if (matchesAll(hay)) {
      final mediaCount = m.effectiveMediaItems.length;
      hits.add(
        GlobalSearchHit(
          id: 'moment_${m.id}',
          category: SearchResultCategory.moments,
          title: m.caption.trim().isNotEmpty
              ? m.caption.trim()
              : 'Khoảnh khắc ngày $vnDate',
          subtitle: 'Khoảnh khắc · $vnDate · $mediaCount tệp',
          fullText: m.caption.trim().isNotEmpty
              ? m.caption
              : 'Khoảnh khắc lưu ngày $vnDate ($mediaCount ảnh/video)',
          dateLabel: vnDate,
          icon: Icons.photo_library_rounded,
          accent: AppTheme.cutePinkDeep,
          targetTabIndex: 4,
          targetIsoDate: m.momentDate,
        ),
      );
    }
  }

  // 4. Mục tiêu Cuộc đời (Tab 2)
  for (final lg in lifeGoals) {
    final stepsText = lg.steps.map((s) => s.title).join(' ');
    final hay =
        '${lg.title} ${lg.note ?? ''} ${lg.targetMilestone ?? ''} $stepsText';
    if (matchesAll(hay)) {
      final doneSteps = lg.steps.where((s) => s.isDone).length;
      final stepNote = lg.steps.isNotEmpty
          ? ' · $doneSteps/${lg.steps.length} bước'
          : '';
      hits.add(
        GlobalSearchHit(
          id: 'lifegoal_${lg.id}',
          category: SearchResultCategory.goals,
          title: lg.title,
          subtitle: 'Mục tiêu Cuộc đời$stepNote',
          fullText: [
            if ((lg.note ?? '').trim().isNotEmpty) lg.note!.trim(),
            if (lg.steps.isNotEmpty)
              'Lộ trình:\n${lg.steps.map((s) => '${s.isDone ? '✓' : '○'} ${s.title}').join('\n')}',
          ].join('\n\n'),
          dateLabel: lg.isCompleted ? 'Hoàn thành' : 'Đang thực hiện',
          icon: Icons.flag_rounded,
          accent: AppTheme.accentWarm,
          targetTabIndex: 2,
        ),
      );
    }
  }

  // 5. Ma Trận Eisenhower (Tab 1)
  for (final g in goals) {
    final dueLabel =
        g.dueDate != null ? AppDateUtils.formatDateTimeVn(g.dueDate!) : '';
    final hay =
        '${g.title} ${g.note ?? ''} $dueLabel ${g.quadrant.title} ${g.quadrant.code}';
    if (matchesAll(hay)) {
      hits.add(
        GlobalSearchHit(
          id: 'matrix_${g.id}',
          category: SearchResultCategory.goals,
          title: g.title,
          subtitle: 'Ma Trận · ${g.quadrant.code}'
              '${dueLabel.isNotEmpty ? ' · Hạn $dueLabel' : ''}',
          fullText: (g.note ?? '').trim().isNotEmpty ? g.note! : g.title,
          dateLabel: dueLabel.isNotEmpty ? dueLabel : g.quadrant.code,
          icon: Icons.grid_view_rounded,
          accent: AppTheme.accentCoral,
          targetTabIndex: 1,
        ),
      );
    }
  }

  // 6. Thư gửi Tương lai (tuyệt đối KHÔNG tìm/lộ nội dung thư chưa tới ngày mở!)
  for (final l in futureLetters) {
    final delivered = l.isDelivered();
    final deliverVn = AppDateUtils.formatVn(l.deliverDate);
    final plainLetter =
        delivered ? RichTextFormatter.stripFormatting(l.content) : '';
    final hay = delivered
        ? '${l.title} $plainLetter $deliverVn ${l.deliverDate}'
        : '${l.title} $deliverVn ${l.deliverDate}';
    if (matchesAll(hay)) {
      hits.add(
        GlobalSearchHit(
          id: 'letter_${l.id}',
          category: SearchResultCategory.letters,
          title: l.title,
          subtitle: delivered
              ? 'Thư Tương lai · Đã mở ($deliverVn)'
              : 'Thư Tương lai · Đang niêm phong tới $deliverVn',
          fullText: delivered
              ? l.content
              : 'Bức thư này đang được niêm phong và sẽ mở vào ngày $deliverVn.',
          dateLabel: deliverVn,
          icon: delivered ? Icons.drafts_rounded : Icons.mail_lock_rounded,
          accent: AppTheme.accentPink,
          targetTabIndex: 2,
          isFutureLetter: true,
        ),
      );
    }
  }

  // 7. Việc cần làm (Tab 0)
  for (final t in todos) {
    final vnDate = AppDateUtils.formatVn(t.targetDate);
    final hay = '${t.title} $vnDate ${t.targetDate}';
    if (matchesAll(hay)) {
      hits.add(
        GlobalSearchHit(
          id: 'todo_${t.id}',
          category: SearchResultCategory.tasksAndCalendar,
          title: t.title,
          subtitle: 'Việc cần làm · $vnDate · '
              '${t.isCompleted ? 'Đã xong' : 'Chưa xong'}',
          fullText: t.title,
          dateLabel: vnDate,
          icon: Icons.checklist_rounded,
          accent: AppTheme.accentCoral,
          targetTabIndex: 0,
          targetIsoDate: t.targetDate,
        ),
      );
    }
  }

  // 8. Hoạt động (+1) & Đếm ngày & Chỉ số
  for (final a in activities) {
    if (matchesAll(a.name)) {
      hits.add(
        GlobalSearchHit(
          id: 'act_${a.id}',
          category: SearchResultCategory.tasksAndCalendar,
          title: a.name,
          subtitle: a.isArchived ? 'Hoạt động (Đã lưu trữ)' : 'Hoạt động (+1)',
          fullText: a.name,
          dateLabel: 'Hoạt động',
          icon: Icons.local_fire_department_rounded,
          accent: AppTheme.streakDuoOrange,
          targetTabIndex: 0,
        ),
      );
    }
  }

  for (final c in counters) {
    final vnDate = AppDateUtils.formatVn(c.referenceDate);
    if (matchesAll('${c.title} $vnDate ${c.referenceDate}')) {
      hits.add(
        GlobalSearchHit(
          id: 'counter_${c.id}',
          category: SearchResultCategory.tasksAndCalendar,
          title: c.title,
          subtitle: '${c.mode.label} · ${c.displayDays} ngày · Mốc $vnDate',
          fullText: '${c.title}\n${c.mode.label}: ${c.displayDays} ngày (mốc $vnDate)',
          dateLabel: vnDate,
          icon: Icons.hourglass_bottom_rounded,
          accent: AppTheme.accentAmber,
          targetTabIndex: 0,
        ),
      );
    }
  }

  for (final mt in metrics) {
    if (matchesAll('${mt.name} ${mt.unit}')) {
      hits.add(
        GlobalSearchHit(
          id: 'metric_${mt.id}',
          category: SearchResultCategory.tasksAndCalendar,
          title: '${mt.name} (${mt.unit})',
          subtitle: 'Hồ sơ Chỉ số',
          fullText: 'Chỉ số: ${mt.name} · Đơn vị: ${mt.unit}',
          dateLabel: 'Chỉ số',
          icon: Icons.monitor_weight_rounded,
          accent: AppTheme.accentEmerald,
          targetTabIndex: 3,
        ),
      );
    }
  }

  // 9. Sự kiện Lịch (Tab 5)
  for (final ev in calendarEvents) {
    final vnDate = AppDateUtils.formatVn(ev.eventDate);
    final hay = '${ev.title} ${ev.note ?? ''} $vnDate ${ev.eventDate}';
    if (matchesAll(hay)) {
      hits.add(
        GlobalSearchHit(
          id: 'cal_${ev.id}',
          category: SearchResultCategory.tasksAndCalendar,
          title: ev.title,
          subtitle: 'Sự kiện Lịch · $vnDate',
          fullText: (ev.note ?? '').trim().isNotEmpty ? ev.note! : ev.title,
          dateLabel: vnDate,
          icon: Icons.calendar_month_rounded,
          accent: AppTheme.accentOrange,
          targetTabIndex: 5,
          targetIsoDate: ev.eventDate,
        ),
      );
    }
  }

  return hits;
}

/// Mở bảng Tìm kiếm nhanh toàn app LifeLog (hỗ trợ tìm không dấu xuyên suốt nhiều năm).
Future<void> showGlobalSearchSheet({
  required BuildContext context,
  required List<JournalEntryModel> journalEntries,
  required List<PermanentNoteModel> permanentNotes,
  required List<PermanentNoteSectionModel> permanentNoteSections,
  required List<MomentModel> moments,
  required List<LifeGoalModel> lifeGoals,
  required List<FutureLetterModel> futureLetters,
  required List<EisenhowerGoalModel> goals,
  required List<DailyTodoModel> todos,
  required List<ActivityModel> activities,
  required List<DayCounterModel> counters,
  required List<MetricModel> metrics,
  required List<CalendarEventModel> calendarEvents,
  required void Function(int tabIndex, {String? isoDate, bool openMailbox})
      onNavigateToHit,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _GlobalSearchSheet(
      journalEntries: journalEntries,
      permanentNotes: permanentNotes,
      permanentNoteSections: permanentNoteSections,
      moments: moments,
      lifeGoals: lifeGoals,
      futureLetters: futureLetters,
      goals: goals,
      todos: todos,
      activities: activities,
      counters: counters,
      metrics: metrics,
      calendarEvents: calendarEvents,
      onNavigateToHit: onNavigateToHit,
    ),
  );
}

class _GlobalSearchSheet extends StatefulWidget {
  const _GlobalSearchSheet({
    required this.journalEntries,
    required this.permanentNotes,
    required this.permanentNoteSections,
    required this.moments,
    required this.lifeGoals,
    required this.futureLetters,
    required this.goals,
    required this.todos,
    required this.activities,
    required this.counters,
    required this.metrics,
    required this.calendarEvents,
    required this.onNavigateToHit,
  });

  final List<JournalEntryModel> journalEntries;
  final List<PermanentNoteModel> permanentNotes;
  final List<PermanentNoteSectionModel> permanentNoteSections;
  final List<MomentModel> moments;
  final List<LifeGoalModel> lifeGoals;
  final List<FutureLetterModel> futureLetters;
  final List<EisenhowerGoalModel> goals;
  final List<DailyTodoModel> todos;
  final List<ActivityModel> activities;
  final List<DayCounterModel> counters;
  final List<MetricModel> metrics;
  final List<CalendarEventModel> calendarEvents;
  final void Function(int tabIndex, {String? isoDate, bool openMailbox})
      onNavigateToHit;

  @override
  State<_GlobalSearchSheet> createState() => _GlobalSearchSheetState();
}

class _GlobalSearchSheetState extends State<_GlobalSearchSheet> {
  final _queryCtrl = TextEditingController();
  SearchResultCategory _selectedCat = SearchResultCategory.all;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  void _openHitDetail(GlobalSearchHit hit) {
    HapticFeedback.selectionClick();
    showDetailInfoSheet(
      context,
      headerTitle: hit.category.label,
      headerIcon: hit.icon,
      accent: hit.accent,
      badgeText: hit.dateLabel,
      mainTitle: hit.title,
      bodySectionTitle: 'Nội dung chi tiết',
      bodyText: hit.fullText,
      renderRichBody: hit.category == SearchResultCategory.journal ||
          hit.category == SearchResultCategory.notes ||
          hit.category == SearchResultCategory.letters,
      extraActionsBuilder: (detailCtx) => [
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(detailCtx);
            Navigator.pop(context);
            widget.onNavigateToHit(
              hit.targetTabIndex,
              isoDate: hit.targetIsoDate,
              openMailbox: hit.isFutureLetter,
            );
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.aquaSplashDeep,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(
            Icons.open_in_new_rounded,
            size: 17,
            color: Colors.white,
          ),
          label: const Text(
            'Đi tới mục này',
            style: TextStyle(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenH = MediaQuery.of(context).size.height;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final query = _queryCtrl.text;

    final allHits = runGlobalAppSearch(
      query: query,
      journalEntries: widget.journalEntries,
      permanentNotes: widget.permanentNotes,
      permanentNoteSections: widget.permanentNoteSections,
      moments: widget.moments,
      lifeGoals: widget.lifeGoals,
      futureLetters: widget.futureLetters,
      goals: widget.goals,
      todos: widget.todos,
      activities: widget.activities,
      counters: widget.counters,
      metrics: widget.metrics,
      calendarEvents: widget.calendarEvents,
    );

    final filteredHits = _selectedCat == SearchResultCategory.all
        ? allHits
        : allHits.where((h) => h.category == _selectedCat).toList();

    return Container(
      constraints: BoxConstraints(maxHeight: screenH * 0.90),
      padding: EdgeInsets.fromLTRB(18, 12, 18, 16 + bottomInset),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4.5,
              decoration: BoxDecoration(
                color: AppTheme.aquaSplash.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: AppTheme.aquaSplashGradient,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.search_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tìm kiếm nhanh toàn LifeLog',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Tìm Nhật ký, Ghi chú, Khoảnh khắc, Mục tiêu, Việc & Lịch (hỗ trợ gõ không dấu)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _queryCtrl,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppTheme.aquaSplashDeep,
              ),
              hintText: 'Nhập từ khóa, năm (vd: 2026, chạy bộ, nhật ký)...',
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _queryCtrl.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.clear_rounded, size: 19),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),

          // Bộ lọc phân khu kết quả
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: SearchResultCategory.values.map((cat) {
                final count = cat == SearchResultCategory.all
                    ? allHits.length
                    : allHits.where((h) => h.category == cat).length;
                final selected = _selectedCat == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: BouncyTap(
                    scaleDown: 0.94,
                    onTap: () => setState(() => _selectedCat = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.5,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: selected
                            ? cat.color
                            : (isDark
                                ? AppTheme.darkSubtleSurface
                                : AppTheme.lightSubtleSurface),
                        border: Border.all(
                          color: selected
                              ? cat.color
                              : (isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder),
                        ),
                      ),
                      child: Text(
                        query.trim().isNotEmpty
                            ? '${cat.label} ($count)'
                            : cat.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: selected
                              ? Colors.white
                              : (isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: query.trim().isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.manage_search_rounded,
                          size: 46,
                          color: AppTheme.aquaSplash.withValues(alpha: 0.8),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Gõ bất kỳ từ khóa hoặc năm nào để tìm ngay',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ví dụ: "2026", "sinh nhật", "chay bo", "du lich"...',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : filteredHits.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Không tìm thấy kết quả nào cho "$query"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: filteredHits.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final hit = filteredHits[index];
                          return InkWell(
                            onTap: () => _openHitDetail(hit),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: hit.accent.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: hit.accent.withValues(alpha: 0.14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      hit.icon,
                                      size: 19,
                                      color: hit.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          hit.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          hit.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 19,
                                    color: Colors.grey.shade400,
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
