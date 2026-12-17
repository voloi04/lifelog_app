import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/german_curriculum.dart';
import '../../core/constants/german_grammar_data.dart';
import '../../core/constants/visual_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/study_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/sound_feedback_service.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/premium_ui.dart';
import 'study_admin_config_sheet.dart';
import 'study_custom_editor_sheet.dart';
import 'study_practice_sheet.dart';

/// Bảng màu Quốc kỳ Đức **Schwarz · Rot · Gold** (Đen · Đỏ · Vàng kim) cho toàn trang Học Tiếng Đức.
const Color _kDeSchwarz = Color(0xFF14161A);
const Color _kDeRot = Color(0xFFDC2626);
const Color _kDeGold = Color(0xFFFACC15);
const Color _kDeGoldDeep = Color(0xFFCA8A04);

enum _StudySubView { vocab, games, grammar }

enum _VocabFilter {
  all('Tất cả'),
  customOnly('Từ tự tạo'),
  der('der'),
  die('die'),
  das('das'),
  noun('Danh từ'),
  verb('Động từ'),
  adjective('Tính từ'),
  adverb('Trạng từ'),
  phrase('Cụm / Nối'),
  due('Cần ôn'),
  unlearned('Chưa học'),
  mastered('Đã thuộc'),
  starred('Đánh sao');

  const _VocabFilter(this.label);
  final String label;
}

enum _VocabSort {
  curriculum('Giáo trình (A1 → C2)'),
  alphaAsc('Chữ cái A → Z'),
  alphaDesc('Chữ cái Z → A'),
  levelDesc('Trình độ C2 → A1'),
  dueFirst('Ưu tiên Cần ôn (SRS)'),
  starredFirst('Ưu tiên Đánh sao');

  const _VocabSort(this.label);
  final String label;
}

enum _TopicSort {
  curriculum('Thứ tự giáo trình'),
  alphaAsc('Tên chủ đề A → Z'),
  wordCountDesc('Nhiều từ nhất'),
  leastMasteredFirst('Ưu tiên chưa thuộc'),
  mostMasteredFirst('Đã thuộc cao nhất');

  const _TopicSort(this.label);
  final String label;
}

enum _GrammarStatusFilter {
  all('Tất cả'),
  todo('Chưa học'),
  done('Đã xong');

  const _GrammarStatusFilter(this.label);
  final String label;
}

enum _GrammarSort {
  orderAsc('Lộ trình Bài 1 → mới nhất'),
  levelDesc('Nâng cao C2 → A1'),
  todoFirst('Chưa học lên đầu'),
  doneFirst('Đã xong lên đầu');

  const _GrammarSort(this.label);
  final String label;
}

enum _GameDeckScope {
  levelOrTopic('Theo trình độ / Chủ đề'),
  dueOnly('Cần ôn (SRS)'),
  masteredOnly('Từ đã thuộc (Ôn lại)'),
  weakOnly('Từ hay sai / Chưa vững'),
  unlearnedOnly('Từ chưa học (Mới)'),
  starredOnly('Từ đã đánh sao'),
  customOnly('Từ tự tạo của tôi'),
  allCurriculum('Toàn bộ giáo trình A1–C2');

  const _GameDeckScope(this.label);
  final String label;
}

/// Trang **Học Tiếng Đức (Deutsch Studio — A1 → C2)** phong cách Quốc kỳ Đức **Schwarz · Rot · Gold**:
/// - Giáo trình Tiếng Đức tích hợp sẵn **46 chủ đề · 1.020 từ vựng chuẩn Goethe A1 → C2** (nhiều chủ đề Đời sống & Công nghệ)
///   kết hợp **thêm Chủ đề & Từ vựng thủ công** hỗ trợ nhiều nghĩa & nhiều câu ghép/ví dụ.
/// - **Sắp xếp & Lọc chuyên sâu** cho cả Từ vựng lẫn **27 bài Ngữ pháp A1 → C2** (162 câu mini-quiz logic).
/// - **Đấu trường 6 chế độ chơi (có Điền từ vào câu, 8 phạm vi ôn tập & vòng xoay không lặp từ đúng) & Quản trị Admin**.
class StudyTab extends StatefulWidget {
  const StudyTab({
    super.key,
    required this.progress,
    required this.sessions,
    this.customTopics = const <GermanTopic>[],
    this.customWords = const <GermanVocabWord>[],
    this.adminConfig = GermanStudyAdminConfig.defaults,
    this.isAdmin = false,
    required this.onToggleWordStar,
    required this.onReviewWord,
    this.onRecordGameAttempt,
    this.onUpdateCycleState,
    required this.onToggleGrammarCompleted,
    required this.onCompletePracticeSession,
    this.onCreateCustomTopic,
    this.onUpdateCustomTopic,
    this.onDeleteCustomTopic,
    this.onCreateCustomWord,
    this.onUpdateCustomWord,
    this.onDeleteCustomWord,
    this.onSaveAdminConfig,
    this.onSpeak,
  });

  final GermanStudyProgress progress;
  final List<StudyPracticeSessionModel> sessions;
  final List<GermanTopic> customTopics;
  final List<GermanVocabWord> customWords;
  final GermanStudyAdminConfig adminConfig;
  final bool isAdmin;
  final Future<void> Function(String wordId) onToggleWordStar;
  final Future<void> Function(GermanVocabWord word, StudyReviewGrade grade)
      onReviewWord;
  final Future<void> Function(GermanVocabWord word, bool isCorrect)?
      onRecordGameAttempt;
  final Future<void> Function(String modeKey, Set<String> completedWordIds)?
      onUpdateCycleState;
  final Future<void> Function(String lessonId) onToggleGrammarCompleted;
  final Future<void> Function({
    required GermanPracticeMode mode,
    required int totalItems,
    required int correctCount,
    required int score,
    String? topicId,
  }) onCompletePracticeSession;
  final Future<void> Function(GermanTopic topic)? onCreateCustomTopic;
  final Future<void> Function(GermanTopic topic)? onUpdateCustomTopic;
  final Future<void> Function(String topicId)? onDeleteCustomTopic;
  final Future<void> Function(GermanVocabWord word)? onCreateCustomWord;
  final Future<void> Function(GermanVocabWord word)? onUpdateCustomWord;
  final Future<void> Function(String wordId)? onDeleteCustomWord;
  final Future<void> Function(GermanStudyAdminConfig config)? onSaveAdminConfig;
  final Future<void> Function(String text, {double rate})? onSpeak;

  @override
  State<StudyTab> createState() => _StudyTabState();
}

class _StudyTabState extends State<StudyTab>
    with SingleTickerProviderStateMixin {
  static const int _kPageSize = 24;

  late final AnimationController _flagAnimCtrl;

  _StudySubView _subView = _StudySubView.vocab;
  GermanCefrLevel? _selectedLevel; // null = Tất cả (A1 → C1)
  String? _selectedTopicId; // null = Tất cả chủ đề trong trình độ đang chọn
  _VocabFilter _vocabFilter = _VocabFilter.all;
  _VocabSort _vocabSort = _VocabSort.curriculum;
  _TopicSort _topicSort = _TopicSort.curriculum;
  _GrammarStatusFilter _grammarFilter = _GrammarStatusFilter.all;
  _GrammarSort _grammarSort = _GrammarSort.orderAsc;
  _GameDeckScope _gameScope = _GameDeckScope.levelOrTopic;

  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _grammarSearchCtrl = TextEditingController();
  String _searchQuery = '';
  String _grammarSearchQuery = '';
  int _visibleVocabLimit = _kPageSize;

  @override
  void initState() {
    super.initState();
    _flagAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    );
    // Chỉ lặp vô hạn trên thiết bị thật để widget test pumpAndSettle kết thúc mượt mà
    final isTestBinding =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTestBinding) {
      _flagAnimCtrl.value = 0.35;
    } else {
      _flagAnimCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _flagAnimCtrl.dispose();
    _searchCtrl.dispose();
    _grammarSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _speakGerman(String text, {double rate = 0.92}) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (widget.onSpeak != null) {
      await widget.onSpeak!(clean, rate: rate);
      return;
    }
    await DeviceBridgeService.instance.speakText(
      clean,
      languageTag: 'de-DE',
      speechRate: rate,
    );
  }

  bool get _canAdminEdit =>
      widget.isAdmin && widget.onSaveAdminConfig != null;

  List<GermanTopic> get _allTopics => widget.adminConfig
      .resolveTopics(GermanCurriculum.topics, widget.customTopics);

  List<GermanVocabWord> get _allWords => widget.adminConfig
      .resolveWords(GermanCurriculum.words, widget.customWords);

  List<GermanGrammarLesson> get _allGrammarLessons =>
      widget.adminConfig.resolveGrammarLessons(GermanGrammarCatalog.lessons);

  List<GermanGrammarLesson> _grammarLessonsForLevel(GermanCefrLevel? level) {
    if (level == null) return _allGrammarLessons;
    return _allGrammarLessons.where((l) => l.cefrLevel == level).toList();
  }

  GermanTopic? _findTopicById(String id) {
    for (final t in _allTopics) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<GermanVocabWord> _wordsForLevel(GermanCefrLevel? level) {
    if (level == null) return _allWords;
    return _allWords.where((w) => w.cefrLevel == level).toList();
  }

  List<GermanVocabWord> _wordsForTopic(String topicId) =>
      _allWords.where((w) => w.topicId == topicId).toList();

  double _topicMasteryRatio(GermanTopic topic) {
    final words = _wordsForTopic(topic.id);
    if (words.isEmpty) return 0;
    final mastered =
        words.where((w) => widget.progress.isMastered(w.id)).length;
    return mastered / words.length;
  }

  List<GermanTopic> get _visibleTopics {
    final list = _selectedLevel == null
        ? List<GermanTopic>.of(_allTopics)
        : _allTopics.where((t) => t.cefrLevel == _selectedLevel).toList();
    switch (_topicSort) {
      case _TopicSort.curriculum:
        break;
      case _TopicSort.alphaAsc:
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case _TopicSort.wordCountDesc:
        list.sort(
          (a, b) =>
              _wordsForTopic(b.id).length.compareTo(_wordsForTopic(a.id).length),
        );
        break;
      case _TopicSort.leastMasteredFirst:
        list.sort(
          (a, b) => _topicMasteryRatio(a).compareTo(_topicMasteryRatio(b)),
        );
        break;
      case _TopicSort.mostMasteredFirst:
        list.sort(
          (a, b) => _topicMasteryRatio(b).compareTo(_topicMasteryRatio(a)),
        );
        break;
    }
    return list;
  }

  GermanTopic? get _activeTopic {
    if (_selectedTopicId == null) return null;
    final topic = _findTopicById(_selectedTopicId!);
    if (topic == null) return null;
    if (_selectedLevel != null && topic.cefrLevel != _selectedLevel) {
      return null;
    }
    return topic;
  }

  List<GermanVocabWord> get _baseScopedWords {
    final topic = _activeTopic;
    if (topic != null) return _wordsForTopic(topic.id);
    return _wordsForLevel(_selectedLevel);
  }

  List<GermanVocabWord> get _filteredAndSortedVocab {
    final now = DateTime.now();
    final query = _searchQuery.trim();
    final filtered = _baseScopedWords.where((w) {
      switch (_vocabFilter) {
        case _VocabFilter.all:
          break;
        case _VocabFilter.customOnly:
          if (!w.isCustom) return false;
          break;
        case _VocabFilter.der:
          if (w.article != GermanArticle.der) return false;
          break;
        case _VocabFilter.die:
          if (w.article != GermanArticle.die) return false;
          break;
        case _VocabFilter.das:
          if (w.article != GermanArticle.das) return false;
          break;
        case _VocabFilter.noun:
          if (w.wordType != StudyWordType.noun) return false;
          break;
        case _VocabFilter.verb:
          if (w.wordType != StudyWordType.verb) return false;
          break;
        case _VocabFilter.adjective:
          if (w.wordType != StudyWordType.adjective) return false;
          break;
        case _VocabFilter.adverb:
          if (w.wordType != StudyWordType.adverb) return false;
          break;
        case _VocabFilter.phrase:
          if (w.wordType != StudyWordType.phrase &&
              w.wordType != StudyWordType.preposition &&
              w.wordType != StudyWordType.conjunction) {
            return false;
          }
          break;
        case _VocabFilter.due:
          if (!widget.progress.isDue(w.id, now)) return false;
          break;
        case _VocabFilter.unlearned:
          if (widget.progress.progressFor(w.id).reviewCount > 0) return false;
          break;
        case _VocabFilter.mastered:
          if (!widget.progress.isMastered(w.id)) return false;
          break;
        case _VocabFilter.starred:
          if (!widget.progress.isStarred(w.id)) return false;
          break;
      }

      if (query.isNotEmpty) {
        final searchable = <String>[
          w.displayWordWithArticle,
          w.bareWordWithoutArticle,
          w.cefrLevel.code,
          w.cefrLevel.fullLabel,
          w.wordType.label,
          w.grammarForm ?? '',
          w.meanings.join(' '),
          w.explanation,
          for (final ex in w.examples) '${ex.sentence} ${ex.translation}',
        ];
        if (!matchesExactSearchPhrase(searchable, query)) return false;
      }

      return true;
    }).toList();

    switch (_vocabSort) {
      case _VocabSort.curriculum:
        break;
      case _VocabSort.alphaAsc:
        filtered.sort(
          (a, b) => a.bareWordWithoutArticle
              .toLowerCase()
              .compareTo(b.bareWordWithoutArticle.toLowerCase()),
        );
        break;
      case _VocabSort.alphaDesc:
        filtered.sort(
          (a, b) => b.bareWordWithoutArticle
              .toLowerCase()
              .compareTo(a.bareWordWithoutArticle.toLowerCase()),
        );
        break;
      case _VocabSort.levelDesc:
        filtered.sort(
          (a, b) => b.cefrLevel.index.compareTo(a.cefrLevel.index),
        );
        break;
      case _VocabSort.dueFirst:
        filtered.sort((a, b) {
          final ad = widget.progress.isDue(a.id, now) ? 0 : 1;
          final bd = widget.progress.isDue(b.id, now) ? 0 : 1;
          if (ad != bd) return ad.compareTo(bd);
          final am = widget.progress.progressFor(a.id).masteryLevel;
          final bm = widget.progress.progressFor(b.id).masteryLevel;
          return am.compareTo(bm);
        });
        break;
      case _VocabSort.starredFirst:
        filtered.sort((a, b) {
          final asStar = widget.progress.isStarred(a.id) ? 0 : 1;
          final bsStar = widget.progress.isStarred(b.id) ? 0 : 1;
          if (asStar != bsStar) return asStar.compareTo(bsStar);
          return a.bareWordWithoutArticle
              .toLowerCase()
              .compareTo(b.bareWordWithoutArticle.toLowerCase());
        });
        break;
    }

    return filtered;
  }

  List<GermanGrammarLesson> get _filteredAndSortedGrammar {
    final query = _grammarSearchQuery.trim();
    final list = _grammarLessonsForLevel(_selectedLevel).where((l) {
      final done = widget.progress.isGrammarCompleted(l.id);
      if (_grammarFilter == _GrammarStatusFilter.todo && done) return false;
      if (_grammarFilter == _GrammarStatusFilter.done && !done) return false;

      if (query.isNotEmpty) {
        final fields = <String>[
          l.title,
          l.germanTitle,
          l.cefrLevel.code,
          l.summary,
          for (final sec in l.sections) '${sec.heading} ${sec.body}',
        ];
        if (!matchesExactSearchPhrase(fields, query)) return false;
      }
      return true;
    }).toList();

    switch (_grammarSort) {
      case _GrammarSort.orderAsc:
        list.sort((a, b) => a.order.compareTo(b.order));
        break;
      case _GrammarSort.levelDesc:
        list.sort((a, b) {
          final cmp = b.cefrLevel.index.compareTo(a.cefrLevel.index);
          return cmp != 0 ? cmp : b.order.compareTo(a.order);
        });
        break;
      case _GrammarSort.todoFirst:
        list.sort((a, b) {
          final ad = widget.progress.isGrammarCompleted(a.id) ? 1 : 0;
          final bd = widget.progress.isGrammarCompleted(b.id) ? 1 : 0;
          if (ad != bd) return ad.compareTo(bd);
          return a.order.compareTo(b.order);
        });
        break;
      case _GrammarSort.doneFirst:
        list.sort((a, b) {
          final ad = widget.progress.isGrammarCompleted(a.id) ? 0 : 1;
          final bd = widget.progress.isGrammarCompleted(b.id) ? 0 : 1;
          if (ad != bd) return ad.compareTo(bd);
          return a.order.compareTo(b.order);
        });
        break;
    }

    return list;
  }

  List<GermanVocabWord> _resolveGamePoolFor(_GameDeckScope scope) {
    final now = DateTime.now();
    switch (scope) {
      case _GameDeckScope.levelOrTopic:
        return _baseScopedWords;
      case _GameDeckScope.dueOnly:
        return _allWords.where((w) => widget.progress.isDue(w.id, now)).toList();
      case _GameDeckScope.masteredOnly:
        return _allWords
            .where((w) => widget.progress.isMastered(w.id))
            .toList();
      case _GameDeckScope.weakOnly:
        return _allWords.where((w) => widget.progress.isWeak(w.id)).toList();
      case _GameDeckScope.unlearnedOnly:
        return _allWords
            .where((w) => widget.progress.progressFor(w.id).reviewCount == 0)
            .toList();
      case _GameDeckScope.starredOnly:
        return _allWords.where((w) => widget.progress.isStarred(w.id)).toList();
      case _GameDeckScope.customOnly:
        return _allWords.where((w) => w.isCustom).toList();
      case _GameDeckScope.allCurriculum:
        return _allWords;
    }
  }

  List<GermanVocabWord> _resolveGamePool() => _resolveGamePoolFor(_gameScope);

  String _resolveGameDeckTitle() {
    switch (_gameScope) {
      case _GameDeckScope.levelOrTopic:
        final topic = _activeTopic;
        if (topic != null) {
          return '${topic.cefrLevel.code} · ${topic.title}';
        }
        if (_selectedLevel != null) {
          return 'Trình độ ${_selectedLevel!.fullLabel}';
        }
        return 'Toàn bộ Tiếng Đức A1–C2';
      case _GameDeckScope.dueOnly:
        return 'Từ cần ôn hôm nay (SRS)';
      case _GameDeckScope.masteredOnly:
        return 'Ôn lại các từ đã thuộc';
      case _GameDeckScope.weakOnly:
        return 'Ôn tập từ hay sai / chưa vững';
      case _GameDeckScope.unlearnedOnly:
        return 'Khám phá từ chưa học';
      case _GameDeckScope.starredOnly:
        return 'Từ vựng đã đánh sao';
      case _GameDeckScope.customOnly:
        return 'Kho từ vựng tự tạo của tôi';
      case _GameDeckScope.allCurriculum:
        return 'Toàn bộ giáo trình A1–C2';
    }
  }

  Future<void> _launchPractice(
    GermanPracticeMode mode, {
    List<GermanVocabWord>? overrideWords,
    String? overrideTitle,
    String? overrideTopicId,
  }) async {
    final pool = overrideWords ?? _resolveGamePool();
    if (pool.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Chưa có từ vựng nào trong phạm vi này — hãy chọn Trình độ/Chủ đề hoặc thêm từ trước nhé!',
          ),
        ),
      );
      return;
    }
    SoundFeedbackService.instance.playPop();
    await showGermanPracticeSheet(
      context: context,
      deckTitle: overrideTitle ?? _resolveGameDeckTitle(),
      words: pool,
      initialMode: mode,
      progress: widget.progress,
      adminConfig: widget.adminConfig,
      allAvailableWords: _allWords,
      onReviewWord: widget.onReviewWord,
      onRecordGameAttempt: widget.onRecordGameAttempt,
      onUpdateCycleState: widget.onUpdateCycleState,
      onSessionComplete: (finishedMode, total, correct, score) async {
        await widget.onCompletePracticeSession(
          mode: finishedMode,
          totalItems: total,
          correctCount: correct,
          score: score,
          topicId: overrideTopicId ?? _activeTopic?.id,
        );
      },
      onSpeak: _speakGerman,
    );
  }

  Future<void> _openCreateTopicSheet({GermanTopic? existing}) async {
    if (existing == null && widget.onCreateCustomTopic == null) return;
    if (existing != null && widget.onUpdateCustomTopic == null) return;
    await showCustomGermanTopicSheet(
      context: context,
      existing: existing,
      initialLevel: _selectedLevel ?? GermanCefrLevel.a1,
      onSave: (topic) async {
        if (existing == null) {
          await widget.onCreateCustomTopic?.call(topic);
        } else {
          await widget.onUpdateCustomTopic?.call(topic);
        }
      },
      onDelete: existing != null && widget.onDeleteCustomTopic != null
          ? (id) async {
              await widget.onDeleteCustomTopic!(id);
              if (mounted && _selectedTopicId == id) {
                setState(() => _selectedTopicId = null);
              }
            }
          : null,
    );
  }

  Future<void> _openCreateWordSheet({
    GermanVocabWord? existing,
    bool autoAppendBlankExample = false,
  }) async {
    if (existing == null && widget.onCreateCustomWord == null) return;
    if (existing != null && widget.onUpdateCustomWord == null) return;
    await showCustomGermanWordSheet(
      context: context,
      availableTopics: _allTopics,
      existing: existing,
      initialTopicId: _activeTopic?.id,
      initialLevel:
          _selectedLevel ?? _activeTopic?.cefrLevel ?? GermanCefrLevel.a1,
      autoAppendBlankExample: autoAppendBlankExample,
      onSave: (word) async {
        if (existing == null) {
          await widget.onCreateCustomWord?.call(word);
        } else {
          await widget.onUpdateCustomWord?.call(word);
        }
      },
      onDelete: existing != null && widget.onDeleteCustomWord != null
          ? widget.onDeleteCustomWord
          : null,
      onSpeak: _speakGerman,
    );
  }

  Future<void> _openEditBuiltInWord(
    GermanVocabWord word, {
    bool autoAppendBlankExample = false,
  }) async {
    if (!_canAdminEdit) return;
    final hasOverride = widget.adminConfig.hasWordOverride(word.id);
    await showCustomGermanWordSheet(
      context: context,
      availableTopics: _allTopics,
      existing: word,
      initialTopicId: word.topicId,
      initialLevel: word.cefrLevel,
      isBuiltInOverride: true,
      autoAppendBlankExample: autoAppendBlankExample,
      deleteLabel: 'Ẩn từ này',
      onResetToDefault: hasOverride
          ? () async {
              final next =
                  Map<String, GermanVocabWord>.of(widget.adminConfig.wordOverrides)
                    ..remove(word.id);
              await widget.onSaveAdminConfig!(
                widget.adminConfig.copyWith(wordOverrides: next),
              );
            }
          : null,
      onSave: (updated) async {
        final next =
            Map<String, GermanVocabWord>.of(widget.adminConfig.wordOverrides);
        next[word.id] = updated.copyWith(id: word.id, isCustom: false);
        await widget.onSaveAdminConfig!(
          widget.adminConfig.copyWith(wordOverrides: next),
        );
      },
      onDelete: (id) async {
        final hidden = Set<String>.of(widget.adminConfig.hiddenWordIds)..add(id);
        await widget.onSaveAdminConfig!(
          widget.adminConfig.copyWith(hiddenWordIds: hidden),
        );
      },
      onSpeak: _speakGerman,
    );
  }

  Future<void> _openEditBuiltInTopic(GermanTopic topic) async {
    if (!_canAdminEdit) return;
    final hasOverride = widget.adminConfig.hasTopicOverride(topic.id);
    await showCustomGermanTopicSheet(
      context: context,
      existing: topic,
      initialLevel: topic.cefrLevel,
      isBuiltInOverride: true,
      deleteLabel: 'Ẩn chủ đề',
      onResetToDefault: hasOverride
          ? () async {
              final next =
                  Map<String, GermanTopic>.of(widget.adminConfig.topicOverrides)
                    ..remove(topic.id);
              await widget.onSaveAdminConfig!(
                widget.adminConfig.copyWith(topicOverrides: next),
              );
            }
          : null,
      onSave: (updated) async {
        final next =
            Map<String, GermanTopic>.of(widget.adminConfig.topicOverrides);
        next[topic.id] = updated.copyWith(id: topic.id, isCustom: false);
        await widget.onSaveAdminConfig!(
          widget.adminConfig.copyWith(topicOverrides: next),
        );
      },
      onDelete: (id) async {
        final hidden = Set<String>.of(widget.adminConfig.hiddenTopicIds)..add(id);
        await widget.onSaveAdminConfig!(
          widget.adminConfig.copyWith(hiddenTopicIds: hidden),
        );
        if (mounted && _selectedTopicId == id) {
          setState(() => _selectedTopicId = null);
        }
      },
    );
  }

  Future<void> _openGrammarLessonEditor({GermanGrammarLesson? existing}) async {
    if (!_canAdminEdit) return;
    int maxOrder = 27;
    for (final l in _allGrammarLessons) {
      if (l.order > maxOrder) maxOrder = l.order;
    }
    final isBuiltIn = existing != null && !existing.isCustom;
    final hasOverride =
        isBuiltIn && widget.adminConfig.hasGrammarLessonOverride(existing.id);

    await showGermanGrammarLessonEditorSheet(
      context: context,
      existing: existing,
      nextSuggestedOrder: maxOrder + 1,
      isBuiltInOverride: isBuiltIn,
      onResetToDefault: hasOverride
          ? () async {
              final next = Map<String, GermanGrammarLesson>.of(
                widget.adminConfig.grammarLessonOverrides,
              )..remove(existing.id);
              await widget.onSaveAdminConfig!(
                widget.adminConfig.copyWith(grammarLessonOverrides: next),
              );
            }
          : null,
      onDelete: existing != null
          ? (id) async {
              if (existing.isCustom) {
                final next = widget.adminConfig.customGrammarLessons
                    .where((l) => l.id != id)
                    .toList();
                await widget.onSaveAdminConfig!(
                  widget.adminConfig.copyWith(customGrammarLessons: next),
                );
              } else {
                final hidden =
                    Set<String>.of(widget.adminConfig.hiddenGrammarLessonIds)
                      ..add(id);
                await widget.onSaveAdminConfig!(
                  widget.adminConfig.copyWith(hiddenGrammarLessonIds: hidden),
                );
              }
            }
          : null,
      onSave: (saved) async {
        if (existing == null) {
          final next = <GermanGrammarLesson>[
            ...widget.adminConfig.customGrammarLessons,
            saved,
          ];
          await widget.onSaveAdminConfig!(
            widget.adminConfig.copyWith(customGrammarLessons: next),
          );
        } else if (existing.isCustom) {
          final next = widget.adminConfig.customGrammarLessons
              .map((l) => l.id == existing.id ? saved : l)
              .toList();
          await widget.onSaveAdminConfig!(
            widget.adminConfig.copyWith(customGrammarLessons: next),
          );
        } else {
          final next = Map<String, GermanGrammarLesson>.of(
            widget.adminConfig.grammarLessonOverrides,
          );
          next[existing.id] = saved;
          await widget.onSaveAdminConfig!(
            widget.adminConfig.copyWith(grammarLessonOverrides: next),
          );
        }
      },
    );
  }

  void _showMasteryLegendDialog(BuildContext ctx) {
    showDialog<void>(
      context: ctx,
      builder: (dCtx) {
        final isDark = Theme.of(dCtx).brightness == Brightness.dark;
        Widget row(Color c, String title, String desc) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    width: 10,
                    height: 10,
                    // unslop-anything-ignore status-dot (chú thích màu 4 trạng thái ghi nhớ từ vựng)
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: c,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          desc,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );

        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Row(
            children: [
              Icon(Icons.school_rounded, color: _kDeRot, size: 22),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '4 Trạng thái & 6 Cấp độ (0 → 5)',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                row(
                  Colors.grey.shade500,
                  '1. Chưa học (0 lượt đánh dấu)',
                  'Từ mới hoàn toàn, chưa từng bấm đánh dấu thủ công.',
                ),
                row(
                  const Color(0xFFE11D48),
                  '2. Cần ôn (Cấp 0/5)',
                  'Khi bạn bấm "Cần ôn" → từ được đưa vào bộ Cần ôn ngay hôm nay.',
                ),
                row(
                  const Color(0xFFF59E0B),
                  '3. Hơi nhớ (Cấp 1/5 → 2/5)',
                  'Bấm "Hơi nhớ" lần 1 đạt Cấp 1/5 (nhắc sau 1 ngày), lần 2 lên Cấp 2/5 (nhắc sau 3 ngày).',
                ),
                row(
                  AppTheme.accentEmerald,
                  '4. Đã thuộc (Cấp 3/5 → 4/5 → 5/5)',
                  '• Cấp 3/5 (Mới thuộc): bấm "Đã thuộc" lần 1 — nhắc sau 7 ngày.\n'
                      '• Cấp 4/5 (Nhớ vững): bấm "Đã thuộc" lần 2 — nhắc sau 14 ngày.\n'
                      '• Cấp 5/5 (Thành thạo tối đa): bấm "Đã thuộc" từ lần 3 trở đi — mốc cao nhất (30 ngày).',
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: _kDeGoldDeep.withValues(alpha: 0.12),
                  ),
                  child: const Text(
                    'Lưu ý: Chơi 6 Game ôn tập KHÔNG tự hạ cấp hay làm mất từ Đã thuộc / Cần ôn. Trạng thái chỉ đổi khi bạn tự bấm nút đánh dấu.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dCtx),
              style: FilledButton.styleFrom(
                backgroundColor: _kDeSchwarz,
                foregroundColor: _kDeGold,
              ),
              child: const Text('Đã hiểu'),
            ),
          ],
        );
      },
    );
  }

  void _openTopicPickerSheet() {
    SoundFeedbackService.instance.playPop();
    final pickerSearchCtrl = TextEditingController();
    String pickerQuery = '';
    GermanCefrLevel? pickerLevel = _selectedLevel;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final base = pickerLevel == null
              ? _allTopics
              : _allTopics.where((t) => t.cefrLevel == pickerLevel).toList();
          final matched = base.where((t) {
            if (pickerQuery.trim().isEmpty) return true;
            return matchesExactSearchPhrase(<String>[
              t.title,
              t.germanSubtitle,
              t.description,
              t.cefrLevel.code,
              t.cefrLevel.fullLabel,
            ], pickerQuery);
          }).toList();

          return Material(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.88,
              ),
              child: Column(
                children: [
                  _germanTricolorTopRibbon(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 17,
                          backgroundColor: _kDeSchwarz,
                          child: Icon(
                            Icons.topic_rounded,
                            size: 18,
                            color: _kDeGold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tìm & Chọn nhanh Chủ đề (${matched.length}/${_allTopics.length})',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                _canAdminEdit
                                    ? 'Chạm chủ đề để mở · Bấm bút chì để Admin sửa trực tiếp'
                                    : 'Gõ tên tiếng Việt, tiếng Đức hoặc lọc nhanh theo A1–C2',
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
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: pickerSearchCtrl,
                      onChanged: (v) => setModalState(() => pickerQuery = v),
                      decoration: InputDecoration(
                        hintText: 'Tìm nhanh chủ đề (Công nghệ, Du lịch, IT...)...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: pickerQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  pickerSearchCtrl.clear();
                                  setModalState(() => pickerQuery = '');
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              )
                            : null,
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _cefrSelectorChip(
                            label: 'Tất cả',
                            active: pickerLevel == null,
                            color: _kDeSchwarz,
                            activeTextColor: _kDeGold,
                            isDark: isDark,
                            onTap: () =>
                                setModalState(() => pickerLevel = null),
                          ),
                          const SizedBox(width: 6),
                          for (final lvl in GermanCefrLevel.values) ...[
                            _cefrSelectorChip(
                              label: lvl.code,
                              active: pickerLevel == lvl,
                              color: lvl == GermanCefrLevel.c1
                                  ? _kDeSchwarz
                                  : lvl.color,
                              activeTextColor: lvl == GermanCefrLevel.c1
                                  ? _kDeGold
                                  : Colors.white,
                              isDark: isDark,
                              onTap: () =>
                                  setModalState(() => pickerLevel = lvl),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          sliver: SliverList.builder(
                            itemCount: matched.length + 1,
                            itemBuilder: (context, idx) {
                              if (idx == 0) {
                                final isAll = _selectedTopicId == null &&
                                    _selectedLevel == pickerLevel;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      side: BorderSide(
                                        color: isAll
                                            ? _kDeRot
                                            : (isDark
                                                ? Colors.white
                                                    .withValues(alpha: 0.10)
                                                : Colors.grey.shade200),
                                      ),
                                    ),
                                    leading: VisualIconBadge(
                                      preset: VisualIcons.resolve(
                                        iconKey: 'star',
                                        defaultKey: 'study',
                                      ),
                                      size: 36,
                                    ),
                                    title: Text(
                                      pickerLevel == null
                                          ? 'Tất cả chủ đề A1–C2'
                                          : 'Tất cả chủ đề trình độ ${pickerLevel!.code}',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${_wordsForLevel(pickerLevel).length} từ vựng',
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _selectedLevel = pickerLevel;
                                        _selectedTopicId = null;
                                        _visibleVocabLimit = _kPageSize;
                                      });
                                      Navigator.pop(ctx);
                                    },
                                  ),
                                );
                              }

                              final topic = matched[idx - 1];
                              final tWords = _wordsForTopic(topic.id);
                              final mastered = tWords
                                  .where((w) => widget.progress.isMastered(w.id))
                                  .length;
                              final selected = _selectedTopicId == topic.id;
                              final isOv = widget.adminConfig
                                  .hasTopicOverride(topic.id);
                              final canEditTopic =
                                  (topic.isCustom &&
                                          widget.onUpdateCustomTopic != null) ||
                                      (!topic.isCustom && _canAdminEdit);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: selected
                                          ? topic.cefrLevel.color
                                          : (isDark
                                              ? Colors.white
                                                  .withValues(alpha: 0.10)
                                              : Colors.grey.shade200),
                                      width: selected ? 1.6 : 1.0,
                                    ),
                                  ),
                                  leading: VisualIconBadge(
                                    preset: VisualIcons.resolve(
                                      iconKey: topic.iconKey,
                                      defaultKey: 'study',
                                    ),
                                    size: 36,
                                  ),
                                  title: Row(
                                    children: [
                                      _cefrBadge(topic.cefrLevel),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          topic.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Text(
                                    '${topic.germanSubtitle} · $mastered/${tWords.length} thuộc'
                                    '${topic.isCustom ? ' · Tự tạo' : (isOv ? ' · Đã sửa' : '')}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                  trailing: canEditTopic
                                      ? IconButton(
                                          onPressed: () {
                                            Navigator.pop(ctx);
                                            if (topic.isCustom) {
                                              _openCreateTopicSheet(
                                                existing: topic,
                                              );
                                            } else {
                                              _openEditBuiltInTopic(topic);
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.edit_rounded,
                                            size: 18,
                                          ),
                                          tooltip: 'Sửa chủ đề',
                                        )
                                      : null,
                                  onTap: () {
                                    setState(() {
                                      _selectedLevel = null;
                                      _selectedTopicId = topic.id;
                                      _visibleVocabLimit = _kPageSize;
                                    });
                                    Navigator.pop(ctx);
                                  },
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
      ),
    ).whenComplete(pickerSearchCtrl.dispose);
  }

  Future<void> _openAdminConfig({
    int initialTab = 0,
    String? focusGrammarLessonId,
  }) async {
    if (!widget.isAdmin || widget.onSaveAdminConfig == null) return;
    SoundFeedbackService.instance.playPop();
    await showStudyAdminConfigSheet(
      context: context,
      initialConfig: widget.adminConfig,
      onSaveConfig: widget.onSaveAdminConfig!,
      onImportCustomWord: widget.onCreateCustomWord,
      initialTab: initialTab,
      focusGrammarLessonId: focusGrammarLessonId,
    );
  }

  int get _todayXpSessionCount {
    final todayKey = AppDateUtils.toIsoDate(DateTime.now());
    int count = 0;
    for (final s in widget.sessions) {
      if (s.isEligibleForXp && s.dateKey == todayKey) {
        count += 1;
      }
    }
    return count.clamp(0, StudyPracticeSessionModel.kMaxXpSessionsPerDay);
  }

  // ===========================================================================
  // WORD DETAIL SHEET
  // ===========================================================================

  void _openWordDetailSheet(GermanVocabWord word) {
    SoundFeedbackService.instance.playPop();
    final topic = _findTopicById(word.topicId);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        bool starred = widget.progress.isStarred(word.id);
        GermanWordProgress currentWp = widget.progress.progressFor(word.id);
        final canEditWord =
            (word.isCustom && widget.onUpdateCustomWord != null) ||
                (!word.isCustom && _canAdminEdit);
        final isOverridden = widget.adminConfig.hasWordOverride(word.id);

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final accent = word.accentColor;
            final mastery = currentWp.masteryLevel;
            final isDueFlag = currentWp.isDueForReview(DateTime.now());

            return Material(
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
                    _germanTricolorTopRibbon(),
                    const SizedBox(height: 8),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 10, 4),
                      child: Row(
                        children: [
                          _cefrBadge(word.cefrLevel, showGoethe: true),
                          const SizedBox(width: 6),
                          if (topic != null)
                            Expanded(
                              child: Text(
                                topic.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                            )
                          else
                            const Spacer(),
                          if (isOverridden) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: _kDeGoldDeep.withValues(alpha: 0.16),
                              ),
                              child: const Text(
                                'Đã sửa',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: _kDeGoldDeep,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          if (canEditWord)
                            IconButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                if (word.isCustom) {
                                  _openCreateWordSheet(existing: word);
                                } else {
                                  _openEditBuiltInWord(word);
                                }
                              },
                              icon: const Icon(Icons.edit_rounded, size: 20),
                              tooltip: word.isCustom
                                  ? 'Sửa từ thủ công'
                                  : 'Admin sửa từ & thêm ví dụ',
                            ),
                          IconButton(
                            onPressed: () async {
                              setModalState(() => starred = !starred);
                              await widget.onToggleWordStar(word.id);
                            },
                            icon: Icon(
                              starred
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: starred ? _kDeGoldDeep : null,
                            ),
                            tooltip: 'Đánh dấu sao',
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
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                            sliver: SliverList.list(
                              children: [
                                // Khung tiêu đề từ vựng + TTS
                                Container(
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(22),
                                    color: accent.withValues(alpha: 0.09),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.30),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      if (word.article != null) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                            color: word.article!.color
                                                .withValues(alpha: 0.16),
                                          ),
                                          child: Text(
                                            '${word.article!.genderVi} (${word.article!.genderDe}) · ${word.article!.indefinite} ${word.bareWordWithoutArticle}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: word.article!.color,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                      ],
                                      Text(
                                        word.displayWordWithArticle,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${word.phonetic}  ·  ${word.wordType.label} (${word.wordType.germanLabel})',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: isDark
                                              ? Colors.grey.shade300
                                              : Colors.grey.shade700,
                                        ),
                                      ),
                                      if (word.grammarForm != null &&
                                          word.grammarForm!.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: isDark
                                                ? Colors.white
                                                    .withValues(alpha: 0.07)
                                                : Colors.white,
                                          ),
                                          child: Text(
                                            word.wordType == StudyWordType.noun
                                                ? 'Số nhiều: ${word.grammarForm}'
                                                : (word.wordType ==
                                                        StudyWordType.verb
                                                    ? 'Chia động từ: ${word.grammarForm}'
                                                    : 'So sánh: ${word.grammarForm}'),
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 8,
                                        alignment: WrapAlignment.center,
                                        children: [
                                          FilledButton.tonalIcon(
                                            onPressed: () => _speakGerman(
                                              word.displayWordWithArticle,
                                              rate: 0.92,
                                            ),
                                            icon: Icon(
                                              Icons.volume_up_rounded,
                                              size: 17,
                                              color: accent,
                                            ),
                                            label: const Text('Đọc chuẩn (DE)'),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () => _speakGerman(
                                              word.displayWordWithArticle,
                                              rate: 0.58,
                                            ),
                                            icon: Icon(
                                              Icons.slow_motion_video_rounded,
                                              size: 17,
                                              color: accent,
                                            ),
                                            label: const Text('Đọc chậm'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Nghĩa tiếng Việt
                                const Text(
                                  'Nghĩa tiếng Việt',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (int i = 0; i < word.meanings.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${i + 1}. ',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            color: accent,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            word.meanings[i],
                                            style: const TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 12),

                                // Giải thích chuẩn CEFR & ngữ pháp
                                Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: word.cefrLevel.color
                                        .withValues(alpha: 0.10),
                                    border: Border.all(
                                      color: word.cefrLevel.color
                                          .withValues(alpha: 0.30),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.school_rounded,
                                            size: 17,
                                            color: word.cefrLevel.color,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              'Giải thích & Cách dùng (${word.cefrLevel.goetheBadge})',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w900,
                                                color: word.cefrLevel.color,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        word.explanation,
                                        style: TextStyle(
                                          fontSize: 13,
                                          height: 1.5,
                                          color: isDark
                                              ? Colors.grey.shade200
                                              : Colors.grey.shade800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Câu ví dụ kèm loa đọc + nút Admin thêm nhanh ví dụ
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Câu ví dụ thực tế (chạm loa để nghe)',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    if (canEditWord)
                                      TextButton.icon(
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          if (word.isCustom) {
                                            _openCreateWordSheet(
                                              existing: word,
                                              autoAppendBlankExample: true,
                                            );
                                          } else {
                                            _openEditBuiltInWord(
                                              word,
                                              autoAppendBlankExample: true,
                                            );
                                          }
                                        },
                                        style: TextButton.styleFrom(
                                          foregroundColor: _kDeRot,
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.add_circle_outline_rounded,
                                          size: 16,
                                        ),
                                        label: const Text(
                                          'Thêm ví dụ',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                for (final ex in word.examples)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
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
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        IconButton(
                                          onPressed: () =>
                                              _speakGerman(ex.sentence),
                                          icon: Icon(
                                            Icons.volume_up_rounded,
                                            color: accent,
                                            size: 20,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Đọc câu ví dụ',
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                ex.sentence,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                ex.translation,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: isDark
                                                      ? Colors.grey.shade400
                                                      : Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 10),

                                // Đánh dấu nhanh mức độ ghi nhớ (chỉ đổi khi bạn tự thao tác)
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        mastery >= 3
                                            ? 'Trạng thái: Đã thuộc (cấp $mastery/5 — ${mastery >= 5 ? 'Thành thạo tối đa' : (mastery == 4 ? 'Nhớ vững' : 'Mới thuộc')})'
                                            : (isDueFlag
                                                ? 'Trạng thái: Cần ôn (cấp 0/5) — chỉ đổi khi bạn bấm:'
                                                : (mastery > 0
                                                    ? 'Trạng thái: Hơi nhớ (cấp $mastery/5) — chỉ đổi khi bạn bấm:'
                                                    : 'Trạng thái: Chưa học — đánh dấu thủ công:')),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          _showMasteryLegendDialog(ctx),
                                      icon: const Icon(
                                        Icons.help_outline_rounded,
                                        size: 18,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Giải thích trạng thái & cấp 0–5',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    for (final g
                                        in StudyReviewGrade.values) ...[
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right:
                                                g == StudyReviewGrade.mastered
                                                    ? 0
                                                    : 7,
                                          ),
                                          child: OutlinedButton(
                                            onPressed: () async {
                                              SoundFeedbackService.instance
                                                  .playTing();
                                              await widget.onReviewWord(
                                                word,
                                                g,
                                              );
                                              setModalState(() {
                                                currentWp = currentWp.applyGrade(
                                                  g,
                                                  DateTime.now(),
                                                );
                                              });
                                            },
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: g.color,
                                              backgroundColor: ((g ==
                                                              StudyReviewGrade
                                                                  .mastered &&
                                                          mastery >= 3) ||
                                                      (g ==
                                                              StudyReviewGrade
                                                                  .again &&
                                                          isDueFlag &&
                                                          mastery == 0) ||
                                                      (g ==
                                                              StudyReviewGrade
                                                                  .good &&
                                                          mastery > 0 &&
                                                          mastery < 3))
                                                  ? g.color.withValues(
                                                      alpha: 0.14,
                                                    )
                                                  : null,
                                              side: BorderSide(
                                                color: g.color
                                                    .withValues(alpha: 0.55),
                                                width: ((g ==
                                                                StudyReviewGrade
                                                                    .mastered &&
                                                            mastery >= 3) ||
                                                        (g ==
                                                                StudyReviewGrade
                                                                    .again &&
                                                            isDueFlag &&
                                                            mastery == 0))
                                                    ? 1.8
                                                    : 1.1,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 10,
                                                horizontal: 4,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(13),
                                              ),
                                            ),
                                            child: Text(
                                              g.label,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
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
        );
      },
    );
  }

  // ===========================================================================
  // GRAMMAR LESSON READER + INTERACTIVE MINI-QUIZ SHEET
  // ===========================================================================

  void _openGrammarLessonSheet(GermanGrammarLesson lesson) {
    SoundFeedbackService.instance.playPop();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        bool completed = widget.progress.isGrammarCompleted(lesson.id);
        final selectedAnswers = <int, int>{};
        bool quizSessionLogged = false;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final accent = colorFromHex(lesson.colorHex);
            final effectiveQuiz = widget.adminConfig.quizForLesson(lesson);
            int correctQuizCount = 0;
            for (final entry in selectedAnswers.entries) {
              if (entry.key < effectiveQuiz.length &&
                  effectiveQuiz[entry.key].correctIndex == entry.value) {
                correctQuizCount += 1;
              }
            }

            return Material(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.93,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _germanTricolorTopRibbon(),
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
                          VisualIconBadge(
                            preset: VisualIcons.resolve(
                              iconKey: lesson.iconKey,
                              defaultKey: 'study',
                            ),
                            size: 38,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    _cefrBadge(lesson.cefrLevel),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Bài ${lesson.order} · ${lesson.readMinutes} phút',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lesson.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_canAdminEdit)
                            IconButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _openGrammarLessonEditor(existing: lesson);
                              },
                              icon: const Icon(Icons.edit_rounded, size: 20),
                              tooltip: 'Admin sửa nội dung bài ngữ pháp',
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
                            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                            sliver: SliverList.list(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: accent.withValues(alpha: 0.10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lesson.germanTitle,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w900,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        lesson.summary,
                                        style: TextStyle(
                                          fontSize: 13,
                                          height: 1.45,
                                          color: isDark
                                              ? Colors.grey.shade200
                                              : Colors.grey.shade800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                for (final section in lesson.sections) ...[
                                  Text(
                                    section.heading,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    section.body,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.5,
                                      color: isDark
                                          ? Colors.grey.shade200
                                          : Colors.grey.shade800,
                                    ),
                                  ),
                                  if (section.tableHeaders.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: DataTable(
                                          headingRowHeight: 38,
                                          dataRowMinHeight: 36,
                                          dataRowMaxHeight: 54,
                                          columnSpacing: 16,
                                          horizontalMargin: 12,
                                          headingRowColor:
                                              WidgetStateProperty.all(
                                            accent.withValues(alpha: 0.14),
                                          ),
                                          border: TableBorder.all(
                                            color: isDark
                                                ? Colors.white
                                                    .withValues(alpha: 0.10)
                                                : Colors.grey.shade200,
                                          ),
                                          columns: [
                                            for (final h
                                                in section.tableHeaders)
                                              DataColumn(
                                                label: Text(
                                                  h,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w900,
                                                    color: accent,
                                                  ),
                                                ),
                                              ),
                                          ],
                                          rows: [
                                            for (final row in section.tableRows)
                                              DataRow(
                                                cells: [
                                                  for (int ci = 0;
                                                      ci < row.length;
                                                      ci++)
                                                    DataCell(
                                                      Text(
                                                        row[ci],
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight: ci == 0
                                                              ? FontWeight.w800
                                                              : FontWeight.w600,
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
                                  if (section.examples.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    for (final ex in section.examples)
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 7),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          color: isDark
                                              ? Colors.white
                                                  .withValues(alpha: 0.05)
                                              : const Color(0xFFF8FAFC),
                                        ),
                                        child: Row(
                                          children: [
                                            IconButton(
                                              onPressed: () =>
                                                  _speakGerman(ex.sentence),
                                              icon: Icon(
                                                Icons.volume_up_rounded,
                                                size: 19,
                                                color: accent,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    ex.sentence,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                  Text(
                                                    ex.translation,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: isDark
                                                          ? Colors.grey.shade400
                                                          : Colors
                                                              .grey.shade600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                  if (section.tip != null &&
                                      section.tip!.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        color: _kDeGoldDeep
                                            .withValues(alpha: 0.12),
                                        border: Border.all(
                                          color: _kDeGoldDeep
                                              .withValues(alpha: 0.36),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.lightbulb_rounded,
                                            size: 18,
                                            color: _kDeGoldDeep,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              section.tip!,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                height: 1.45,
                                                fontWeight: FontWeight.w700,
                                                color: isDark
                                                    ? Colors.grey.shade200
                                                    : Colors.grey.shade800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                ],

                                // Mini-Quiz cuối bài ngữ pháp
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.04)
                                        : const Color(0xFFFFFBEB),
                                    border: Border.all(
                                      color: _kDeGoldDeep
                                          .withValues(alpha: 0.36),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.fact_check_rounded,
                                            size: 19,
                                            color: accent,
                                          ),
                                          const SizedBox(width: 7),
                                          Expanded(
                                            child: Text(
                                              'Bài tập kiểm tra nhanh (${effectiveQuiz.length} câu)',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w900,
                                                color: accent,
                                              ),
                                            ),
                                          ),
                                          if (widget.isAdmin &&
                                              widget.onSaveAdminConfig != null)
                                            TextButton.icon(
                                              onPressed: () {
                                                Navigator.pop(ctx);
                                                _openAdminConfig(
                                                  initialTab: 3,
                                                  focusGrammarLessonId:
                                                      lesson.id,
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.edit_note_rounded,
                                                size: 16,
                                              ),
                                              label: const Text(
                                                'Admin sửa',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          if (selectedAnswers.isNotEmpty)
                                            Text(
                                              '$correctQuizCount/${effectiveQuiz.length} đúng',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                                color: AppTheme.accentEmerald,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      for (int qi = 0;
                                          qi < effectiveQuiz.length;
                                          qi++) ...[
                                        Text(
                                          'Câu ${qi + 1}: ${effectiveQuiz[qi].prompt}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 7),
                                        for (int oi = 0;
                                            oi <
                                                effectiveQuiz[qi]
                                                    .options
                                                    .length;
                                            oi++)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 6,
                                            ),
                                            child: _buildGrammarOptionTile(
                                              label:
                                                  effectiveQuiz[qi].options[oi],
                                              optionIndex: oi,
                                              selectedIndex:
                                                  selectedAnswers[qi],
                                              correctIndex: effectiveQuiz[qi]
                                                  .correctIndex,
                                              isDark: isDark,
                                              onTap: selectedAnswers
                                                      .containsKey(qi)
                                                  ? null
                                                  : () {
                                                      final ok = oi ==
                                                          effectiveQuiz[qi]
                                                              .correctIndex;
                                                      if (ok) {
                                                        SoundFeedbackService
                                                            .instance
                                                            .playTing();
                                                      } else {
                                                        SoundFeedbackService
                                                            .instance
                                                            .playPop();
                                                      }
                                                      setModalState(() {
                                                        selectedAnswers[qi] =
                                                            oi;
                                                      });
                                                      if (!quizSessionLogged &&
                                                          selectedAnswers
                                                                  .length ==
                                                              effectiveQuiz
                                                                  .length) {
                                                        quizSessionLogged =
                                                            true;
                                                        int finalRight = 0;
                                                        for (final e
                                                            in selectedAnswers
                                                                .entries) {
                                                          if (effectiveQuiz[
                                                                      e.key]
                                                                  .correctIndex ==
                                                              e.value) {
                                                            finalRight += 1;
                                                          }
                                                        }
                                                        widget
                                                            .onCompletePracticeSession(
                                                          mode:
                                                              GermanPracticeMode
                                                                  .quiz,
                                                          totalItems:
                                                              effectiveQuiz
                                                                  .length,
                                                          correctCount:
                                                              finalRight,
                                                          score:
                                                              finalRight * 100,
                                                          topicId: lesson.id,
                                                        );
                                                      }
                                                    },
                                            ),
                                          ),
                                        if (selectedAnswers.containsKey(qi))
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            child: Text(
                                              'Giải thích: ${effectiveQuiz[qi].explanation}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: selectedAnswers[qi] ==
                                                        effectiveQuiz[qi]
                                                            .correctIndex
                                                    ? AppTheme.accentEmerald
                                                    : _kDeRot,
                                              ),
                                            ),
                                          )
                                        else
                                          const SizedBox(height: 8),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                FilledButton.icon(
                                  onPressed: () async {
                                    SoundFeedbackService.instance.playTing();
                                    setModalState(() => completed = !completed);
                                    await widget
                                        .onToggleGrammarCompleted(lesson.id);
                                  },
                                  icon: Icon(
                                    completed
                                        ? Icons.check_circle_rounded
                                        : Icons.check_circle_outline_rounded,
                                    size: 19,
                                  ),
                                  label: Text(
                                    completed
                                        ? 'Đã học xong bài này (chạm để bỏ dấu)'
                                        : 'Đánh dấu đã học xong bài này',
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: completed
                                        ? AppTheme.accentEmerald
                                        : _kDeRot,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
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
          },
        );
      },
    );
  }

  Widget _buildGrammarOptionTile({
    required String label,
    required int optionIndex,
    required int? selectedIndex,
    required int correctIndex,
    required bool isDark,
    required VoidCallback? onTap,
  }) {
    final answered = selectedIndex != null;
    final isCorrect = optionIndex == correctIndex;
    final isPicked = optionIndex == selectedIndex;

    Color bg = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white;
    Color border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.grey.shade300;
    Color fg = isDark ? Colors.white : const Color(0xFF0F172A);

    if (answered) {
      if (isCorrect) {
        bg = AppTheme.accentEmerald.withValues(alpha: 0.15);
        border = AppTheme.accentEmerald;
        fg = AppTheme.accentEmerald;
      } else if (isPicked) {
        bg = _kDeRot.withValues(alpha: 0.14);
        border = _kDeRot;
        fg = _kDeRot;
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: bg,
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
            if (answered && isCorrect)
              const Icon(
                Icons.check_circle_rounded,
                size: 17,
                color: AppTheme.accentEmerald,
              )
            else if (answered && isPicked && !isCorrect)
              const Icon(
                Icons.cancel_rounded,
                size: 17,
                color: _kDeRot,
              ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // MAIN BUILD — GERMAN FLAG SCHWARZ · ROT · GOLD ANIMATED STUDIO
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final totalWords = _allWords.length;
    final masteredCount = widget.progress.masteredCount;
    final dueCount = widget.progress.dueCount(now);
    final grammarDone = widget.progress.completedGrammarIds.length;
    final totalGrammar = _allGrammarLessons.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      children: [
        // 1. HERO HEADER QUỐC KỲ ĐỨC (SCHWARZ · ROT · GOLD) CÓ HIỆU ỨNG ÁNH SÁNG CHUYỂN ĐỘNG
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: _kDeRot,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAnimatedGermanFlagHero(
                  masteredCount: masteredCount,
                  totalWords: totalWords,
                  dueCount: dueCount,
                  grammarDone: grammarDone,
                  totalGrammar: totalGrammar,
                ),
                const SizedBox(height: 12),

                // Bộ lọc đầy đủ 6 trình độ chuẩn Goethe CEFR (Tất cả / A1 / A2 / B1 / B2 / C1 / C2)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _cefrSelectorChip(
                        label: 'Tất cả ($totalWords)',
                        active: _selectedLevel == null,
                        color: _kDeSchwarz,
                        activeTextColor: _kDeGold,
                        isDark: isDark,
                        onTap: () => setState(() {
                          _selectedLevel = null;
                          _selectedTopicId = null;
                          _visibleVocabLimit = _kPageSize;
                        }),
                      ),
                      const SizedBox(width: 7),
                      for (final lvl in GermanCefrLevel.values) ...[
                        _cefrSelectorChip(
                          label: '${lvl.code} (${_wordsForLevel(lvl).length})',
                          active: _selectedLevel == lvl,
                          color: lvl == GermanCefrLevel.c1
                              ? _kDeSchwarz
                              : (lvl == GermanCefrLevel.c2
                                  ? const Color(0xFF7C2D12)
                                  : lvl.color),
                          activeTextColor: (lvl == GermanCefrLevel.c1 ||
                                  lvl == GermanCefrLevel.c2)
                              ? _kDeGold
                              : Colors.white,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _selectedLevel = lvl;
                            _selectedTopicId = null;
                            _visibleVocabLimit = _kPageSize;
                          }),
                        ),
                        const SizedBox(width: 7),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 3 Sub-Tabs chính phong cách Schwarz · Rot · Gold
                Row(
                  children: [
                    _subTabButton(
                      view: _StudySubView.vocab,
                      icon: Icons.menu_book_rounded,
                      label: 'Từ vựng',
                      accentColor: _kDeSchwarz,
                      activeFg: _kDeGold,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 7),
                    _subTabButton(
                      view: _StudySubView.games,
                      icon: Icons.sports_esports_rounded,
                      label: 'Chơi & Test',
                      accentColor: _kDeRot,
                      activeFg: Colors.white,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 7),
                    _subTabButton(
                      view: _StudySubView.grammar,
                      icon: Icons.auto_stories_rounded,
                      label: 'Ngữ pháp',
                      accentColor: _kDeGoldDeep,
                      activeFg: Colors.white,
                      isDark: isDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        if (_subView == _StudySubView.vocab) ...[
          _buildVocabView(isDark, now),
        ] else if (_subView == _StudySubView.games) ...[
          _buildGamesArenaView(isDark),
        ] else ...[
          _buildGrammarCourseView(isDark),
        ],
      ],
    );
  }

  Widget _buildAnimatedGermanFlagHero({
    required int masteredCount,
    required int totalWords,
    required int dueCount,
    required int grammarDone,
    required int totalGrammar,
  }) {
    final ratio =
        totalWords <= 0 ? 0.0 : (masteredCount / totalWords).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AnimatedBuilder(
        animation: _flagAnimCtrl,
        builder: (context, child) {
          final t = _flagAnimCtrl.value;
          final sheenX = -1.3 + (t * 2.6);
          final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi);

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF111317), // Schwarz
                  Color(0xFF3F1215), // Dark Crimson transition
                  Color(0xFFDC2626), // Rot
                  Color(0xFFCA8A04), // Gold
                ],
                stops: [0.0, 0.34, 0.68, 1.0],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Luồng ánh sáng vàng kim lướt chéo mềm mại trên lá cờ Đức
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(sheenX - 0.55, -1.0),
                          end: Alignment(sheenX + 0.55, 1.0),
                          colors: [
                            Colors.transparent,
                            _kDeGold.withValues(alpha: 0.12 + 0.08 * pulse),
                            Colors.white.withValues(alpha: 0.16),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.42, 0.54, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Dải cờ Đức 3 sắc ngang sắc nét trên mép trên
                    _germanTricolorTopRibbon(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
                      child: child,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: _kDeSchwarz.withValues(alpha: 0.45),
                  child: const Icon(
                    Icons.school_rounded,
                    color: _kDeGold,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Flexible(
                            child: Text(
                              'Tiếng Đức · Deutsch Studio',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _germanFlagMiniPill(),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'A1 → C2 · $masteredCount/$totalWords từ thuộc · $dueCount cần ôn · $grammarDone/$totalGrammar ngữ pháp',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.94),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.isAdmin && widget.onSaveAdminConfig != null) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () => _openAdminConfig(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.35),
                      foregroundColor: _kDeGold,
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 19),
                    tooltip: 'Admin chỉnh Game & Câu hỏi',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: Colors.black.withValues(alpha: 0.30),
                valueColor: const AlwaysStoppedAnimation<Color>(_kDeGold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // SUB-VIEW 1: TỪ VỰNG THEO CHỦ ĐỀ A1–C1 + SẮP XẾP + LỌC ĐẦY ĐỦ
  // ===========================================================================

  Widget _buildVocabView(bool isDark, DateTime now) {
    final topics = _visibleTopics;
    final filtered = _filteredAndSortedVocab;
    final displayed = filtered.take(_visibleVocabLimit).toList();
    final activeTopic = _activeTopic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hàng thao tác nhanh: thêm Chủ đề & Từ vựng thủ công (nhiều câu ghép/ví dụ)
        if (widget.onCreateCustomTopic != null ||
            widget.onCreateCustomWord != null) ...[
          Row(
            children: [
              if (widget.onCreateCustomTopic != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openCreateTopicSheet(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isDark ? _kDeGold : const Color(0xFF14161A),
                      side: BorderSide(
                        color: isDark
                            ? _kDeGold.withValues(alpha: 0.45)
                            : const Color(0xFF14161A).withValues(alpha: 0.25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.create_new_folder_rounded, size: 17),
                    label: const Text(
                      'Thêm chủ đề',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              if (widget.onCreateCustomTopic != null &&
                  widget.onCreateCustomWord != null)
                const SizedBox(width: 8),
              if (widget.onCreateCustomWord != null)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _openCreateWordSheet(),
                    style: FilledButton.styleFrom(
                      backgroundColor: _kDeSchwarz,
                      foregroundColor: _kDeGold,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Thêm từ & ví dụ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],

        // Thanh Tìm nhanh & Sắp xếp Chủ đề (nhảy tức thì qua 46+ chủ đề)
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _openTopicPickerSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.white,
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.manage_search_rounded,
                        size: 18,
                        color: _kDeRot,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          activeTopic != null
                              ? 'Chủ đề: ${activeTopic.title}'
                              : 'Tìm nhanh chủ đề (${topics.length})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<_TopicSort>(
              tooltip: 'Sắp xếp chủ đề',
              initialValue: _topicSort,
              onSelected: (next) {
                SoundFeedbackService.instance.playPop();
                setState(() => _topicSort = next);
              },
              itemBuilder: (context) => [
                for (final s in _TopicSort.values)
                  PopupMenuItem<_TopicSort>(
                    value: s,
                    child: Row(
                      children: [
                        Icon(
                          _topicSort == s
                              ? Icons.check_circle_rounded
                              : Icons.swap_vert_rounded,
                          size: 17,
                          color: _topicSort == s
                              ? _kDeRot
                              : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _topicSort == s
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              child: Container(
                height: 39,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: _topicSort != _TopicSort.curriculum
                      ? _kDeSchwarz
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white),
                  border: Border.all(
                    color: _topicSort != _TopicSort.curriculum
                        ? _kDeGold
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.swap_vert_rounded,
                      size: 17,
                      color: _topicSort != _TopicSort.curriculum
                          ? _kDeGold
                          : _kDeRot,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Xếp CĐ',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: _topicSort != _TopicSort.curriculum
                            ? _kDeGold
                            : (isDark
                                ? Colors.grey.shade200
                                : Colors.grey.shade800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Carousel chọn Chủ đề tiếng Đức A1–C2 (46 chủ đề sẵn + Chủ đề thủ công)
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: topics.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              if (idx == 0) {
                final allSelected = _selectedTopicId == null;
                final scopeWords = _wordsForLevel(_selectedLevel);
                final mastered = scopeWords
                    .where((w) => widget.progress.isMastered(w.id))
                    .length;
                return _buildTopicCard(
                  title: 'Tất cả chủ đề',
                  subtitle:
                      _selectedLevel?.goetheBadge ?? 'A1 · A2 · B1 · B2 · C1 · C2',
                  badgeText: _selectedLevel?.code ?? 'A1–C2',
                  badgeColor: _selectedLevel?.color ?? _kDeRot,
                  iconKey: 'star',
                  mastered: mastered,
                  total: scopeWords.length,
                  selected: allSelected,
                  isDark: isDark,
                  onTap: () => setState(() {
                    _selectedTopicId = null;
                    _visibleVocabLimit = _kPageSize;
                  }),
                );
              }
              final topic = topics[idx - 1];
              final tWords = _wordsForTopic(topic.id);
              final mastered = tWords
                  .where((w) => widget.progress.isMastered(w.id))
                  .length;
              return _buildTopicCard(
                title: topic.title,
                subtitle: topic.isCustom
                    ? 'Tự tạo · ${topic.germanSubtitle}'
                    : topic.germanSubtitle,
                badgeText: topic.cefrLevel.code,
                badgeColor: topic.cefrLevel.color,
                iconKey: topic.iconKey,
                mastered: mastered,
                total: tWords.length,
                selected: _selectedTopicId == topic.id,
                isDark: isDark,
                onTap: () => setState(() {
                  _selectedTopicId = topic.id;
                  _visibleVocabLimit = _kPageSize;
                }),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Thanh luyện tập nhanh ngay trên chủ đề đang xem
        DepthCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      activeTopic != null
                          ? '${activeTopic.title} (${activeTopic.germanSubtitle})'
                          : (_selectedLevel != null
                              ? 'Từ vựng ${_selectedLevel!.fullLabel}'
                              : 'Kho từ vựng Tiếng Đức chuẩn Goethe A1–C2'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (activeTopic != null &&
                      ((activeTopic.isCustom &&
                              widget.onUpdateCustomTopic != null) ||
                          (!activeTopic.isCustom && _canAdminEdit)))
                    IconButton(
                      onPressed: () {
                        if (activeTopic.isCustom) {
                          _openCreateTopicSheet(existing: activeTopic);
                        } else {
                          _openEditBuiltInTopic(activeTopic);
                        }
                      },
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                      tooltip: activeTopic.isCustom
                          ? 'Sửa chủ đề thủ công'
                          : 'Admin sửa chủ đề có sẵn',
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                activeTopic?.description ??
                    (_selectedLevel?.description ??
                        '${_allTopics.length} chủ đề · ${_allWords.length} từ vựng đầy đủ A1 → C2 (ưu tiên Công nghệ & Đời sống) kèm thêm thủ công & giọng đọc Đức.'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final mode in GermanPracticeMode.values) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: BouncyTap(
                          onTap: () => _launchPractice(
                            mode,
                            overrideWords: _baseScopedWords,
                            overrideTitle: activeTopic != null
                                ? '${activeTopic.cefrLevel.code} · ${activeTopic.title}'
                                : (_selectedLevel?.fullLabel ??
                                    'Tiếng Đức A1–C2'),
                            overrideTopicId: activeTopic?.id,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: mode.color.withValues(alpha: 0.13),
                              border: Border.all(
                                color: mode.color.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(mode.icon, size: 15, color: mode.color),
                                const SizedBox(width: 5),
                                Text(
                                  mode.shortLabel,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: mode.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Thanh Tìm kiếm cụm chính xác + Nút Sắp xếp từ vựng
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() {
                  _searchQuery = v;
                  _visibleVocabLimit = _kPageSize;
                }),
                decoration: InputDecoration(
                  hintText: 'Tìm từ Đức, nghĩa Việt, A1–C2...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {
                              _searchQuery = '';
                              _visibleVocabLimit = _kPageSize;
                            });
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : Colors.grey.shade300,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<_VocabSort>(
              tooltip: 'Sắp xếp từ vựng',
              initialValue: _vocabSort,
              onSelected: (next) {
                SoundFeedbackService.instance.playPop();
                setState(() {
                  _vocabSort = next;
                  _visibleVocabLimit = _kPageSize;
                });
              },
              itemBuilder: (context) => [
                for (final s in _VocabSort.values)
                  PopupMenuItem<_VocabSort>(
                    value: s,
                    child: Row(
                      children: [
                        Icon(
                          _vocabSort == s
                              ? Icons.check_circle_rounded
                              : Icons.sort_rounded,
                          size: 17,
                          color: _vocabSort == s
                              ? _kDeRot
                              : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _vocabSort == s
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: _vocabSort != _VocabSort.curriculum
                      ? _kDeSchwarz
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white),
                  border: Border.all(
                    color: _vocabSort != _VocabSort.curriculum
                        ? _kDeGold
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sort_rounded,
                      size: 19,
                      color: _vocabSort != _VocabSort.curriculum
                          ? _kDeGold
                          : _kDeRot,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Sắp xếp',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _vocabSort != _VocabSort.curriculum
                            ? _kDeGold
                            : (isDark
                                ? Colors.grey.shade200
                                : Colors.grey.shade800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Thanh Lọc đa tiêu chí (der/die/das, Loại từ, Cần ôn, Chưa học, Đã thuộc, Đánh sao)
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _VocabFilter.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, i) {
              final f = _VocabFilter.values[i];
              final active = _vocabFilter == f;
              Color chipColor = _kDeSchwarz;
              Color activeFg = _kDeGold;
              if (f == _VocabFilter.der) {
                chipColor = const Color(0xFF0284C7);
                activeFg = Colors.white;
              } else if (f == _VocabFilter.die) {
                chipColor = _kDeRot;
                activeFg = Colors.white;
              } else if (f == _VocabFilter.das || f == _VocabFilter.mastered) {
                chipColor = const Color(0xFF10B981);
                activeFg = Colors.white;
              } else if (f == _VocabFilter.starred || f == _VocabFilter.due) {
                chipColor = _kDeGoldDeep;
                activeFg = Colors.white;
              }
              return InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: () => setState(() {
                  _vocabFilter = f;
                  _visibleVocabLimit = _kPageSize;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: active
                        ? chipColor
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.white),
                    border: Border.all(
                      color: active
                          ? chipColor
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.grey.shade300),
                    ),
                  ),
                  child: Text(
                    f.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: active
                          ? activeFg
                          : (isDark
                              ? Colors.grey.shade200
                              : Colors.grey.shade800),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: Text(
                'Hiển thị ${displayed.length} / ${filtered.length} từ · ${_vocabSort.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ),
            if (_vocabFilter != _VocabFilter.all ||
                _vocabSort != _VocabSort.curriculum ||
                _searchQuery.isNotEmpty)
              InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: () {
                  _searchCtrl.clear();
                  setState(() {
                    _searchQuery = '';
                    _vocabFilter = _VocabFilter.all;
                    _vocabSort = _VocabSort.curriculum;
                    _visibleVocabLimit = _kPageSize;
                  });
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    'Đặt lại lọc',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _kDeRot,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        if (displayed.isEmpty)
          DepthCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 38,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Không tìm thấy từ vựng phù hợp bộ lọc hiện tại.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          )
        else ...[
          for (final word in displayed)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _buildVocabCard(word, isDark, now),
            ),
          if (filtered.length > displayed.length)
            OutlinedButton.icon(
              onPressed: () =>
                  setState(() => _visibleVocabLimit += _kPageSize),
              icon: const Icon(Icons.expand_more_rounded),
              label: Text(
                'Xem thêm ${filtered.length - displayed.length} từ nữa',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _kDeRot,
                side: BorderSide(color: _kDeRot.withValues(alpha: 0.4)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildTopicCard({
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required String iconKey,
    required int mastered,
    required int total,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final ratio = total <= 0 ? 0.0 : (mastered / total).clamp(0.0, 1.0);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 174,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected
              ? badgeColor.withValues(alpha: isDark ? 0.22 : 0.11)
              : (isDark ? const Color(0xFF17191E) : Colors.white),
          border: Border.all(
            color: selected
                ? badgeColor
                : (isDark
                    ? Colors.white.withValues(alpha: 0.10)
                    : Colors.grey.shade200),
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                VisualIconBadge(
                  preset: VisualIcons.resolve(
                    iconKey: iconKey,
                    defaultKey: 'study',
                  ),
                  size: 28,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: badgeColor.withValues(alpha: 0.16),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 4,
                      backgroundColor: isDark
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$mastered/$total',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVocabCard(GermanVocabWord word, bool isDark, DateTime now) {
    final accent = word.accentColor;
    final starred = widget.progress.isStarred(word.id);
    final mastered = widget.progress.isMastered(word.id);
    final due = widget.progress.isDue(word.id, now);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openWordDetailSheet(word),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: isDark ? const Color(0xFF17191E) : Colors.white,
          border: Border.all(
            color: mastered
                ? AppTheme.accentEmerald.withValues(alpha: 0.40)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.09)
                    : Colors.grey.shade200),
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(18),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              word.displayWordWithArticle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: accent,
                              ),
                            ),
                          ),
                          if (word.isCustom ||
                              widget.adminConfig.hasWordOverride(word.id)) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                color: _kDeGoldDeep.withValues(alpha: 0.18),
                              ),
                              child: Text(
                                word.isCustom ? 'Tự tạo' : 'Đã sửa',
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: _kDeGoldDeep,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          _cefrBadge(word.cefrLevel),
                          const SizedBox(width: 4),
                          if (mastered)
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: AppTheme.accentEmerald,
                            )
                          else if (due)
                            const Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: _kDeGoldDeep,
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        word.meanings.join(' · '),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (word.grammarForm != null &&
                          word.grammarForm!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${word.phonetic} · ${word.grammarForm}',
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
                      const SizedBox(height: 4),
                      Text(
                        word.explanation,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () =>
                        _speakGerman(word.displayWordWithArticle, rate: 0.92),
                    icon: Icon(
                      Icons.volume_up_rounded,
                      size: 20,
                      color: accent,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Nghe tiếng Đức',
                  ),
                  IconButton(
                    onPressed: () => widget.onToggleWordStar(word.id),
                    icon: Icon(
                      starred ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 20,
                      color: starred ? _kDeGoldDeep : Colors.grey.shade400,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Đánh sao',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // SUB-VIEW 2: ĐẤU TRƯỜNG CHƠI & KIỂM TRA TỪ VỰNG (5 MODES)
  // ===========================================================================

  Widget _buildGamesArenaView(bool isDark) {
    final pool = _resolveGamePool();
    final nounCount = pool.where((w) => w.article != null).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DepthCard(
          accentGlow: _kDeGoldDeep,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: _kDeRot,
                  ),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      'Phạm vi từ vựng kiểm tra',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    '${pool.length} từ · $nounCount danh từ',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _kDeRot,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final scope in _GameDeckScope.values)
                    Builder(
                      builder: (_) {
                        final active = _gameScope == scope;
                        final count = _resolveGamePoolFor(scope).length;
                        return InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => setState(() => _gameScope = scope),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              color: active
                                  ? _kDeSchwarz
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.06)
                                      : Colors.grey.shade100),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  scope.label,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: active
                                        ? _kDeGold
                                        : (isDark
                                            ? Colors.grey.shade200
                                            : Colors.grey.shade800),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    color: active
                                        ? _kDeGold.withValues(alpha: 0.22)
                                        : (isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.09)
                                            : Colors.black
                                                .withValues(alpha: 0.06)),
                                  ),
                                  child: Text(
                                    '$count',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                      color: active
                                          ? _kDeGold
                                          : (isDark
                                              ? Colors.grey.shade300
                                              : Colors.grey.shade700),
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
              ),
              const SizedBox(height: 8),
              Text(
                'Đang chọn: ${_resolveGameDeckTitle()}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Đã thuộc & Cần ôn luôn được giữ nguyên khi ôn — chỉ đổi khi bạn tự thao tác. Mỗi trò chơi tính vòng riêng.',
                style: TextStyle(
                  fontSize: 10.8,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Nút Quản trị Admin chỉnh luật Game & Câu hỏi (chỉ hiện với Admin)
        if (widget.isAdmin && widget.onSaveAdminConfig != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FilledButton.icon(
              onPressed: () => _openAdminConfig(),
              style: FilledButton.styleFrom(
                backgroundColor: _kDeSchwarz,
                foregroundColor: _kDeGold,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.tune_rounded, size: 19),
              label: const Text(
                'Admin tùy chỉnh Trò chơi & Câu hỏi',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],

        // Bộ câu hỏi Thử thách riêng do Admin biên soạn (nếu có)
        if (widget.adminConfig.customQuizQuestions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BouncyTap(
              onTap: () => showAdminCustomQuizRunnerSheet(
                context: context,
                questions: widget.adminConfig.customQuizQuestions,
                onSpeak: _speakGerman,
                onSessionComplete: (total, correct, score) async {
                  await widget.onCompletePracticeSession(
                    mode: GermanPracticeMode.quiz,
                    totalItems: total,
                    correctCount: correct,
                    score: score,
                    topicId: 'admin_custom_quiz',
                  );
                },
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: _kDeSchwarz,
                  border: Border.all(
                    color: _kDeGold.withValues(alpha: 0.70),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: _kDeRot,
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bộ câu hỏi Thử thách của Admin (${widget.adminConfig.customQuizQuestions.length} câu)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: _kDeGold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bộ câu hỏi tuyển chọn riêng theo chủ đề & trình độ — chấm điểm và giải thích ngay!',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const CircleAvatar(
                      radius: 16,
                      backgroundColor: _kDeGold,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 19,
                        color: _kDeSchwarz,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],

        for (final mode in const <GermanPracticeMode>[
          GermanPracticeMode.artikelSprint,
          GermanPracticeMode.fillInBlank,
          GermanPracticeMode.speedMatch,
          GermanPracticeMode.flashcard,
          GermanPracticeMode.typing,
          GermanPracticeMode.quiz,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildGameLaunchCard(mode, isDark),
          ),

        DepthCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 19,
                    color: _kDeGoldDeep,
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Tiến độ thưởng XP hôm nay',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    '$_todayXpSessionCount / ${StudyPracticeSessionModel.kMaxXpSessionsPerDay} phiên (+10 XP)',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.accentEmerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Hoàn thành từ 5 thẻ/câu hỏi trở lên trong mỗi lượt chơi để nhận +10 XP & duy trì chuỗi Streak sống kỷ luật.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              if (widget.sessions.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final s in widget.sessions.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 15,
                          color: s.isEligibleForXp
                              ? AppTheme.accentEmerald
                              : Colors.grey.shade400,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            '${s.modeDisplayName} · ${s.correctCount}/${s.cardsReviewed} đúng',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (s.score > 0)
                          Text(
                            '${s.score} đ',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: _kDeGoldDeep,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _liveModeSubtitle(GermanPracticeMode mode) {
    final cfg = widget.adminConfig;
    switch (mode) {
      case GermanPracticeMode.artikelSprint:
        return '${cfg.artikelRoundCount} câu · ${cfg.artikelHearts} trái tim · ${cfg.artikelPointsPerHit} đ/câu × Combo';
      case GermanPracticeMode.speedMatch:
        return '${cfg.speedMatchSeconds} giây · ${cfg.speedMatchPairsPerRound} cặp/vòng · +${cfg.speedMatchBonusSeconds}s thưởng qua vòng';
      case GermanPracticeMode.flashcard:
        return '${cfg.flashcardBatchSize} thẻ/phiên · Lật thẻ 3D · Lặp lại ngắt quãng SRS';
      case GermanPracticeMode.typing:
        return '${cfg.typingBatchSize} câu/phiên · Phím nhanh ä ö ü ß${cfg.typingRequireArticleDefault ? ' · Bắt buộc mạo từ' : ''}';
      case GermanPracticeMode.quiz:
        return '${cfg.quizBatchSize} câu/phiên · 4 đáp án + Chế độ chỉ nghe (Listening Mode)';
      case GermanPracticeMode.fillInBlank:
        return '${cfg.fillBlankBatchSize} câu/phiên · Đoán từ còn thiếu theo ngữ cảnh câu (4 đáp án hoặc Tự gõ)';
    }
  }

  Widget _buildGameLaunchCard(GermanPracticeMode mode, bool isDark) {
    final best = widget.progress.highScoreFor(mode.key);
    return BouncyTap(
      onTap: () => _launchPractice(mode),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? const Color(0xFF17191E) : Colors.white,
          border: Border.all(color: mode.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: mode.color.withValues(alpha: 0.14),
              child: Icon(mode.icon, color: mode.color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          mode.label,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (best > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: _kDeGoldDeep.withValues(alpha: 0.15),
                          ),
                          child: Text(
                            'Kỷ lục $best đ',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: _kDeGoldDeep,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _liveModeSubtitle(mode),
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color:
                          isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: mode.color,
              child: const Icon(
                Icons.play_arrow_rounded,
                size: 19,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // SUB-VIEW 3: GIÁO TRÌNH NGỮ PHÁP TIẾNG ĐỨC A1 → C1 (24 BÀI) + TÌM / SẮP XẾP / LỌC
  // ===========================================================================

  Widget _buildGrammarCourseView(bool isDark) {
    final allInLevel = _grammarLessonsForLevel(_selectedLevel);
    final completedInScope = allInLevel
        .where((l) => widget.progress.isGrammarCompleted(l.id))
        .length;
    final lessons = _filteredAndSortedGrammar;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DepthCard(
          accentGlow: _kDeGoldDeep,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Lộ trình Ngữ pháp Tiếng Đức A1 → C2',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    '$completedInScope / ${allInLevel.length} bài',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.accentEmerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Trọn bộ ${_allGrammarLessons.length} chuyên đề từ căn bản đến thành thạo C2 kèm bảng chia trực quan, ví dụ phát âm & mini-quiz chấm điểm ngay.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: allInLevel.isEmpty
                      ? 0
                      : (completedInScope / allInLevel.length).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(_kDeGoldDeep),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_canAdminEdit) ...[
          FilledButton.icon(
            onPressed: () => _openGrammarLessonEditor(),
            style: FilledButton.styleFrom(
              backgroundColor: _kDeSchwarz,
              foregroundColor: _kDeGold,
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: Text(
              'Admin thêm bài Ngữ pháp mới (Bài ${_allGrammarLessons.length + 1})',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Tìm kiếm + Sắp xếp Ngữ pháp
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _grammarSearchCtrl,
                onChanged: (v) => setState(() => _grammarSearchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Tìm bài ngữ pháp (Genitiv, Konjunktiv, Passiv...)...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _grammarSearchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _grammarSearchCtrl.clear();
                            setState(() => _grammarSearchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : Colors.grey.shade300,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<_GrammarSort>(
              tooltip: 'Sắp xếp ngữ pháp',
              initialValue: _grammarSort,
              onSelected: (next) {
                SoundFeedbackService.instance.playPop();
                setState(() => _grammarSort = next);
              },
              itemBuilder: (context) => [
                for (final s in _GrammarSort.values)
                  PopupMenuItem<_GrammarSort>(
                    value: s,
                    child: Row(
                      children: [
                        Icon(
                          _grammarSort == s
                              ? Icons.check_circle_rounded
                              : Icons.sort_rounded,
                          size: 17,
                          color: _grammarSort == s
                              ? _kDeRot
                              : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _grammarSort == s
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: _grammarSort != _GrammarSort.orderAsc
                      ? _kDeSchwarz
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white),
                  border: Border.all(
                    color: _grammarSort != _GrammarSort.orderAsc
                        ? _kDeGold
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sort_rounded,
                      size: 19,
                      color: _grammarSort != _GrammarSort.orderAsc
                          ? _kDeGold
                          : _kDeRot,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Sắp xếp',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _grammarSort != _GrammarSort.orderAsc
                            ? _kDeGold
                            : (isDark
                                ? Colors.grey.shade200
                                : Colors.grey.shade800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Chip lọc trạng thái Ngữ pháp (cuộn ngang an toàn trên màn hẹp / cỡ chữ 120%)
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final f in _GrammarStatusFilter.values) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => setState(() => _grammarFilter = f),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              color: _grammarFilter == f
                                  ? _kDeSchwarz
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.06)
                                      : Colors.white),
                              border: Border.all(
                                color: _grammarFilter == f
                                    ? _kDeGold
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.12)
                                        : Colors.grey.shade300),
                              ),
                            ),
                            child: Text(
                              f.label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: _grammarFilter == f
                                    ? _kDeGold
                                    : (isDark
                                        ? Colors.grey.shade200
                                        : Colors.grey.shade800),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${lessons.length} bài',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (lessons.isEmpty)
          DepthCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 36,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Không có bài ngữ pháp nào khớp bộ lọc hiện tại.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          )
        else
          for (final lesson in lessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildGrammarLessonCard(lesson, isDark),
            ),
      ],
    );
  }

  Widget _buildGrammarLessonCard(GermanGrammarLesson lesson, bool isDark) {
    final done = widget.progress.isGrammarCompleted(lesson.id);
    final accent = colorFromHex(lesson.colorHex);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openGrammarLessonSheet(lesson),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? const Color(0xFF17191E) : Colors.white,
          border: Border.all(
            color: done
                ? AppTheme.accentEmerald.withValues(alpha: 0.45)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.10)
                    : Colors.grey.shade200),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VisualIconBadge(
              preset: VisualIcons.resolve(
                iconKey: lesson.iconKey,
                defaultKey: 'study',
              ),
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _cefrBadge(lesson.cefrLevel),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Bài ${lesson.order} · ${lesson.readMinutes} phút · ${widget.adminConfig.quizForLesson(lesson).length} câu hỏi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      if (lesson.isCustom ||
                          widget.adminConfig
                              .hasGrammarLessonOverride(lesson.id)) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: _kDeGoldDeep.withValues(alpha: 0.16),
                          ),
                          child: Text(
                            lesson.isCustom ? 'Tự tạo' : 'Đã sửa',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: _kDeGoldDeep,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      if (done)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 19,
                          color: AppTheme.accentEmerald,
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    lesson.germanTitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lesson.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color:
                          isDark ? Colors.grey.shade300 : Colors.grey.shade700,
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

  // ===========================================================================
  // SMALL HELPER WIDGETS
  // ===========================================================================

  Widget _germanTricolorTopRibbon() {
    return const SizedBox(
      height: 4,
      child: Row(
        children: [
          Expanded(child: ColoredBox(color: _kDeSchwarz)),
          Expanded(child: ColoredBox(color: _kDeRot)),
          Expanded(child: ColoredBox(color: _kDeGold)),
        ],
      ),
    );
  }

  Widget _germanFlagMiniPill() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: const SizedBox(
        width: 22,
        height: 15,
        child: Column(
          children: [
            Expanded(child: ColoredBox(color: _kDeSchwarz)),
            Expanded(child: ColoredBox(color: _kDeRot)),
            Expanded(child: ColoredBox(color: _kDeGold)),
          ],
        ),
      ),
    );
  }

  Widget _cefrBadge(GermanCefrLevel level, {bool showGoethe = false}) {
    final isDarkBadge =
        level == GermanCefrLevel.c1 || level == GermanCefrLevel.c2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: isDarkBadge
            ? (level == GermanCefrLevel.c2
                ? const Color(0xFF7C2D12)
                : _kDeSchwarz.withValues(alpha: 0.90))
            : level.color.withValues(alpha: 0.16),
      ),
      child: Text(
        showGoethe ? level.goetheBadge : level.code,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          color: isDarkBadge ? _kDeGold : level.color,
        ),
      ),
    );
  }

  Widget _cefrSelectorChip({
    required String label,
    required bool active,
    required Color color,
    Color activeTextColor = Colors.white,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          color: active
              ? color
              : (isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.grey.shade100),
          border: active && color == _kDeSchwarz
              ? Border.all(color: _kDeGold.withValues(alpha: 0.70))
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: active
                ? activeTextColor
                : (isDark ? Colors.grey.shade200 : Colors.grey.shade800),
          ),
        ),
      ),
    );
  }

  Widget _subTabButton({
    required _StudySubView view,
    required IconData icon,
    required String label,
    required Color accentColor,
    required Color activeFg,
    required bool isDark,
  }) {
    final active = _subView == view;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _subView = view),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: active
                ? accentColor
                : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade100),
            border: Border.all(
              color: active
                  ? (accentColor == _kDeSchwarz
                      ? _kDeGold.withValues(alpha: 0.75)
                      : accentColor)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active
                    ? activeFg
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: active
                        ? activeFg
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
}
