import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/visual_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/future_letter_model.dart';
import '../../models/gamification_model.dart';
import '../../models/journal_entry_model.dart';
import '../../models/life_goal_model.dart';
import '../../models/permanent_note_model.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/global_search_sheet.dart'
    show foldVietnameseSearch, matchesExactSearchPhrase;
import '../../widgets/note_video_player_dialog.dart';
import '../../widgets/premium_ui.dart';
import '../../widgets/rich_text_editor.dart';
import 'future_mailbox_sheet.dart';

enum _PermNoteFilter { all, starred, checklist, hasDoneTick, hasMedia, hasExtra }

enum _PermNoteSort {
  updatedDesc('Mới cập nhật'),
  oldestAsc('Cũ nhất'),
  titleAsc('Tên A → Z'),
  starredFirst('Sao ưu tiên');

  const _PermNoteSort(this.label);
  final String label;
}

enum _LifeGoalFilter { all, starred, inProgress, completed, hasSteps }

enum _LifeGoalSort {
  defaultOrder('Mặc định'),
  newestDesc('Mới nhất'),
  starredFirst('Sao ưu tiên'),
  progressDesc('Tiến độ cao'),
  titleAsc('Tên A → Z');

  const _LifeGoalSort(this.label);
  final String label;
}

/// Vật lý cuộn ngang đầm tay nhưng linh hoạt cho thanh Phần Ghi chú & Mục tiêu:
/// - Kéo nhẹ / lướt chậm di chuyển êm và dễ căn.
/// - Lướt mạnh / vuốt nhanh tăng tốc mượt lên tối đa.
/// Pha nhẹ màu chủ đạo vào màu mực chữ cho Nhật ký, Ghi chú & Mục tiêu
/// để tạo bản sắc riêng của từng khu vực mà vẫn giữ độ tương phản sắc nét ở cả Sáng & Tối.
Color _tintedSectionInk(Color accent, bool isDark, {double strength = 0.28}) {
  final baseInk = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  final factor = isDark ? (strength * 0.92).clamp(0.0, 0.55) : strength.clamp(0.0, 0.55);
  return Color.lerp(baseInk, accent, factor) ?? baseInk;
}

class _ProgressiveDragScrollPhysics extends ClampingScrollPhysics {
  const _ProgressiveDragScrollPhysics({super.parent});

  @override
  _ProgressiveDragScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _ProgressiveDragScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  double get dragStartDistanceMotionThreshold => 5.0;

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final absOffset = offset.abs();
    double scale;
    if (absOffset <= 8.0) {
      scale = 0.78;
    } else if (absOffset >= 20.0) {
      scale = 1.0;
    } else {
      final t = (absOffset - 8.0) / 12.0;
      scale = 0.78 + 0.22 * t;
    }
    return super.applyPhysicsToUserOffset(position, offset * scale);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final speed = velocity.abs();
    if (speed == 0) {
      return super.createBallisticSimulation(position, velocity);
    }
    double factor;
    if (speed < 900.0) {
      factor = 0.42;
    } else if (speed >= 2000.0) {
      factor = 1.0;
    } else {
      final t = (speed - 900.0) / 1100.0;
      factor = 0.42 + 0.58 * (t * t);
    }
    return super.createBallisticSimulation(position, velocity * factor);
  }
}

const List<({String title, String color, String icon})> _kSectionSuggestions = [
  (title: 'Tiếng Anh', color: '#0EA5E9', icon: 'book'),
  (title: 'Ý tưởng', color: '#8B5CF6', icon: 'idea'),
  (title: 'Công việc', color: '#10B981', icon: 'work'),
  (title: 'Tài chính', color: '#F59E0B', icon: 'money'),
  (title: 'Học tập', color: '#EC4899', icon: 'school'),
];

const List<({String title, String color, String icon})>
    _kLifeGoalSectionSuggestions = [
  (title: 'Sự nghiệp', color: '#0284C7', icon: 'work'),
  (title: 'Tài chính', color: '#F59E0B', icon: 'money'),
  (title: 'Sức khỏe', color: '#10B981', icon: 'heart'),
  (title: 'Du lịch', color: '#EC4899', icon: 'plane'),
  (title: 'Gia đình', color: '#F43F5E', icon: 'home'),
  (title: 'Học tập', color: '#8B5CF6', icon: 'school'),
];

/// Tab 3 (giữa Ma trận và Chỉ số):
/// 1) Nhật ký hằng ngày kiểu cuốn tập có dòng kẻ ngang + Xem nhiều ngày (+12 XP/dòng)
/// 2) Thư gửi Tương lai (niêm phong ẩn nội dung, khóa 30 ngày / 7 ngày / <7 ngày, mở đọc khi tới ngày)
/// 3) Ghi chú Vĩnh viễn (chia Phần/Chủ đề tách biệt + đính kèm Ảnh/Chụp ảnh & Video lưu cục bộ)
/// 4) Mục tiêu Cuộc đời (Trong năm / 1–3 năm / Cả đời + Phần tùy chỉnh giống Ghi chú + checklist từng bước, +50 XP)
class JournalTab extends StatefulWidget {
  const JournalTab({
    super.key,
    required this.selectedDate,
    required this.journalEntries,
    required this.futureLetters,
    this.permanentNoteSections = const <PermanentNoteSectionModel>[],
    this.permanentNoteTabOrder = const <String>[],
    this.hiddenPermanentNoteSectionIds = const <String>{},
    this.generalNoteDefaultStyle = PermanentNoteStyle.normal,
    this.permanentNotes = const <PermanentNoteModel>[],
    this.lifeGoalSections = const <LifeGoalSectionModel>[],
    this.lifeGoalTabOrder = const <String>[],
    this.hiddenLifeGoalSectionIds = const <String>{},
    required this.lifeGoals,
    this.xpPerLifeGoal = GamificationSummary.kXpPerLifeGoal,
    required this.onAddJournalEntry,
    this.onAddJournalEntryWithMood,
    this.onUpdateJournalEntry,
    required this.onDeleteJournalEntry,
    required this.onCreateFutureLetter,
    required this.onUpdateFutureLetter,
    required this.onMarkFutureLetterRead,
    required this.onArchiveFutureLetter,
    required this.onDeleteFutureLetter,
    this.loadFutureLetterMediaBytes,
    required this.onOpenMailbox,
    this.onCreatePermanentNoteSection,
    this.onUpdatePermanentNoteSection,
    this.onDeletePermanentNoteSection,
    this.onReorderPermanentNoteSections,
    this.onSaveHiddenPermanentNoteSectionIds,
    this.onSaveHiddenLifeGoalSectionIds,
    this.onChangeGeneralNoteDefaultStyle,
    this.onSetPermanentNoteSectionStyle,
    this.loadNoteMediaBytes,
    this.onCreatePermanentNote,
    this.onUpdatePermanentNote,
    this.onTogglePermanentNoteStarred,
    this.onTogglePermanentNoteDone,
    this.onUpdatePermanentNoteChecklist,
    this.onDeletePermanentNote,
    this.onCreateLifeGoalSection,
    this.onUpdateLifeGoalSection,
    this.onDeleteLifeGoalSection,
    this.onReorderLifeGoalSections,
    required this.onCreateLifeGoal,
    required this.onUpdateLifeGoal,
    this.onUpdateLifeGoalSteps,
    this.onArchiveLifeGoal,
    this.onToggleLifeGoalStarred,
    required this.onToggleLifeGoal,
    required this.onDeleteLifeGoal,
  });

  final String selectedDate;
  final List<JournalEntryModel> journalEntries;
  final List<FutureLetterModel> futureLetters;
  final List<PermanentNoteSectionModel> permanentNoteSections;
  final List<String> permanentNoteTabOrder;
  final Set<String> hiddenPermanentNoteSectionIds;
  final PermanentNoteStyle generalNoteDefaultStyle;
  final List<PermanentNoteModel> permanentNotes;
  final List<LifeGoalSectionModel> lifeGoalSections;
  final List<String> lifeGoalTabOrder;
  final Set<String> hiddenLifeGoalSectionIds;
  final List<LifeGoalModel> lifeGoals;
  final int xpPerLifeGoal;

  final Future<void> Function({
    required String content,
    required String entryDate,
  }) onAddJournalEntry;
  final Future<void> Function({
    required String content,
    required String entryDate,
    JournalMood? mood,
  })? onAddJournalEntryWithMood;
  final Future<void> Function({
    required String entryId,
    required String content,
    JournalMood? mood,
    bool clearMood,
  })? onUpdateJournalEntry;
  final Future<void> Function(String entryId) onDeleteJournalEntry;

  final Future<void> Function({
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  }) onCreateFutureLetter;
  final Future<void> Function({
    required FutureLetterModel existing,
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment>? mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
    List<String> removedMediaIds,
  }) onUpdateFutureLetter;
  final Future<void> Function(String letterId) onMarkFutureLetterRead;
  final Future<void> Function(FutureLetterModel letter, bool archived)
      onArchiveFutureLetter;
  final Future<void> Function(FutureLetterModel letter) onDeleteFutureLetter;
  final Future<Uint8List?> Function(String mediaId)? loadFutureLetterMediaBytes;
  final VoidCallback onOpenMailbox;

  final Future<String?> Function({
    required String title,
    required String colorHex,
    String? iconKey,
    PermanentNoteStyle defaultStyle,
  })? onCreatePermanentNoteSection;
  final Future<void> Function({
    required String sectionId,
    required String title,
    required String colorHex,
    String? iconKey,
    PermanentNoteStyle? defaultStyle,
  })? onUpdatePermanentNoteSection;
  final Future<void> Function(String sectionId)? onDeletePermanentNoteSection;
  final Future<void> Function(List<String> orderedIds)?
      onReorderPermanentNoteSections;
  final Future<void> Function(Set<String> hiddenIds)?
      onSaveHiddenPermanentNoteSectionIds;
  final Future<void> Function(Set<String> hiddenIds)?
      onSaveHiddenLifeGoalSectionIds;
  final Future<void> Function(PermanentNoteStyle style)?
      onChangeGeneralNoteDefaultStyle;
  final Future<void> Function(String sectionId, PermanentNoteStyle style)?
      onSetPermanentNoteSectionStyle;
  final Future<Uint8List?> Function(String mediaId)? loadNoteMediaBytes;

  final Future<void> Function({
    String? title,
    required String content,
    String? extraContent,
    required String colorHex,
    String? iconKey,
    String? sectionId,
    PermanentNoteStyle noteStyle,
    List<NoteChecklistItem> checklistItems,
    bool hasDoneCheckbox,
    bool isDone,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  })? onCreatePermanentNote;
  final Future<void> Function({
    required String noteId,
    String? title,
    required String content,
    String? extraContent,
    required String colorHex,
    String? iconKey,
    String? sectionId,
    PermanentNoteStyle? noteStyle,
    List<NoteChecklistItem>? checklistItems,
    bool? hasDoneCheckbox,
    bool? isDone,
    List<NoteMediaAttachment>? mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
    List<String> removedMediaIds,
  })? onUpdatePermanentNote;
  final Future<void> Function(String noteId, bool starred)?
      onTogglePermanentNoteStarred;
  final Future<void> Function(String noteId, bool isDone)?
      onTogglePermanentNoteDone;
  final Future<void> Function(String noteId, List<NoteChecklistItem> items)?
      onUpdatePermanentNoteChecklist;
  final Future<void> Function(PermanentNoteModel note)? onDeletePermanentNote;

  final Future<String?> Function({
    required String title,
    required String colorHex,
    String? iconKey,
  })? onCreateLifeGoalSection;
  final Future<void> Function({
    required String sectionId,
    required String title,
    required String colorHex,
    String? iconKey,
  })? onUpdateLifeGoalSection;
  final Future<void> Function(String sectionId)? onDeleteLifeGoalSection;
  final Future<void> Function(List<String> orderedIds)?
      onReorderLifeGoalSections;

  final Future<void> Function({
    required String title,
    String? note,
    String? targetMilestone,
    LifeGoalCategory category,
    String? sectionId,
    List<LifeGoalStep> steps,
  }) onCreateLifeGoal;
  final Future<void> Function({
    required String goalId,
    required String title,
    String? note,
    String? targetMilestone,
    LifeGoalCategory category,
    String? sectionId,
    List<LifeGoalStep>? steps,
  }) onUpdateLifeGoal;
  final Future<void> Function(String goalId, List<LifeGoalStep> steps)?
      onUpdateLifeGoalSteps;
  final Future<void> Function(String goalId, bool archived)? onArchiveLifeGoal;
  final Future<void> Function(String goalId, bool starred)?
      onToggleLifeGoalStarred;
  final Future<void> Function(LifeGoalModel goal) onToggleLifeGoal;
  final Future<void> Function(String goalId) onDeleteLifeGoal;

  @override
  State<JournalTab> createState() => _JournalTabState();
}

class _EditableNoteMedia {
  const _EditableNoteMedia({
    required this.attachment,
    this.newBytes,
  });

  final NoteMediaAttachment attachment;
  final Uint8List? newBytes;
}

class _JournalTabState extends State<JournalTab> {
  final _journalCtrl =
      WysiwygRichTextController(accent: AppTheme.accentLavender);
  final _permNoteCtrl = WysiwygRichTextController(accent: AppTheme.accentTeal);
  final _permNoteSearchCtrl = TextEditingController();
  final _lifeGoalCtrl = TextEditingController();
  final _lifeGoalSearchCtrl = TextEditingController();
  JournalMood? _selectedMood;
  final _picker = ImagePicker();

  late String _viewingJournalDate;
  String? _selectedSectionId; // null = "Ghi chú chung"
  _PermNoteFilter _permNoteFilter = _PermNoteFilter.all;
  _PermNoteSort _permNoteSort = _PermNoteSort.updatedDesc;
  bool _searchAllNoteSections = false;
  bool _quickNoteHasDoneCheckbox = false;
  final Map<String, bool> _localNoteStarOverrides = <String, bool>{};
  final Map<String, bool> _localNoteDoneOverrides = <String, bool>{};
  final Map<String, List<NoteChecklistItem>> _localNoteChecklistOverrides =
      <String, List<NoteChecklistItem>>{};
  final Map<String, PermanentNoteStyle> _localSectionStyleOverrides =
      <String, PermanentNoteStyle>{};
  PermanentNoteStyle? _localGeneralNoteStyle;
  Set<String>? _localHiddenNoteSectionIds;
  Set<String>? _localHiddenLifeSectionIds;
  List<String>? _localPermSectionOrderIds;
  LifeGoalCategory? _selectedLifeGoalCategory; // null = "Tất cả"
  String? _selectedLifeGoalSectionId; // null = không lọc theo phần tùy chỉnh
  _LifeGoalFilter _lifeGoalFilter = _LifeGoalFilter.all;
  _LifeGoalSort _lifeGoalSort = _LifeGoalSort.defaultOrder;
  final Map<String, bool> _localLifeGoalStarOverrides = <String, bool>{};
  List<String>? _localLifeSectionOrderIds;

  bool _savingJournal = false;
  bool _savingPermNote = false;
  bool _savingLifeGoal = false;

  @override
  void initState() {
    super.initState();
    _viewingJournalDate = AppDateUtils.todayIso();
  }

  @override
  void didUpdateWidget(covariant JournalTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _viewingJournalDate = widget.selectedDate;
    }
    if (_selectedSectionId != null &&
        !widget.permanentNoteSections.any((s) => s.id == _selectedSectionId)) {
      _selectedSectionId = null;
    }
    if (_selectedLifeGoalSectionId != null &&
        !widget.lifeGoalSections
            .any((s) => s.id == _selectedLifeGoalSectionId)) {
      _selectedLifeGoalSectionId = null;
    }
    if (_localNoteStarOverrides.isNotEmpty) {
      final byId = <String, PermanentNoteModel>{
        for (final n in widget.permanentNotes) n.id: n,
      };
      _localNoteStarOverrides.removeWhere((id, localStar) {
        final remote = byId[id];
        return remote == null || remote.isStarred == localStar;
      });
    }
    if (_localNoteDoneOverrides.isNotEmpty) {
      final byId = <String, PermanentNoteModel>{
        for (final n in widget.permanentNotes) n.id: n,
      };
      _localNoteDoneOverrides.removeWhere((id, localDone) {
        final remote = byId[id];
        return remote == null || remote.isDone == localDone;
      });
    }
    if (_localNoteChecklistOverrides.isNotEmpty) {
      final byId = <String, PermanentNoteModel>{
        for (final n in widget.permanentNotes) n.id: n,
      };
      _localNoteChecklistOverrides.removeWhere((id, localList) {
        final remote = byId[id];
        if (remote == null) return true;
        if (remote.checklistItems.length != localList.length) return false;
        for (int i = 0; i < localList.length; i++) {
          if (remote.checklistItems[i].id != localList[i].id ||
              remote.checklistItems[i].isDone != localList[i].isDone ||
              remote.checklistItems[i].title != localList[i].title) {
            return false;
          }
        }
        return true;
      });
    }
    if (_localSectionStyleOverrides.isNotEmpty) {
      final byId = <String, PermanentNoteSectionModel>{
        for (final s in widget.permanentNoteSections) s.id: s,
      };
      _localSectionStyleOverrides.removeWhere((id, localStyle) {
        final remote = byId[id];
        return remote == null || remote.defaultStyle == localStyle;
      });
    }
    if (_localGeneralNoteStyle != null &&
        widget.generalNoteDefaultStyle == _localGeneralNoteStyle) {
      _localGeneralNoteStyle = null;
    }
    if (_localHiddenNoteSectionIds != null &&
        setEquals(
          widget.hiddenPermanentNoteSectionIds,
          _localHiddenNoteSectionIds,
        )) {
      _localHiddenNoteSectionIds = null;
    }
    if (_localHiddenLifeSectionIds != null &&
        setEquals(
          widget.hiddenLifeGoalSectionIds,
          _localHiddenLifeSectionIds,
        )) {
      _localHiddenLifeSectionIds = null;
    }
    if (_localLifeGoalStarOverrides.isNotEmpty) {
      final byId = <String, LifeGoalModel>{
        for (final g in widget.lifeGoals) g.id: g,
      };
      _localLifeGoalStarOverrides.removeWhere((id, localStar) {
        final remote = byId[id];
        return remote == null || remote.isStarred == localStar;
      });
    }
    if (_localPermSectionOrderIds != null) {
      final remoteOrder = PermanentNoteSectionModel.resolveTabOrder(
        customSections: widget.permanentNoteSections,
        savedOrder: widget.permanentNoteTabOrder,
      );
      final sameSet = remoteOrder.length == _localPermSectionOrderIds!.length &&
          remoteOrder.toSet().containsAll(_localPermSectionOrderIds!);
      if (!sameSet || listEquals(remoteOrder, _localPermSectionOrderIds)) {
        _localPermSectionOrderIds = null;
      }
    }
    if (_localLifeSectionOrderIds != null) {
      final remoteOrder = LifeGoalSectionModel.resolveTabOrder(
        customSections: widget.lifeGoalSections,
        savedOrder: widget.lifeGoalTabOrder,
      );
      final sameSet = remoteOrder.length == _localLifeSectionOrderIds!.length &&
          remoteOrder.toSet().containsAll(_localLifeSectionOrderIds!);
      if (!sameSet || listEquals(remoteOrder, _localLifeSectionOrderIds)) {
        _localLifeSectionOrderIds = null;
      }
    }
  }

  @override
  void dispose() {
    _journalCtrl.dispose();
    _permNoteCtrl.dispose();
    _permNoteSearchCtrl.dispose();
    _lifeGoalCtrl.dispose();
    _lifeGoalSearchCtrl.dispose();
    super.dispose();
  }

  bool _isNoteStarred(PermanentNoteModel note) {
    return _localNoteStarOverrides[note.id] ?? note.isStarred;
  }

  Future<void> _handleToggleNoteStarred(PermanentNoteModel note) async {
    HapticFeedback.selectionClick();
    final next = !_isNoteStarred(note);
    setState(() => _localNoteStarOverrides[note.id] = next);
    await widget.onTogglePermanentNoteStarred?.call(note.id, next);
  }

  bool _isNoteDone(PermanentNoteModel note) {
    return _localNoteDoneOverrides[note.id] ?? note.isDone;
  }

  List<NoteChecklistItem> _effectiveNoteChecklist(PermanentNoteModel note) {
    return _localNoteChecklistOverrides[note.id] ?? note.checklistItems;
  }

  Future<void> _handleToggleNoteDone(PermanentNoteModel note) async {
    HapticFeedback.selectionClick();
    final next = !_isNoteDone(note);
    setState(() => _localNoteDoneOverrides[note.id] = next);
    await widget.onTogglePermanentNoteDone?.call(note.id, next);
  }

  Future<void> _handleUpdateNoteChecklist(
    PermanentNoteModel note,
    List<NoteChecklistItem> nextItems,
  ) async {
    HapticFeedback.selectionClick();
    setState(() => _localNoteChecklistOverrides[note.id] = nextItems);
    await widget.onUpdatePermanentNoteChecklist?.call(note.id, nextItems);
  }

  PermanentNoteStyle _effectiveSectionStyle(PermanentNoteSectionModel? sec) {
    if (sec == null) {
      return _localGeneralNoteStyle ?? widget.generalNoteDefaultStyle;
    }
    return _localSectionStyleOverrides[sec.id] ?? sec.defaultStyle;
  }

  Future<void> _handleChangeActiveSectionStyle(
    PermanentNoteSectionModel? sec,
    PermanentNoteStyle nextStyle,
  ) async {
    HapticFeedback.selectionClick();
    if (sec == null) {
      setState(() => _localGeneralNoteStyle = nextStyle);
      await widget.onChangeGeneralNoteDefaultStyle?.call(nextStyle);
    } else {
      setState(() => _localSectionStyleOverrides[sec.id] = nextStyle);
      await widget.onSetPermanentNoteSectionStyle?.call(sec.id, nextStyle);
    }
  }

  Set<String> get _effectiveHiddenNoteSectionIds =>
      _localHiddenNoteSectionIds ?? widget.hiddenPermanentNoteSectionIds;

  Set<String> get _effectiveHiddenLifeSectionIds =>
      _localHiddenLifeSectionIds ?? widget.hiddenLifeGoalSectionIds;

  Future<void> _toggleHiddenNoteSection(String tabId) async {
    HapticFeedback.selectionClick();
    final next = Set<String>.from(_effectiveHiddenNoteSectionIds);
    if (!next.remove(tabId)) {
      next.add(tabId);
    }
    setState(() => _localHiddenNoteSectionIds = next);
    await widget.onSaveHiddenPermanentNoteSectionIds?.call(next);
  }

  Future<void> _toggleHiddenLifeSection(String tabId) async {
    HapticFeedback.selectionClick();
    final next = Set<String>.from(_effectiveHiddenLifeSectionIds);
    if (!next.remove(tabId)) {
      next.add(tabId);
    }
    setState(() => _localHiddenLifeSectionIds = next);
    await widget.onSaveHiddenLifeGoalSectionIds?.call(next);
  }

  String _lifeGoalTabIdForGoal(LifeGoalModel g) {
    if (g.normalizedSectionId.isNotEmpty) return g.normalizedSectionId;
    return LifeGoalSectionModel.categoryTabId(g.category);
  }

  void _openNoteSectionVisibilitySheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final orderedTabs = _orderedPermanentNoteTabIds();
    final secById = <String, PermanentNoteSectionModel>{
      for (final s in widget.permanentNoteSections) s.id: s,
    };
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final hiddenIds = _effectiveHiddenNoteSectionIds;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor:
                          AppTheme.accentAmber.withValues(alpha: 0.16),
                      child: const Icon(
                        Icons.visibility_rounded,
                        color: AppTheme.accentAmber,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ẩn / Hiện phần trong Mọi phần',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Tắt công tắc để ẩn ghi chú của phần đó khỏi "Mọi phần" (chỉ thấy khi ấn trực tiếp vào phần).',
                            style: TextStyle(
                              fontSize: 11.2,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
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
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: orderedTabs.length,
                    itemBuilder: (_, idx) {
                      final tabId = orderedTabs[idx];
                      final isGeneral =
                          tabId == PermanentNoteSectionModel.kGeneralTabId;
                      final sec = isGeneral ? null : secById[tabId];
                      if (!isGeneral && sec == null) {
                        return const SizedBox.shrink();
                      }
                      final title = isGeneral ? 'Ghi chú chung' : sec!.title;
                      final color = isGeneral
                          ? AppTheme.accentTeal
                          : colorFromHex(sec!.colorHex);
                      final count = widget.permanentNotes
                          .where((n) => n.sectionTabId == tabId)
                          .length;
                      final isVisibleInAll = !hiddenIds.contains(tabId);
                      return SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 6,
                        ),
                        secondary: CircleAvatar(
                          radius: 17,
                          backgroundColor: color.withValues(alpha: 0.16),
                          child: Icon(
                            isVisibleInAll
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            size: 18,
                            color: color,
                          ),
                        ),
                        title: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          isVisibleInAll
                              ? '$count ghi chú · Đang hiện ở "Mọi phần"'
                              : '$count ghi chú · Đang ẩn khỏi "Mọi phần" (chỉ thấy khi ấn vào phần)',
                          style: TextStyle(
                            fontSize: 11,
                            color: isVisibleInAll
                                ? Colors.grey.shade500
                                : AppTheme.accentAmber,
                            fontWeight: isVisibleInAll
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                        value: isVisibleInAll,
                        activeThumbColor: color,
                        onChanged: (_) async {
                          await _toggleHiddenNoteSection(tabId);
                          setModalState(() {});
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openLifeGoalSectionVisibilitySheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final orderedTabs = _orderedLifeGoalTabIds()
        .where((id) => id != LifeGoalSectionModel.kAllTabId)
        .toList();
    final secById = <String, LifeGoalSectionModel>{
      for (final s in widget.lifeGoalSections) s.id: s,
    };
    final activeGoals = widget.lifeGoals.where((g) => !g.isArchived).toList();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final hiddenIds = _effectiveHiddenLifeSectionIds;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor:
                          AppTheme.primaryDeep.withValues(alpha: 0.16),
                      child: const Icon(
                        Icons.visibility_rounded,
                        color: AppTheme.primaryDeep,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ẩn / Hiện phần Mục tiêu ở "Tất cả"',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Tắt công tắc để ẩn toàn bộ mục tiêu của phần đó khỏi "Tất cả" — chỉ hiện khi bạn chạm vào đúng phần đó.',
                            style: TextStyle(
                              fontSize: 11.2,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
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
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: orderedTabs.length,
                    itemBuilder: (_, idx) {
                      final tabId = orderedTabs[idx];
                      final cat = LifeGoalSectionModel.categoryFromTabId(tabId);
                      final sec = cat == null ? secById[tabId] : null;
                      if (cat == null && sec == null) {
                        return const SizedBox.shrink();
                      }
                      final title = cat != null ? cat.label : sec!.title;
                      final color =
                          cat != null ? cat.color : colorFromHex(sec!.colorHex);
                      final count = activeGoals
                          .where((g) => _lifeGoalTabIdForGoal(g) == tabId)
                          .length;
                      final isVisibleInAll = !hiddenIds.contains(tabId);
                      return SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 6,
                        ),
                        secondary: CircleAvatar(
                          radius: 17,
                          backgroundColor: color.withValues(alpha: 0.16),
                          child: Icon(
                            isVisibleInAll
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            size: 18,
                            color: color,
                          ),
                        ),
                        title: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          isVisibleInAll
                              ? '$count mục tiêu · Đang hiện ở "Tất cả"'
                              : '$count mục tiêu · Đang ẩn khỏi "Tất cả" (chỉ thấy khi ấn vào phần)',
                          style: TextStyle(
                            fontSize: 11,
                            color: isVisibleInAll
                                ? Colors.grey.shade500
                                : AppTheme.accentAmber,
                            fontWeight: isVisibleInAll
                                ? FontWeight.w500
                                : FontWeight.w700,
                          ),
                        ),
                        value: isVisibleInAll,
                        activeThumbColor: color,
                        onChanged: (_) async {
                          await _toggleHiddenLifeSection(tabId);
                          setModalState(() {});
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool _isLifeGoalStarred(LifeGoalModel goal) {
    return _localLifeGoalStarOverrides[goal.id] ?? goal.isStarred;
  }

  Future<void> _handleToggleLifeGoalStarred(LifeGoalModel goal) async {
    HapticFeedback.selectionClick();
    final next = !_isLifeGoalStarred(goal);
    setState(() => _localLifeGoalStarOverrides[goal.id] = next);
    await widget.onToggleLifeGoalStarred?.call(goal.id, next);
  }

  List<String> _orderedPermanentNoteTabIds() {
    final baseOrder = PermanentNoteSectionModel.resolveTabOrder(
      customSections: widget.permanentNoteSections,
      savedOrder: widget.permanentNoteTabOrder,
    );
    final localIds = _localPermSectionOrderIds;
    if (localIds == null || localIds.length != baseOrder.length) {
      return baseOrder;
    }
    final validSet = baseOrder.toSet();
    final result = <String>[];
    final seen = <String>{};
    for (final id in localIds) {
      if (validSet.contains(id) && seen.add(id)) result.add(id);
    }
    for (final id in baseOrder) {
      if (seen.add(id)) result.add(id);
    }
    return result;
  }

  List<PermanentNoteSectionModel> _orderedPermanentNoteSections() {
    final byId = <String, PermanentNoteSectionModel>{
      for (final s in widget.permanentNoteSections) s.id: s,
    };
    final tabIds = _orderedPermanentNoteTabIds();
    return <PermanentNoteSectionModel>[
      for (final id in tabIds)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }

  List<String> _orderedLifeGoalTabIds() {
    final baseOrder = LifeGoalSectionModel.resolveTabOrder(
      customSections: widget.lifeGoalSections,
      savedOrder: widget.lifeGoalTabOrder,
    );
    final localIds = _localLifeSectionOrderIds;
    if (localIds == null || localIds.length != baseOrder.length) {
      return baseOrder;
    }
    final validSet = baseOrder.toSet();
    final result = <String>[];
    final seen = <String>{};
    for (final id in localIds) {
      if (validSet.contains(id) && seen.add(id)) result.add(id);
    }
    for (final id in baseOrder) {
      if (seen.add(id)) result.add(id);
    }
    return result;
  }

  List<LifeGoalSectionModel> _orderedLifeGoalSections() {
    final byId = <String, LifeGoalSectionModel>{
      for (final s in widget.lifeGoalSections) s.id: s,
    };
    final tabIds = _orderedLifeGoalTabIds();
    return <LifeGoalSectionModel>[
      for (final id in tabIds)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }

  void _handleReorderPermanentSections(
    List<String> currentTabIds,
    int oldIndex,
    int newIndex,
  ) {
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= currentTabIds.length ||
        newIndex < 0 ||
        newIndex >= currentTabIds.length) {
      return;
    }
    HapticFeedback.mediumImpact();
    final next = List<String>.from(currentTabIds);
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    setState(() => _localPermSectionOrderIds = next);
    widget.onReorderPermanentNoteSections?.call(next);
  }

  void _handleReorderLifeGoalSections(
    List<String> currentTabIds,
    int oldIndex,
    int newIndex,
  ) {
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= currentTabIds.length ||
        newIndex < 0 ||
        newIndex >= currentTabIds.length) {
      return;
    }
    HapticFeedback.mediumImpact();
    final next = List<String>.from(currentTabIds);
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    setState(() => _localLifeSectionOrderIds = next);
    widget.onReorderLifeGoalSections?.call(next);
  }

  Widget _buildSectionDragProxy(
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (ctx, c) {
        final t = Curves.easeOutCubic.transform(animation.value);
        return Transform.scale(
          scale: 1.0 + 0.05 * t,
          child: Material(
            color: Colors.transparent,
            elevation: 6 * t,
            shadowColor: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(12),
            child: c,
          ),
        );
      },
      child: child,
    );
  }

  PermanentNoteSectionModel? _findSectionById(String? sectionId) {
    final clean = (sectionId ?? '').trim();
    if (clean.isEmpty) return null;
    for (final s in widget.permanentNoteSections) {
      if (s.id == clean) return s;
    }
    return null;
  }

  // ===========================================================================
  // 1. NHẬT KÝ HẰNG NGÀY (CUỐN TẬP CÓ DÒNG KẺ NGANG)
  // ===========================================================================

  Future<void> _submitJournalLine() async {
    final text = _journalCtrl.toRichText();
    if (text.isEmpty || _savingJournal) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() => _savingJournal = true);
    try {
      if (widget.onAddJournalEntryWithMood != null) {
        await widget.onAddJournalEntryWithMood!(
          content: text,
          entryDate: _viewingJournalDate,
          mood: _selectedMood,
        );
      } else {
        await widget.onAddJournalEntry(
          content: text,
          entryDate: _viewingJournalDate,
        );
      }
      _journalCtrl.clear();
      setState(() => _selectedMood = null);
    } finally {
      if (mounted) setState(() => _savingJournal = false);
    }
  }

  void _shiftJournalDate(int deltaDays) {
    HapticFeedback.selectionClick();
    final cur = AppDateUtils.parseIsoDate(_viewingJournalDate);
    setState(() {
      _viewingJournalDate =
          AppDateUtils.toIsoDate(cur.add(Duration(days: deltaDays)));
    });
  }

  Future<void> _pickJournalDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showCuteDatePicker(
      context: context,
      initialDate: AppDateUtils.parseIsoDate(_viewingJournalDate),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Chọn ngày xem Nhật ký',
    );
    if (picked != null && mounted) {
      setState(() => _viewingJournalDate = AppDateUtils.toIsoDate(picked));
    }
  }

  Future<void> _confirmDeleteJournal(JournalEntryModel entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa dòng nhật ký này?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Dòng nhật ký đã chọn sẽ bị xóa khỏi trang nhật ký.',
          style: TextStyle(fontSize: 13.5),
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
      await widget.onDeleteJournalEntry(entry.id);
    }
  }

  void _openJournalDetail(JournalEntryModel entry) {
    FocusManager.instance.primaryFocus?.unfocus();
    showDetailInfoSheet(
      context,
      headerTitle: 'Chi tiết dòng nhật ký',
      headerIcon: Icons.menu_book_rounded,
      accent: AppTheme.accentLavender,
      badgeText: entry.mood != null
          ? '${entry.mood!.emoji} ${entry.mood!.label} · ${AppDateUtils.formatVn(entry.entryDate)}'
          : AppDateUtils.formatVn(entry.entryDate),
      mainTitle: entry.mood != null
          ? '${entry.mood!.emoji} Nhật ký ${AppDateUtils.formatVn(entry.entryDate)} · ${entry.mood!.label}'
          : 'Trang nhật ký ngày ${AppDateUtils.formatVn(entry.entryDate)}',
      metaRows: [
        (
          icon: Icons.access_time_rounded,
          label: 'Thời gian viết (đăng)',
          value: entry.displayPostedAt,
          valueColor: AppTheme.accentLavender,
        ),
        (
          icon: Icons.calendar_today_rounded,
          label: 'Trang nhật ký ngày',
          value: AppDateUtils.formatVn(entry.entryDate),
          valueColor: null,
        ),
      ],
      bodySectionTitle: 'NỘI DUNG NHẬT KÝ',
      bodyText: entry.content,
      renderRichBody: true,
      extraActionsBuilder: (sheetCtx) => [
        if (widget.onUpdateJournalEntry != null)
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(sheetCtx);
              _openJournalEditorSheet(entry);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentLavender,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: const Icon(
              Icons.edit_note_rounded,
              size: 18,
              color: Colors.white,
            ),
            label: const Text(
              'Chỉnh sửa',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            _confirmDeleteJournal(entry);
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
            'Xóa dòng',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  void _openJournalEditorSheet(JournalEntryModel entry) {
    FocusManager.instance.primaryFocus?.unfocus();
    final contentCtrl = WysiwygRichTextController(
      richText: entry.content,
      accent: AppTheme.accentLavender,
    );
    JournalMood? editedMood = entry.mood;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final surface = Theme.of(ctx).colorScheme.surface;
          final canSave = !saving && contentCtrl.text.trim().isNotEmpty;

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Material(
              color: surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.88,
                ),
                // unslop-anything-ignore unvirtualized-list (form chỉnh sửa 1 dòng nhật ký với 10 chip cảm xúc cố định)
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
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
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.accentLavender
                                  .withValues(alpha: 0.14),
                            ),
                            child: const Icon(
                              Icons.edit_note_rounded,
                              color: AppTheme.accentLavender,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Chỉnh sửa dòng nhật ký',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Ngày ${AppDateUtils.formatVn(entry.entryDate)}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accentLavender,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: saving ? null : () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Cảm xúc (chạm lại để bỏ chọn):',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: JournalMood.values.map((m) {
                            final active = editedMood == m;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setModalState(
                                    () => editedMood = active ? null : m,
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    color: active
                                        ? m.color.withValues(
                                            alpha: isDark ? 0.28 : 0.16,
                                          )
                                        : (isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.04)
                                            : Colors.white),
                                    border: Border.all(
                                      color: active
                                          ? m.color
                                          : (isDark
                                              ? AppTheme.darkBorder
                                              : AppTheme.lightBorder),
                                      width: active ? 1.4 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        m.emoji,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        m.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: active
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: active
                                              ? m.color
                                              : (isDark
                                                  ? Colors.grey.shade300
                                                  : Colors.grey.shade700),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      WysiwygRichTextField(
                        controller: contentCtrl,
                        accent: AppTheme.accentLavender,
                        labelText: 'Nội dung nhật ký',
                        hintText: 'Chỉnh sửa nội dung dòng nhật ký của bạn...',
                        maxLength: 15000,
                        minLines: 4,
                        maxLines: 10,
                        onChanged: () => setModalState(() {}),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: !canSave
                            ? null
                            : () async {
                                final text = contentCtrl.toRichText();
                                if (text.isEmpty) return;
                                FocusManager.instance.primaryFocus?.unfocus();
                                setModalState(() => saving = true);
                                try {
                                  await widget.onUpdateJournalEntry?.call(
                                    entryId: entry.id,
                                    content: text,
                                    mood: editedMood,
                                    clearMood: editedMood == null,
                                  );
                                  if (ctx.mounted) Navigator.pop(ctx);
                                } finally {
                                  if (ctx.mounted) {
                                    setModalState(() => saving = false);
                                  }
                                }
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.accentLavender,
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
            ),
          );
        },
      ),
    );
  }

  /// Bottom Sheet xem Nhật ký của nhiều ngày cùng lúc (gom theo từng trang ngày)
  void _openMultiDayJournalSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final grouped = <String, List<JournalEntryModel>>{};
    for (final e in widget.journalEntries) {
      grouped.putIfAbsent(e.entryDate, () => <JournalEntryModel>[]).add(e);
    }
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    String rangeFilter = 'all';
    final searchCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final now = DateTime.now();
          final todayOnly = DateTime(now.year, now.month, now.day);
          final q = searchCtrl.text.trim();

          final visibleDates = sortedDates.where((iso) {
            if (rangeFilter != 'all') {
              final dt = AppDateUtils.parseIsoDate(iso);
              final diff = todayOnly.difference(dt).inDays;
              if (rangeFilter == '7d' && diff > 7) return false;
              if (rangeFilter == '30d' && diff > 30) return false;
            }
            if (q.isNotEmpty) {
              final entries = grouped[iso] ?? const [];
              final dateStr = AppDateUtils.formatVn(iso);
              if (matchesExactSearchPhrase([dateStr, iso], q)) return true;
              return entries.any(
                (e) => matchesExactSearchPhrase(
                  [RichTextFormatter.stripFormatting(e.content)],
                  q,
                ),
              );
            }
            return true;
          }).toList();

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
            ),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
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
                          Icons.auto_stories_rounded,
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
                              'Nhật ký nhiều ngày (${sortedDates.length} ngày)',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Xem lại toàn bộ các dòng bạn đã ghi qua từng ngày',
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Column(
                    children: [
                      TextField(
                        controller: searchCtrl,
                        onChanged: (_) => setModalState(() {}),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search_rounded, size: 19),
                          hintText: 'Tìm nội dung hoặc ngày (VD: 30/11)...',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _MiniFilterPill(
                            label: 'Tất cả',
                            active: rangeFilter == 'all',
                            onTap: () =>
                                setModalState(() => rangeFilter = 'all'),
                          ),
                          const SizedBox(width: 6),
                          _MiniFilterPill(
                            label: '7 ngày qua',
                            active: rangeFilter == '7d',
                            onTap: () =>
                                setModalState(() => rangeFilter = '7d'),
                          ),
                          const SizedBox(width: 6),
                          _MiniFilterPill(
                            label: '30 ngày qua',
                            active: rangeFilter == '30d',
                            onTap: () =>
                                setModalState(() => rangeFilter = '30d'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: visibleDates.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(28),
                          child: Text(
                            'Chưa có dòng nhật ký nào phù hợp bộ lọc.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: visibleDates.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (ctx, idx) {
                            final dateIso = visibleDates[idx];
                            final items = (grouped[dateIso] ?? const [])
                                .where(
                                  (e) =>
                                      q.isEmpty ||
                                      matchesExactSearchPhrase(
                                        [
                                          RichTextFormatter.stripFormatting(
                                            e.content,
                                          ),
                                          AppDateUtils.formatVn(dateIso),
                                          dateIso,
                                        ],
                                        q,
                                      ),
                                )
                                .toList();
                            final isToday = dateIso == AppDateUtils.todayIso();

                            return Container(
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : const Color(0xFFFCFEFF),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        14, 10, 10, 8),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_rounded,
                                          size: 14,
                                          color: isToday
                                              ? AppTheme.primaryDeep
                                              : Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            isToday
                                                ? 'Hôm nay · ${AppDateUtils.formatVn(dateIso)}'
                                                : AppDateUtils.formatVn(
                                                    dateIso,
                                                  ),
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: isToday
                                                  ? (isDark
                                                      ? AppTheme.babyBlueMid
                                                      : AppTheme.primaryDeep)
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(ctx);
                                            setState(() =>
                                                _viewingJournalDate = dateIso);
                                          },
                                          style: TextButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                          child: const Text(
                                            'Mở trang này',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _RuledNotebookPage(
                                    entries: items,
                                    isDark: isDark,
                                    compact: true,
                                    onTapEntry: _openJournalDetail,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // 2B. GHI CHÚ VĨNH VIỄN — CHIA PHẦN (SECTIONS) + ĐÍNH KÈM ẢNH & VIDEO
  // ===========================================================================

  void _openSectionEditorSheet({PermanentNoteSectionModel? existing}) {
    FocusManager.instance.primaryFocus?.unfocus();
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    String colorHex = existing?.colorHex ?? '#F97316';
    PermanentNoteStyle defaultStyle =
        existing?.defaultStyle ?? PermanentNoteStyle.normal;
    String iconKey = VisualIcons.resolve(
      iconKey: existing?.iconKey,
      fallbackText: existing?.title,
      defaultKey: 'code',
    ).key;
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
            defaultKey: 'code',
          );

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.86,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form tạo/sửa ghi chú & mục tiêu với ít chip chọn cố định)
              child: SingleChildScrollView(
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
                    Row(
                      children: [
                        VisualIconBadge(
                          preset: iconPreset,
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEdit
                                ? 'Chỉnh sửa Phần ghi chú'
                                : 'Tạo Phần ghi chú mới',
                            style: const TextStyle(
                              fontSize: 15.5,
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
                    if (!isEdit) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _kSectionSuggestions.map((s) {
                          final sColor = colorFromHex(s.color);
                          final picked = titleCtrl.text.trim().toLowerCase() ==
                              s.title.toLowerCase();
                          return InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () => setModalState(() {
                              titleCtrl.text = s.title;
                              colorHex = s.color;
                              iconKey = s.icon;
                            }),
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
                              child: Text(
                                s.title,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: picked ? Colors.white : null,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      maxLength: 40,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Tên phần ghi chú *',
                        hintText: 'VD: Học tập, Tiếng Anh, Ý tưởng...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Biểu tượng phần:',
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
                      onSelected: (p) => setModalState(() => iconKey = p.key),
                    ),
                    const SizedBox(height: 12),
                    ColorPickerRow(
                      selectedHex: colorHex,
                      label: 'Màu sắc phần:',
                      onChanged: (hex) => setModalState(() => colorHex = hex),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Kiểu ghi chú mặc định cho phần này:',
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
                        for (final st in PermanentNoteStyle.values)
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () =>
                                setModalState(() => defaultStyle = st),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: defaultStyle == st
                                    ? st.color
                                    : (isDark
                                        ? AppTheme.darkSubtleSurface
                                        : st.color.withValues(alpha: 0.08)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: defaultStyle == st
                                      ? st.color
                                      : st.color.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    st.icon,
                                    size: 14,
                                    color: defaultStyle == st
                                        ? Colors.white
                                        : st.color,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    st.label,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: defaultStyle == st
                                          ? Colors.white
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      defaultStyle.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: saving || titleCtrl.text.trim().isEmpty
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                if (isEdit) {
                                  await widget.onUpdatePermanentNoteSection
                                      ?.call(
                                    sectionId: existing.id,
                                    title: titleCtrl.text.trim(),
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                    defaultStyle: defaultStyle,
                                  );
                                } else {
                                  final newId = await widget
                                      .onCreatePermanentNoteSection
                                      ?.call(
                                    title: titleCtrl.text.trim(),
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                    defaultStyle: defaultStyle,
                                  );
                                  if (newId != null &&
                                      newId.isNotEmpty &&
                                      mounted) {
                                    setState(() => _selectedSectionId = newId);
                                  }
                                }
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
                      icon: const Icon(Icons.folder_special_rounded,
                          color: Colors.white),
                      label: Text(
                        saving
                            ? 'Đang lưu...'
                            : (isEdit ? 'Lưu thay đổi' : 'Tạo phần ghi chú'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (isEdit) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () {
                                Navigator.pop(ctx);
                                _confirmDeleteSection(existing);
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentCoral,
                          side: BorderSide(
                            color: AppTheme.accentCoral.withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text(
                          'Xóa phần này',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteSection(PermanentNoteSectionModel section) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa phần ghi chú này?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Phần "${section.title}" sẽ bị xóa. Các ghi chú bên trong vẫn được giữ an toàn và chuyển về "Ghi chú chung".',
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
            child: const Text('Xóa phần', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      if (_selectedSectionId == section.id && mounted) {
        setState(() => _selectedSectionId = null);
      }
      await widget.onDeletePermanentNoteSection?.call(section.id);
    }
  }

  Future<void> _submitQuickPermanentNote() async {
    final text = _permNoteCtrl.toRichText();
    if (text.isEmpty || _savingPermNote || widget.onCreatePermanentNote == null) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() => _savingPermNote = true);
    final activeSec = _findSectionById(_selectedSectionId);
    final activeStyle = _effectiveSectionStyle(activeSec);
    final nowMs = DateTime.now().microsecondsSinceEpoch;
    List<NoteChecklistItem> checklist = const <NoteChecklistItem>[];
    String finalTitle = '';
    String finalContent = text;
    if (activeStyle == PermanentNoteStyle.checklist) {
      final plainLines = RichTextFormatter.stripFormatting(text)
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      if (plainLines.length >= 2) {
        finalTitle = plainLines.first;
        checklist = [
          for (int i = 1; i < plainLines.length; i++)
            NoteChecklistItem(
              id: 'chk_${nowMs}_$i',
              title: plainLines[i],
            ),
        ];
        finalContent = '';
      } else if (plainLines.length == 1) {
        finalTitle = plainLines.first;
        checklist = [
          NoteChecklistItem(id: 'chk_${nowMs}_0', title: plainLines.first),
        ];
        finalContent = '';
      }
    }
    try {
      await widget.onCreatePermanentNote!(
        title: finalTitle,
        content: finalContent,
        colorHex: activeSec?.colorHex ?? '#14B8A6',
        iconKey: activeSec?.iconKey ?? 'pin',
        sectionId: activeSec?.id,
        noteStyle: activeStyle,
        checklistItems: checklist,
        hasDoneCheckbox: _quickNoteHasDoneCheckbox,
        isDone: false,
        mediaItems: const <NoteMediaAttachment>[],
        mediaBytesToSave: const <String, Uint8List>{},
      );
      _permNoteCtrl.clear();
    } finally {
      if (mounted) setState(() => _savingPermNote = false);
    }
  }

  void _openPermanentNoteEditorSheet({PermanentNoteModel? existing}) {
    FocusManager.instance.primaryFocus?.unfocus();
    final isEdit = existing != null;
    String? sectionId = isEdit ? existing.sectionId : _selectedSectionId;
    final initialSec = _findSectionById(sectionId);
    String colorHex = existing?.colorHex ?? initialSec?.colorHex ?? '#14B8A6';
    PermanentNoteStyle noteStyle =
        existing?.noteStyle ?? _effectiveSectionStyle(initialSec);
    bool userTouchedStyle = isEdit;
    bool hasDoneCheckbox = existing?.hasDoneCheckbox ?? false;
    bool isDone = existing != null ? _isNoteDone(existing) : false;
    final checklistDraft = <NoteChecklistItem>[
      if (existing != null) ..._effectiveNoteChecklist(existing),
    ];
    bool showChecklistSection =
        noteStyle == PermanentNoteStyle.checklist || checklistDraft.isNotEmpty;
    final newChecklistItemCtrl = TextEditingController();
    int checklistSeq = 0;
    final initialAccent = colorFromHex(colorHex);
    final titleCtrl = WysiwygRichTextController(
      richText: existing?.title,
      accent: initialAccent,
    );
    final contentCtrl = WysiwygRichTextController(
      richText: existing?.content,
      accent: initialAccent,
    );
    final extraContentCtrl = WysiwygRichTextController(
      richText: existing?.extraContent,
      accent: initialAccent,
    );
    int activeEditorField = 1; // 0 = Tiêu đề, 1 = Nội dung, 2 = Bổ sung
    bool showExtraContent = existing?.hasExtraContent ?? false;
    String iconKey = VisualIcons.resolve(
      iconKey: existing?.iconKey ?? initialSec?.iconKey,
      fallbackText: existing != null
          ? RichTextFormatter.stripFormatting(existing.displayHeadline)
          : null,
      defaultKey: 'pin',
    ).key;

    final mediaList = <_EditableNoteMedia>[
      if (existing != null)
        for (final m in existing.mediaItems)
          _EditableNoteMedia(attachment: m),
    ];
    final removedMediaIds = <String>[];
    bool saving = false;
    bool pickingMedia = false;
    String? mediaStatusMsg;
    int mediaCounter = 0;

    String nextMediaId(String prefix) {
      mediaCounter += 1;
      return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$mediaCounter';
    }

    Future<void> pickGalleryImages(StateSetter setModalState) async {
      if (pickingMedia || mediaList.length >= 12) return;
      setModalState(() {
        pickingMedia = true;
        mediaStatusMsg = null;
      });
      try {
        final files = await _picker.pickMultiImage();
        if (files.isEmpty) return;
        for (final f in files) {
          if (mediaList.length >= 12) break;
          final bytes = await f.readAsBytes();
          if (bytes.isEmpty) continue;
          final id = nextMediaId('img');
          mediaList.add(
            _EditableNoteMedia(
              attachment: NoteMediaAttachment(
                id: id,
                type: 'image',
                fileName: f.name,
              ),
              newBytes: bytes,
            ),
          );
        }
      } catch (_) {
        mediaStatusMsg = 'Không thể chọn ảnh từ thư viện.';
      } finally {
        setModalState(() => pickingMedia = false);
      }
    }

    Future<void> captureCameraImage(StateSetter setModalState) async {
      if (pickingMedia || mediaList.length >= 12) return;
      setModalState(() {
        pickingMedia = true;
        mediaStatusMsg = null;
      });
      try {
        final file = await _picker.pickImage(source: ImageSource.camera);
        if (file == null) return;
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty) return;
        final id = nextMediaId('cam');
        mediaList.add(
          _EditableNoteMedia(
            attachment: NoteMediaAttachment(
              id: id,
              type: 'image',
              fileName: file.name,
            ),
            newBytes: bytes,
          ),
        );
      } catch (_) {
        mediaStatusMsg = 'Không thể mở máy ảnh chụp hình.';
      } finally {
        setModalState(() => pickingMedia = false);
      }
    }

    Future<void> pickVideo(
      ImageSource source,
      StateSetter setModalState,
    ) async {
      if (pickingMedia || mediaList.length >= 12) return;
      setModalState(() {
        pickingMedia = true;
        mediaStatusMsg = null;
      });
      try {
        final file = await _picker.pickVideo(source: source);
        if (file == null) return;
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty) return;
        if (bytes.length > 80 * 1024 * 1024) {
          mediaStatusMsg = 'Video vượt quá 80 MB, hãy chọn đoạn ngắn hơn.';
          return;
        }
        final id = nextMediaId('vid');
        mediaList.add(
          _EditableNoteMedia(
            attachment: NoteMediaAttachment(
              id: id,
              type: 'video',
              fileName: file.name,
            ),
            newBytes: bytes,
          ),
        );
      } catch (_) {
        mediaStatusMsg = 'Không thể tải video. Vui lòng thử lại.';
      } finally {
        setModalState(() => pickingMedia = false);
      }
    }

    Future<void> openVideoSourcePicker(
      BuildContext sheetCtx,
      StateSetter setModalState,
    ) async {
      if (kIsWeb) {
        await pickVideo(ImageSource.gallery, setModalState);
        return;
      }
      final source = await showModalBottomSheet<ImageSource>(
        context: sheetCtx,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (c) => Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          decoration: BoxDecoration(
            color: Theme.of(c).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 14),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.video_library_rounded,
                  color: AppTheme.primaryDeep,
                ),
                title: const Text(
                  'Chọn video từ thư viện',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () => Navigator.pop(c, ImageSource.gallery),
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.videocam_rounded,
                  color: AppTheme.accentPink,
                ),
                title: const Text(
                  'Quay video trực tiếp',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () => Navigator.pop(c, ImageSource.camera),
              ),
            ],
          ),
        ),
      );
      if (source != null) {
        await pickVideo(source, setModalState);
      }
    }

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
            defaultKey: 'pin',
          );
          final canSave = !saving &&
              !pickingMedia &&
              (titleCtrl.text.trim().isNotEmpty ||
                  contentCtrl.text.trim().isNotEmpty ||
                  extraContentCtrl.text.trim().isNotEmpty ||
                  checklistDraft.any((c) => c.title.trim().isNotEmpty) ||
                  mediaList.isNotEmpty);

          final activeController = activeEditorField == 0
              ? titleCtrl
              : (activeEditorField == 2 ? extraContentCtrl : contentCtrl);
          final activeFieldLabel = activeEditorField == 0
              ? 'Tiêu đề ghi chú'
              : (activeEditorField == 2
                  ? 'Nội dung bổ sung'
                  : 'Nội dung ghi chú');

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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                    child: Row(
                      children: [
                        VisualIconBadge(
                          preset: iconPreset,
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEdit
                                ? 'Chỉnh sửa Ghi chú vĩnh viễn'
                                : 'Thêm Ghi chú vĩnh viễn',
                            style: const TextStyle(
                              fontSize: 15.5,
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                    child: WysiwygFormattingToolbar(
                      controller: activeController,
                      accent: accent,
                      activeFieldLabel: activeFieldLabel,
                      onFormatApplied: () => setModalState(() {}),
                    ),
                  ),
                  Flexible(
                    // unslop-anything-ignore unvirtualized-list (form tạo/sửa ghi chú & mục tiêu với ít chip chọn cố định)
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                    // Chọn / đổi Phần (Section) cho ghi chú (hiển thị đủ mọi phần để dễ đổi khi chỉnh sửa)
                    Row(
                      children: [
                        Icon(
                          Icons.folder_open_rounded,
                          size: 15,
                          color: accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isEdit
                                ? 'Thuộc phần (chạm để chuyển phần):'
                                : 'Thuộc phần ghi chú:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.grey.shade200
                                  : Colors.grey.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniFilterPill(
                          label: 'Ghi chú chung',
                          active: sectionId == null || sectionId!.isEmpty,
                          onTap: () => setModalState(() {
                            sectionId = null;
                            if (!userTouchedStyle) {
                              noteStyle = _effectiveSectionStyle(null);
                              if (noteStyle == PermanentNoteStyle.checklist) {
                                showChecklistSection = true;
                              }
                            }
                          }),
                        ),
                        for (final sec in _orderedPermanentNoteSections())
                          _SectionColorPill(
                            title: sec.title,
                            color: colorFromHex(sec.colorHex),
                            active: sectionId == sec.id,
                            onTap: () => setModalState(() {
                              sectionId = sec.id;
                              if (!userTouchedStyle) {
                                noteStyle = _effectiveSectionStyle(sec);
                                if (noteStyle == PermanentNoteStyle.checklist) {
                                  showChecklistSection = true;
                                }
                              }
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Chọn kiểu ghi chú đa năng (Bình thường / Danh sách / Bản nháp / Tài liệu)
                    Row(
                      children: [
                        Icon(noteStyle.icon, size: 15, color: noteStyle.color),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'Kiểu ghi chú:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final st in PermanentNoteStyle.values)
                          InkWell(
                            borderRadius: BorderRadius.circular(11),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setModalState(() {
                                noteStyle = st;
                                userTouchedStyle = true;
                                if (st == PermanentNoteStyle.checklist) {
                                  showChecklistSection = true;
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: noteStyle == st
                                    ? st.color
                                    : (isDark
                                        ? AppTheme.darkSubtleSurface
                                        : st.color.withValues(alpha: 0.08)),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: noteStyle == st
                                      ? st.color
                                      : st.color.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    st.icon,
                                    size: 13.5,
                                    color: noteStyle == st
                                        ? Colors.white
                                        : st.color,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    st.label,
                                    style: TextStyle(
                                      fontSize: 11.2,
                                      fontWeight: FontWeight.w800,
                                      color: noteStyle == st
                                          ? Colors.white
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Nút bật/tắt tự do dấu tick Done khi viết ghi chú
                    Material(
                      color: hasDoneCheckbox
                          ? AppTheme.accentEmerald
                              .withValues(alpha: isDark ? 0.14 : 0.08)
                          : (isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: hasDoneCheckbox
                              ? AppTheme.accentEmerald.withValues(alpha: 0.45)
                              : (isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        child: SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(
                            hasDoneCheckbox
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 20,
                            color: hasDoneCheckbox
                                ? AppTheme.accentEmerald
                                : Colors.grey.shade500,
                          ),
                          title: const Text(
                            'Thêm dấu tick hoàn thành (Done)',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: Text(
                            hasDoneCheckbox
                                ? 'Hiện ô tick Done ngay ngoài thẻ ghi chú để đánh dấu khi xong'
                                : 'Bật nếu bạn muốn có thể đánh dấu hoàn thành cho ghi chú này',
                            style: TextStyle(
                              fontSize: 10.8,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          value: hasDoneCheckbox,
                          activeThumbColor: AppTheme.accentEmerald,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setModalState(() {
                              hasDoneCheckbox = v;
                              if (!v) isDone = false;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: titleCtrl,
                      maxLength: 150,
                      minLines: 1,
                      maxLines: 3,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      onTap: () {
                        if (activeEditorField != 0) {
                          setModalState(() => activeEditorField = 0);
                        }
                      },
                      onChanged: (_) => setModalState(() {}),
                      decoration: InputDecoration(
                        labelText: noteStyle == PermanentNoteStyle.checklist
                            ? 'Tên danh sách (tùy chọn)'
                            : (noteStyle == PermanentNoteStyle.draft
                                ? 'Tiêu đề bản nháp (tùy chọn)'
                                : 'Tiêu đề ngắn (tùy chọn)'),
                        hintText: noteStyle == PermanentNoteStyle.checklist
                            ? 'VD: Đồ mang đi du lịch, Việc chuẩn bị...'
                            : (noteStyle == PermanentNoteStyle.draft
                                ? 'VD: Ý tưởng bài viết, Kịch bản video...'
                                : 'VD: OOP cơ bản, Nguyên tắc sống...'),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Danh sách mục có ô tick (mở sẵn cho kiểu Danh sách, hoặc tự do bật cho mọi kiểu)
                    if (showChecklistSection) ...[
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7)
                              .withValues(alpha: isDark ? 0.12 : 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF0284C7)
                                .withValues(alpha: 0.30),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.checklist_rounded,
                                  size: 16,
                                  color: Color(0xFF0284C7),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Danh sách mục con (${checklistDraft.where((c) => c.isDone).length}/${checklistDraft.length})',
                                    style: const TextStyle(
                                      fontSize: 12.2,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (noteStyle != PermanentNoteStyle.checklist &&
                                    checklistDraft.isEmpty)
                                  TextButton(
                                    onPressed: () => setModalState(
                                      () => showChecklistSection = false,
                                    ),
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text(
                                      'Ẩn',
                                      style: TextStyle(fontSize: 11.5),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: newChecklistItemCtrl,
                                    maxLength: 160,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) {
                                      final t =
                                          newChecklistItemCtrl.text.trim();
                                      if (t.isEmpty) return;
                                      checklistSeq += 1;
                                      setModalState(() {
                                        checklistDraft.add(
                                          NoteChecklistItem(
                                            id: 'chk_${DateTime.now().microsecondsSinceEpoch}_$checklistSeq',
                                            title: t,
                                          ),
                                        );
                                        newChecklistItemCtrl.clear();
                                      });
                                    },
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      counterText: '',
                                      hintText:
                                          'Thêm 1 mục danh sách rồi bấm +...',
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 9,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                FilledButton(
                                  onPressed: () {
                                    final t = newChecklistItemCtrl.text.trim();
                                    if (t.isEmpty) return;
                                    checklistSeq += 1;
                                    setModalState(() {
                                      checklistDraft.add(
                                        NoteChecklistItem(
                                          id: 'chk_${DateTime.now().microsecondsSinceEpoch}_$checklistSeq',
                                          title: t,
                                        ),
                                      );
                                      newChecklistItemCtrl.clear();
                                    });
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF0284C7),
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(40, 40),
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                  ),
                                  child: const Icon(Icons.add_rounded, size: 20),
                                ),
                              ],
                            ),
                            if (checklistDraft.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              for (int i = 0; i < checklistDraft.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: () => setModalState(() {
                                          checklistDraft[i] = checklistDraft[i]
                                              .copyWith(
                                            isDone: !checklistDraft[i].isDone,
                                          );
                                        }),
                                        child: Icon(
                                          checklistDraft[i].isDone
                                              ? Icons.check_box_rounded
                                              : Icons
                                                  .check_box_outline_blank_rounded,
                                          size: 20,
                                          color: checklistDraft[i].isDone
                                              ? AppTheme.accentEmerald
                                              : Colors.grey.shade500,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          checklistDraft[i].title,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            decoration: checklistDraft[i].isDone
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: checklistDraft[i].isDone
                                                ? Colors.grey.shade500
                                                : null,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        constraints: const BoxConstraints(
                                          minWidth: 28,
                                          minHeight: 28,
                                        ),
                                        onPressed: () => setModalState(
                                          () => checklistDraft.removeAt(i),
                                        ),
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 16,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ] else ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => setModalState(
                            () => showChecklistSection = true,
                          ),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            foregroundColor: const Color(0xFF0284C7),
                          ),
                          icon: const Icon(Icons.checklist_rounded, size: 16),
                          label: const Text(
                            'Thêm danh sách mục con (tùy chọn)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],

                    TextField(
                      controller: contentCtrl,
                      maxLength: 20000,
                      minLines: noteStyle == PermanentNoteStyle.checklist ? 2 : 4,
                      maxLines: 9,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      onTap: () {
                        if (activeEditorField != 1) {
                          setModalState(() => activeEditorField = 1);
                        }
                      },
                      onChanged: (_) => setModalState(() {}),
                      decoration: InputDecoration(
                        labelText: noteStyle == PermanentNoteStyle.checklist
                            ? 'Ghi chú kèm danh sách (tùy chọn)'
                            : (noteStyle == PermanentNoteStyle.draft
                                ? 'Nội dung bản nháp'
                                : 'Nội dung ghi chú'),
                        hintText: noteStyle == PermanentNoteStyle.draft
                            ? 'Viết thoải mái mọi ý tưởng thô, chỉnh sửa dần sau...'
                            : 'Ghi chú này sẽ luôn hiển thị trong phần đã chọn cho tới khi bạn xóa...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (noteStyle == PermanentNoteStyle.draft) ...[
                      Builder(
                        builder: (_) {
                          final plain = contentCtrl.text.trim();
                          final words = plain.isEmpty
                              ? 0
                              : plain.split(RegExp(r'\s+')).length;
                          return Padding(
                            padding: const EdgeInsets.only(top: 2, bottom: 4),
                            child: Text(
                              'Bản nháp · $words từ · ${plain.length} ký tự',
                              style: TextStyle(
                                fontSize: 10.8,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accentAmber,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setModalState(() {
                            showExtraContent = !showExtraContent;
                            if (showExtraContent) {
                              activeEditorField = 2;
                            } else if (activeEditorField == 2) {
                              activeEditorField = 1;
                            }
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                showExtraContent
                                    ? Icons.expand_less_rounded
                                    : Icons.post_add_rounded,
                                size: 17,
                                color: accent,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                showExtraContent
                                    ? 'Ẩn ô nội dung bổ sung'
                                    : 'Thêm nội dung bổ sung (tùy chọn)',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: showExtraContent
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: TextField(
                                controller: extraContentCtrl,
                                maxLength: 10000,
                                minLines: 3,
                                maxLines: 7,
                                keyboardType: TextInputType.multiline,
                                textInputAction: TextInputAction.newline,
                                onTap: () {
                                  if (activeEditorField != 2) {
                                    setModalState(() => activeEditorField = 2);
                                  }
                                },
                                onChanged: (_) => setModalState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Nội dung bổ sung (tùy chọn)',
                                  hintText:
                                      'Nhập ghi chú mở rộng, ví dụ, đường link hoặc lưu ý phụ...',
                                  alignLabelWithHint: true,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 10),

                    // Thanh đính kèm Ảnh / Chụp ảnh / Video (lưu cục bộ 100% HD)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : AppTheme.lightSubtleSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color:
                              isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.perm_media_rounded,
                                size: 16,
                                color: AppTheme.primaryDeep,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Ảnh & Video đính kèm (${mediaList.length}/12)',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (pickingMedia)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _MediaActionButton(
                                icon: Icons.photo_library_rounded,
                                label: 'Chọn ảnh',
                                color: AppTheme.primaryDeep,
                                onTap: pickingMedia
                                    ? null
                                    : () => pickGalleryImages(setModalState),
                              ),
                              if (!kIsWeb)
                                _MediaActionButton(
                                  icon: Icons.camera_alt_rounded,
                                  label: 'Chụp ảnh',
                                  color: AppTheme.accentEmerald,
                                  onTap: pickingMedia
                                      ? null
                                      : () => captureCameraImage(setModalState),
                                ),
                              _MediaActionButton(
                                icon: Icons.videocam_rounded,
                                label: 'Video',
                                color: AppTheme.accentPink,
                                onTap: pickingMedia
                                    ? null
                                    : () => openVideoSourcePicker(
                                          ctx,
                                          setModalState,
                                        ),
                              ),
                            ],
                          ),
                          if (mediaStatusMsg != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              mediaStatusMsg!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accentCoral,
                              ),
                            ),
                          ],
                          if (mediaList.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 84,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: mediaList.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (c, i) {
                                  final item = mediaList[i];
                                  return Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: item.attachment.isVideo
                                            ? Container(
                                                width: 108,
                                                height: 84,
                                                padding:
                                                    const EdgeInsets.all(8),
                                                decoration: const BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      Color(0xFF1E293B),
                                                      Color(0xFF0F172A),
                                                    ],
                                                  ),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .play_circle_fill_rounded,
                                                      color: Colors.white,
                                                      size: 28,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      item.attachment
                                                                  .fileName ??
                                                          'Video',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: Colors.white70,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            : SizedBox(
                                                width: 84,
                                                height: 84,
                                                child: item.newBytes != null
                                                    ? Image.memory(
                                                        item.newBytes!,
                                                        fit: BoxFit.cover,
                                                      )
                                                    : _AsyncNoteMediaImage(
                                                        mediaId:
                                                            item.attachment.id,
                                                        loader: widget
                                                            .loadNoteMediaBytes,
                                                        fit: BoxFit.cover,
                                                      ),
                                              ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: GestureDetector(
                                          onTap: () {
                                            setModalState(() {
                                              final removed =
                                                  mediaList.removeAt(i);
                                              if (removed.newBytes == null) {
                                                removedMediaIds.add(
                                                  removed.attachment.id,
                                                );
                                              }
                                            });
                                          },
                                          child: Container(
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              color: Colors.black
                                                  .withValues(alpha: 0.7),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'Biểu tượng:',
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
                      onSelected: (p) => setModalState(() => iconKey = p.key),
                    ),
                    const SizedBox(height: 12),
                    ColorPickerRow(
                      selectedHex: colorHex,
                      label: 'Màu thẻ ghi chú:',
                      onChanged: (hex) => setModalState(() => colorHex = hex),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: !canSave
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              final attachments =
                                  mediaList.map((e) => e.attachment).toList();
                              final bytesMap = <String, Uint8List>{
                                for (final e in mediaList)
                                  if (e.newBytes != null &&
                                      e.newBytes!.isNotEmpty)
                                    e.attachment.id: e.newBytes!,
                              };
                              final richTitle = titleCtrl.toRichText();
                              final richContent = contentCtrl.toRichText();
                              final pendingInline =
                                  newChecklistItemCtrl.text.trim();
                              if (pendingInline.isNotEmpty) {
                                checklistSeq += 1;
                                checklistDraft.add(
                                  NoteChecklistItem(
                                    id: 'chk_${DateTime.now().microsecondsSinceEpoch}_$checklistSeq',
                                    title: pendingInline,
                                  ),
                                );
                              }
                              final cleanChecklist = checklistDraft
                                  .where((c) => c.title.trim().isNotEmpty)
                                  .toList();
                              final safeContent = richContent.isNotEmpty
                                  ? richContent
                                  : (cleanChecklist.isNotEmpty
                                      ? ''
                                      : (richTitle.isNotEmpty
                                          ? richTitle
                                          : 'Ghi chú kèm tệp đính kèm'));
                              final trimmedExtra =
                                  extraContentCtrl.toRichText();
                              try {
                                if (isEdit) {
                                  await widget.onUpdatePermanentNote?.call(
                                    noteId: existing.id,
                                    title: richTitle,
                                    content: safeContent,
                                    extraContent: trimmedExtra,
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                    sectionId: sectionId,
                                    noteStyle: noteStyle,
                                    checklistItems: cleanChecklist,
                                    hasDoneCheckbox: hasDoneCheckbox,
                                    isDone: hasDoneCheckbox ? isDone : false,
                                    mediaItems: attachments,
                                    mediaBytesToSave: bytesMap,
                                    removedMediaIds: removedMediaIds,
                                  );
                                } else {
                                  await widget.onCreatePermanentNote?.call(
                                    title: richTitle,
                                    content: safeContent,
                                    extraContent: trimmedExtra.isEmpty
                                        ? null
                                        : trimmedExtra,
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                    sectionId: sectionId,
                                    noteStyle: noteStyle,
                                    checklistItems: cleanChecklist,
                                    hasDoneCheckbox: hasDoneCheckbox,
                                    isDone: hasDoneCheckbox ? isDone : false,
                                    mediaItems: attachments,
                                    mediaBytesToSave: bytesMap,
                                  );
                                }
                                if (mounted && _selectedSectionId != sectionId) {
                                  setState(
                                    () => _selectedSectionId = sectionId,
                                  );
                                }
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
                      icon: const Icon(Icons.push_pin_rounded,
                          color: Colors.white),
                      label: Text(
                        saving
                            ? 'Đang lưu...'
                            : (isEdit
                                ? 'Lưu thay đổi'
                                : 'Ghim ghi chú vĩnh viễn'),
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

  Future<void> _confirmDeletePermanentNote(PermanentNoteModel note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa ghi chú vĩnh viễn?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Ghi chú "${RichTextFormatter.stripFormatting(note.displayHeadline)}" sẽ bị xóa khỏi danh sách ghi chú vĩnh viễn.',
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
      await widget.onDeletePermanentNote?.call(note);
    }
  }

  void _openFullScreenImageViewer(Uint8List bytes, {String? title}) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.5,
              child: Center(
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(ctx).padding.top + 10,
            left: 16,
            right: 12,
            child: Row(
              children: [
                if ((title ?? '').trim().isNotEmpty)
                  Expanded(
                    child: Text(
                      title!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _playAttachedVideo(NoteMediaAttachment video) async {
    final bytes = await widget.loadNoteMediaBytes?.call(video.id);
    if (!mounted) return;
    if (bytes == null || bytes.isEmpty) {
      XpCelebrationOverlay.show(
        context,
        message: 'Không tìm thấy tệp video trên thiết bị này.',
        accent: AppTheme.accentCoral,
      );
      return;
    }
    await showNoteVideoPlayerDialog(
      context,
      mediaId: video.id,
      bytes: bytes,
      fileName: video.fileName,
    );
  }

  void _openPermanentNoteDetail(PermanentNoteModel note) {
    FocusManager.instance.primaryFocus?.unfocus();
    final accent = colorFromHex(note.colorHex);
    final iconPreset = VisualIcons.resolve(
      iconKey: note.iconKey,
      fallbackText: note.displayHeadline,
      defaultKey: 'pin',
    );
    final section = _findSectionById(note.sectionId);
    final hasSeparateTitle = note.title.isNotEmpty;
    final imageItems = note.mediaItems.where((m) => m.isImage).toList();
    final videoItems = note.mediaItems.where((m) => m.isVideo).toList();
    final quickStepCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final starred = _isNoteStarred(note);
          final done = _isNoteDone(note);
          final liveChecklist = _effectiveNoteChecklist(note);
          final doneChecks = liveChecklist.where((c) => c.isDone).length;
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
                    const BorderRadius.vertical(top: Radius.circular(30)),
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ghi chú · ${note.noteStyle.label}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                section != null
                                    ? 'Phần: ${section.title}'
                                    : 'Ghi chú chung',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: starred
                              ? 'Bỏ dấu sao ghi chú'
                              : 'Đánh dấu sao ghi chú',
                          onPressed: () async {
                            await _handleToggleNoteStarred(note);
                            setSheetState(() {});
                          },
                          icon: Icon(
                            starred
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: starred
                                ? AppTheme.accentWarm
                                : Colors.grey.shade400,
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
                    // unslop-anything-ignore unvirtualized-list (popup xem chi tiết ghi chú tối đa vài tệp đính kèm)
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (note.hasDoneCheckbox) ...[
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () async {
                                await _handleToggleNoteDone(note);
                                setSheetState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: done
                                      ? AppTheme.accentEmerald.withValues(
                                          alpha: isDark ? 0.20 : 0.12,
                                        )
                                      : (isDark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: done
                                        ? AppTheme.accentEmerald
                                        : (isDark
                                            ? AppTheme.darkBorder
                                            : AppTheme.lightBorder),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      done
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: done
                                          ? AppTheme.accentEmerald
                                          : Colors.grey.shade500,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        done
                                            ? 'Đã hoàn thành (Done) · Chạm để bỏ tick'
                                            : 'Chưa hoàn thành · Chạm để đánh dấu Done',
                                        style: TextStyle(
                                          fontSize: 12.8,
                                          fontWeight: FontWeight.w800,
                                          color: done
                                              ? AppTheme.accentEmerald
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (hasSeparateTitle || note.content.isNotEmpty)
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
                              child: hasSeparateTitle
                                  ? FormattedRichTextView(
                                      text: note.title,
                                      accent: accent,
                                      selectable: true,
                                      baseStyle: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.45,
                                        decoration: (note.hasDoneCheckbox &&
                                                done)
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: _tintedSectionInk(
                                          accent,
                                          isDark,
                                          strength: 0.36,
                                        ),
                                      ),
                                    )
                                  : FormattedRichTextView(
                                      text: note.content,
                                      accent: accent,
                                      selectable: true,
                                      baseStyle: TextStyle(
                                        fontSize: 14,
                                        height: 1.55,
                                        color: _tintedSectionInk(
                                          accent,
                                          isDark,
                                          strength: 0.24,
                                        ),
                                      ),
                                    ),
                            ),
                          if (hasSeparateTitle && note.content.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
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
                              child: FormattedRichTextView(
                                text: note.content,
                                baseStyle: TextStyle(
                                  fontSize: 14,
                                  height: 1.55,
                                  color: _tintedSectionInk(
                                    accent,
                                    isDark,
                                    strength: 0.24,
                                  ),
                                ),
                                accent: accent,
                                selectable: true,
                              ),
                            ),
                          ],
                          if (liveChecklist.isNotEmpty ||
                              note.noteStyle ==
                                  PermanentNoteStyle.checklist) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0284C7)
                                    .withValues(alpha: isDark ? 0.12 : 0.06),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFF0284C7)
                                      .withValues(alpha: 0.30),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.checklist_rounded,
                                        size: 16,
                                        color: Color(0xFF0284C7),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'DANH SÁCH ($doneChecks/${liveChecklist.length})',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF0284C7),
                                          ),
                                        ),
                                      ),
                                      if (liveChecklist.isNotEmpty)
                                        Text(
                                          '${((doneChecks / liveChecklist.length) * 100).round()}%',
                                          style: AppTheme.monoStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFF0284C7),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (liveChecklist.isNotEmpty) ...[
                                    const SizedBox(height: 7),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value:
                                            doneChecks / liveChecklist.length,
                                        minHeight: 5.5,
                                        backgroundColor: const Color(0xFF0284C7)
                                            .withValues(alpha: 0.16),
                                        valueColor:
                                            const AlwaysStoppedAnimation(
                                          Color(0xFF0284C7),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    for (int i = 0;
                                        i < liveChecklist.length;
                                        i++)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 5),
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          onTap: () async {
                                            final next =
                                                List<NoteChecklistItem>.from(
                                              liveChecklist,
                                            );
                                            next[i] = next[i].copyWith(
                                              isDone: !next[i].isDone,
                                            );
                                            await _handleUpdateNoteChecklist(
                                              note,
                                              next,
                                            );
                                            setSheetState(() {});
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 3,
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  liveChecklist[i].isDone
                                                      ? Icons.check_box_rounded
                                                      : Icons
                                                          .check_box_outline_blank_rounded,
                                                  size: 20,
                                                  color: liveChecklist[i].isDone
                                                      ? AppTheme.accentEmerald
                                                      : Colors.grey.shade500,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    liveChecklist[i].title,
                                                    style: TextStyle(
                                                      fontSize: 13.2,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      decoration:
                                                          liveChecklist[i]
                                                                  .isDone
                                                              ? TextDecoration
                                                                  .lineThrough
                                                              : null,
                                                      color: liveChecklist[i]
                                                              .isDone
                                                          ? Colors.grey.shade500
                                                          : null,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: quickStepCtrl,
                                          maxLength: 160,
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            counterText: '',
                                            hintText: 'Thêm nhanh 1 mục mới...',
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                          ),
                                          onSubmitted: (_) async {
                                            final t = quickStepCtrl.text.trim();
                                            if (t.isEmpty) return;
                                            final next = [
                                              ...liveChecklist,
                                              NoteChecklistItem(
                                                id: 'chk_${DateTime.now().microsecondsSinceEpoch}',
                                                title: t,
                                              ),
                                            ];
                                            quickStepCtrl.clear();
                                            await _handleUpdateNoteChecklist(
                                              note,
                                              next,
                                            );
                                            setSheetState(() {});
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      FilledButton(
                                        onPressed: () async {
                                          final t = quickStepCtrl.text.trim();
                                          if (t.isEmpty) return;
                                          final next = [
                                            ...liveChecklist,
                                            NoteChecklistItem(
                                              id: 'chk_${DateTime.now().microsecondsSinceEpoch}',
                                              title: t,
                                            ),
                                          ];
                                          quickStepCtrl.clear();
                                          await _handleUpdateNoteChecklist(
                                            note,
                                            next,
                                          );
                                          setSheetState(() {});
                                        },
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF0284C7),
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(38, 38),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.add_rounded,
                                          size: 19,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                      if (note.hasExtraContent) ...[
                        const SizedBox(height: 14),
                        Text(
                          'NỘI DUNG BỔ SUNG',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: accent.withValues(
                              alpha: isDark ? 0.12 : 0.06,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.28),
                            ),
                          ),
                          child: FormattedRichTextView(
                            text: note.trimmedExtraContent,
                            accent: accent,
                            selectable: true,
                          ),
                        ),
                      ],
                      if (note.updatedAt != null || note.createdAt != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Cập nhật: ${AppDateUtils.formatDateTimeVn(note.updatedAt ?? note.createdAt!)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (imageItems.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          'HÌNH ẢNH ĐÍNH KÈM (${imageItems.length})',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: imageItems.map((img) {
                            final side = imageItems.length == 1 ? 220.0 : 104.0;
                            return _ClickableNoteMediaPhoto(
                              media: img,
                              size: side,
                              loader: widget.loadNoteMediaBytes,
                              onOpenFull: (bytes) => _openFullScreenImageViewer(
                                bytes,
                                title: img.fileName ?? note.displayHeadline,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      if (videoItems.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          'VIDEO ĐÍNH KÈM (${videoItems.length})',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final vid in videoItems) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _playAttachedVideo(vid),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1E293B),
                                    Color(0xFF0F172A),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentPink
                                          .withValues(alpha: 0.25),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (vid.fileName ?? '').isNotEmpty
                                              ? vid.fileName!
                                              : 'Video đính kèm',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const Text(
                                          'Chạm để mở trình phát video',
                                          style: TextStyle(
                                            color: Colors.white60,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.white70,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _openPermanentNoteEditorSheet(existing: note);
                            },
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text(
                              'Chỉnh sửa',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _confirmDeletePermanentNote(note);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.accentCoral,
                              side: BorderSide(
                                color:
                                    AppTheme.accentCoral.withValues(alpha: 0.4),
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
                              'Xóa',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: FilledButton.styleFrom(
                              backgroundColor: isDark
                                  ? const Color(0xFF1F3040)
                                  : const Color(0xFFE2EFF7),
                              foregroundColor: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text(
                              'Đóng',
                              style: TextStyle(fontWeight: FontWeight.w800),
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

  // ===========================================================================
  // 3. MỤC TIÊU CUỘC ĐỜI (+50 XP) — PHẦN TÙY CHỈNH, PHÂN LOẠI & CHECKLIST CHẶNG
  // ===========================================================================

  LifeGoalSectionModel? _findLifeGoalSectionById(String? sectionId) {
    final clean = (sectionId ?? '').trim();
    if (clean.isEmpty) return null;
    for (final s in widget.lifeGoalSections) {
      if (s.id == clean) return s;
    }
    return null;
  }

  void _openLifeGoalSectionEditorSheet({LifeGoalSectionModel? existing}) {
    FocusManager.instance.primaryFocus?.unfocus();
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    String colorHex = existing?.colorHex ?? '#0284C7';
    String iconKey = VisualIcons.resolve(
      iconKey: existing?.iconKey,
      fallbackText: existing?.title,
      defaultKey: 'flag',
    ).key;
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
            defaultKey: 'flag',
          );

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.86,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form tạo/sửa ghi chú & mục tiêu với ít chip chọn cố định)
              child: SingleChildScrollView(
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
                    Row(
                      children: [
                        VisualIconBadge(
                          preset: iconPreset,
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEdit
                                ? 'Chỉnh sửa Phần Mục tiêu'
                                : 'Tạo Phần Mục tiêu mới',
                            style: const TextStyle(
                              fontSize: 15.5,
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
                    if (!isEdit) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _kLifeGoalSectionSuggestions.map((s) {
                          final sColor = colorFromHex(s.color);
                          final picked = titleCtrl.text.trim().toLowerCase() ==
                              s.title.toLowerCase();
                          return InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () => setModalState(() {
                              titleCtrl.text = s.title;
                              colorHex = s.color;
                              iconKey = s.icon;
                            }),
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
                              child: Text(
                                s.title,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: picked ? Colors.white : null,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      maxLength: 40,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Tên phần mục tiêu *',
                        hintText: 'VD: Sự nghiệp, Tài chính, Du lịch...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Biểu tượng phần:',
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
                      onSelected: (p) => setModalState(() => iconKey = p.key),
                    ),
                    const SizedBox(height: 12),
                    ColorPickerRow(
                      selectedHex: colorHex,
                      label: 'Màu sắc phần:',
                      onChanged: (hex) => setModalState(() => colorHex = hex),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: saving || titleCtrl.text.trim().isEmpty
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                if (isEdit) {
                                  await widget.onUpdateLifeGoalSection?.call(
                                    sectionId: existing.id,
                                    title: titleCtrl.text.trim(),
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                  );
                                } else {
                                  final newId = await widget
                                      .onCreateLifeGoalSection
                                      ?.call(
                                    title: titleCtrl.text.trim(),
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                  );
                                  if (newId != null &&
                                      newId.isNotEmpty &&
                                      mounted) {
                                    setState(() {
                                      _selectedLifeGoalSectionId = newId;
                                      _selectedLifeGoalCategory = null;
                                    });
                                  }
                                }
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
                        Icons.folder_special_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        saving
                            ? 'Đang lưu...'
                            : (isEdit ? 'Lưu thay đổi' : 'Tạo phần mục tiêu'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (isEdit) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () {
                                Navigator.pop(ctx);
                                _confirmDeleteLifeGoalSection(existing);
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentCoral,
                          side: BorderSide(
                            color: AppTheme.accentCoral.withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text(
                          'Xóa phần này',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteLifeGoalSection(
    LifeGoalSectionModel section,
  ) async {
    final sectionGoalCount = widget.lifeGoals
        .where((g) => g.normalizedSectionId == section.id)
        .length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa phần mục tiêu này?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          sectionGoalCount > 0
              ? 'Phần "${section.title}" cùng toàn bộ $sectionGoalCount mục tiêu thuộc phần này sẽ bị xóa vĩnh viễn và không thể khôi phục.'
              : 'Phần "${section.title}" sẽ bị xóa khỏi danh sách Mục tiêu.',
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
            child: Text(
              sectionGoalCount > 0 ? 'Xóa phần & mục tiêu' : 'Xóa phần',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      if (_selectedLifeGoalSectionId == section.id && mounted) {
        setState(() => _selectedLifeGoalSectionId = null);
      }
      await widget.onDeleteLifeGoalSection?.call(section.id);
    }
  }

  Future<void> _submitQuickLifeGoal() async {
    final text = _lifeGoalCtrl.text.trim();
    if (text.isEmpty || _savingLifeGoal) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() => _savingLifeGoal = true);
    try {
      await widget.onCreateLifeGoal(
        title: text,
        category: _selectedLifeGoalCategory ?? LifeGoalCategory.lifetime,
        sectionId: _selectedLifeGoalSectionId,
        steps: const <LifeGoalStep>[],
      );
      _lifeGoalCtrl.clear();
    } finally {
      if (mounted) setState(() => _savingLifeGoal = false);
    }
  }

  String _milestoneHintForCategory(LifeGoalCategory category) {
    switch (category) {
      case LifeGoalCategory.year:
        return 'VD: Năm ${DateTime.now().year}, Quý 4/${DateTime.now().year}...';
      case LifeGoalCategory.shortTerm:
        return 'VD: Trong 2 năm tới, 2026–2028...';
      case LifeGoalCategory.lifetime:
        return 'VD: Năm 2035, Dài hạn...';
    }
  }

  void _openLifeGoalEditorSheet({LifeGoalModel? existing}) {
    FocusManager.instance.primaryFocus?.unfocus();
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final milestoneCtrl =
        TextEditingController(text: existing?.targetMilestone ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    final newStepCtrl = TextEditingController();

    LifeGoalCategory category = existing?.category ??
        _selectedLifeGoalCategory ??
        LifeGoalCategory.year;
    String? goalSectionId =
        isEdit ? existing.sectionId : _selectedLifeGoalSectionId;
    final steps = <LifeGoalStep>[
      if (existing != null) ...existing.steps,
    ];
    int stepSeq = 0;
    bool saving = false;

    void addStep(StateSetter setModalState) {
      final text = newStepCtrl.text.trim();
      if (text.isEmpty) return;
      stepSeq += 1;
      setModalState(() {
        steps.add(
          LifeGoalStep(
            id: 'st_${DateTime.now().microsecondsSinceEpoch}_$stepSeq',
            title: text,
          ),
        );
        newStepCtrl.clear();
      });
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final selectedSec = _findLifeGoalSectionById(goalSectionId);
          final editorAccent =
              selectedSec != null ? colorFromHex(selectedSec.colorHex) : category.color;
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form tạo/sửa ghi chú & mục tiêu với ít chip chọn cố định)
              child: SingleChildScrollView(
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
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0369A1), Color(0xFFD97706)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEdit
                                ? 'Chỉnh sửa Mục tiêu'
                                : 'Thêm Mục tiêu',
                            style: const TextStyle(
                              fontSize: 15.5,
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
                    const SizedBox(height: 12),

                    // Chọn Phần mục tiêu thống nhất (Trong năm / 1–3 năm / Cả đời + các Phần tùy chỉnh)
                    Text(
                      'Thuộc phần mục tiêu:',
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
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final cat in LifeGoalCategory.values)
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setModalState(() {
                              goalSectionId = null;
                              category = cat;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: (selectedSec == null && category == cat)
                                    ? cat.color
                                    : cat.color.withValues(
                                        alpha: isDark ? 0.14 : 0.08,
                                      ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: (selectedSec == null && category == cat)
                                      ? cat.color
                                      : cat.color.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    cat.icon,
                                    size: 14,
                                    color: (selectedSec == null && category == cat)
                                        ? Colors.white
                                        : cat.color,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    cat.shortLabel,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: (selectedSec == null && category == cat)
                                          ? Colors.white
                                          : cat.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        for (final sec in _orderedLifeGoalSections()) ...[
                          Builder(
                            builder: (_) {
                              final secColor = colorFromHex(sec.colorHex);
                              final picked = selectedSec?.id == sec.id;
                              final secIcon = VisualIcons.resolve(
                                iconKey: sec.iconKey,
                                fallbackText: sec.title,
                                defaultKey: 'flag',
                              ).icon;
                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setModalState(
                                  () => goalSectionId = sec.id,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: picked
                                        ? secColor
                                        : secColor.withValues(
                                            alpha: isDark ? 0.14 : 0.08,
                                          ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: picked
                                          ? secColor
                                          : secColor.withValues(alpha: 0.30),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        secIcon,
                                        size: 14,
                                        color: picked ? Colors.white : secColor,
                                      ),
                                      const SizedBox(width: 5),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 155,
                                        ),
                                        child: Text(
                                          sec.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: picked
                                                ? Colors.white
                                                : secColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: titleCtrl,
                      maxLength: 160,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Mục tiêu lớn của bạn *',
                        hintText: 'VD: Tự do tài chính, Mua nhà cho bố mẹ...',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: milestoneCtrl,
                      maxLength: 32,
                      decoration: InputDecoration(
                        labelText: 'Cột mốc dự kiến (tùy chọn)',
                        hintText: selectedSec != null
                            ? 'VD: Quý 4/${DateTime.now().year}, Trong năm nay...'
                            : _milestoneHintForCategory(category),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Chia nhỏ các chặng / bước thực hiện
                    Container(
                      padding: const EdgeInsets.all(12),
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.checklist_rounded,
                                size: 16,
                                color: editorAccent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Các bước / chặng cần đạt (${steps.length})',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: newStepCtrl,
                                  maxLength: 100,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => addStep(setModalState),
                                  decoration: const InputDecoration(
                                    hintText: 'VD: Tiết kiệm quỹ khẩn cấp 6 tháng...',
                                    counterText: '',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              FilledButton(
                                onPressed: () => addStep(setModalState),
                                style: FilledButton.styleFrom(
                                  backgroundColor: editorAccent,
                                  minimumSize: const Size(44, 44),
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          if (steps.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            for (int i = 0; i < steps.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => setModalState(() {
                                        steps[i] = steps[i]
                                            .copyWith(isDone: !steps[i].isDone);
                                      }),
                                      child: Icon(
                                        steps[i].isDone
                                            ? Icons.check_circle_rounded
                                            : Icons.radio_button_unchecked,
                                        size: 20,
                                        color: steps[i].isDone
                                            ? AppTheme.accentEmerald
                                            : Colors.grey.shade500,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        steps[i].title,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          decoration: steps[i].isDone
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: steps[i].isDone
                                              ? Colors.grey.shade500
                                              : null,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => setModalState(
                                        () => steps.removeAt(i),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: noteCtrl,
                      maxLength: 1000,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Tầm nhìn & Lý do quan trọng (tùy chọn)',
                        hintText:
                            'Ghi lại lý do mục tiêu này quan trọng với bạn...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: saving || titleCtrl.text.trim().isEmpty
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                if (isEdit) {
                                  await widget.onUpdateLifeGoal(
                                    goalId: existing.id,
                                    title: titleCtrl.text.trim(),
                                    note: noteCtrl.text.trim(),
                                    targetMilestone: milestoneCtrl.text.trim(),
                                    category: category,
                                    sectionId: goalSectionId,
                                    steps: steps,
                                  );
                                } else {
                                  await widget.onCreateLifeGoal(
                                    title: titleCtrl.text.trim(),
                                    note: noteCtrl.text.trim(),
                                    targetMilestone: milestoneCtrl.text.trim(),
                                    category: category,
                                    sectionId: goalSectionId,
                                    steps: steps,
                                  );
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => saving = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: editorAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded, color: Colors.white),
                      label: Text(
                        saving
                            ? 'Đang lưu...'
                            : (isEdit ? 'Lưu thay đổi' : 'Lưu mục tiêu lớn'),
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
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteLifeGoal(LifeGoalModel goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa Mục tiêu?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Mục tiêu "${goal.title}" sẽ bị xóa khỏi danh sách mục tiêu lớn của bạn.',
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
      await widget.onDeleteLifeGoal(goal.id);
    }
  }

  void _openLifeGoalDetail(LifeGoalModel goal) {
    FocusManager.instance.primaryFocus?.unfocus();
    final localSteps = List<LifeGoalStep>.from(goal.steps);
    bool localCompleted = goal.isCompleted;
    final goalSec = _findLifeGoalSectionById(goal.sectionId);
    final baseColor =
        goalSec != null ? colorFromHex(goalSec.colorHex) : goal.category.color;
    final baseIcon = goalSec != null
        ? VisualIcons.resolve(
            iconKey: goalSec.iconKey,
            fallbackText: goalSec.title,
            defaultKey: 'flag',
          ).icon
        : goal.category.icon;
    final baseLabel = goalSec != null ? goalSec.title : goal.category.label;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final accent = localCompleted ? AppTheme.accentEmerald : baseColor;
          final doneSteps = localSteps.where((s) => s.isDone).length;
          final ratio =
              localSteps.isEmpty ? 0.0 : doneSteps / localSteps.length;

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
            ),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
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
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: 0.14),
                        ),
                        child: Icon(
                          baseIcon,
                          color: accent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mục tiêu',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (localCompleted) ...[
                                  Icon(
                                    Icons.emoji_events_rounded,
                                    size: 13,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Flexible(
                                  child: Text(
                                    localCompleted
                                        ? 'Đã chinh phục'
                                        : baseLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: _isLifeGoalStarred(goal)
                            ? 'Bỏ dấu sao mục tiêu'
                            : 'Đánh dấu sao mục tiêu',
                        onPressed: () async {
                          await _handleToggleLifeGoalStarred(goal);
                          setModalState(() {});
                        },
                        icon: Icon(
                          _isLifeGoalStarred(goal)
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: _isLifeGoalStarred(goal)
                              ? AppTheme.accentWarm
                              : Colors.grey.shade500,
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
                  // unslop-anything-ignore unvirtualized-list (popup chi tiết mục tiêu cuộc đời & checklist bước lộ trình)
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                          child: SelectableText(
                            goal.title,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              height: 1.45,
                              color: _tintedSectionInk(
                                accent,
                                isDark,
                                strength: 0.34,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Meta info card
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                accent.withValues(alpha: isDark ? 0.12 : 0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Column(
                            children: [
                              _DetailMetaRow(
                                icon: baseIcon,
                                label: goalSec != null ? 'Thuộc phần' : 'Phân loại',
                                value: baseLabel,
                                color: baseColor,
                              ),
                              if ((goal.targetMilestone ?? '').isNotEmpty) ...[
                                const SizedBox(height: 8),
                                _DetailMetaRow(
                                  icon: Icons.flag_rounded,
                                  label: 'Cột mốc dự kiến',
                                  value: goal.targetMilestone!,
                                  color: AppTheme.primaryDeep,
                                ),
                              ],
                              const SizedBox(height: 8),
                              _DetailMetaRow(
                                icon: localCompleted
                                    ? Icons.verified_rounded
                                    : Icons.rocket_launch_outlined,
                                label: 'Trạng thái',
                                value: localCompleted
                                    ? (goal.isArchived
                                        ? 'Đã chinh phục · Đã lưu trữ'
                                        : 'Đã chinh phục')
                                    : 'Đang theo đuổi',
                                color: localCompleted
                                    ? AppTheme.accentEmerald
                                    : AppTheme.accentWarm,
                              ),
                              if (goal.completedAt != null && localCompleted) ...[
                                const SizedBox(height: 8),
                                _DetailMetaRow(
                                  icon: Icons.schedule_rounded,
                                  label: 'Chinh phục lúc',
                                  value: AppDateUtils.formatDateTimeVn(
                                    goal.completedAt!,
                                  ),
                                  color: AppTheme.accentEmerald,
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Checklist các bước thực hiện (tick trực tiếp & đồng bộ 2 chiều với trạng thái Hoàn thành)
                        if (localSteps.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Text(
                                'LỘ TRÌNH THỰC HIỆN',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$doneSteps/${localSteps.length} bước · ${(ratio * 100).round()}%',
                                style: AppTheme.monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 6,
                              backgroundColor:
                                  accent.withValues(alpha: 0.16),
                              valueColor: AlwaysStoppedAnimation<Color>(accent),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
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
                            child: Column(
                              children: List.generate(localSteps.length, (i) {
                                final st = localSteps[i];
                                return InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setModalState(() {
                                      localSteps[i] =
                                          st.copyWith(isDone: !st.isDone);
                                      localCompleted = localSteps.isNotEmpty &&
                                          localSteps.every((s) => s.isDone);
                                    });
                                    widget.onUpdateLifeGoalSteps?.call(
                                      goal.id,
                                      List<LifeGoalStep>.from(localSteps),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 7,
                                      horizontal: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          st.isDone
                                              ? Icons.check_circle_rounded
                                              : Icons.radio_button_unchecked,
                                          size: 20,
                                          color: st.isDone
                                              ? AppTheme.accentEmerald
                                              : Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                            st.title,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              decoration: st.isDone
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                              color: st.isDone
                                                  ? Colors.grey.shade500
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],

                        if ((goal.note ?? '').trim().isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            'TẦM NHÌN & GHI CHÚ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(14),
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
                            child: SelectableText(
                              goal.note!.trim(),
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (!localCompleted)
                              FilledButton.icon(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  Navigator.pop(ctx);
                                  widget.onToggleLifeGoal(
                                    LifeGoalModel(
                                      id: goal.id,
                                      title: goal.title,
                                      note: goal.note,
                                      targetMilestone: goal.targetMilestone,
                                      category: goal.category,
                                      sectionId: goal.sectionId,
                                      steps: List<LifeGoalStep>.from(localSteps),
                                      isCompleted: false,
                                      isArchived: goal.isArchived,
                                      completedAt: goal.completedAt,
                                      createdAt: goal.createdAt,
                                    ),
                                  );
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.accentEmerald,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.emoji_events_rounded,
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
                                  Navigator.pop(ctx);
                                  widget.onToggleLifeGoal(
                                    LifeGoalModel(
                                      id: goal.id,
                                      title: goal.title,
                                      note: goal.note,
                                      targetMilestone: goal.targetMilestone,
                                      category: goal.category,
                                      sectionId: goal.sectionId,
                                      steps: List<LifeGoalStep>.from(localSteps),
                                      isCompleted: true,
                                      isArchived: goal.isArchived,
                                      completedAt: goal.completedAt,
                                      createdAt: goal.createdAt,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.undo_rounded, size: 17),
                                label: const Text(
                                  'Bỏ hoàn thành',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                            if ((localCompleted || goal.isArchived) &&
                                widget.onArchiveLifeGoal != null)
                              OutlinedButton.icon(
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await widget.onArchiveLifeGoal?.call(
                                    goal.id,
                                    !goal.isArchived,
                                  );
                                },
                                icon: Icon(
                                  goal.isArchived
                                      ? Icons.unarchive_rounded
                                      : Icons.archive_outlined,
                                  size: 17,
                                ),
                                label: Text(
                                  goal.isArchived ? 'Khôi phục' : 'Lưu trữ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.accentWarm,
                                  side: BorderSide(
                                    color: AppTheme.accentWarm
                                        .withValues(alpha: 0.45),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _openLifeGoalEditorSheet(existing: goal);
                              },
                              icon: const Icon(Icons.edit_outlined, size: 17),
                              label: const Text(
                                'Chỉnh sửa',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _confirmDeleteLifeGoal(goal);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.accentCoral,
                                side: BorderSide(
                                  color: AppTheme.accentCoral
                                      .withValues(alpha: 0.4),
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
                                'Xóa',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: FilledButton.styleFrom(
                                backgroundColor: isDark
                                    ? const Color(0xFF1F3040)
                                    : const Color(0xFFE2EFF7),
                                foregroundColor: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: const Text(
                                'Đóng',
                                style: TextStyle(fontWeight: FontWeight.w800),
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
          );
        },
      ),
    );
  }

  /// Kho lưu trữ Thư gửi Tương lai đã được mở.
  void _openArchivedFutureLettersSheet(List<FutureLetterModel> archived) {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.78,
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
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppTheme.amberGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.archive_rounded,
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
                            'Thư Tương lai đã lưu trữ (${archived.length})',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text(
                            'Các bức thư đã mở được lưu giữ riêng',
                            style: TextStyle(fontSize: 11.5, color: Colors.grey),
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
                child: archived.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 34,
                          horizontal: 24,
                        ),
                        child: Text(
                          'Chưa có bức thư đã mở nào trong kho lưu trữ.\nMở một bức thư đã tới ngày và chọn "Lưu trữ" để giữ gọn gàng tại đây.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: archived.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final letter = archived[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.pop(ctx);
                              showDeliveredLetterReaderSheet(
                                context,
                                letter: letter,
                                loadLetterMediaBytes:
                                    widget.loadFutureLetterMediaBytes,
                                onMarkRead: widget.onMarkFutureLetterRead,
                                onArchive: widget.onArchiveFutureLetter,
                                onDelete: widget.onDeleteFutureLetter,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.accentWarm
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.drafts_rounded,
                                    color: AppTheme.accentWarm,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text.rich(
                                          RichTextFormatter.buildCompactPreviewSpan(
                                            letter.title,
                                            baseStyle: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                            isDark: isDark,
                                            accent: AppTheme.accentWarm,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          'Nhận ${AppDateUtils.formatVn(letter.deliverDate)}',
                                          style: AppTheme.monoStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      await widget.onArchiveFutureLetter(
                                        letter,
                                        false,
                                      );
                                    },
                                    child: const Text(
                                      'Khôi phục',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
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
      },
    );
  }

  /// Kho lưu trữ Mục tiêu Cuộc đời đã hoàn thành.
  void _openArchivedLifeGoalsSheet(List<LifeGoalModel> archived) {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.78,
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
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppTheme.emeraldGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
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
                            'Mục tiêu đã lưu trữ (${archived.length})',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Vẫn giữ trọn vẹn +${widget.xpPerLifeGoal} XP & thành tích của bạn',
                            style: const TextStyle(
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
                child: archived.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 34,
                          horizontal: 24,
                        ),
                        child: Text(
                          'Chưa có mục tiêu nào được lưu trữ.\nSau khi chinh phục một mục tiêu, mở chi tiết và chọn "Lưu trữ" để cất gọn vào bảo tàng thành tựu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: archived.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final goal = archived[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.pop(ctx);
                              _openLifeGoalDetail(goal);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.accentEmerald
                                      .withValues(alpha: 0.38),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: AppTheme.accentEmerald,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          goal.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (goal.completedAt != null)
                                          Text(
                                            'Chinh phục ${AppDateUtils.formatDateTimeVn(goal.completedAt!)}',
                                            style: AppTheme.monoStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.accentEmerald,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      await widget.onArchiveLifeGoal?.call(
                                        goal.id,
                                        false,
                                      );
                                    },
                                    child: const Text(
                                      'Khôi phục',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todayIso = AppDateUtils.todayIso();
    final isViewingToday = _viewingJournalDate == todayIso;

    // 1. Dòng nhật ký của ngày đang xem
    final dayEntries = widget.journalEntries
        .where((e) => e.entryDate == _viewingJournalDate)
        .toList();

    // 2. Thư gửi Tương lai
    final receivedLetters = widget.futureLetters
        .where((l) => l.isDelivered() && !l.isArchived)
        .toList()
      ..sort((a, b) => b.deliverDate.compareTo(a.deliverDate));
    final archivedLetters = widget.futureLetters
        .where((l) => l.isDelivered() && l.isArchived)
        .toList()
      ..sort((a, b) => b.deliverDate.compareTo(a.deliverDate));
    final sealedLetters = widget.futureLetters
        .where((l) => !l.isDelivered())
        .toList()
      ..sort((a, b) => a.deliverDate.compareTo(b.deliverDate));
    final visibleLetters = [...receivedLetters, ...sealedLetters];

    // 3. Ghi chú Vĩnh viễn — hỗ trợ kéo thả sắp xếp mọi phần (cả mặc định lẫn tùy chỉnh), ẩn/hiện phần trong Mọi phần, đa kiểu (Thường/Danh sách/Bản nháp/Tài liệu) & dấu tick Done
    final orderedPermTabIds = _orderedPermanentNoteTabIds();
    final permSectionById = <String, PermanentNoteSectionModel>{
      for (final s in widget.permanentNoteSections) s.id: s,
    };
    final activeSection = _findSectionById(_selectedSectionId);
    final activeSectionKey = activeSection?.id ?? '';
    final activeNoteSectionTabId =
        activeSection?.id ?? PermanentNoteSectionModel.kGeneralTabId;
    final activeNoteStyle = _effectiveSectionStyle(activeSection);
    final hiddenNoteIds = _effectiveHiddenNoteSectionIds;
    final isActiveNoteSectionHidden =
        hiddenNoteIds.contains(activeNoteSectionTabId);
    final generalNotesCount = widget.permanentNotes
        .where((n) => n.normalizedSectionId.isEmpty)
        .length;
    final hiddenNotesInAll = widget.permanentNotes
        .where((n) => hiddenNoteIds.contains(n.sectionTabId))
        .length;
    final hiddenNoteSectionsActiveCount =
        orderedPermTabIds.where(hiddenNoteIds.contains).length;
    final sectionScopedNotes = _searchAllNoteSections
        ? widget.permanentNotes
            .where((n) => !hiddenNoteIds.contains(n.sectionTabId))
            .toList()
        : widget.permanentNotes
            .where((n) => n.normalizedSectionId == activeSectionKey)
            .toList();
    final starredNotesInScope =
        sectionScopedNotes.where(_isNoteStarred).length;
    final rawNoteQuery = _permNoteSearchCtrl.text.trim();

    final visiblePermanentNotes = sectionScopedNotes.where((n) {
      final liveChecklist = _effectiveNoteChecklist(n);
      switch (_permNoteFilter) {
        case _PermNoteFilter.all:
          break;
        case _PermNoteFilter.starred:
          if (!_isNoteStarred(n)) return false;
          break;
        case _PermNoteFilter.checklist:
          if (n.noteStyle != PermanentNoteStyle.checklist &&
              liveChecklist.isEmpty) {
            return false;
          }
          break;
        case _PermNoteFilter.hasDoneTick:
          if (!n.hasDoneCheckbox) return false;
          break;
        case _PermNoteFilter.hasMedia:
          if (!n.hasMedia) return false;
          break;
        case _PermNoteFilter.hasExtra:
          if (!n.hasExtraContent) return false;
          break;
      }
      if (rawNoteQuery.isEmpty) return true;
      final secName = _findSectionById(n.sectionId)?.title ?? 'Ghi chú chung';
      return matchesExactSearchPhrase(
        [
          RichTextFormatter.stripFormatting(n.title),
          RichTextFormatter.stripFormatting(n.content),
          RichTextFormatter.stripFormatting(n.trimmedExtraContent),
          secName,
          n.noteStyle.label,
          ...liveChecklist.map((c) => c.title),
        ],
        rawNoteQuery,
      );
    }).toList();

    DateTime noteTimestamp(PermanentNoteModel n) =>
        n.updatedAt ?? n.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    switch (_permNoteSort) {
      case _PermNoteSort.updatedDesc:
        visiblePermanentNotes
            .sort((a, b) => noteTimestamp(b).compareTo(noteTimestamp(a)));
        break;
      case _PermNoteSort.oldestAsc:
        visiblePermanentNotes
            .sort((a, b) => noteTimestamp(a).compareTo(noteTimestamp(b)));
        break;
      case _PermNoteSort.titleAsc:
        visiblePermanentNotes.sort((a, b) {
          final aName = foldVietnameseSearch(
            RichTextFormatter.stripFormatting(a.displayHeadline),
          );
          final bName = foldVietnameseSearch(
            RichTextFormatter.stripFormatting(b.displayHeadline),
          );
          return aName.compareTo(bName);
        });
        break;
      case _PermNoteSort.starredFirst:
        visiblePermanentNotes.sort((a, b) {
          final sa = _isNoteStarred(a);
          final sb = _isNoteStarred(b);
          if (sa != sb) return sa ? -1 : 1;
          return noteTimestamp(b).compareTo(noteTimestamp(a));
        });
        break;
    }

    // 4. Mục tiêu Cuộc đời — kéo thả mọi phần (cả mặc định lẫn tùy chỉnh), ẩn/hiện phần khỏi "Tất cả", tìm kiếm chính xác, đánh dấu sao, lọc & sắp xếp
    final orderedLifeTabIds = _orderedLifeGoalTabIds();
    final lifeSectionById = <String, LifeGoalSectionModel>{
      for (final s in widget.lifeGoalSections) s.id: s,
    };
    final activeLifeGoals =
        widget.lifeGoals.where((g) => !g.isArchived).toList();
    final archivedLifeGoals =
        widget.lifeGoals.where((g) => g.isArchived).toList();
    final activeLifeSection =
        _findLifeGoalSectionById(_selectedLifeGoalSectionId);
    final hiddenLifeIds = _effectiveHiddenLifeSectionIds;
    final String? activeLifeTabId = activeLifeSection != null
        ? activeLifeSection.id
        : (_selectedLifeGoalCategory != null
            ? LifeGoalSectionModel.categoryTabId(_selectedLifeGoalCategory!)
            : null);
    final isActiveLifeSectionHidden =
        activeLifeTabId != null && hiddenLifeIds.contains(activeLifeTabId);
    final visibleInAllLifeGoals = activeLifeGoals
        .where((g) => !hiddenLifeIds.contains(_lifeGoalTabIdForGoal(g)))
        .toList();
    final hiddenLifeGoalsInAllCount =
        activeLifeGoals.length - visibleInAllLifeGoals.length;
    final hiddenLifeSectionsActiveCount = orderedLifeTabIds
        .where((id) => id != LifeGoalSectionModel.kAllTabId && hiddenLifeIds.contains(id))
        .length;
    final sectionScopedLifeGoals = activeLifeSection != null
        ? activeLifeGoals
            .where((g) => g.normalizedSectionId == activeLifeSection.id)
            .toList()
        : (_selectedLifeGoalCategory == null
            ? visibleInAllLifeGoals
            : activeLifeGoals
                .where(
                  (g) =>
                      g.normalizedSectionId.isEmpty &&
                      g.category == _selectedLifeGoalCategory,
                )
                .toList());
    final starredLifeGoalsInScope =
        sectionScopedLifeGoals.where(_isLifeGoalStarred).length;
    final rawLifeGoalQuery = _lifeGoalSearchCtrl.text.trim();

    final filteredLifeGoals = sectionScopedLifeGoals.where((g) {
      switch (_lifeGoalFilter) {
        case _LifeGoalFilter.all:
          break;
        case _LifeGoalFilter.starred:
          if (!_isLifeGoalStarred(g)) return false;
          break;
        case _LifeGoalFilter.inProgress:
          if (g.isCompleted) return false;
          break;
        case _LifeGoalFilter.completed:
          if (!g.isCompleted) return false;
          break;
        case _LifeGoalFilter.hasSteps:
          if (g.steps.isEmpty) return false;
          break;
      }
      if (rawLifeGoalQuery.isEmpty) return true;
      final secName =
          _findLifeGoalSectionById(g.sectionId)?.title ?? g.category.label;
      return matchesExactSearchPhrase(
        [
          g.title,
          g.note ?? '',
          g.targetMilestone ?? '',
          secName,
          g.category.shortLabel,
          ...g.steps.map((s) => s.title),
        ],
        rawLifeGoalQuery,
      );
    }).toList();

    DateTime goalTimestamp(LifeGoalModel g) =>
        g.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    // Luôn ưu tiên mục chưa hoàn thành lên trên, mục đã xong đẩy xuống dưới cùng
    int compareCompletionFirst(LifeGoalModel a, LifeGoalModel b) {
      if (a.isCompleted == b.isCompleted) return 0;
      return a.isCompleted ? 1 : -1;
    }

    switch (_lifeGoalSort) {
      case _LifeGoalSort.defaultOrder:
        filteredLifeGoals.sort((a, b) {
          final doneCmp = compareCompletionFirst(a, b);
          if (doneCmp != 0) return doneCmp;
          return goalTimestamp(a).compareTo(goalTimestamp(b));
        });
        break;
      case _LifeGoalSort.newestDesc:
        filteredLifeGoals.sort((a, b) {
          final doneCmp = compareCompletionFirst(a, b);
          if (doneCmp != 0) return doneCmp;
          return goalTimestamp(b).compareTo(goalTimestamp(a));
        });
        break;
      case _LifeGoalSort.starredFirst:
        filteredLifeGoals.sort((a, b) {
          final doneCmp = compareCompletionFirst(a, b);
          if (doneCmp != 0) return doneCmp;
          final sa = _isLifeGoalStarred(a);
          final sb = _isLifeGoalStarred(b);
          if (sa != sb) return sa ? -1 : 1;
          return goalTimestamp(a).compareTo(goalTimestamp(b));
        });
        break;
      case _LifeGoalSort.progressDesc:
        filteredLifeGoals.sort((a, b) {
          final doneCmp = compareCompletionFirst(a, b);
          if (doneCmp != 0) return doneCmp;
          final cmp = b.stepProgress.compareTo(a.stepProgress);
          if (cmp != 0) return cmp;
          final sa = _isLifeGoalStarred(a);
          final sb = _isLifeGoalStarred(b);
          if (sa != sb) return sa ? -1 : 1;
          return goalTimestamp(a).compareTo(goalTimestamp(b));
        });
        break;
      case _LifeGoalSort.titleAsc:
        filteredLifeGoals.sort((a, b) {
          final doneCmp = compareCompletionFirst(a, b);
          if (doneCmp != 0) return doneCmp;
          return foldVietnameseSearch(a.title).compareTo(
            foldVietnameseSearch(b.title),
          );
        });
        break;
    }
    final completedLifeCount =
        widget.lifeGoals.where((g) => g.isCompleted).length;
    final totalLifeCount = widget.lifeGoals.length;
    final lifeRatio =
        totalLifeCount > 0 ? completedLifeCount / totalLifeCount : 0.0;

    // unslop-anything-ignore unvirtualized-list (4 thẻ phân khu cố định, danh sách dữ liệu bên trong dùng ListView.separated)
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
      children: [
        // =====================================================================
        // PHẦN 1: CUỐN NHẬT KÝ HẰNG NGÀY
        // =====================================================================
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: AppTheme.accentLavender,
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
                        gradient: AppTheme.lavenderGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentLavender
                                .withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nhật ký mỗi ngày',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            '${dayEntries.length} dòng · ${AppDateUtils.formatVn(_viewingJournalDate)}',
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
                    BouncyTap(
                      onTap: _openMultiDayJournalSheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7.5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : const Color(0xFFEAF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_stories_outlined,
                              size: 15,
                              color: isDark
                                  ? AppTheme.babyBlueMid
                                  : AppTheme.primaryDeep,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Nhiều ngày',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppTheme.babyBlueMid
                                    : AppTheme.primaryDeep,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),

                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkSubtleSurface
                        : AppTheme.lightSubtleSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => _shiftJournalDate(-1),
                        icon: const Icon(Icons.chevron_left_rounded, size: 20),
                        visualDensity: VisualDensity.compact,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: _pickJournalDate,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  isViewingToday
                                      ? 'Hôm nay · ${AppDateUtils.formatVn(_viewingJournalDate)}'
                                      : AppDateUtils.formatVn(
                                          _viewingJournalDate,
                                        ),
                                  style: AppTheme.monoStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: isViewingToday
                                        ? (isDark
                                            ? AppTheme.babyBlueMid
                                            : AppTheme.primaryDeep)
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: Colors.grey.shade500,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (!isViewingToday)
                        TextButton(
                          onPressed: () => setState(
                            () => _viewingJournalDate = todayIso,
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Nay',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      IconButton(
                        onPressed: () => _shiftJournalDate(1),
                        icon: const Icon(Icons.chevron_right_rounded, size: 20),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),

                // Hàng chọn cảm xúc nhanh cho dòng Nhật ký (tùy chọn)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: JournalMood.values.map((m) {
                      final active = _selectedMood == m;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: BouncyTap(
                          scaleDown: 0.94,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(
                              () => _selectedMood = active ? null : m,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9.5,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              color: active
                                  ? m.color.withValues(
                                      alpha: isDark ? 0.28 : 0.18,
                                    )
                                  : (isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface),
                              border: Border.all(
                                color: active
                                    ? m.color
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                                width: active ? 1.4 : 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(m.emoji,
                                    style: const TextStyle(fontSize: 13)),
                                const SizedBox(width: 4),
                                Text(
                                  m.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: active
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: active
                                        ? m.color
                                        : (isDark
                                            ? Colors.grey.shade300
                                            : Colors.grey.shade700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 9),

                WysiwygFormattingToolbar(
                  controller: _journalCtrl,
                  accent: AppTheme.accentLavender,
                ),
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _journalCtrl,
                        maxLength: 15000,
                        minLines: 1,
                        maxLines: 6,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: isViewingToday
                              ? 'Viết điều bạn muốn ghi lại hôm nay...'
                              : 'Viết thêm dòng cho ngày ${AppDateUtils.formatVn(_viewingJournalDate)}...',
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      onTap: _savingJournal ? null : _submitJournalLine,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: AppTheme.lavenderGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentLavender
                                  .withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _savingJournal
                            ? const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.edit_note_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _RuledNotebookPage(
                  entries: dayEntries,
                  isDark: isDark,
                  onTapEntry: _openJournalDetail,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // PHẦN 2: THƯ GỬI TƯƠNG LAI (PHỤ ĐỀ GỌN "x nhận · y chờ")
        // =====================================================================
        StaggeredFadeSlide(
          index: 1,
          child: DepthCard(
            accentGlow: AppTheme.accentPink,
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
                        gradient: AppTheme.pinkGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentPink.withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mail_lock_rounded,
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
                            'Thư gửi Tương lai',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            '${receivedLetters.length} nhận · ${sealedLetters.length} chờ',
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
                      onPressed: () =>
                          _openArchivedFutureLettersSheet(archivedLetters),
                      tooltip: 'Thư đã mở được lưu trữ',
                      visualDensity: VisualDensity.compact,
                      icon: Badge(
                        isLabelVisible: archivedLetters.isNotEmpty,
                        label: Text('${archivedLetters.length}'),
                        child: const Icon(Icons.archive_outlined, size: 20),
                      ),
                    ),
                    BouncyTap(
                      onTap: () => showFutureLetterComposerSheet(
                        context,
                        loadLetterMediaBytes: widget.loadFutureLetterMediaBytes,
                        onCreateLetter: widget.onCreateFutureLetter,
                        onUpdateLetter: widget.onUpdateFutureLetter,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8.5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: AppTheme.pinkGradient,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppTheme.accentPink.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Viết thư',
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
                const SizedBox(height: 12),

                if (visibleLetters.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: isDark
                          ? AppTheme.darkSubtleSurface
                          : AppTheme.lightSubtleSurface,
                      border: Border.all(
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.forward_to_inbox_rounded,
                          size: 27,
                          color: AppTheme.primaryBrand.withValues(alpha: 0.55),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Hãy viết một lá thư gửi chính mình trong tương lai.\nNội dung sẽ được niêm phong bí mật cho tới đúng ngày mở thư!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.45,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 310),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: visibleLetters.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final letter = visibleLetters[idx];
                        final delivered = letter.isDelivered();
                        final canEdit = letter.canEdit();
                        final accent = delivered
                            ? AppTheme.accentEmerald
                            : (canEdit
                                ? AppTheme.primaryDeep
                                : AppTheme.accentWarm);

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            if (delivered) {
                              showDeliveredLetterReaderSheet(
                                context,
                                letter: letter,
                                loadLetterMediaBytes:
                                    widget.loadFutureLetterMediaBytes,
                                onMarkRead: widget.onMarkFutureLetterRead,
                                onArchive: widget.onArchiveFutureLetter,
                                onDelete: widget.onDeleteFutureLetter,
                              );
                            } else {
                              showSealedLetterInfoSheet(
                                context,
                                letter: letter,
                                onEdit: canEdit
                                    ? () => showFutureLetterComposerSheet(
                                          context,
                                          existing: letter,
                                          loadLetterMediaBytes:
                                              widget.loadFutureLetterMediaBytes,
                                          onCreateLetter:
                                              widget.onCreateFutureLetter,
                                          onUpdateLetter:
                                              widget.onUpdateFutureLetter,
                                        )
                                    : null,
                                onDelete: letter.canDelete()
                                    ? () => confirmDeleteFutureLetter(
                                          context,
                                          letter,
                                          widget.onDeleteFutureLetter,
                                        )
                                    : null,
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: delivered
                                  ? AppTheme.accentEmerald.withValues(
                                      alpha: isDark ? 0.12 : 0.07,
                                    )
                                  : (isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: delivered
                                    ? AppTheme.accentEmerald
                                        .withValues(alpha: 0.45)
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent.withValues(alpha: 0.13),
                                  ),
                                  child: Icon(
                                    delivered
                                        ? (letter.isRead
                                            ? Icons.drafts_rounded
                                            : Icons.mark_email_unread_rounded)
                                        : Icons.lock_rounded,
                                    size: 18,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text.rich(
                                              RichTextFormatter
                                                  .buildCompactPreviewSpan(
                                                letter.title,
                                                baseStyle: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                                isDark: isDark,
                                                accent: accent,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (delivered && !letter.isRead)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                  left: 6),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.accentEmerald,
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                              ),
                                              child: const Text(
                                                'MỞ NGAY',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        delivered
                                            ? 'Gửi: ${AppDateUtils.formatVn(letter.writtenDate)} · Đã nhận ${AppDateUtils.formatVn(letter.deliverDate)}'
                                            : 'Gửi: ${AppDateUtils.formatVn(letter.writtenDate)} · Mở: ${AppDateUtils.formatVn(letter.deliverDate)} (còn ${letter.daysUntilDelivery()} ngày)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.monoStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        delivered
                                            ? 'Chạm để mở đọc toàn bộ bức thư'
                                            : (canEdit
                                                ? 'Đã ẩn nội dung · Còn ${letter.remainingEditDays()} ngày được sửa'
                                                : 'Đã niêm phong tuyệt đối'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: accent,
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
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // PHẦN 3: GHI CHÚ VĨNH VIỄN (CHIA PHẦN TÁCH BIỆT + ĐÍNH KÈM ẢNH & VIDEO)
        // =====================================================================
        StaggeredFadeSlide(
          index: 2,
          child: DepthCard(
            accentGlow: AppTheme.accentTeal,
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
                        gradient: AppTheme.amberGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentAmber.withValues(alpha: 0.30),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.push_pin_rounded,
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
                            'Ghi chú Vĩnh viễn',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            '${widget.permanentNotes.length} ghi chú',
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
                      onPressed: _openNoteSectionVisibilitySheet,
                      tooltip: 'Ẩn / hiện phần trong Mọi phần',
                      visualDensity: VisualDensity.compact,
                      icon: Badge(
                        isLabelVisible: hiddenNoteSectionsActiveCount > 0,
                        label: Text('$hiddenNoteSectionsActiveCount'),
                        backgroundColor: AppTheme.accentAmber,
                        child: Icon(
                          hiddenNoteSectionsActiveCount > 0
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_outlined,
                          size: 20,
                          color: hiddenNoteSectionsActiveCount > 0
                              ? AppTheme.accentAmber
                              : (isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700),
                        ),
                      ),
                    ),
                    BouncyTap(
                      onTap: () => _openPermanentNoteEditorSheet(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: AppTheme.amberGradient,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppTheme.accentAmber.withValues(alpha: 0.30),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Chi tiết',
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
                const SizedBox(height: 11),

                // Thanh chọn Phần ghi chú hỗ trợ giữ kéo đổi vị trí MỌI phần (cả mặc định lẫn tùy chỉnh, cuộn đầm tay)
                SizedBox(
                  height: 42,
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const _ProgressiveDragScrollPhysics(),
                    autoScrollerVelocityScalar: 2.8,
                    buildDefaultDragHandles: false,
                    proxyDecorator: _buildSectionDragProxy,
                    footer: Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _openSectionEditorSheet(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: isDark
                                ? AppTheme.darkSubtleSurface
                                : const Color(0xFFEAF6FF),
                            border: Border.all(
                              color: AppTheme.primaryBrand.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.create_new_folder_outlined,
                                size: 14,
                                color: isDark
                                    ? AppTheme.babyBlueMid
                                    : AppTheme.primaryDeep,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '+ Phần mới',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppTheme.babyBlueMid
                                      : AppTheme.primaryDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    itemCount: orderedPermTabIds.length,
                    onReorderItem: (oldIdx, newIdx) =>
                        _handleReorderPermanentSections(
                      orderedPermTabIds,
                      oldIdx,
                      newIdx,
                    ),
                    itemBuilder: (context, idx) {
                      final tabId = orderedPermTabIds[idx];
                      final isGeneral =
                          tabId == PermanentNoteSectionModel.kGeneralTabId;
                      final sec = isGeneral ? null : permSectionById[tabId];
                      return ReorderableDelayedDragStartListener(
                        key: ValueKey('perm_tab_$tabId'),
                        index: idx,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: Center(
                            child: isGeneral || sec == null
                                ? _SectionTabChip(
                                    title: 'Ghi chú chung',
                                    count: generalNotesCount,
                                    icon: _effectiveSectionStyle(null).icon,
                                    color: AppTheme.accentTeal,
                                    active: activeSection == null,
                                    isHiddenFromAll: hiddenNoteIds.contains(
                                      PermanentNoteSectionModel.kGeneralTabId,
                                    ),
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(
                                        () => _selectedSectionId = null,
                                      );
                                    },
                                  )
                                : _SectionTabChip(
                                    title: sec.title,
                                    count: widget.permanentNotes
                                        .where(
                                          (n) =>
                                              n.normalizedSectionId == sec.id,
                                        )
                                        .length,
                                    icon: VisualIcons.resolve(
                                      iconKey: sec.iconKey,
                                      fallbackText: sec.title,
                                      defaultKey: 'code',
                                    ).icon,
                                    color: colorFromHex(sec.colorHex),
                                    active: activeSection?.id == sec.id,
                                    isHiddenFromAll:
                                        hiddenNoteIds.contains(sec.id),
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(
                                        () => _selectedSectionId = sec.id,
                                      );
                                    },
                                    onManageTap: activeSection?.id == sec.id
                                        ? () => _openSectionEditorSheet(
                                              existing: sec,
                                            )
                                        : null,
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (orderedPermTabIds.length >= 2)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'Giữ & kéo phần bất kỳ để đổi vị trí · Chạm biểu tượng chỉnh trên phần tùy chỉnh đang chọn',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),

                // Thanh tùy chỉnh nhanh của Phần đang chọn: Kiểu ghi chú mặc định + Ẩn khỏi Mọi phần + Bật nhanh dấu tick Done
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      PopupMenuButton<PermanentNoteStyle>(
                        tooltip: 'Đổi kiểu mặc định cho phần này',
                        initialValue: activeNoteStyle,
                        onSelected: (nextStyle) =>
                            _handleChangeActiveSectionStyle(
                          activeSection,
                          nextStyle,
                        ),
                        itemBuilder: (_) => [
                          for (final st in PermanentNoteStyle.values)
                            PopupMenuItem<PermanentNoteStyle>(
                              value: st,
                              child: Row(
                                children: [
                                  Icon(
                                    st.icon,
                                    size: 16,
                                    color: st.color,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      st.label,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: st == activeNoteStyle
                                            ? FontWeight.w900
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (st == activeNoteStyle)
                                    Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: st.color,
                                    ),
                                ],
                              ),
                            ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: activeNoteStyle.color
                                .withValues(alpha: isDark ? 0.22 : 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: activeNoteStyle.color
                                  .withValues(alpha: 0.42),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                activeNoteStyle.icon,
                                size: 13.5,
                                color: activeNoteStyle.color,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Kiểu: ${activeNoteStyle.label}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : activeNoteStyle.color,
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down_rounded,
                                size: 16,
                                color: activeNoteStyle.color,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () =>
                            _toggleHiddenNoteSection(activeNoteSectionTabId),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5.5,
                          ),
                          decoration: BoxDecoration(
                            color: isActiveNoteSectionHidden
                                ? AppTheme.accentAmber
                                    .withValues(alpha: isDark ? 0.24 : 0.14)
                                : (isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isActiveNoteSectionHidden
                                  ? AppTheme.accentAmber
                                  : (isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isActiveNoteSectionHidden
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_outlined,
                                size: 13.5,
                                color: isActiveNoteSectionHidden
                                    ? AppTheme.accentAmber
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isActiveNoteSectionHidden
                                    ? 'Đang ẩn khỏi Mọi phần'
                                    : 'Ẩn khỏi Mọi phần',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: isActiveNoteSectionHidden
                                      ? AppTheme.accentAmber
                                      : (isDark
                                          ? Colors.grey.shade300
                                          : Colors.grey.shade700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _quickNoteHasDoneCheckbox =
                                !_quickNoteHasDoneCheckbox,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5.5,
                          ),
                          decoration: BoxDecoration(
                            color: _quickNoteHasDoneCheckbox
                                ? AppTheme.accentEmerald
                                    .withValues(alpha: isDark ? 0.22 : 0.13)
                                : (isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _quickNoteHasDoneCheckbox
                                  ? AppTheme.accentEmerald
                                  : (isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _quickNoteHasDoneCheckbox
                                    ? Icons.check_circle_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: 13.5,
                                color: _quickNoteHasDoneCheckbox
                                    ? AppTheme.accentEmerald
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Kèm tick Done',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: _quickNoteHasDoneCheckbox
                                      ? AppTheme.accentEmerald
                                      : (isDark
                                          ? Colors.grey.shade300
                                          : Colors.grey.shade700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),

                // Thanh định dạng kiểu Word cho ô ghi chú nhanh
                WysiwygFormattingToolbar(
                  controller: _permNoteCtrl,
                  accent: activeSection != null
                      ? colorFromHex(activeSection.colorHex)
                      : AppTheme.accentTeal,
                ),
                const SizedBox(height: 7),

                // Nhập nhanh ghi chú vào Phần đang chọn (thích ứng theo kiểu phần)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _permNoteCtrl,
                        maxLength: 5000,
                        minLines: 1,
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: activeNoteStyle ==
                                  PermanentNoteStyle.checklist
                              ? 'Nhập danh sách vào "${activeSection?.title ?? 'Ghi chú chung'}" (mỗi dòng 1 mục)...'
                              : (activeNoteStyle == PermanentNoteStyle.draft
                                  ? 'Viết nhanh bản nháp vào "${activeSection?.title ?? 'Ghi chú chung'}"...'
                                  : (activeSection != null
                                      ? 'Ghi chú nhanh vào "${activeSection.title}"...'
                                      : 'Ghim nhanh vào Ghi chú chung...')),
                          hintMaxLines: 1,
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      onTap: _savingPermNote ? null : _submitQuickPermanentNote,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: activeSection != null
                              ? LinearGradient(
                                  colors: [
                                    colorFromHex(activeSection.colorHex),
                                    Color.lerp(
                                      colorFromHex(activeSection.colorHex),
                                      Colors.black,
                                      0.18,
                                    )!,
                                  ],
                                )
                              : AppTheme.tealGradient,
                          boxShadow: [
                            BoxShadow(
                              color: (activeSection != null
                                      ? colorFromHex(activeSection.colorHex)
                                      : AppTheme.accentTeal)
                                  .withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _savingPermNote
                            ? const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.push_pin_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Thanh Tìm kiếm + Sắp xếp + Lọc Ghi chú Vĩnh viễn
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _permNoteSearchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Tìm ghi chú theo tiêu đề, nội dung...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 18,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          suffixIcon: rawNoteQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Xóa từ khóa tìm ghi chú',
                                  onPressed: () {
                                    _permNoteSearchCtrl.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                  ),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    PopupMenuButton<_PermNoteSort>(
                      tooltip: 'Sắp xếp ghi chú',
                      initialValue: _permNoteSort,
                      onSelected: (next) {
                        HapticFeedback.selectionClick();
                        setState(() => _permNoteSort = next);
                      },
                      itemBuilder: (_) => [
                        for (final mode in _PermNoteSort.values)
                          PopupMenuItem<_PermNoteSort>(
                            value: mode,
                            child: Row(
                              children: [
                                Icon(
                                  mode == _permNoteSort
                                      ? Icons.check_rounded
                                      : Icons.sort_rounded,
                                  size: 16,
                                  color: mode == _permNoteSort
                                      ? AppTheme.accentAmber
                                      : Colors.grey.shade500,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  mode.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: mode == _permNoteSort
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: _permNoteSort != _PermNoteSort.updatedDesc
                                ? AppTheme.accentAmber.withValues(alpha: 0.7)
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.swap_vert_rounded,
                              size: 15,
                              color: AppTheme.accentAmber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _permNoteSort.label,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _MiniFilterPill(
                        label: 'Tất cả (${sectionScopedNotes.length})',
                        active: _permNoteFilter == _PermNoteFilter.all,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _permNoteFilter = _PermNoteFilter.all);
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Đánh sao ($starredNotesInScope)',
                        active: _permNoteFilter == _PermNoteFilter.starred,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _permNoteFilter = _PermNoteFilter.starred,
                          );
                        },
                      ),
                      if (widget.permanentNoteSections.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        _MiniFilterPill(
                          label: 'Mọi phần',
                          active: _searchAllNoteSections,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(
                              () => _searchAllNoteSections =
                                  !_searchAllNoteSections,
                            );
                          },
                        ),
                      ],
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Danh sách',
                        active: _permNoteFilter == _PermNoteFilter.checklist,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _permNoteFilter = _PermNoteFilter.checklist,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Tick Done',
                        active: _permNoteFilter == _PermNoteFilter.hasDoneTick,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _permNoteFilter = _PermNoteFilter.hasDoneTick,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Ảnh/Video',
                        active: _permNoteFilter == _PermNoteFilter.hasMedia,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _permNoteFilter = _PermNoteFilter.hasMedia,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Có bổ sung',
                        active: _permNoteFilter == _PermNoteFilter.hasExtra,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _permNoteFilter = _PermNoteFilter.hasExtra,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (_searchAllNoteSections && hiddenNotesInAll > 0) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _openNoteSectionVisibilitySheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber
                            .withValues(alpha: isDark ? 0.14 : 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.accentAmber.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.visibility_off_rounded,
                            size: 15,
                            color: AppTheme.accentAmber,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              'Đang ẩn $hiddenNoteSectionsActiveCount phần ($hiddenNotesInAll ghi chú) khỏi "Mọi phần" · Chạm để tùy chỉnh',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.amber.shade200
                                    : const Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 11),

                if (visiblePermanentNotes.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: isDark
                          ? AppTheme.darkSubtleSurface
                          : AppTheme.lightSubtleSurface,
                      border: Border.all(
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          rawNoteQuery.isNotEmpty ||
                                  _permNoteFilter != _PermNoteFilter.all
                              ? 'Không có ghi chú nào khớp bộ lọc / từ khóa hiện tại.'
                              : (activeSection != null
                                  ? 'Phần "${activeSection.title}" chưa có ghi chú nào.\nNhập nhanh ở trên hoặc bấm "Chi tiết" để đính kèm ảnh & video!'
                                  : 'Tạo các phần riêng (VD: Học tập, Tiếng Anh...) để phân loại ghi chú gọn gàng — hỗ trợ cả ảnh & video!'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.45,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        if (rawNoteQuery.isNotEmpty ||
                            _permNoteFilter != _PermNoteFilter.all) ...[
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              _permNoteSearchCtrl.clear();
                              setState(
                                () => _permNoteFilter = _PermNoteFilter.all,
                              );
                            },
                            child: const Text(
                              'Xóa bộ lọc ghi chú',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: visiblePermanentNotes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final note = visiblePermanentNotes[idx];
                        final accent = colorFromHex(note.colorHex);
                        final starred = _isNoteStarred(note);
                        final done = _isNoteDone(note);
                        final liveChecklist = _effectiveNoteChecklist(note);
                        final doneCheckCount =
                            liveChecklist.where((c) => c.isDone).length;
                        final noteSec = _findSectionById(note.sectionId);
                        final iconPreset = VisualIcons.resolve(
                          iconKey: note.iconKey,
                          fallbackText: RichTextFormatter.stripFormatting(
                            note.displayHeadline,
                          ),
                          defaultKey: 'pin',
                        );

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openPermanentNoteDetail(note),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  accent.withValues(
                                    alpha: isDark ? 0.16 : 0.09,
                                  ),
                                  isDark
                                      ? AppTheme.darkSubtleSurface
                                      : Colors.white,
                                ],
                              ),
                              border: Border.all(
                                color: (note.hasDoneCheckbox && done)
                                    ? AppTheme.accentEmerald
                                        .withValues(alpha: 0.55)
                                    : accent.withValues(
                                        alpha: isDark ? 0.36 : 0.28,
                                      ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (note.hasDoneCheckbox)
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _handleToggleNoteDone(note),
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        top: 3,
                                        right: 9,
                                      ),
                                      child: Tooltip(
                                        message: done
                                            ? 'Bỏ đánh dấu Done'
                                            : 'Đánh dấu Done',
                                        child: Icon(
                                          done
                                              ? Icons.check_circle_rounded
                                              : Icons
                                                  .radio_button_unchecked_rounded,
                                          size: 26,
                                          color: done
                                              ? AppTheme.accentEmerald
                                              : accent,
                                        ),
                                      ),
                                    ),
                                  )
                                else ...[
                                  VisualIconBadge(
                                    preset: iconPreset,
                                    size: 36,
                                    overrideColor: accent,
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (note.title.isNotEmpty) ...[
                                        Text.rich(
                                          RichTextFormatter
                                              .buildCompactPreviewSpan(
                                            note.title,
                                            baseStyle: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              decoration: (note.hasDoneCheckbox &&
                                                      done)
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                              color: _tintedSectionInk(
                                                accent,
                                                isDark,
                                                strength: 0.36,
                                              ),
                                            ),
                                            isDark: isDark,
                                            accent: accent,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                      ],
                                      if (note.content.isNotEmpty)
                                        Text.rich(
                                          RichTextFormatter
                                              .buildCompactPreviewSpan(
                                            note.content,
                                            baseStyle: TextStyle(
                                              fontSize: note.title.isNotEmpty
                                                  ? 12.5
                                                  : 13.5,
                                              fontWeight: note.title.isNotEmpty
                                                  ? FontWeight.w500
                                                  : FontWeight.w700,
                                              height: 1.4,
                                              decoration: (note.hasDoneCheckbox &&
                                                      done &&
                                                      note.title.isEmpty)
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                              color: note.title.isNotEmpty
                                                  ? _tintedSectionInk(
                                                      accent,
                                                      isDark,
                                                      strength: 0.22,
                                                    )
                                                  : _tintedSectionInk(
                                                      accent,
                                                      isDark,
                                                      strength: 0.30,
                                                    ),
                                            ),
                                            isDark: isDark,
                                            accent: accent,
                                          ),
                                          maxLines:
                                              note.title.isNotEmpty ? 2 : 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      if (liveChecklist.isNotEmpty) ...[
                                        const SizedBox(height: 5),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          child: LinearProgressIndicator(
                                            value: doneCheckCount /
                                                liveChecklist.length,
                                            minHeight: 4,
                                            backgroundColor:
                                                const Color(0xFF0284C7)
                                                    .withValues(alpha: 0.16),
                                            valueColor:
                                                const AlwaysStoppedAnimation(
                                              Color(0xFF0284C7),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        for (int ci = 0;
                                            ci <
                                                (liveChecklist.length > 3
                                                    ? 3
                                                    : liveChecklist.length);
                                            ci++)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 2,
                                            ),
                                            child: GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                final next = List<
                                                    NoteChecklistItem>.from(
                                                  liveChecklist,
                                                );
                                                next[ci] = next[ci].copyWith(
                                                  isDone: !next[ci].isDone,
                                                );
                                                _handleUpdateNoteChecklist(
                                                  note,
                                                  next,
                                                );
                                              },
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    liveChecklist[ci].isDone
                                                        ? Icons
                                                            .check_box_rounded
                                                        : Icons
                                                            .check_box_outline_blank_rounded,
                                                    size: 16,
                                                    color: liveChecklist[ci]
                                                            .isDone
                                                        ? AppTheme.accentEmerald
                                                        : Colors.grey.shade500,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Expanded(
                                                    child: Text(
                                                      liveChecklist[ci].title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        decoration:
                                                            liveChecklist[ci]
                                                                    .isDone
                                                                ? TextDecoration
                                                                    .lineThrough
                                                                : null,
                                                        color: liveChecklist[ci]
                                                                .isDone
                                                            ? Colors
                                                                .grey.shade500
                                                            : null,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        if (liveChecklist.length > 3)
                                          Text(
                                            '+${liveChecklist.length - 3} mục khác...',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                      ],
                                      if (note.noteStyle !=
                                              PermanentNoteStyle.normal ||
                                          (note.hasDoneCheckbox && done) ||
                                          liveChecklist.isNotEmpty ||
                                          note.hasMedia ||
                                          note.hasExtraContent ||
                                          _searchAllNoteSections) ...[
                                        const SizedBox(height: 5),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            if (note.hasDoneCheckbox && done)
                                              const _LifeGoalChip(
                                                icon: Icons.check_circle_rounded,
                                                label: 'Done',
                                                color: AppTheme.accentEmerald,
                                              ),
                                            if (note.noteStyle !=
                                                PermanentNoteStyle.normal)
                                              _LifeGoalChip(
                                                icon: note.noteStyle.icon,
                                                label: liveChecklist.isNotEmpty
                                                    ? '${note.noteStyle.label} $doneCheckCount/${liveChecklist.length}'
                                                    : note.noteStyle.label,
                                                color: note.noteStyle.color,
                                              )
                                            else if (liveChecklist.isNotEmpty)
                                              _LifeGoalChip(
                                                icon: Icons.checklist_rounded,
                                                label:
                                                    '$doneCheckCount/${liveChecklist.length}',
                                                color: const Color(0xFF0284C7),
                                              ),
                                            if (_searchAllNoteSections)
                                              _LifeGoalChip(
                                                icon: Icons.folder_outlined,
                                                label: noteSec?.title ??
                                                    'Ghi chú chung',
                                                color: noteSec != null
                                                    ? colorFromHex(
                                                        noteSec.colorHex,
                                                      )
                                                    : AppTheme.accentTeal,
                                              ),
                                            if (note.hasExtraContent)
                                              _LifeGoalChip(
                                                icon: Icons.post_add_rounded,
                                                label: 'Bổ sung',
                                                color: accent,
                                              ),
                                            if (note.imageCount > 0)
                                              _LifeGoalChip(
                                                icon: Icons.photo_rounded,
                                                label: '${note.imageCount} ảnh',
                                                color: AppTheme.primaryDeep,
                                              ),
                                            if (note.videoCount > 0)
                                              _LifeGoalChip(
                                                icon: Icons.videocam_rounded,
                                                label:
                                                    '${note.videoCount} video',
                                                color: AppTheme.accentPink,
                                              ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: starred
                                      ? 'Bỏ dấu sao ghi chú'
                                      : 'Đánh dấu sao ghi chú',
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints(
                                    minWidth: 34,
                                    minHeight: 34,
                                  ),
                                  onPressed: () =>
                                      _handleToggleNoteStarred(note),
                                  icon: Icon(
                                    starred
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 19,
                                    color: starred
                                        ? AppTheme.accentWarm
                                        : Colors.grey.shade400,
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
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // PHẦN 4: MỤC TIÊU CUỘC ĐỜI (BỎ DÒNG PHỤ ĐỀ, CHI TIẾT PHÂN LOẠI + CHẶNG)
        // =====================================================================
        StaggeredFadeSlide(
          index: 3,
          child: DepthCard(
            accentGlow: AppTheme.accentWarm,
            borderColor: AppTheme.accentAmber
                .withValues(alpha: isDark ? 0.35 : 0.42),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF132232), Color(0xFF1A1B16)]
                  : const [Color(0xFFFFFFFF), Color(0xFFFFFBF2)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0369A1), Color(0xFF0284C7)],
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: Color(0xFF451A03),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 11),
                          const Expanded(
                            child: Text(
                              'Mục tiêu',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _openLifeGoalSectionVisibilitySheet,
                            tooltip: 'Ẩn / hiện phần trong Tất cả',
                            visualDensity: VisualDensity.compact,
                            icon: Badge(
                              isLabelVisible: hiddenLifeSectionsActiveCount > 0,
                              label: Text('$hiddenLifeSectionsActiveCount'),
                              backgroundColor: const Color(0xFFF59E0B),
                              child: Icon(
                                hiddenLifeSectionsActiveCount > 0
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                _openArchivedLifeGoalsSheet(archivedLifeGoals),
                            tooltip: 'Mục tiêu đã lưu trữ',
                            visualDensity: VisualDensity.compact,
                            icon: Badge(
                              isLabelVisible: archivedLifeGoals.isNotEmpty,
                              label: Text('${archivedLifeGoals.length}'),
                              backgroundColor: const Color(0xFFF59E0B),
                              child: const Icon(
                                Icons.archive_outlined,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          BouncyTap(
                            onTap: () => _openLifeGoalEditorSheet(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                ),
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
                                    'Chi tiết',
                                    style: TextStyle(
                                      fontSize: 11.5,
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
                      const SizedBox(height: 11),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: Container(
                                height: 6.5,
                                color: Colors.white.withValues(alpha: 0.22),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    begin: 0,
                                    end: lifeRatio,
                                  ),
                                  duration: const Duration(milliseconds: 450),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, v, _) =>
                                      FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: v,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFFFDE047),
                                            Color(0xFFF59E0B),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$completedLifeCount/$totalLifeCount chinh phục',
                            style: AppTheme.monoStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFFDE047),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),

                // Thanh chọn Phần mục tiêu hỗ trợ giữ kéo đổi vị trí MỌI phần (cả 4 phần mặc định lẫn tùy chỉnh, cuộn đầm tay)
                SizedBox(
                  height: 42,
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const _ProgressiveDragScrollPhysics(),
                    autoScrollerVelocityScalar: 2.8,
                    buildDefaultDragHandles: false,
                    proxyDecorator: _buildSectionDragProxy,
                    footer: Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _openLifeGoalSectionEditorSheet(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: isDark
                                ? AppTheme.darkSubtleSurface
                                : const Color(0xFFEAF6FF),
                            border: Border.all(
                              color: AppTheme.primaryBrand.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.create_new_folder_outlined,
                                size: 14,
                                color: isDark
                                    ? AppTheme.babyBlueMid
                                    : AppTheme.primaryDeep,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '+ Phần mới',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppTheme.babyBlueMid
                                      : AppTheme.primaryDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    itemCount: orderedLifeTabIds.length,
                    onReorderItem: (oldIdx, newIdx) =>
                        _handleReorderLifeGoalSections(
                      orderedLifeTabIds,
                      oldIdx,
                      newIdx,
                    ),
                    itemBuilder: (context, idx) {
                      final tabId = orderedLifeTabIds[idx];
                      Widget chip;
                      if (tabId == LifeGoalSectionModel.kAllTabId) {
                        chip = _SectionTabChip(
                          title: 'Tất cả',
                          count: visibleInAllLifeGoals.length,
                          icon: Icons.stars_rounded,
                          color: AppTheme.primaryDeep,
                          active: activeLifeSection == null &&
                              _selectedLifeGoalCategory == null,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectedLifeGoalSectionId = null;
                              _selectedLifeGoalCategory = null;
                            });
                          },
                        );
                      } else {
                        final cat =
                            LifeGoalSectionModel.categoryFromTabId(tabId);
                        if (cat != null) {
                          chip = _SectionTabChip(
                            title: cat.shortLabel,
                            count: activeLifeGoals
                                .where(
                                  (g) =>
                                      g.normalizedSectionId.isEmpty &&
                                      g.category == cat,
                                )
                                .length,
                            icon: cat.icon,
                            color: cat.color,
                            active: activeLifeSection == null &&
                                _selectedLifeGoalCategory == cat,
                            isHiddenFromAll: hiddenLifeIds.contains(tabId),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedLifeGoalSectionId = null;
                                _selectedLifeGoalCategory = cat;
                              });
                            },
                          );
                        } else {
                          final sec = lifeSectionById[tabId];
                          chip = sec == null
                              ? const SizedBox.shrink()
                              : _SectionTabChip(
                                  title: sec.title,
                                  count: activeLifeGoals
                                      .where(
                                        (g) => g.normalizedSectionId == sec.id,
                                      )
                                      .length,
                                  icon: VisualIcons.resolve(
                                    iconKey: sec.iconKey,
                                    fallbackText: sec.title,
                                    defaultKey: 'flag',
                                  ).icon,
                                  color: colorFromHex(sec.colorHex),
                                  active: activeLifeSection?.id == sec.id,
                                  isHiddenFromAll:
                                      hiddenLifeIds.contains(sec.id),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _selectedLifeGoalSectionId = sec.id;
                                      _selectedLifeGoalCategory = null;
                                    });
                                  },
                                  onManageTap: activeLifeSection?.id == sec.id
                                      ? () => _openLifeGoalSectionEditorSheet(
                                            existing: sec,
                                          )
                                      : null,
                                );
                        }
                      }
                      return ReorderableDelayedDragStartListener(
                        key: ValueKey('life_tab_$tabId'),
                        index: idx,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: Center(child: chip),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    'Giữ & kéo phần bất kỳ để đổi vị trí · Chạm biểu tượng chỉnh trên phần tùy chỉnh đang chọn',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
                if (activeLifeTabId != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => _toggleHiddenLifeSection(activeLifeTabId),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isActiveLifeSectionHidden
                              ? AppTheme.accentAmber
                                  .withValues(alpha: isDark ? 0.22 : 0.14)
                              : (isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isActiveLifeSectionHidden
                                ? AppTheme.accentAmber
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isActiveLifeSectionHidden
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_outlined,
                              size: 14.5,
                              color: isActiveLifeSectionHidden
                                  ? AppTheme.accentAmber
                                  : Colors.grey.shade600,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isActiveLifeSectionHidden
                                    ? 'Đang ẩn khỏi "Tất cả" · Chạm để hiện lại'
                                    : 'Ẩn phần này khỏi "Tất cả"',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.2,
                                  fontWeight: FontWeight.w800,
                                  color: isActiveLifeSectionHidden
                                      ? AppTheme.accentAmber
                                      : (isDark
                                          ? Colors.grey.shade300
                                          : Colors.grey.shade700),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ] else if (hiddenLifeGoalsInAllCount > 0) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _openLifeGoalSectionVisibilitySheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber
                            .withValues(alpha: isDark ? 0.14 : 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.accentAmber.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.visibility_off_rounded,
                            size: 15,
                            color: AppTheme.accentAmber,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              'Đang ẩn $hiddenLifeSectionsActiveCount phần ($hiddenLifeGoalsInAllCount mục tiêu) khỏi "Tất cả" · Chạm phần để xem hoặc quản lý',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.amber.shade200
                                    : const Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 11),

                // Nhập nhanh 1 mục tiêu lớn
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _lifeGoalCtrl,
                        maxLength: 160,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submitQuickLifeGoal(),
                        decoration: InputDecoration(
                          hintText: activeLifeSection != null
                              ? 'Thêm mục tiêu vào phần "${activeLifeSection.title}"...'
                              : (_selectedLifeGoalCategory != null
                                  ? 'Thêm nhanh ${_selectedLifeGoalCategory!.label.toLowerCase()}...'
                                  : 'Thêm nhanh một mục tiêu mới...'),
                          hintMaxLines: 1,
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      onTap: _savingLifeGoal ? null : _submitQuickLifeGoal,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppTheme.accentAmber.withValues(alpha: 0.30),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _savingLifeGoal
                            ? const Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.flag_rounded,
                                color: Colors.white,
                                size: 21,
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Thanh Tìm kiếm + Sắp xếp + Lọc Mục tiêu Cuộc đời
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _lifeGoalSearchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Tìm mục tiêu, lộ trình, ghi chú...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 18,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          suffixIcon: rawLifeGoalQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Xóa từ khóa tìm mục tiêu',
                                  onPressed: () {
                                    _lifeGoalSearchCtrl.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                  ),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    PopupMenuButton<_LifeGoalSort>(
                      tooltip: 'Sắp xếp mục tiêu',
                      initialValue: _lifeGoalSort,
                      onSelected: (next) {
                        HapticFeedback.selectionClick();
                        setState(() => _lifeGoalSort = next);
                      },
                      itemBuilder: (_) => [
                        for (final mode in _LifeGoalSort.values)
                          PopupMenuItem<_LifeGoalSort>(
                            value: mode,
                            child: Row(
                              children: [
                                Icon(
                                  mode == _lifeGoalSort
                                      ? Icons.check_rounded
                                      : Icons.sort_rounded,
                                  size: 16,
                                  color: mode == _lifeGoalSort
                                      ? AppTheme.accentAmber
                                      : Colors.grey.shade500,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  mode.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: mode == _lifeGoalSort
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: _lifeGoalSort != _LifeGoalSort.defaultOrder
                                ? AppTheme.accentAmber.withValues(alpha: 0.7)
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.swap_vert_rounded,
                              size: 15,
                              color: AppTheme.accentAmber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _lifeGoalSort.label,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _MiniFilterPill(
                        label: 'Tất cả (${sectionScopedLifeGoals.length})',
                        active: _lifeGoalFilter == _LifeGoalFilter.all,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _lifeGoalFilter = _LifeGoalFilter.all,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Đánh sao ($starredLifeGoalsInScope)',
                        active: _lifeGoalFilter == _LifeGoalFilter.starred,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _lifeGoalFilter = _LifeGoalFilter.starred,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Đang làm',
                        active: _lifeGoalFilter == _LifeGoalFilter.inProgress,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _lifeGoalFilter = _LifeGoalFilter.inProgress,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Đã xong',
                        active: _lifeGoalFilter == _LifeGoalFilter.completed,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _lifeGoalFilter = _LifeGoalFilter.completed,
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniFilterPill(
                        label: 'Có lộ trình',
                        active: _lifeGoalFilter == _LifeGoalFilter.hasSteps,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(
                            () => _lifeGoalFilter = _LifeGoalFilter.hasSteps,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),

                if (filteredLifeGoals.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 22,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: isDark
                          ? AppTheme.darkSubtleSurface
                          : Colors.white.withValues(alpha: 0.85),
                      border: Border.all(
                        color: AppTheme.accentAmber.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          size: 28,
                          color: AppTheme.accentAmber.withValues(alpha: 0.65),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rawLifeGoalQuery.isNotEmpty ||
                                  _lifeGoalFilter != _LifeGoalFilter.all
                              ? 'Không có mục tiêu nào khớp bộ lọc / từ khóa hiện tại.'
                              : (activeLifeSection != null
                                  ? 'Phần "${activeLifeSection.title}" chưa có mục tiêu nào. Nhập nhanh ở trên hoặc bấm "Chi tiết" để thêm!'
                                  : (_selectedLifeGoalCategory != null
                                      ? 'Chưa có ${_selectedLifeGoalCategory!.label.toLowerCase()} nào. Bấm "Chi tiết" để lập mục tiêu kèm các chặng thực hiện!'
                                      : 'Ghi lại những mục tiêu năm, trung hạn, cả đời hoặc chia theo từng phần riêng để theo dõi từng bước chinh phục.')),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.45,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        if (rawLifeGoalQuery.isNotEmpty ||
                            _lifeGoalFilter != _LifeGoalFilter.all) ...[
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              _lifeGoalSearchCtrl.clear();
                              setState(
                                () => _lifeGoalFilter = _LifeGoalFilter.all,
                              );
                            },
                            child: const Text(
                              'Xóa bộ lọc mục tiêu',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  _LifeGoalNotebookPage(
                    goals: filteredLifeGoals,
                    isDark: isDark,
                    isStarred: _isLifeGoalStarred,
                    onToggleStar: _handleToggleLifeGoalStarred,
                    resolveAccent: (goal) {
                      final goalSec = _findLifeGoalSectionById(goal.sectionId);
                      return goalSec != null
                          ? colorFromHex(goalSec.colorHex)
                          : goal.category.color;
                    },
                    onToggleGoal: widget.onToggleLifeGoal,
                    onToggleStep: (goal, stepIndex) {
                      HapticFeedback.selectionClick();
                      final updated = List<LifeGoalStep>.from(goal.steps);
                      final st = updated[stepIndex];
                      updated[stepIndex] = st.copyWith(isDone: !st.isDone);
                      widget.onUpdateLifeGoalSteps?.call(goal.id, updated);
                    },
                    onOpenDetail: _openLifeGoalDetail,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Giao diện sổ tay tối giản kiểu Nhật ký dành riêng cho Mục tiêu Cuộc đời:
/// - Trang giấy có lề trái, số thứ tự & đường kẻ ngang phân tách rõ ràng (khác hẳn Việc hằng ngày).
/// - Dùng ô tick VUÔNG sắc nét thay cho hình tròn; ẩn toàn bộ badge phụ bên ngoài (chỉ xem trong chi tiết).
/// - Khi mục tiêu có lộ trình, hiển thị trực tiếp các bước lộ trình theo kiểu Header 2 thụt lề,
///   chữ in nghiêng kèm ô tick vuông có thể tick ngay bên ngoài!
class _LifeGoalNotebookPage extends StatelessWidget {
  const _LifeGoalNotebookPage({
    required this.goals,
    required this.isDark,
    required this.isStarred,
    required this.onToggleStar,
    required this.resolveAccent,
    required this.onToggleGoal,
    required this.onToggleStep,
    required this.onOpenDetail,
  });

  final List<LifeGoalModel> goals;
  final bool isDark;
  final bool Function(LifeGoalModel goal) isStarred;
  final ValueChanged<LifeGoalModel> onToggleStar;
  final Color Function(LifeGoalModel goal) resolveAccent;
  final ValueChanged<LifeGoalModel> onToggleGoal;
  final void Function(LifeGoalModel goal, int stepIndex) onToggleStep;
  final ValueChanged<LifeGoalModel> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final ruleColor = isDark
        ? AppTheme.accentAmber.withValues(alpha: 0.16)
        : const Color(0xFFFDE68A).withValues(alpha: 0.72);
    final marginColor = isDark
        ? const Color(0xFFF43F5E).withValues(alpha: 0.30)
        : const Color(0xFFFDA4AF).withValues(alpha: 0.58);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E1721) : const Color(0xFFFFFEFA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? AppTheme.darkBorder
              : AppTheme.accentAmber.withValues(alpha: 0.34),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(),
            itemCount: goals.length,
            itemBuilder: (context, idx) {
              final goal = goals[idx];
              final accent = resolveAccent(goal);
              final isLast = idx == goals.length - 1;

              return Container(
                decoration: BoxDecoration(
                  color: goal.isCompleted
                      ? AppTheme.accentEmerald.withValues(
                          alpha: isDark ? 0.08 : 0.04,
                        )
                      : null,
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(color: ruleColor, width: 1),
                        ),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Cột lề trái đánh số thứ tự kiểu trang sổ
                      Container(
                        width: 34,
                        padding: const EdgeInsets.only(top: 13),
                        alignment: Alignment.topCenter,
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(color: marginColor, width: 1.2),
                          ),
                        ),
                        child: Text(
                          '${idx + 1}'.padLeft(2, '0'),
                          style: AppTheme.monoStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: goal.isCompleted
                                ? AppTheme.accentEmerald
                                : Colors.grey.shade500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(11, 11, 12, 11),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Header 1: Ô tick vuông + Tiêu đề Mục tiêu tối giản
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 1),
                                    child: _SquareGoalCheckbox(
                                      checked: goal.isCompleted,
                                      size: 21,
                                      radius: 6,
                                      borderColor: accent,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        onToggleGoal(goal);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () => onOpenDetail(goal),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 1,
                                        ),
                                        child: Text(
                                          goal.title,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            height: 1.32,
                                            letterSpacing: -0.15,
                                            decoration: goal.isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: goal.isCompleted
                                                ? Colors.grey.shade500
                                                : _tintedSectionInk(
                                                    accent,
                                                    isDark,
                                                    strength: 0.34,
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Builder(
                                    builder: (_) {
                                      final starred = isStarred(goal);
                                      return IconButton(
                                        tooltip: starred
                                            ? 'Bỏ dấu sao mục tiêu'
                                            : 'Đánh dấu sao mục tiêu',
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 30,
                                          minHeight: 30,
                                        ),
                                        onPressed: () => onToggleStar(goal),
                                        icon: Icon(
                                          starred
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 18.5,
                                          color: starred
                                              ? AppTheme.accentWarm
                                              : Colors.grey.shade400,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),

                              // Header 2: Lộ trình chi tiết ngay bên ngoài (thụt lề + tick vuông + in nghiêng)
                              if (goal.steps.isNotEmpty) ...[
                                const SizedBox(height: 7),
                                Container(
                                  margin: const EdgeInsets.only(left: 10),
                                  padding: const EdgeInsets.only(left: 12),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      left: BorderSide(
                                        color: (goal.isCompleted
                                                ? AppTheme.accentEmerald
                                                : accent)
                                            .withValues(alpha: 0.34),
                                        width: 1.6,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: List.generate(
                                      goal.steps.length,
                                      (sIdx) {
                                        final step = goal.steps[sIdx];
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            bottom: sIdx < goal.steps.length - 1
                                                ? 6
                                                : 0,
                                          ),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(7),
                                            onTap: () =>
                                                onToggleStep(goal, sIdx),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 2,
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                      top: 1.5,
                                                    ),
                                                    child: _SquareGoalCheckbox(
                                                      checked: step.isDone,
                                                      size: 16,
                                                      radius: 4.5,
                                                      borderColor: accent
                                                          .withValues(
                                                        alpha: 0.72,
                                                      ),
                                                      onTap: () => onToggleStep(
                                                        goal,
                                                        sIdx,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      step.title,
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        height: 1.35,
                                                        decoration: step.isDone
                                                            ? TextDecoration
                                                                .lineThrough
                                                            : null,
                                                        color: step.isDone
                                                            ? Colors
                                                                .grey.shade500
                                                            : _tintedSectionInk(
                                                                accent,
                                                                isDark,
                                                                strength: 0.24,
                                                              ),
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
                                ),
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
        ),
      ),
    );
  }
}

/// Ô tick hình vuông sắc nét dành riêng cho Mục tiêu Cuộc đời & các bước lộ trình.
class _SquareGoalCheckbox extends StatelessWidget {
  const _SquareGoalCheckbox({
    required this.checked,
    required this.size,
    required this.radius,
    required this.borderColor,
    required this.onTap,
  });

  final bool checked;
  final double size;
  final double radius;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: checked ? AppTheme.accentEmerald : Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: checked ? AppTheme.accentEmerald : borderColor,
            width: checked ? 1.8 : 1.7,
          ),
        ),
        child: checked
            ? Icon(
                Icons.check_rounded,
                size: size * 0.72,
                color: Colors.white,
              )
            : null,
      ),
    );
  }
}

/// Giao diện trang giấy cuốn tập có đường lề trái & các đường kẻ ngang rõ ràng.
class _RuledNotebookPage extends StatelessWidget {
  const _RuledNotebookPage({
    required this.entries,
    required this.isDark,
    required this.onTapEntry,
    this.compact = false,
  });

  final List<JournalEntryModel> entries;
  final bool isDark;
  final ValueChanged<JournalEntryModel> onTapEntry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ruleColor = isDark
        ? AppTheme.primaryBrand.withValues(alpha: 0.16)
        : const Color(0xFFBAE6FD).withValues(alpha: 0.65);
    final marginColor = isDark
        ? const Color(0xFFF43F5E).withValues(alpha: 0.28)
        : const Color(0xFFFDA4AF).withValues(alpha: 0.55);

    if (entries.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0E1721) : const Color(0xFFFCFEFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                bottom: 0,
                left: 34,
                child: Container(width: 1.2, color: marginColor),
              ),
              Column(
                children: List.generate(3, (i) {
                  return Container(
                    height: 36,
                    width: double.infinity,
                    padding: const EdgeInsets.only(left: 44, right: 14),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: i < 2
                            ? BorderSide(color: ruleColor, width: 1)
                            : BorderSide.none,
                      ),
                    ),
                    child: i == 1
                        ? Text(
                            'Trang nhật ký trống — viết dòng đầu tiên ở trên nhé...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: Colors.grey.shade500,
                            ),
                          )
                        : null,
                  );
                }),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0E1721) : const Color(0xFFFCFEFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: compact ? double.infinity : 320,
          ),
          child: ListView.builder(
            shrinkWrap: true,
            physics: compact
                ? const NeverScrollableScrollPhysics()
                : const ClampingScrollPhysics(),
            itemCount: entries.length,
            itemBuilder: (context, idx) {
              final entry = entries[idx];
              return InkWell(
                onTap: () => onTapEntry(entry),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: ruleColor, width: 1),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(color: marginColor, width: 1.2),
                            ),
                          ),
                          child: Text(
                            '${idx + 1}',
                            style: AppTheme.monoStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (entry.mood != null) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: entry.mood!.color.withValues(
                                        alpha: isDark ? 0.22 : 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      entry.mood!.emoji,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                ],
                                Expanded(
                                  child: Text.rich(
                                    RichTextFormatter.buildCompactPreviewSpan(
                                      entry.content,
                                      baseStyle: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        height: 1.45,
                                        color: _tintedSectionInk(
                                          AppTheme.accentLavender,
                                          isDark,
                                          strength: 0.28,
                                        ),
                                      ),
                                      isDark: isDark,
                                      accent: AppTheme.accentLavender,
                                    ),
                                    maxLines: compact ? 2 : 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (entry.displayShortTime.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    entry.displayShortTime,
                                    style: AppTheme.monoStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppTheme.babyBlueMid
                                              .withValues(alpha: 0.85)
                                          : AppTheme.primaryDeep
                                              .withValues(alpha: 0.78),
                                    ),
                                  ),
                                ],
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
      ),
    );
  }
}

class _SectionTabChip extends StatelessWidget {
  const _SectionTabChip({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.active,
    required this.onTap,
    this.isHiddenFromAll = false,
    this.onManageTap,
  });

  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final bool active;
  final bool isHiddenFromAll;
  final VoidCallback onTap;
  final VoidCallback? onManageTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? color
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : color.withValues(alpha: 0.08)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? color : color.withValues(alpha: 0.30),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? Colors.white : color,
            ),
            const SizedBox(width: 5),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : null,
                ),
              ),
            ),
            if (isHiddenFromAll) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.visibility_off_rounded,
                size: 12.5,
                color: active
                    ? Colors.white.withValues(alpha: 0.90)
                    : AppTheme.accentAmber,
              ),
            ],
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1),
              decoration: BoxDecoration(
                color: active
                    ? Colors.white.withValues(alpha: 0.24)
                    : color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '$count',
                style: AppTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : color,
                ),
              ),
            ),
            if (onManageTap != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onManageTap,
                child: const Tooltip(
                  message: 'Sửa / Xóa phần',
                  child: Icon(
                    Icons.tune_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionColorPill extends StatelessWidget {
  const _SectionColorPill({
    required this.title,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String title;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? color
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : color.withValues(alpha: 0.09)),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active ? color : color.withValues(alpha: 0.30),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}

class _MediaActionButton extends StatelessWidget {
  const _MediaActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.30)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AsyncNoteMediaImage extends StatefulWidget {
  const _AsyncNoteMediaImage({
    required this.mediaId,
    required this.loader,
    this.fit = BoxFit.cover,
  });

  final String mediaId;
  final Future<Uint8List?> Function(String mediaId)? loader;
  final BoxFit fit;

  @override
  State<_AsyncNoteMediaImage> createState() => _AsyncNoteMediaImageState();
}

class _AsyncNoteMediaImageState extends State<_AsyncNoteMediaImage> {
  Future<Uint8List?>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader?.call(widget.mediaId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        final bytes = snap.data;
        if (bytes != null && bytes.isNotEmpty) {
          return Image.memory(bytes, fit: widget.fit);
        }
        return Container(
          color: Colors.grey.withValues(alpha: 0.14),
          alignment: Alignment.center,
          child: snap.connectionState == ConnectionState.waiting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.broken_image_outlined, color: Colors.grey),
        );
      },
    );
  }
}

class _ClickableNoteMediaPhoto extends StatefulWidget {
  const _ClickableNoteMediaPhoto({
    required this.media,
    required this.size,
    required this.loader,
    required this.onOpenFull,
  });

  final NoteMediaAttachment media;
  final double size;
  final Future<Uint8List?> Function(String mediaId)? loader;
  final ValueChanged<Uint8List> onOpenFull;

  @override
  State<_ClickableNoteMediaPhoto> createState() =>
      _ClickableNoteMediaPhotoState();
}

class _ClickableNoteMediaPhotoState extends State<_ClickableNoteMediaPhoto> {
  Future<Uint8List?>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader?.call(widget.media.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        final bytes = snap.data;
        return GestureDetector(
          onTap: bytes != null && bytes.isNotEmpty
              ? () => widget.onOpenFull(bytes)
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: bytes != null && bytes.isNotEmpty
                  ? Image.memory(bytes, fit: BoxFit.cover)
                  : Container(
                      color: Colors.grey.withValues(alpha: 0.14),
                      alignment: Alignment.center,
                      child: snap.connectionState == ConnectionState.waiting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey,
                            ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailMetaRow extends StatelessWidget {
  const _DetailMetaRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniFilterPill extends StatelessWidget {
  const _MiniFilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? AppTheme.primaryDeep
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : const Color(0xFFEAF6FF)),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active
                ? AppTheme.primaryDeep
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: active
                ? Colors.white
                : (isDark ? AppTheme.babyBlueMid : AppTheme.primaryDeep),
          ),
        ),
      ),
    );
  }
}

class _LifeGoalChip extends StatelessWidget {
  const _LifeGoalChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: color),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
