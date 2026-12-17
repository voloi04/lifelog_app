import 'package:material_ui/material_ui.dart';

import '../../core/constants/visual_icons.dart';
import '../../models/study_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/sound_feedback_service.dart';
import '../../widgets/color_picker_row.dart';

const Color _kCustomDeSchwarz = Color(0xFF14161A);
const Color _kCustomDeRot = Color(0xFFDC2626);
const Color _kCustomDeGold = Color(0xFFFACC15);

/// Mở bảng tạo hoặc chỉnh sửa **Chủ đề Tiếng Đức** (`A1 → C2`) — hỗ trợ cả chủ đề thủ công lẫn Admin tùy chỉnh chủ đề có sẵn.
Future<void> showCustomGermanTopicSheet({
  required BuildContext context,
  GermanTopic? existing,
  GermanCefrLevel initialLevel = GermanCefrLevel.a1,
  bool isBuiltInOverride = false,
  String deleteLabel = 'Xóa',
  Future<void> Function()? onResetToDefault,
  required Future<void> Function(GermanTopic topic) onSave,
  Future<void> Function(String topicId)? onDelete,
}) {
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final subtitleCtrl =
      TextEditingController(text: existing?.germanSubtitle ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  GermanCefrLevel level = existing?.cefrLevel ?? initialLevel;
  String iconKey = existing?.iconKey ?? 'study';
  String colorHex = existing?.colorHex ?? '#DC2626';
  bool saving = false;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Material(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _germanRibbon(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                    child: Row(
                      children: [
                        VisualIconBadge(
                          preset: VisualIcons.resolve(
                            iconKey: iconKey,
                            defaultKey: 'study',
                          ),
                          size: 36,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            existing == null
                                ? 'Thêm Chủ đề Tiếng Đức thủ công'
                                : (isBuiltInOverride
                                    ? 'Admin tùy chỉnh Chủ đề có sẵn'
                                    : 'Chỉnh sửa Chủ đề thủ công'),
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
                          padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                          sliver: SliverList.list(
                            children: [
                              TextField(
                                controller: titleCtrl,
                                maxLength: 60,
                                decoration: const InputDecoration(
                                  labelText: 'Tên chủ đề tiếng Việt *',
                                  hintText: 'VD: Từ vựng Công nghệ Flutter / Phỏng vấn IT',
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: subtitleCtrl,
                                maxLength: 60,
                                decoration: const InputDecoration(
                                  labelText: 'Tên phụ tiếng Đức (tùy chọn)',
                                  hintText: 'VD: Software & Tech-Gespräche',
                                  counterText: '',
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Trình độ CEFR',
                                style: TextStyle(
                                  fontSize: 12.5,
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
                                controller: descCtrl,
                                maxLength: 160,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Mô tả ngắn về chủ đề',
                                  hintText: 'VD: Các cụm từ chuyên ngành hay dùng hằng ngày...',
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Biểu tượng & Màu chủ đề',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              VisualIconPicker(
                                selectedKey: iconKey,
                                onSelected: (preset) =>
                                    setModalState(() => iconKey = preset.key),
                              ),
                              const SizedBox(height: 10),
                              ColorPickerRow(
                                selectedHex: colorHex,
                                onChanged: (hex) =>
                                    setModalState(() => colorHex = hex),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  if (existing != null && onDelete != null) ...[
                                    OutlinedButton.icon(
                                      onPressed: saving
                                          ? null
                                          : () async {
                                              setModalState(
                                                () => saving = true,
                                              );
                                              await onDelete(existing.id);
                                              if (ctx.mounted) {
                                                Navigator.pop(ctx);
                                              }
                                            },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _kCustomDeRot,
                                      ),
                                      icon: Icon(
                                        isBuiltInOverride
                                            ? Icons.visibility_off_rounded
                                            : Icons.delete_outline_rounded,
                                        size: 18,
                                      ),
                                      label: Text(deleteLabel),
                                    ),
                                    const SizedBox(width: 10),
                                  ],
                                  if (onResetToDefault != null) ...[
                                    OutlinedButton.icon(
                                      onPressed: saving
                                          ? null
                                          : () async {
                                              setModalState(
                                                () => saving = true,
                                              );
                                              await onResetToDefault();
                                              if (ctx.mounted) {
                                                Navigator.pop(ctx);
                                              }
                                            },
                                      icon: const Icon(
                                        Icons.restore_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Về gốc'),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: saving
                                          ? null
                                          : () async {
                                              final title =
                                                  titleCtrl.text.trim();
                                              if (title.isEmpty) return;
                                              setModalState(
                                                () => saving = true,
                                              );
                                              final topic = GermanTopic(
                                                id: existing?.id ??
                                                    'custom_topic_${DateTime.now().millisecondsSinceEpoch}',
                                                title: title,
                                                germanSubtitle:
                                                    subtitleCtrl.text
                                                            .trim()
                                                            .isEmpty
                                                        ? 'Mein Thema (${level.code})'
                                                        : subtitleCtrl.text
                                                            .trim(),
                                                cefrLevel: level,
                                                description:
                                                    descCtrl.text.trim().isEmpty
                                                        ? 'Chủ đề Tiếng Đức tự tạo (${level.fullLabel}).'
                                                        : descCtrl.text.trim(),
                                                iconKey: iconKey,
                                                colorHex: colorHex,
                                                isCustom: !isBuiltInOverride,
                                              );
                                              SoundFeedbackService.instance
                                                  .playTing();
                                              await onSave(topic);
                                              if (ctx.mounted) {
                                                Navigator.pop(ctx);
                                              }
                                            },
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _kCustomDeSchwarz,
                                        foregroundColor: _kCustomDeGold,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 13,
                                        ),
                                      ),
                                      icon: const Icon(Icons.save_rounded),
                                      label: Text(
                                        saving
                                            ? 'Đang lưu...'
                                            : (existing == null
                                                ? 'Tạo chủ đề'
                                                : 'Lưu chủ đề'),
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
    ),
  ).whenComplete(() {
    titleCtrl.dispose();
    subtitleCtrl.dispose();
    descCtrl.dispose();
  });
}

/// Mở bảng thêm hoặc chỉnh sửa **Từ vựng Tiếng Đức** (cả từ thủ công lẫn Admin chỉnh sửa / thêm ví dụ cho 1.020 từ có sẵn)
/// — hỗ trợ nhiều nghĩa tiếng Việt & **nhiều câu ghép / câu ví dụ** không giới hạn kèm đọc thử TTS!
Future<void> showCustomGermanWordSheet({
  required BuildContext context,
  required List<GermanTopic> availableTopics,
  GermanVocabWord? existing,
  String? initialTopicId,
  GermanCefrLevel initialLevel = GermanCefrLevel.a1,
  bool isBuiltInOverride = false,
  bool autoAppendBlankExample = false,
  String deleteLabel = 'Xóa từ',
  Future<void> Function()? onResetToDefault,
  required Future<void> Function(GermanVocabWord word) onSave,
  Future<void> Function(String wordId)? onDelete,
  Future<void> Function(String text, {double rate})? onSpeak,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CustomGermanWordSheet(
      availableTopics: availableTopics,
      existing: existing,
      initialTopicId: initialTopicId,
      initialLevel: initialLevel,
      isBuiltInOverride: isBuiltInOverride,
      autoAppendBlankExample: autoAppendBlankExample,
      deleteLabel: deleteLabel,
      onResetToDefault: onResetToDefault,
      onSave: onSave,
      onDelete: onDelete,
      onSpeak: onSpeak,
    ),
  );
}

class _ExampleRowDraft {
  _ExampleRowDraft({String sentence = '', String translation = ''})
      : sentenceCtrl = TextEditingController(text: sentence),
        translationCtrl = TextEditingController(text: translation);

  final TextEditingController sentenceCtrl;
  final TextEditingController translationCtrl;

  void dispose() {
    sentenceCtrl.dispose();
    translationCtrl.dispose();
  }
}

class _CustomGermanWordSheet extends StatefulWidget {
  const _CustomGermanWordSheet({
    required this.availableTopics,
    this.existing,
    this.initialTopicId,
    required this.initialLevel,
    this.isBuiltInOverride = false,
    this.autoAppendBlankExample = false,
    this.deleteLabel = 'Xóa từ',
    this.onResetToDefault,
    required this.onSave,
    this.onDelete,
    this.onSpeak,
  });

  final List<GermanTopic> availableTopics;
  final GermanVocabWord? existing;
  final String? initialTopicId;
  final GermanCefrLevel initialLevel;
  final bool isBuiltInOverride;
  final bool autoAppendBlankExample;
  final String deleteLabel;
  final Future<void> Function()? onResetToDefault;
  final Future<void> Function(GermanVocabWord word) onSave;
  final Future<void> Function(String wordId)? onDelete;
  final Future<void> Function(String text, {double rate})? onSpeak;

  @override
  State<_CustomGermanWordSheet> createState() => _CustomGermanWordSheetState();
}

class _CustomGermanWordSheetState extends State<_CustomGermanWordSheet> {
  late final TextEditingController _wordCtrl;
  late final TextEditingController _grammarCtrl;
  late final TextEditingController _phoneticCtrl;
  late final TextEditingController _explanationCtrl;
  late final List<TextEditingController> _meaningCtrls;
  late final List<_ExampleRowDraft> _exampleDrafts;

  late String _topicId;
  late GermanCefrLevel _level;
  late StudyWordType _wordType;
  GermanArticle? _article;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _wordCtrl = TextEditingController(text: e?.bareWordWithoutArticle ?? '');
    _grammarCtrl = TextEditingController(text: e?.grammarForm ?? '');
    _phoneticCtrl = TextEditingController(text: e?.phonetic ?? '');
    _explanationCtrl = TextEditingController(text: e?.explanation ?? '');

    final initialMeanings = (e?.meanings ?? const <String>[]).isNotEmpty
        ? e!.meanings
        : const <String>[''];
    _meaningCtrls = [
      for (final m in initialMeanings) TextEditingController(text: m),
    ];

    final initialExamples = e?.examples ?? const <StudyExampleSentence>[];
    if (initialExamples.isNotEmpty) {
      _exampleDrafts = [
        for (final ex in initialExamples)
          _ExampleRowDraft(
            sentence: ex.sentence,
            translation: ex.translation,
          ),
        if (widget.autoAppendBlankExample) _ExampleRowDraft(),
      ];
    } else {
      // Mở sẵn 2 dòng câu ví dụ / câu ghép để người dùng dễ nhập nhiều câu ngay lập tức
      _exampleDrafts = [_ExampleRowDraft(), _ExampleRowDraft()];
    }

    final validTopicIds = widget.availableTopics.map((t) => t.id).toSet();
    final candidateTopic = e?.topicId ?? widget.initialTopicId;
    if (candidateTopic != null && validTopicIds.contains(candidateTopic)) {
      _topicId = candidateTopic;
    } else if (widget.availableTopics.isNotEmpty) {
      _topicId = widget.availableTopics.first.id;
    } else {
      _topicId = 'a1_greetings';
    }

    final matchedTopic = widget.availableTopics
        .where((t) => t.id == _topicId)
        .cast<GermanTopic?>()
        .firstWhere((t) => t != null, orElse: () => null);
    _level = e?.cefrLevel ?? matchedTopic?.cefrLevel ?? widget.initialLevel;
    _wordType = e?.wordType ?? StudyWordType.noun;
    _article = e?.article;
  }

  @override
  void dispose() {
    _wordCtrl.dispose();
    _grammarCtrl.dispose();
    _phoneticCtrl.dispose();
    _explanationCtrl.dispose();
    for (final c in _meaningCtrls) {
      c.dispose();
    }
    for (final d in _exampleDrafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _insertCharTo(TextEditingController ctrl, String ch) {
    final text = ctrl.text;
    final sel = ctrl.selection;
    final start = sel.isValid && sel.start >= 0 ? sel.start : text.length;
    final end = sel.isValid && sel.end >= 0 ? sel.end : text.length;
    final next = text.replaceRange(start, end, ch);
    ctrl.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + ch.length),
    );
  }

  Future<void> _speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (widget.onSpeak != null) {
      await widget.onSpeak!(clean, rate: 0.90);
      return;
    }
    await DeviceBridgeService.instance
        .speakText(clean, languageTag: 'de-DE', speechRate: 0.90);
  }

  Future<void> _submit() async {
    final rawWord = _wordCtrl.text.trim();
    final meanings = _meaningCtrls
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (rawWord.isEmpty || meanings.isEmpty) return;

    final examples = <StudyExampleSentence>[];
    for (final d in _exampleDrafts) {
      final s = d.sentenceCtrl.text.trim();
      final tr = d.translationCtrl.text.trim();
      if (s.isNotEmpty) {
        examples.add(
          StudyExampleSentence(
            sentence: s,
            translation: tr.isEmpty ? meanings.first : tr,
          ),
        );
      }
    }

    setState(() => _saving = true);
    try {
      final word = GermanVocabWord(
        id: widget.existing?.id ??
            'custom_word_${DateTime.now().millisecondsSinceEpoch}',
        topicId: _topicId,
        cefrLevel: _level,
        word: rawWord,
        article: _wordType == StudyWordType.noun ? _article : null,
        wordType: _wordType,
        grammarForm: _grammarCtrl.text.trim().isEmpty
            ? null
            : _grammarCtrl.text.trim(),
        phonetic: _phoneticCtrl.text.trim().isEmpty
            ? '/$rawWord/'
            : _phoneticCtrl.text.trim(),
        meanings: meanings,
        explanation: _explanationCtrl.text.trim().isEmpty
            ? 'Từ vựng tự thêm chuẩn ${_level.code} (${_wordType.label}).'
            : _explanationCtrl.text.trim(),
        examples: examples.isNotEmpty
            ? examples
            : [
                StudyExampleSentence(
                  sentence: _article != null
                      ? '${_article!.label} $rawWord ist sehr wichtig.'
                      : '$rawWord.',
                  translation: meanings.first,
                ),
              ],
        isCustom: !widget.isBuiltInOverride,
      );
      SoundFeedbackService.instance.playTing();
      await widget.onSave(word);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.94,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _germanRibbon(),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: _kCustomDeSchwarz,
                      child: Icon(
                        Icons.add_card_rounded,
                        color: _kCustomDeGold,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.existing == null
                                ? 'Thêm Từ vựng & Câu ghép thủ công'
                                : (widget.isBuiltInOverride
                                    ? 'Admin tùy chỉnh Từ vựng & Ví dụ'
                                    : 'Chỉnh sửa Từ vựng thủ công'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Thêm nhiều nghĩa & bao nhiêu câu ví dụ / câu ghép tùy ý',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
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
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 26),
                      sliver: SliverList.list(
                        children: [
                          // Chọn Chủ đề
                          DropdownButtonFormField<String>(
                            initialValue: _topicId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Thuộc chủ đề *',
                            ),
                            items: [
                              for (final t in widget.availableTopics)
                                DropdownMenuItem<String>(
                                  value: t.id,
                                  child: Text(
                                    '${t.isCustom ? '★ ' : ''}[${t.cefrLevel.code}] ${t.title}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                            ],
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _topicId = v);
                            },
                          ),
                          const SizedBox(height: 10),

                          // Trình độ CEFR A1 -> C2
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
                                  selected: _level == l,
                                  onSelected: (_) =>
                                      setState(() => _level = l),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Loại từ
                          const Text(
                            'Loại từ',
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
                              for (final wt in StudyWordType.values)
                                ChoiceChip(
                                  label: Text(wt.label),
                                  selected: _wordType == wt,
                                  onSelected: (_) => setState(() {
                                    _wordType = wt;
                                    if (wt != StudyWordType.noun) {
                                      _article = null;
                                    }
                                  }),
                                ),
                            ],
                          ),

                          if (_wordType == StudyWordType.noun) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'Mạo từ giống danh từ (der / die / das)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [
                                ChoiceChip(
                                  label: const Text('Không'),
                                  selected: _article == null,
                                  onSelected: (_) =>
                                      setState(() => _article = null),
                                ),
                                for (final art in GermanArticle.values)
                                  ChoiceChip(
                                    label: Text(
                                      '${art.label} (${art.genderVi})',
                                    ),
                                    selected: _article == art,
                                    onSelected: (_) =>
                                        setState(() => _article = art),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 10),

                          // Ô nhập từ tiếng Đức + phím nhanh ä ö ü ß
                          TextField(
                            controller: _wordCtrl,
                            maxLength: 80,
                            decoration: InputDecoration(
                              labelText: 'Từ vựng tiếng Đức *',
                              hintText: 'VD: Schnittstelle, herunterladen...',
                              counterText: '',
                              suffixIcon: IconButton(
                                onPressed: () => _speak(
                                  _article != null
                                      ? '${_article!.label} ${_wordCtrl.text.trim()}'
                                      : _wordCtrl.text.trim(),
                                ),
                                icon: const Icon(
                                  Icons.volume_up_rounded,
                                  color: _kCustomDeRot,
                                ),
                                tooltip: 'Nghe phát âm thử',
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            runSpacing: 5,
                            children: [
                              for (final ch in kGermanQuickChars)
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => _insertCharTo(_wordCtrl, ch),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.08)
                                          : Colors.grey.shade100,
                                    ),
                                    child: Text(
                                      ch,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _grammarCtrl,
                                  maxLength: 80,
                                  decoration: const InputDecoration(
                                    labelText: 'Số nhiều / Chia động từ',
                                    hintText: 'VD: die Schnittstellen',
                                    counterText: '',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _phoneticCtrl,
                                  maxLength: 60,
                                  decoration: const InputDecoration(
                                    labelText: 'Phiên âm IPA (tùy chọn)',
                                    hintText: 'VD: /ˈʃnɪtʃtɛlə/',
                                    counterText: '',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Nhiều Nghĩa tiếng Việt
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Nghĩa tiếng Việt * (có thể thêm nhiều nghĩa)',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(
                                  () => _meaningCtrls.add(
                                    TextEditingController(),
                                  ),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 17),
                                label: const Text('Thêm nghĩa'),
                              ),
                            ],
                          ),
                          for (int i = 0; i < _meaningCtrls.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _meaningCtrls[i],
                                      maxLength: 100,
                                      decoration: InputDecoration(
                                        labelText: 'Nghĩa ${i + 1}${i == 0 ? ' *' : ''}',
                                        counterText: '',
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  if (_meaningCtrls.length > 1)
                                    IconButton(
                                      onPressed: () {
                                        final c = _meaningCtrls.removeAt(i);
                                        c.dispose();
                                        setState(() {});
                                      },
                                      icon: const Icon(
                                        Icons.remove_circle_outline_rounded,
                                        color: _kCustomDeRot,
                                        size: 20,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 6),

                          TextField(
                            controller: _explanationCtrl,
                            maxLength: 400,
                            minLines: 2,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Giải thích ngữ cảnh & mẹo nhớ',
                              hintText:
                                  'VD: Dùng phổ biến trong lập trình API, cấu trúc đi kèm...',
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Nhiều Câu ghép / Câu ví dụ
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Các câu ghép & câu ví dụ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: _kCustomDeRot,
                                  ),
                                ),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => setState(
                                  () => _exampleDrafts.add(_ExampleRowDraft()),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 17),
                                label: const Text('Thêm câu ví dụ'),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 8),
                            child: Text(
                              'Mẹo: Câu ví dụ mới chứa từ này (VD: "Hallo! Ich bin Minh.") sẽ tự động ưu tiên xuất hiện trong trò chơi Điền từ vào câu & Gõ chữ. Có thể bọc [từ] để chỉ định đích danh vị trí đục lỗ.',
                              style: TextStyle(
                                fontSize: 11.2,
                                height: 1.38,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                          for (int i = 0; i < _exampleDrafts.length; i++)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(11),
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
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Câu ví dụ / Câu ghép #${i + 1}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: () => _speak(
                                          _exampleDrafts[i].sentenceCtrl.text,
                                        ),
                                        icon: const Icon(
                                          Icons.volume_up_rounded,
                                          size: 18,
                                          color: _kCustomDeRot,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                        tooltip: 'Nghe thử câu tiếng Đức',
                                      ),
                                      if (_exampleDrafts.length > 1)
                                        IconButton(
                                          onPressed: () {
                                            final removed =
                                                _exampleDrafts.removeAt(i);
                                            removed.dispose();
                                            setState(() {});
                                          },
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                            color: _kCustomDeRot,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Xóa câu này',
                                        ),
                                    ],
                                  ),
                                  TextField(
                                    controller: _exampleDrafts[i].sentenceCtrl,
                                    maxLength: 260,
                                    maxLines: 2,
                                    decoration: const InputDecoration(
                                      labelText: 'Câu tiếng Đức (có thể là câu ghép dài)',
                                      hintText:
                                          'VD: Obwohl der Server ausgelastet war, blieb die App schnell.',
                                      counterText: '',
                                      isDense: true,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller:
                                        _exampleDrafts[i].translationCtrl,
                                    maxLength: 260,
                                    maxLines: 2,
                                    decoration: const InputDecoration(
                                      labelText: 'Dịch nghĩa tiếng Việt',
                                      hintText:
                                          'VD: Mặc dù máy chủ quá tải, ứng dụng vẫn chạy nhanh.',
                                      counterText: '',
                                      isDense: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              if (widget.existing != null &&
                                  widget.onDelete != null) ...[
                                OutlinedButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () async {
                                          setState(() => _saving = true);
                                          await widget
                                              .onDelete!(widget.existing!.id);
                                          if (context.mounted) {
                                            Navigator.pop(context);
                                          }
                                        },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _kCustomDeRot,
                                  ),
                                  icon: Icon(
                                    widget.isBuiltInOverride
                                        ? Icons.visibility_off_rounded
                                        : Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(widget.deleteLabel),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (widget.onResetToDefault != null) ...[
                                OutlinedButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () async {
                                          setState(() => _saving = true);
                                          await widget.onResetToDefault!();
                                          if (context.mounted) {
                                            Navigator.pop(context);
                                          }
                                        },
                                  icon: const Icon(
                                    Icons.restore_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Về gốc'),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _saving ? null : _submit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _kCustomDeRot,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  icon: const Icon(Icons.save_rounded),
                                  label: Text(
                                    _saving
                                        ? 'Đang lưu...'
                                        : (widget.existing == null
                                            ? 'Lưu từ vựng mới'
                                            : 'Cập nhật từ vựng'),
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

/// Mở trình soạn thảo **Bài Ngữ pháp Tiếng Đức đầy đủ** cho Admin:
/// sửa toàn bộ lý thuyết, ví dụ, mẹo ghi nhớ của 27 bài có sẵn HOẶC tạo Bài Ngữ pháp mới (Bài 28+)!
Future<void> showGermanGrammarLessonEditorSheet({
  required BuildContext context,
  GermanGrammarLesson? existing,
  int nextSuggestedOrder = 28,
  bool isBuiltInOverride = false,
  Future<void> Function()? onResetToDefault,
  Future<void> Function(String lessonId)? onDelete,
  required Future<void> Function(GermanGrammarLesson lesson) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _GrammarLessonEditorSheet(
      existing: existing,
      nextSuggestedOrder: nextSuggestedOrder,
      isBuiltInOverride: isBuiltInOverride,
      onResetToDefault: onResetToDefault,
      onDelete: onDelete,
      onSave: onSave,
    ),
  );
}

class _GrammarSectionDraft {
  _GrammarSectionDraft({
    String heading = '',
    String body = '',
    String tip = '',
    List<StudyExampleSentence> examples = const <StudyExampleSentence>[],
    this.preservedHeaders = const <String>[],
    this.preservedRows = const <List<String>>[],
  })  : headingCtrl = TextEditingController(text: heading),
        bodyCtrl = TextEditingController(text: body),
        tipCtrl = TextEditingController(text: tip),
        exampleDrafts = examples.isEmpty
            ? <_ExampleRowDraft>[]
            : [
                for (final ex in examples)
                  _ExampleRowDraft(
                    sentence: ex.sentence,
                    translation: ex.translation,
                  ),
              ];

  final TextEditingController headingCtrl;
  final TextEditingController bodyCtrl;
  final TextEditingController tipCtrl;
  final List<_ExampleRowDraft> exampleDrafts;
  final List<String> preservedHeaders;
  final List<List<String>> preservedRows;

  void dispose() {
    headingCtrl.dispose();
    bodyCtrl.dispose();
    tipCtrl.dispose();
    for (final e in exampleDrafts) {
      e.dispose();
    }
  }
}

class _GrammarLessonEditorSheet extends StatefulWidget {
  const _GrammarLessonEditorSheet({
    this.existing,
    required this.nextSuggestedOrder,
    required this.isBuiltInOverride,
    this.onResetToDefault,
    this.onDelete,
    required this.onSave,
  });

  final GermanGrammarLesson? existing;
  final int nextSuggestedOrder;
  final bool isBuiltInOverride;
  final Future<void> Function()? onResetToDefault;
  final Future<void> Function(String lessonId)? onDelete;
  final Future<void> Function(GermanGrammarLesson lesson) onSave;

  @override
  State<_GrammarLessonEditorSheet> createState() =>
      _GrammarLessonEditorSheetState();
}

class _GrammarLessonEditorSheetState extends State<_GrammarLessonEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _germanTitleCtrl;
  late final TextEditingController _summaryCtrl;
  late final TextEditingController _orderCtrl;
  late final TextEditingController _minutesCtrl;
  late GermanCefrLevel _level;
  late String _iconKey;
  late String _colorHex;
  late final List<_GrammarSectionDraft> _sections;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _germanTitleCtrl = TextEditingController(text: e?.germanTitle ?? '');
    _summaryCtrl = TextEditingController(text: e?.summary ?? '');
    _orderCtrl = TextEditingController(
      text: '${e?.order ?? widget.nextSuggestedOrder}',
    );
    _minutesCtrl = TextEditingController(text: '${e?.readMinutes ?? 6}');
    _level = e?.cefrLevel ?? GermanCefrLevel.a2;
    _iconKey = e?.iconKey ?? 'study';
    _colorHex = e?.colorHex ?? '#DC2626';
    if (e != null && e.sections.isNotEmpty) {
      _sections = [
        for (final s in e.sections)
          _GrammarSectionDraft(
            heading: s.heading,
            body: s.body,
            tip: s.tip ?? '',
            examples: s.examples,
            preservedHeaders: s.tableHeaders,
            preservedRows: s.tableRows,
          ),
      ];
    } else {
      _sections = [
        _GrammarSectionDraft(
          heading: '1. Công thức & Quy tắc cốt lõi',
          examples: const [
            StudyExampleSentence(sentence: '', translation: ''),
          ],
        ),
      ];
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _germanTitleCtrl.dispose();
    _summaryCtrl.dispose();
    _orderCtrl.dispose();
    _minutesCtrl.dispose();
    for (final s in _sections) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    final builtSections = <GermanGrammarSection>[];
    for (final d in _sections) {
      final h = d.headingCtrl.text.trim();
      final b = d.bodyCtrl.text.trim();
      if (h.isEmpty && b.isEmpty) continue;
      final exList = <StudyExampleSentence>[];
      for (final ex in d.exampleDrafts) {
        final s = ex.sentenceCtrl.text.trim();
        if (s.isNotEmpty) {
          exList.add(
            StudyExampleSentence(
              sentence: s,
              translation: ex.translationCtrl.text.trim(),
            ),
          );
        }
      }
      builtSections.add(
        GermanGrammarSection(
          heading: h.isEmpty ? 'Nội dung chính' : h,
          body: b,
          tableHeaders: d.preservedHeaders,
          tableRows: d.preservedRows,
          examples: exList,
          tip: d.tipCtrl.text.trim().isEmpty ? null : d.tipCtrl.text.trim(),
        ),
      );
    }
    if (builtSections.isEmpty) {
      builtSections.add(
        const GermanGrammarSection(
          heading: '1. Nội dung chính',
          body: 'Ghi chú ngữ pháp do Admin biên soạn.',
        ),
      );
    }

    setState(() => _saving = true);
    try {
      final order =
          (int.tryParse(_orderCtrl.text.trim()) ?? widget.nextSuggestedOrder)
              .clamp(1, 999);
      final readMin =
          (int.tryParse(_minutesCtrl.text.trim()) ?? 6).clamp(1, 60);
      final lesson = GermanGrammarLesson(
        id: widget.existing?.id ??
            'custom_gram_${DateTime.now().millisecondsSinceEpoch}',
        cefrLevel: _level,
        order: order,
        title: title,
        germanTitle: _germanTitleCtrl.text.trim().isEmpty
            ? 'Grammatik (${_level.code})'
            : _germanTitleCtrl.text.trim(),
        summary: _summaryCtrl.text.trim().isEmpty
            ? 'Bài ngữ pháp tiếng Đức ${_level.fullLabel} do Admin tùy chỉnh.'
            : _summaryCtrl.text.trim(),
        readMinutes: readMin,
        iconKey: _iconKey,
        colorHex: _colorHex,
        sections: builtSections,
        quiz: widget.existing?.quiz ??
            const <GermanGrammarQuizQuestion>[
              GermanGrammarQuizQuestion(
                prompt: 'Câu kiểm tra nhanh (Admin có thể chỉnh trong mục Sửa câu hỏi):',
                options: ['Đáp án đúng', 'Đáp án nhiễu'],
                correctIndex: 0,
                explanation: 'Mở Quản trị Ngữ pháp để tùy chỉnh câu hỏi chi tiết.',
              ),
            ],
        isCustom: !widget.isBuiltInOverride,
      );
      SoundFeedbackService.instance.playTing();
      await widget.onSave(lesson);
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.94,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _germanRibbon(),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                child: Row(
                  children: [
                    VisualIconBadge(
                      preset: VisualIcons.resolve(
                        iconKey: _iconKey,
                        defaultKey: 'study',
                      ),
                      size: 36,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.existing == null
                            ? 'Tạo Bài Ngữ pháp mới (Admin)'
                            : (widget.isBuiltInOverride
                                ? 'Admin sửa nội dung Bài Ngữ pháp'
                                : 'Chỉnh sửa Bài Ngữ pháp tự tạo'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                        ),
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
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 26),
                      sliver: SliverList.list(
                        children: [
                          TextField(
                            controller: _titleCtrl,
                            maxLength: 110,
                            decoration: const InputDecoration(
                              labelText: 'Tiêu đề bài ngữ pháp *',
                              hintText: 'VD: Bài 28: Cấu trúc câu điều kiện nâng cao',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _germanTitleCtrl,
                            maxLength: 100,
                            decoration: const InputDecoration(
                              labelText: 'Tiêu đề tiếng Đức',
                              hintText: 'VD: Konditionalsätze & Inversion',
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final l in GermanCefrLevel.values)
                                ChoiceChip(
                                  label: Text(l.code),
                                  selected: _level == l,
                                  onSelected: (_) => setState(() => _level = l),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _orderCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Số thứ tự bài',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _minutesCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Thời gian đọc (phút)',
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _summaryCtrl,
                            maxLength: 260,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Tóm tắt mục tiêu bài học',
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Các mục lý thuyết & ví dụ',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(
                                  () => _sections.add(
                                    _GrammarSectionDraft(
                                      heading:
                                          '${_sections.length + 1}. Mục mới',
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 17),
                                label: const Text('Thêm mục'),
                              ),
                            ],
                          ),
                          for (int sIdx = 0; sIdx < _sections.length; sIdx++)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.04)
                                    : const Color(0xFFF8FAFC),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.10)
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Mục ${sIdx + 1}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: _kCustomDeRot,
                                          ),
                                        ),
                                      ),
                                      if (_sections.length > 1)
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _sections
                                                  .removeAt(sIdx)
                                                  .dispose();
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                    ],
                                  ),
                                  TextField(
                                    controller: _sections[sIdx].headingCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Tiêu đề mục',
                                      isDense: true,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _sections[sIdx].bodyCtrl,
                                    maxLines: 4,
                                    decoration: const InputDecoration(
                                      labelText: 'Nội dung giải thích / Công thức',
                                      isDense: true,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _sections[sIdx].tipCtrl,
                                    maxLines: 2,
                                    decoration: const InputDecoration(
                                      labelText: 'Mẹo ghi nhớ (tùy chọn)',
                                      isDense: true,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          'Câu ví dụ trong mục',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: () => setState(
                                          () => _sections[sIdx]
                                              .exampleDrafts
                                              .add(_ExampleRowDraft()),
                                        ),
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 15,
                                        ),
                                        label: const Text(
                                          'Thêm ví dụ',
                                          style: TextStyle(fontSize: 11.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                  for (int eIdx = 0;
                                      eIdx <
                                          _sections[sIdx].exampleDrafts.length;
                                      eIdx++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  controller: _sections[sIdx]
                                                      .exampleDrafts[eIdx]
                                                      .sentenceCtrl,
                                                  decoration: InputDecoration(
                                                    labelText:
                                                        'Câu Đức ${eIdx + 1}',
                                                    isDense: true,
                                                  ),
                                                ),
                                              ),
                                              IconButton(
                                                onPressed: () {
                                                  setState(() {
                                                    _sections[sIdx]
                                                        .exampleDrafts
                                                        .removeAt(eIdx)
                                                        .dispose();
                                                  });
                                                },
                                                icon: const Icon(
                                                  Icons.close_rounded,
                                                  size: 16,
                                                ),
                                                visualDensity:
                                                    VisualDensity.compact,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          TextField(
                                            controller: _sections[sIdx]
                                                .exampleDrafts[eIdx]
                                                .translationCtrl,
                                            decoration: const InputDecoration(
                                              labelText: 'Dịch tiếng Việt',
                                              isDense: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (widget.existing != null &&
                                  widget.onDelete != null) ...[
                                OutlinedButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () async {
                                          setState(() => _saving = true);
                                          await widget
                                              .onDelete!(widget.existing!.id);
                                          if (context.mounted) {
                                            Navigator.pop(context);
                                          }
                                        },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _kCustomDeRot,
                                  ),
                                  icon: Icon(
                                    widget.isBuiltInOverride
                                        ? Icons.visibility_off_rounded
                                        : Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    widget.isBuiltInOverride ? 'Ẩn bài' : 'Xóa',
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (widget.onResetToDefault != null) ...[
                                OutlinedButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () async {
                                          setState(() => _saving = true);
                                          await widget.onResetToDefault!();
                                          if (context.mounted) {
                                            Navigator.pop(context);
                                          }
                                        },
                                  icon: const Icon(
                                    Icons.restore_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Về gốc'),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _saving ? null : _submit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _kCustomDeSchwarz,
                                    foregroundColor: _kCustomDeGold,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  icon: const Icon(Icons.save_rounded),
                                  label: Text(
                                    _saving
                                        ? 'Đang lưu...'
                                        : 'Lưu bài Ngữ pháp',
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

Widget _germanRibbon() {
  return const SizedBox(
    height: 4,
    child: Row(
      children: [
        Expanded(child: ColoredBox(color: _kCustomDeSchwarz)),
        Expanded(child: ColoredBox(color: _kCustomDeRot)),
        Expanded(child: ColoredBox(color: _kCustomDeGold)),
      ],
    ),
  );
}
