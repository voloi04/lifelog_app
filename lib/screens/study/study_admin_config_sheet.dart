import 'package:material_ui/material_ui.dart';

import '../../core/constants/german_grammar_data.dart';
import '../../core/theme/app_theme.dart';
import '../../models/study_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/sound_feedback_service.dart';
import '../../widgets/global_search_sheet.dart' show matchesExactSearchPhrase;
import '../../widgets/premium_ui.dart';

const Color _kAdminDeSchwarz = Color(0xFF14161A);
const Color _kAdminDeRot = Color(0xFFDC2626);
const Color _kAdminDeGold = Color(0xFFFACC15);
const Color _kAdminDeGoldDeep = Color(0xFFCA8A04);

/// Mở bảng **Quản trị Admin Học Tiếng Đức**:
/// 1) Tùy chỉnh luật & thông số 5 Trò chơi (số câu, trái tim, thời gian 60s, điểm, XP...)
/// 2) Tạo / Sửa / Xóa Bộ câu hỏi Thử thách riêng của Admin (A1 → C2)
/// 3) Chỉnh sửa / Thêm / Xóa / Khôi phục câu hỏi trắc nghiệm của toàn bộ 27 bài Ngữ pháp
Future<void> showStudyAdminConfigSheet({
  required BuildContext context,
  required GermanStudyAdminConfig initialConfig,
  required Future<void> Function(GermanStudyAdminConfig nextConfig) onSaveConfig,
  int initialTab = 0,
  String? focusGrammarLessonId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StudyAdminConfigSheet(
      initialConfig: initialConfig,
      onSaveConfig: onSaveConfig,
      initialTab: initialTab,
      focusGrammarLessonId: focusGrammarLessonId,
    ),
  );
}

class _StudyAdminConfigSheet extends StatefulWidget {
  const _StudyAdminConfigSheet({
    required this.initialConfig,
    required this.onSaveConfig,
    this.initialTab = 0,
    this.focusGrammarLessonId,
  });

  final GermanStudyAdminConfig initialConfig;
  final Future<void> Function(GermanStudyAdminConfig nextConfig) onSaveConfig;
  final int initialTab;
  final String? focusGrammarLessonId;

  @override
  State<_StudyAdminConfigSheet> createState() => _StudyAdminConfigSheetState();
}

class _StudyAdminConfigSheetState extends State<_StudyAdminConfigSheet> {
  late GermanStudyAdminConfig _draft;
  late int _tabIndex; // 0: Game | 1: Câu hỏi Admin | 2: Câu hỏi 27 bài Ngữ pháp
  bool _saving = false;
  final TextEditingController _gramSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _draft = widget.initialConfig;
    _tabIndex = widget.initialTab.clamp(0, 2);
    if (widget.focusGrammarLessonId != null) {
      _tabIndex = 2;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final lesson = GermanGrammarCatalog.byId(widget.focusGrammarLessonId!);
        if (lesson != null) _openGrammarQuizEditor(lesson);
      });
    }
  }

  @override
  void dispose() {
    _gramSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _persist(
    GermanStudyAdminConfig next, {
    String? notice,
  }) async {
    setState(() {
      _draft = next;
      _saving = true;
    });
    try {
      await widget.onSaveConfig(next);
      SoundFeedbackService.instance.playTing();
      if (mounted && notice != null) {
        XpCelebrationOverlay.show(
          context,
          message: notice,
          accent: _kAdminDeRot,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openAdminQuizEditor({AdminStudyQuizQuestion? existing}) async {
    final promptCtrl = TextEditingController(text: existing?.prompt ?? '');
    final tagCtrl =
        TextEditingController(text: existing?.topicTag ?? 'Công nghệ');
    final audioCtrl =
        TextEditingController(text: existing?.germanAudioText ?? '');
    final expCtrl = TextEditingController(text: existing?.explanation ?? '');
    final optCtrls = List<TextEditingController>.generate(
      4,
      (i) => TextEditingController(
        text: (existing != null && i < existing.options.length)
            ? existing.options[i]
            : '',
      ),
    );
    GermanCefrLevel level = existing?.cefrLevel ?? GermanCefrLevel.b1;
    int correctIndex = existing?.correctIndex ?? 0;

    final saved = await showModalBottomSheet<AdminStudyQuizQuestion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Material(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.90,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _tricolorStrip(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                existing == null
                                    ? 'Thêm câu hỏi Thử thách mới'
                                    : 'Chỉnh sửa câu hỏi Thử thách',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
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
                      Flexible(
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding:
                                  const EdgeInsets.fromLTRB(18, 4, 18, 22),
                              sliver: SliverList.list(
                                children: [
                                  const Text(
                                    'Trình độ CEFR',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final l in GermanCefrLevel.values)
                                        ChoiceChip(
                                          label: Text(l.code),
                                          selected: level == l,
                                          onSelected: (_) =>
                                              setModalState(() => level = l),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: tagCtrl,
                                    maxLength: 36,
                                    decoration: const InputDecoration(
                                      labelText: 'Nhãn chủ đề (VD: Công nghệ, Ngữ pháp)',
                                      counterText: '',
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: promptCtrl,
                                    maxLength: 280,
                                    minLines: 2,
                                    maxLines: 4,
                                    decoration: const InputDecoration(
                                      labelText: 'Nội dung câu hỏi *',
                                      hintText:
                                          'VD: Chọn mạo từ đúng cho "Quellcode" (mã nguồn)',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: audioCtrl,
                                    maxLength: 200,
                                    decoration: const InputDecoration(
                                      labelText:
                                          'Câu tiếng Đức đọc loa TTS (tùy chọn)',
                                      hintText:
                                          'VD: Der Quellcode muss sauber sein.',
                                      counterText: '',
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Các đáp án (chọn chấm tròn bên trái làm đáp án đúng)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  for (int i = 0; i < 4; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        children: [
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                            onTap: () => setModalState(
                                              () => correctIndex = i,
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                correctIndex == i
                                                    ? Icons
                                                        .radio_button_checked_rounded
                                                    : Icons
                                                        .radio_button_unchecked_rounded,
                                                color: correctIndex == i
                                                    ? AppTheme.accentEmerald
                                                    : (isDark
                                                        ? Colors.grey.shade400
                                                        : Colors.grey.shade500),
                                                size: 22,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: TextField(
                                              controller: optCtrls[i],
                                              maxLength: 120,
                                              decoration: InputDecoration(
                                                labelText:
                                                    'Đáp án ${String.fromCharCode(65 + i)}${i < 2 ? ' *' : ''}',
                                                counterText: '',
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: expCtrl,
                                    maxLength: 320,
                                    minLines: 2,
                                    maxLines: 4,
                                    decoration: const InputDecoration(
                                      labelText: 'Lời giải thích đáp án',
                                      hintText:
                                          'Giải thích ngắn gọn vì sao đáp án này đúng...',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton.icon(
                                    onPressed: () {
                                      final prompt = promptCtrl.text.trim();
                                      final nonEmpty = <String>[];
                                      int mappedCorrect = 0;
                                      for (int i = 0; i < 4; i++) {
                                        final v = optCtrls[i].text.trim();
                                        if (v.isNotEmpty) {
                                          if (i == correctIndex) {
                                            mappedCorrect = nonEmpty.length;
                                          }
                                          nonEmpty.add(v);
                                        }
                                      }
                                      if (prompt.isEmpty ||
                                          nonEmpty.length < 2) {
                                        return;
                                      }
                                      Navigator.pop(
                                        ctx,
                                        AdminStudyQuizQuestion(
                                          id: existing?.id ??
                                              'adm_q_${DateTime.now().millisecondsSinceEpoch}',
                                          cefrLevel: level,
                                          topicTag: tagCtrl.text.trim().isEmpty
                                              ? 'Tổng hợp'
                                              : tagCtrl.text.trim(),
                                          prompt: prompt,
                                          options: nonEmpty,
                                          correctIndex: mappedCorrect.clamp(
                                            0,
                                            nonEmpty.length - 1,
                                          ),
                                          explanation: expCtrl.text.trim().isEmpty
                                              ? 'Đáp án đúng là: ${nonEmpty[mappedCorrect.clamp(0, nonEmpty.length - 1)]}'
                                              : expCtrl.text.trim(),
                                          germanAudioText:
                                              audioCtrl.text.trim().isEmpty
                                                  ? null
                                                  : audioCtrl.text.trim(),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _kAdminDeRot,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 13,
                                      ),
                                    ),
                                    icon: const Icon(Icons.save_rounded),
                                    label: const Text(
                                      'Lưu câu hỏi',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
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
              ),
            );
          },
        );
      },
    );

    promptCtrl.dispose();
    tagCtrl.dispose();
    audioCtrl.dispose();
    expCtrl.dispose();
    for (final c in optCtrls) {
      c.dispose();
    }

    if (saved == null) return;
    final list = List<AdminStudyQuizQuestion>.from(_draft.customQuizQuestions);
    final idx = list.indexWhere((q) => q.id == saved.id);
    if (idx >= 0) {
      list[idx] = saved;
    } else {
      list.insert(0, saved);
    }
    await _persist(
      _draft.copyWith(customQuizQuestions: list),
      notice: existing == null
          ? 'Đã thêm câu hỏi Thử thách mới!'
          : 'Đã cập nhật câu hỏi Thử thách!',
    );
  }

  Future<void> _openGrammarQuizEditor(GermanGrammarLesson lesson) async {
    final questions = List<GermanGrammarQuizQuestion>.from(
      _draft.quizForLesson(lesson),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            Future<void> editQuestion({int? index}) async {
              final q = index != null ? questions[index] : null;
              final pCtrl = TextEditingController(text: q?.prompt ?? '');
              final eCtrl = TextEditingController(text: q?.explanation ?? '');
              final oCtrls = List<TextEditingController>.generate(
                4,
                (i) => TextEditingController(
                  text: (q != null && i < q.options.length) ? q.options[i] : '',
                ),
              );
              int cIdx = q?.correctIndex ?? 0;

              final edited = await showDialog<GermanGrammarQuizQuestion>(
                context: ctx,
                builder: (dCtx) => StatefulBuilder(
                  builder: (dCtx, setDlgState) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    title: Text(
                      index == null
                          ? 'Thêm câu hỏi cho Bài ${lesson.order}'
                          : 'Sửa câu ${index + 1} · Bài ${lesson.order}',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    content: SingleChildScrollView(
                      child: Builder(
                        builder: (_) {
                          Widget optField(int i) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    InkWell(
                                      onTap: () => setDlgState(() => cIdx = i),
                                      child: Icon(
                                        cIdx == i
                                            ? Icons.radio_button_checked_rounded
                                            : Icons
                                                .radio_button_unchecked_rounded,
                                        size: 20,
                                        color: cIdx == i
                                            ? AppTheme.accentEmerald
                                            : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: TextField(
                                        controller: oCtrls[i],
                                        decoration: InputDecoration(
                                          labelText:
                                              'Đáp án ${String.fromCharCode(65 + i)}',
                                          isDense: true,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: pCtrl,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'Đề câu hỏi *',
                                ),
                              ),
                              const SizedBox(height: 8),
                              optField(0),
                              optField(1),
                              optField(2),
                              optField(3),
                              TextField(
                                controller: eCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Giải thích đáp án',
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dCtx),
                        child: const Text('Hủy'),
                      ),
                      FilledButton(
                        onPressed: () {
                          final prompt = pCtrl.text.trim();
                          final opts = <String>[];
                          int mapped = 0;
                          for (int i = 0; i < 4; i++) {
                            final v = oCtrls[i].text.trim();
                            if (v.isNotEmpty) {
                              if (i == cIdx) mapped = opts.length;
                              opts.add(v);
                            }
                          }
                          if (prompt.isEmpty || opts.length < 2) return;
                          Navigator.pop(
                            dCtx,
                            GermanGrammarQuizQuestion(
                              prompt: prompt,
                              options: opts,
                              correctIndex: mapped.clamp(0, opts.length - 1),
                              explanation: eCtrl.text.trim().isEmpty
                                  ? 'Đáp án đúng: ${opts[mapped.clamp(0, opts.length - 1)]}'
                                  : eCtrl.text.trim(),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _kAdminDeRot,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Lưu'),
                      ),
                    ],
                  ),
                ),
              );

              pCtrl.dispose();
              eCtrl.dispose();
              for (final c in oCtrls) {
                c.dispose();
              }

              if (edited == null) return;
              setModalState(() {
                if (index != null) {
                  questions[index] = edited;
                } else {
                  questions.add(edited);
                }
              });
              final nextMap = Map<String, List<GermanGrammarQuizQuestion>>.from(
                _draft.grammarQuizOverrides,
              )..[lesson.id] = List<GermanGrammarQuizQuestion>.from(questions);
              await _persist(
                _draft.copyWith(grammarQuizOverrides: nextMap),
                notice: 'Đã cập nhật câu hỏi Bài ${lesson.order}!',
              );
            }

            return Material(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.88,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _tricolorStrip(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bài ${lesson.order} (${lesson.cefrLevel.code}) · ${questions.length} câu',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: _kAdminDeRot,
                                  ),
                                ),
                                Text(
                                  lesson.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w900,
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
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          FilledButton.icon(
                            onPressed: () => editQuestion(),
                            style: FilledButton.styleFrom(
                              backgroundColor: _kAdminDeSchwarz,
                              foregroundColor: _kAdminDeGold,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Thêm câu hỏi'),
                          ),
                          if (_draft.hasGrammarOverride(lesson.id))
                            OutlinedButton.icon(
                              onPressed: () async {
                                final nextMap = Map<String,
                                    List<GermanGrammarQuizQuestion>>.from(
                                  _draft.grammarQuizOverrides,
                                )..remove(lesson.id);
                                setModalState(() {
                                  questions
                                    ..clear()
                                    ..addAll(lesson.quiz);
                                });
                                await _persist(
                                  _draft.copyWith(
                                    grammarQuizOverrides: nextMap,
                                  ),
                                  notice:
                                      'Đã khôi phục câu hỏi gốc Bài ${lesson.order}',
                                );
                              },
                              icon: const Icon(Icons.restore_rounded, size: 17),
                              label: const Text('Khôi phục gốc'),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                            sliver: SliverList.builder(
                              itemCount: questions.length,
                              itemBuilder: (ctx, i) {
                                final q = questions[i];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.05)
                                        : const Color(0xFFF8FAFC),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white
                                              .withValues(alpha: 0.10)
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Câu ${i + 1}: ${q.prompt}',
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                editQuestion(index: i),
                                            icon: const Icon(
                                              Icons.edit_rounded,
                                              size: 18,
                                            ),
                                            visualDensity:
                                                VisualDensity.compact,
                                            tooltip: 'Sửa câu hỏi',
                                          ),
                                          if (questions.length > 1)
                                            IconButton(
                                              onPressed: () async {
                                                setModalState(
                                                  () => questions.removeAt(i),
                                                );
                                                final nextMap = Map<
                                                    String,
                                                    List<
                                                        GermanGrammarQuizQuestion>>.from(
                                                  _draft.grammarQuizOverrides,
                                                )..[lesson.id] = List<
                                                      GermanGrammarQuizQuestion>.from(
                                                    questions,
                                                  );
                                                await _persist(
                                                  _draft.copyWith(
                                                    grammarQuizOverrides:
                                                        nextMap,
                                                  ),
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                size: 18,
                                                color: _kAdminDeRot,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              tooltip: 'Xóa câu hỏi',
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Đáp án đúng: ${q.options[q.correctIndex]}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.accentEmerald,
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
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gramQuery = _gramSearchCtrl.text.trim();
    final filteredLessons = GermanGrammarCatalog.lessons.where((l) {
      if (gramQuery.isEmpty) return true;
      return matchesExactSearchPhrase(
        [l.title, l.germanTitle, l.cefrLevel.code, 'bài ${l.order}'],
        gramQuery,
      );
    }).toList();

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _tricolorStrip(),
            const SizedBox(height: 8),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: _kAdminDeSchwarz,
                    child: Icon(
                      Icons.tune_rounded,
                      color: _kAdminDeGold,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quản trị Admin · Game & Câu hỏi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Tùy chỉnh luật 5 trò chơi, bộ câu hỏi thử thách & 27 bài ngữ pháp',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Đóng',
                  ),
                ],
              ),
            ),

            // 3 tab quản trị
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _tabBtn(0, 'Cài đặt Game', Icons.sports_esports_rounded, isDark),
                  const SizedBox(width: 6),
                  _tabBtn(
                    1,
                    'Câu hỏi (${_draft.customQuizQuestions.length})',
                    Icons.quiz_rounded,
                    isDark,
                  ),
                  const SizedBox(width: 6),
                  _tabBtn(
                    2,
                    'Ngữ pháp (${_draft.grammarQuizOverrides.length})',
                    Icons.auto_stories_rounded,
                    isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            Flexible(
              child: CustomScrollView(
                slivers: [
                  if (_tabIndex == 0)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 24),
                      sliver: SliverList.list(
                        children: [
                          _sectionTitle('1. Săn Mạo Từ der / die / das'),
                          _stepperRow(
                            label: 'Số câu mỗi ván',
                            valueText: '${_draft.artikelRoundCount} câu',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                artikelRoundCount: _draft.artikelRoundCount - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                artikelRoundCount: _draft.artikelRoundCount + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Số trái tim (mạng sống)',
                            valueText: '${_draft.artikelHearts} tim',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                artikelHearts: _draft.artikelHearts - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                artikelHearts: _draft.artikelHearts + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Điểm cơ bản mỗi câu đúng',
                            valueText: '${_draft.artikelPointsPerHit} đ',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                artikelPointsPerHit:
                                    _draft.artikelPointsPerHit - 20,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                artikelPointsPerHit:
                                    _draft.artikelPointsPerHit + 20,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 12),
                          _sectionTitle('2. Ghép Cặp Tốc Độ'),
                          _stepperRow(
                            label: 'Thời gian mỗi ván',
                            valueText: '${_draft.speedMatchSeconds} giây',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                speedMatchSeconds:
                                    _draft.speedMatchSeconds - 10,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                speedMatchSeconds:
                                    _draft.speedMatchSeconds + 10,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Số cặp từ mỗi vòng',
                            valueText: '${_draft.speedMatchPairsPerRound} cặp',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                speedMatchPairsPerRound:
                                    _draft.speedMatchPairsPerRound - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                speedMatchPairsPerRound:
                                    _draft.speedMatchPairsPerRound + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Thưởng thời gian qua vòng',
                            valueText: '+${_draft.speedMatchBonusSeconds} giây',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                speedMatchBonusSeconds:
                                    _draft.speedMatchBonusSeconds - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                speedMatchBonusSeconds:
                                    _draft.speedMatchBonusSeconds + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 12),
                          _sectionTitle('3. Flashcard, Gõ chữ, Trắc nghiệm & XP'),
                          _stepperRow(
                            label: 'Số thẻ Flashcard mỗi phiên',
                            valueText: '${_draft.flashcardBatchSize} thẻ',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                flashcardBatchSize:
                                    _draft.flashcardBatchSize - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                flashcardBatchSize:
                                    _draft.flashcardBatchSize + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Số câu Gõ chữ mỗi phiên',
                            valueText: '${_draft.typingBatchSize} câu',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                typingBatchSize: _draft.typingBatchSize - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                typingBatchSize: _draft.typingBatchSize + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Số câu Trắc nghiệm mỗi phiên',
                            valueText: '${_draft.quizBatchSize} câu',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                quizBatchSize: _draft.quizBatchSize - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                quizBatchSize: _draft.quizBatchSize + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Số câu Điền từ vào câu mỗi phiên',
                            valueText: '${_draft.fillBlankBatchSize} câu',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                fillBlankBatchSize:
                                    _draft.fillBlankBatchSize - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                fillBlankBatchSize:
                                    _draft.fillBlankBatchSize + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Mặc định bắt buộc gõ mạo từ (der/die/das)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: const Text(
                              'Áp dụng cho chế độ Xem nghĩa gõ chữ Đức',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            value: _draft.typingRequireArticleDefault,
                            onChanged: (v) => setState(
                              () => _draft = _draft.copyWith(
                                typingRequireArticleDefault: v,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () => _persist(
                                            GermanStudyAdminConfig.defaults
                                                .copyWith(
                                              grammarQuizOverrides:
                                                  _draft.grammarQuizOverrides,
                                              customQuizQuestions:
                                                  _draft.customQuizQuestions,
                                            ),
                                            notice:
                                                'Đã khôi phục thông số trò chơi về mặc định!',
                                          ),
                                  icon: const Icon(Icons.restore_rounded,
                                      size: 18),
                                  label: const Text('Mặc định'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: FilledButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () => _persist(
                                            _draft,
                                            notice:
                                                'Đã lưu cấu hình Trò chơi Tiếng Đức!',
                                          ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _kAdminDeRot,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                  ),
                                  icon: const Icon(Icons.save_rounded, size: 18),
                                  label: Text(
                                    _saving ? 'Đang lưu...' : 'Lưu cài đặt Game',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else if (_tabIndex == 1)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 24),
                      sliver: SliverList.list(
                        children: [
                          FilledButton.icon(
                            onPressed: () => _openAdminQuizEditor(),
                            style: FilledButton.styleFrom(
                              backgroundColor: _kAdminDeSchwarz,
                              foregroundColor: _kAdminDeGold,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.add_circle_outline_rounded),
                            label: const Text(
                              'Thêm câu hỏi Thử thách mới',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_draft.customQuizQuestions.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : const Color(0xFFF8FAFC),
                              ),
                              child: const Text(
                                'Chưa có câu hỏi Thử thách nào do Admin tạo.\nBấm nút phía trên để tự biên soạn bộ câu hỏi Công nghệ, Ngữ pháp hoặc Đố vui cho Đấu trường Tiếng Đức!',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 13, height: 1.45),
                              ),
                            )
                          else
                            for (final q in _draft.customQuizQuestions)
                              Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.05)
                                      : const Color(0xFFF8FAFC),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.10)
                                        : Colors.grey.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                            color: _kAdminDeSchwarz,
                                          ),
                                          child: Text(
                                            '${q.cefrLevel.code} · ${q.topicTag}',
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w900,
                                              color: _kAdminDeGold,
                                            ),
                                          ),
                                        ),
                                        const Spacer(),
                                        IconButton(
                                          onPressed: () =>
                                              _openAdminQuizEditor(existing: q),
                                          icon: const Icon(
                                            Icons.edit_rounded,
                                            size: 18,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Sửa',
                                        ),
                                        IconButton(
                                          onPressed: () async {
                                            final next = List<
                                                AdminStudyQuizQuestion>.from(
                                              _draft.customQuizQuestions,
                                            )..removeWhere((e) => e.id == q.id);
                                            await _persist(
                                              _draft.copyWith(
                                                customQuizQuestions: next,
                                              ),
                                              notice: 'Đã xóa câu hỏi Thử thách',
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                            color: _kAdminDeRot,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Xóa',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      q.prompt,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Đáp án đúng: ${q.options[q.correctIndex]}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.accentEmerald,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        ],
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 24),
                      sliver: SliverList.list(
                        children: [
                          TextField(
                            controller: _gramSearchCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search_rounded, size: 20),
                              hintText: 'Tìm bài ngữ pháp (VD: Genitiv, C2, Bài 1)...',
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final lesson in filteredLessons)
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _openGrammarQuizEditor(lesson),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.05)
                                      : const Color(0xFFF8FAFC),
                                  border: Border.all(
                                    color: _draft.hasGrammarOverride(lesson.id)
                                        ? _kAdminDeGoldDeep
                                        : (isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.10)
                                            : Colors.grey.shade200),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                'Bài ${lesson.order} · ${lesson.cefrLevel.code}',
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w900,
                                                  color: _kAdminDeRot,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '(${_draft.quizForLesson(lesson).length} câu)',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: isDark
                                                      ? Colors.grey.shade400
                                                      : Colors.grey.shade600,
                                                ),
                                              ),
                                              if (_draft.hasGrammarOverride(
                                                lesson.id,
                                              )) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 1.5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      99,
                                                    ),
                                                    color: _kAdminDeSchwarz,
                                                  ),
                                                  child: const Text(
                                                    'Đã sửa',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: _kAdminDeGold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            lesson.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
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
  }

  Widget _tabBtn(int idx, String label, IconData icon, bool isDark) {
    final active = _tabIndex == idx;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => setState(() => _tabIndex = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            color: active
                ? _kAdminDeSchwarz
                : (isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.grey.shade100),
            border: Border.all(
              color: active ? _kAdminDeGold : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: active ? _kAdminDeGold : _kAdminDeRot,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: active
                        ? _kAdminDeGold
                        : (isDark
                            ? Colors.grey.shade200
                            : Colors.grey.shade800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w900,
          color: _kAdminDeRot,
        ),
      ),
    );
  }

  Widget _stepperRow({
    required String label,
    required String valueText,
    required VoidCallback onDec,
    required VoidCallback onInc,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : const Color(0xFFF8FAFC),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: onDec,
            icon: const Icon(Icons.remove_circle_outline_rounded, size: 21),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 72,
            child: Text(
              valueText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: onInc,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 21),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _tricolorStrip() {
    return const SizedBox(
      height: 4,
      child: Row(
        children: [
          Expanded(child: ColoredBox(color: _kAdminDeSchwarz)),
          Expanded(child: ColoredBox(color: _kAdminDeRot)),
          Expanded(child: ColoredBox(color: _kAdminDeGold)),
        ],
      ),
    );
  }
}

/// Chơi trực tiếp Bộ câu hỏi Thử thách do Admin biên soạn.
Future<void> showAdminCustomQuizRunnerSheet({
  required BuildContext context,
  required List<AdminStudyQuizQuestion> questions,
  Future<void> Function(int totalItems, int correctCount, int score)?
      onSessionComplete,
  Future<void> Function(String text, {double rate})? onSpeak,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AdminCustomQuizRunner(
      questions: questions,
      onSessionComplete: onSessionComplete,
      onSpeak: onSpeak,
    ),
  );
}

class _AdminCustomQuizRunner extends StatefulWidget {
  const _AdminCustomQuizRunner({
    required this.questions,
    this.onSessionComplete,
    this.onSpeak,
  });

  final List<AdminStudyQuizQuestion> questions;
  final Future<void> Function(int totalItems, int correctCount, int score)?
      onSessionComplete;
  final Future<void> Function(String text, {double rate})? onSpeak;

  @override
  State<_AdminCustomQuizRunner> createState() => _AdminCustomQuizRunnerState();
}

class _AdminCustomQuizRunnerState extends State<_AdminCustomQuizRunner> {
  int _index = 0;
  int? _picked;
  int _correct = 0;
  int _score = 0;
  bool _finished = false;
  bool _logged = false;

  Future<void> _speak(String text) async {
    if (widget.onSpeak != null) {
      await widget.onSpeak!(text, rate: 0.90);
    } else {
      await DeviceBridgeService.instance
          .speakText(text, languageTag: 'de-DE', speechRate: 0.90);
    }
  }

  void _pick(int optIdx) {
    if (_picked != null || _index >= widget.questions.length) return;
    final q = widget.questions[_index];
    final ok = optIdx == q.correctIndex;
    if (ok) {
      SoundFeedbackService.instance.playTing();
      _correct += 1;
      _score += 120;
    } else {
      SoundFeedbackService.instance.playPop();
    }
    setState(() => _picked = optIdx);
  }

  void _next() {
    if (_index + 1 >= widget.questions.length) {
      setState(() => _finished = true);
      if (!_logged) {
        _logged = true;
        SoundFeedbackService.instance.playChime();
        widget.onSessionComplete?.call(
          widget.questions.length,
          _correct,
          _score,
        );
      }
      return;
    }
    setState(() {
      _index += 1;
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = widget.questions.length;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 4,
              child: Row(
                children: [
                  Expanded(child: ColoredBox(color: _kAdminDeSchwarz)),
                  Expanded(child: ColoredBox(color: _kAdminDeRot)),
                  Expanded(child: ColoredBox(color: _kAdminDeGold)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: _kAdminDeSchwarz,
                    child: Icon(
                      Icons.quiz_rounded,
                      color: _kAdminDeGold,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thử thách Câu hỏi Admin',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          _finished
                              ? 'Hoàn thành $total câu · $_score đ'
                              : 'Câu ${_index + 1} / $total · $_score đ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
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
            ),
            Flexible(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    sliver: SliverList.list(
                      children: [
                        if (_finished || total == 0) ...[
                          const Icon(
                            Icons.emoji_events_rounded,
                            size: 56,
                            color: _kAdminDeGoldDeep,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Đúng $_correct / $total câu · $_score điểm',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => Navigator.pop(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: _kAdminDeSchwarz,
                              foregroundColor: _kAdminDeGold,
                            ),
                            child: const Text('Hoàn tất'),
                          ),
                        ] else ...[
                          Builder(
                            builder: (_) {
                              final q = widget.questions[_index];
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          color: _kAdminDeSchwarz,
                                        ),
                                        child: Text(
                                          '${q.cefrLevel.code} · ${q.topicTag}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            color: _kAdminDeGold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    q.prompt,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      height: 1.4,
                                    ),
                                  ),
                                  if (q.germanAudioText != null &&
                                      q.germanAudioText!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _speak(q.germanAudioText!),
                                        icon: const Icon(
                                          Icons.volume_up_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Nghe câu tiếng Đức'),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  for (int i = 0; i < q.options.length; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(15),
                                        onTap: () => _pick(i),
                                        child: Container(
                                          padding: const EdgeInsets.all(13),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            color: _picked == null
                                                ? (isDark
                                                    ? Colors.white
                                                        .withValues(alpha: 0.05)
                                                    : const Color(0xFFF8FAFC))
                                                : (i == q.correctIndex
                                                    ? AppTheme.accentEmerald
                                                        .withValues(alpha: 0.16)
                                                    : (i == _picked
                                                        ? _kAdminDeRot
                                                            .withValues(
                                                            alpha: 0.14,
                                                          )
                                                        : Colors.transparent)),
                                            border: Border.all(
                                              color: _picked == null
                                                  ? (isDark
                                                      ? Colors.white.withValues(
                                                          alpha: 0.12,
                                                        )
                                                      : Colors.grey.shade300)
                                                  : (i == q.correctIndex
                                                      ? AppTheme.accentEmerald
                                                      : (i == _picked
                                                          ? _kAdminDeRot
                                                          : Colors.grey
                                                              .withValues(
                                                              alpha: 0.25,
                                                            ))),
                                              width: _picked != null &&
                                                      (i == q.correctIndex ||
                                                          i == _picked)
                                                  ? 1.7
                                                  : 1.0,
                                            ),
                                          ),
                                          child: Text(
                                            '${String.fromCharCode(65 + i)}. ${q.options[i]}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (_picked != null) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        color: (_picked == q.correctIndex
                                                ? AppTheme.accentEmerald
                                                : _kAdminDeRot)
                                            .withValues(alpha: 0.10),
                                      ),
                                      child: Text(
                                        q.explanation,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          height: 1.45,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    FilledButton(
                                      onPressed: _next,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _kAdminDeRot,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 13,
                                        ),
                                      ),
                                      child: Text(
                                        _index + 1 >= total
                                            ? 'Xem kết quả'
                                            : 'Câu tiếp theo',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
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
  }
}
