import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/german_curriculum.dart';
import '../../core/theme/app_theme.dart';
import '../../models/study_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/sound_feedback_service.dart';

/// 6 chế độ Luyện tập & Trò chơi kiểm tra từ vựng tiếng Đức chuyên nghiệp.
enum GermanPracticeMode {
  flashcard(
    key: 'flashcard',
    label: 'Flashcard 3D',
    shortLabel: 'Flashcard',
    subtitle: 'Lật thẻ thông minh · Lặp lại ngắt quãng SRS · Phát âm chuẩn Đức',
    icon: Icons.style_rounded,
    color: Color(0xFF0284C7),
  ),
  artikelSprint(
    key: 'artikel_sprint',
    label: 'Săn Mạo Từ der/die/das',
    shortLabel: 'der/die/das',
    subtitle: 'Game phản xạ giống danh từ · 3 trái tim · Nhân điểm Combo',
    icon: Icons.bolt_rounded,
    color: Color(0xFFE11D48),
  ),
  speedMatch(
    key: 'speed_match',
    label: 'Ghép Cặp Tốc Độ 60s',
    shortLabel: 'Ghép cặp',
    subtitle: 'Ghép nhanh từ tiếng Đức ↔ nghĩa tiếng Việt đua kỷ lục điểm cao',
    icon: Icons.extension_rounded,
    color: Color(0xFF10B981),
  ),
  typing(
    key: 'typing',
    label: 'Xem Nghĩa Gõ Chữ',
    shortLabel: 'Gõ chữ',
    subtitle: 'Luyện chính tả Đức với phím tắt ä ö ü ß & gợi ý theo câu ví dụ',
    icon: Icons.keyboard_rounded,
    color: Color(0xFFD97706),
  ),
  quiz(
    key: 'quiz',
    label: 'Trắc Nghiệm & Nghe',
    shortLabel: 'Trắc nghiệm',
    subtitle: '4 đáp án nhanh + Chế độ chỉ nghe phát âm (Listening Mode)',
    icon: Icons.quiz_rounded,
    color: Color(0xFF0369A1),
  ),
  fillInBlank(
    key: 'fill_blank',
    label: 'Điền Từ Vào Câu',
    shortLabel: 'Điền vào câu',
    subtitle: 'Đọc ngữ cảnh câu tiếng Đức & đoán từ còn thiếu (Chọn 4 đáp án hoặc Tự gõ)',
    icon: Icons.edit_note_rounded,
    color: Color(0xFF7C3AED),
  );

  const GermanPracticeMode({
    required this.key,
    required this.label,
    required this.shortLabel,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String key;
  final String label;
  final String shortLabel;
  final String subtitle;
  final IconData icon;
  final Color color;
}

/// Kết quả chọn & che chỗ trống hợp logic cho một từ vựng từ danh sách câu ví dụ.
class GermanClozeSelection {
  const GermanClozeSelection({
    required this.fullSentence,
    required this.maskedSentence,
    required this.translation,
    required this.expectedToken,
    required this.matchedTargetWord,
    required this.exampleIndex,
    required this.totalExamples,
  });

  final String fullSentence;
  final String maskedSentence;
  final String translation;
  final String expectedToken;
  final bool matchedTargetWord;
  final int exampleIndex;
  final int totalExamples;

  bool get isBlankAtStart => maskedSentence.trimLeft().startsWith('______');
}

const Set<String> _kGrammarHelperWords = <String>{
  'der',
  'die',
  'das',
  'den',
  'dem',
  'des',
  'ein',
  'eine',
  'einen',
  'einem',
  'einer',
  'er',
  'sie',
  'es',
  'wir',
  'ihr',
  'ich',
  'du',
  'hat',
  'ist',
  'war',
  'wird',
  'am',
  'im',
  'zum',
  'zur',
  'mehr',
  'als',
  'sehr',
  'nicht',
};

/// Tách và che đúng chỗ trống cho từ vựng mục tiêu trong 1 câu ví dụ tiếng Đức:
/// - Ưu tiên dấu ngoặc vuông `[từ]` nếu Admin tự chỉ định rõ từ cần điền.
/// - Sau đó khớp chính xác toàn từ (che TẤT CẢ lần xuất hiện để không lộ đáp án).
/// - Sau đó khớp các biến thể trong `grammarForm` (VD: `Haus -> Häuser`, `gehen -> ging`) hoặc gốc chia động từ.
/// - Nếu câu ví dụ KHÔNG hề chứa từ mục tiêu → trả về `matchedTarget: false` (TUYỆT ĐỐI không che nhầm từ khác).
({String full, String masked, String token, bool matchedTarget})
    extractGermanClozeFromSentence(
  GermanVocabWord word,
  String rawSentence,
) {
  final sentence = rawSentence.trim();
  if (sentence.isEmpty) {
    return (
      full: '',
      masked: '______',
      token: word.bareWordWithoutArticle,
      matchedTarget: false,
    );
  }

  // 0. Hỗ trợ Admin tự đánh dấu ngoặc vuông [từ] để chỉ định đích danh vị trí đục lỗ
  final bracketRe = RegExp(r'\[([^\[\]]+)\]');
  final bracketMatch = bracketRe.firstMatch(sentence);
  if (bracketMatch != null) {
    final token = bracketMatch.group(1)!.trim();
    if (token.isNotEmpty) {
      final full = sentence.replaceAllMapped(bracketRe, (m) => m.group(1)!);
      final tokenRe = RegExp(
        '(?<![A-Za-zÄÖÜäöüß])${RegExp.escape(token)}(?![A-Za-zÄÖÜäöüß])',
        caseSensitive: false,
      );
      final masked = full.replaceAll(tokenRe, '______');
      return (full: full, masked: masked, token: token, matchedTarget: true);
    }
  }

  final bare = word.bareWordWithoutArticle
      .replaceAll(RegExp(r'\s*\(.*?\)'), '')
      .trim();

  if (bare.isNotEmpty) {
    // 1. Khớp chính xác toàn từ (VD: Hallo trong "Hallo! Wie geht es dir?") — che MỌI lần xuất hiện
    final exactRe = RegExp(
      '(?<![A-Za-zÄÖÜäöüß])${RegExp.escape(bare)}(?![A-Za-zÄÖÜäöüß])',
      caseSensitive: false,
    );
    final exactMatch = exactRe.firstMatch(sentence);
    if (exactMatch != null) {
      final found = exactMatch.group(0)!;
      final masked = sentence.replaceAll(exactRe, '______');
      return (full: sentence, masked: masked, token: found, matchedTarget: true);
    }

    // 2. Khớp các dạng biến cách / số nhiều / quá khứ liệt kê trong grammarForm
    final rawForm = (word.grammarForm ?? '').trim();
    if (rawForm.isNotEmpty) {
      final tokens = rawForm
          .split(RegExp(r'[·,/;()]+|\s+'))
          .map((t) => t.trim())
          .where(
            (t) =>
                t.length >= 3 &&
                !_kGrammarHelperWords.contains(t.toLowerCase()),
          )
          .toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      for (final form in tokens) {
        final formRe = RegExp(
          '(?<![A-Za-zÄÖÜäöüß])${RegExp.escape(form)}(?![A-Za-zÄÖÜäöüß])',
          caseSensitive: false,
        );
        final formMatch = formRe.firstMatch(sentence);
        if (formMatch != null) {
          final found = formMatch.group(0)!;
          final masked = sentence.replaceAll(formRe, '______');
          return (
            full: sentence,
            masked: masked,
            token: found,
            matchedTarget: true,
          );
        }
      }
    }

    // 3. Khớp theo gốc động từ / tính từ / danh từ khi chia đuôi trong câu
    final firstPart = bare.split(' ').first;
    String stem = firstPart;
    if (stem.length > 4 && stem.toLowerCase().endsWith('en')) {
      stem = stem.substring(0, stem.length - 2);
    } else if (stem.length > 4 && stem.toLowerCase().endsWith('n')) {
      stem = stem.substring(0, stem.length - 1);
    }
    if (stem.length >= 3) {
      final stemRe = RegExp(
        '(?<![A-Za-zÄÖÜäöüß])${RegExp.escape(stem)}[A-Za-zÄÖÜäöüß]*',
        caseSensitive: false,
      );
      final stemMatch = stemRe.firstMatch(sentence);
      if (stemMatch != null) {
        final found = stemMatch.group(0)!;
        final masked = sentence.replaceAll(stemRe, '______');
        return (
          full: sentence,
          masked: masked,
          token: found,
          matchedTarget: true,
        );
      }
    }
  }

  return (
    full: sentence,
    masked: sentence,
    token: bare.isNotEmpty ? bare : word.bareWordWithoutArticle,
    matchedTarget: false,
  );
}

/// Chọn câu ví dụ hợp logic nhất trong `word.examples` cho trò chơi:
/// - Lọc ra tất cả câu ví dụ thực sự chứa từ mục tiêu (hoặc dạng chia của nó).
/// - Ưu tiên câu ví dụ MỚI NHẤT (thường là câu Admin vừa thêm ở cuối danh sách) xuất hiện ngay lượt đầu,
///   sau đó xoay vòng lần lượt sang các câu ví dụ còn lại qua `visitIndex`.
/// - Nếu không có câu nào chứa từ mục tiêu → tạo chỗ trống logic đúng bằng từ mục tiêu (KHÔNG bao giờ che sai từ).
GermanClozeSelection selectLogicalClozeExample(
  GermanVocabWord word, {
  int visitIndex = 0,
}) {
  final examples = word.examples;
  final matchedIndices = <int>[];
  final extractedByIdx =
      <int, ({String full, String masked, String token, bool matchedTarget})>{};

  for (int i = 0; i < examples.length; i++) {
    final res = extractGermanClozeFromSentence(word, examples[i].sentence);
    extractedByIdx[i] = res;
    if (res.matchedTarget) {
      matchedIndices.add(i);
    }
  }

  if (matchedIndices.isNotEmpty) {
    // Đảo thứ tự để câu mới thêm (cuối danh sách) xuất hiện ngay lượt đầu, rồi xoay vòng đều
    final ordered = matchedIndices.reversed.toList();
    final chosenIdx = ordered[visitIndex % ordered.length];
    final ex = examples[chosenIdx];
    final res = extractedByIdx[chosenIdx]!;
    return GermanClozeSelection(
      fullSentence: res.full,
      maskedSentence: res.masked,
      translation: ex.translation,
      expectedToken: res.token,
      matchedTargetWord: true,
      exampleIndex: chosenIdx,
      totalExamples: examples.length,
    );
  }

  // Fallback hợp logic: không che nhầm từ lạ, luôn yêu cầu điền đúng từ mục tiêu
  final target = word.bareWordWithoutArticle
      .replaceAll(RegExp(r'\s*\(.*?\)'), '')
      .trim();
  final safeTarget = target.isNotEmpty ? target : word.bareWordWithoutArticle;
  final fallbackNote = examples.isNotEmpty
      ? '${examples.last.translation} (${examples.last.sentence})'
      : word.primaryMeaning;
  return GermanClozeSelection(
    fullSentence: '${word.displayWordWithArticle} — ${word.primaryMeaning}',
    maskedSentence: '______ (${word.wordType.label})',
    translation: fallbackNote,
    expectedToken: safeTarget,
    matchedTargetWord: false,
    exampleIndex: -1,
    totalExamples: examples.length,
  );
}

/// Mở Đấu trường Luyện tập & Chơi Game kiểm tra từ vựng tiếng Đức.
Future<void> showGermanPracticeSheet({
  required BuildContext context,
  required String deckTitle,
  required List<GermanVocabWord> words,
  required GermanPracticeMode initialMode,
  required GermanStudyProgress progress,
  GermanStudyAdminConfig adminConfig = GermanStudyAdminConfig.defaults,
  List<GermanVocabWord>? allAvailableWords,
  Future<void> Function(GermanVocabWord word, StudyReviewGrade grade)?
      onReviewWord,
  Future<void> Function(GermanVocabWord word, bool isCorrect)?
      onRecordGameAttempt,
  Future<void> Function(String modeKey, Set<String> completedWordIds)?
      onUpdateCycleState,
  Future<void> Function(
    GermanPracticeMode mode,
    int totalItems,
    int correctCount,
    int score,
  )?
      onSessionComplete,
  Future<void> Function(String text, {double rate})? onSpeak,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => GermanPracticeSheet(
      deckTitle: deckTitle,
      words: words,
      initialMode: initialMode,
      progress: progress,
      adminConfig: adminConfig,
      allAvailableWords: allAvailableWords,
      onReviewWord: onReviewWord,
      onRecordGameAttempt: onRecordGameAttempt,
      onUpdateCycleState: onUpdateCycleState,
      onSessionComplete: onSessionComplete,
      onSpeak: onSpeak,
    ),
  );
}

class GermanPracticeSheet extends StatefulWidget {
  const GermanPracticeSheet({
    super.key,
    required this.deckTitle,
    required this.words,
    required this.initialMode,
    required this.progress,
    this.adminConfig = GermanStudyAdminConfig.defaults,
    this.allAvailableWords,
    this.onReviewWord,
    this.onRecordGameAttempt,
    this.onUpdateCycleState,
    this.onSessionComplete,
    this.onSpeak,
  });

  final String deckTitle;
  final List<GermanVocabWord> words;
  final GermanPracticeMode initialMode;
  final GermanStudyProgress progress;
  final GermanStudyAdminConfig adminConfig;
  final List<GermanVocabWord>? allAvailableWords;
  final Future<void> Function(GermanVocabWord word, StudyReviewGrade grade)?
      onReviewWord;
  final Future<void> Function(GermanVocabWord word, bool isCorrect)?
      onRecordGameAttempt;
  final Future<void> Function(String modeKey, Set<String> completedWordIds)?
      onUpdateCycleState;
  final Future<void> Function(
    GermanPracticeMode mode,
    int totalItems,
    int correctCount,
    int score,
  )?
      onSessionComplete;
  final Future<void> Function(String text, {double rate})? onSpeak;

  @override
  State<GermanPracticeSheet> createState() => _GermanPracticeSheetState();
}

class _GermanPracticeSheetState extends State<GermanPracticeSheet>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();
  late GermanPracticeMode _mode;
  late List<GermanVocabWord> _queue;
  late AnimationController _flipCtrl;

  // Trạng thái chung cho các chế độ từng câu
  int _index = 0;
  int _reviewedUniqueCount = 0;
  int _correctCount = 0;
  int _score = 0;
  int _combo = 0;
  int _bestCombo = 0;
  final Set<String> _countedWordIds = <String>{};
  final Set<String> _missedWordIds = <String>{};
  bool _finished = false;
  bool _sessionLogged = false;
  bool _isNewHighScore = false;

  // Mode 1: Flashcard
  bool _isFlipped = false;
  bool _reverseFlashcard = false;

  // Mode 2: Săn mạo từ der/die/das
  int _hearts = 3;
  GermanArticle? _pickedArticle;
  bool _articleAnswered = false;
  bool _articleCorrect = false;

  // Mode 3: Speed Match 60s
  Timer? _matchTimer;
  int _matchSecondsLeft = 60;
  int _matchRound = 0;
  List<GermanVocabWord> _matchLeft = <GermanVocabWord>[];
  List<GermanVocabWord> _matchRight = <GermanVocabWord>[];
  String? _selectedLeftId;
  String? _selectedRightId;
  final Set<String> _matchedRoundIds = <String>{};
  String? _wrongFlashLeftId;
  String? _wrongFlashRightId;
  int _matchTotalPairsCleared = 0;
  int _matchTotalAttempts = 0;

  // Mode 4: Typing
  final TextEditingController _typingCtrl = TextEditingController();
  final FocusNode _typingFocus = FocusNode();
  bool _requireArticle = false;
  bool _typingSubmitted = false;
  bool _typingCorrect = false;
  int _hintChars = 0;
  GermanClozeSelection? _typingCloze;

  // Mode 5: Quiz & Listening
  bool _listeningOnly = false;
  List<GermanVocabWord> _quizOptions = <GermanVocabWord>[];
  int? _quizSelectedIdx;
  bool _quizAnswered = false;
  StudyExampleSentence? _quizExample;

  // Mode 6: Điền từ vào câu (Cloze Sentence — 4 đáp án hoặc Tự gõ)
  bool _fillBlankTypingMode = false;
  String _fillBlankMaskedSentence = '';
  String _fillBlankFullSentence = '';
  String _fillBlankTranslation = '';
  String _fillBlankExpectedToken = '';
  int _fillBlankExampleIndex = -1;
  int _fillBlankTotalExamples = 0;
  List<String> _fillBlankOptions = <String>[];
  int? _fillBlankSelectedIdx;
  bool _fillBlankAnswered = false;
  bool _fillBlankCorrect = false;
  int _fillBlankHintChars = 0;
  final TextEditingController _fillBlankCtrl = TextEditingController();

  // Xoay vòng câu ví dụ (ưu tiên ví dụ mới nhất Admin vừa thêm xuất hiện ngay lượt đầu)
  final Map<String, int> _exampleCursorByWord = <String, int>{};

  int _nextExampleCursor(String wordId) {
    final cur = _exampleCursorByWord[wordId] ?? 0;
    _exampleCursorByWord[wordId] = cur + 1;
    return cur;
  }

  StudyExampleSentence? _pickRotatingExample(GermanVocabWord word) {
    if (word.examples.isEmpty) return null;
    final cursor = _nextExampleCursor('${word.id}_ex');
    // Ưu tiên câu mới nhất ở cuối danh sách trước rồi xoay vòng đều
    final reversedIdx = word.examples.length - 1 - (cursor % word.examples.length);
    return word.examples[reversedIdx];
  }

  // Theo dõi vòng chơi không lặp từ đã làm đúng (mỗi chế độ tính vòng độc lập)
  late final Map<String, Set<String>> _cycleByMode;
  final Map<String, GermanWordProgress> _localWordProgress =
      <String, GermanWordProgress>{};
  bool _artikelSupplemented = false;

  GermanWordProgress _progressForWord(String wordId) =>
      _localWordProgress[wordId] ?? widget.progress.progressFor(wordId);

  GermanStudyAdminConfig get _cfg => widget.adminConfig;

  List<GermanVocabWord> get _wordPool =>
      widget.allAvailableWords ?? GermanCurriculum.words;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _requireArticle = _cfg.typingRequireArticleDefault;
    _cycleByMode = <String, Set<String>>{
      for (final e in widget.progress.completedCycleByMode.entries)
        e.key: Set<String>.from(e.value),
    };
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _startSession();
  }

  @override
  void dispose() {
    _matchTimer?.cancel();
    _flipCtrl.dispose();
    _typingCtrl.dispose();
    _typingFocus.dispose();
    _fillBlankCtrl.dispose();
    super.dispose();
  }

  /// Lọc chỉ các từ CHƯA làm đúng trong vòng chơi hiện tại của `mode`.
  /// Nếu đã hoàn thành sạch 100% phạm vi thì tự reset vòng cho đúng phạm vi đó để bắt đầu vòng mới.
  List<GermanVocabWord> _selectUnseenCycleWords(
    GermanPracticeMode mode,
    List<GermanVocabWord> pool, {
    bool bypassCycle = false,
  }) {
    if (bypassCycle || pool.isEmpty) return List<GermanVocabWord>.from(pool);
    final passed = _cycleByMode.putIfAbsent(mode.key, () => <String>{});
    final unseen = pool.where((w) => !passed.contains(w.id)).toList();
    if (unseen.isNotEmpty) return unseen;

    // Đã làm đúng sạch 100% từ trong phạm vi → đặt lại vòng cho phạm vi này
    for (final w in pool) {
      passed.remove(w.id);
    }
    widget.onUpdateCycleState?.call(mode.key, Set<String>.from(passed));
    return List<GermanVocabWord>.from(pool);
  }

  /// Danh sách toàn bộ từ hợp lệ trong phạm vi hiện tại cho `mode`.
  List<GermanVocabWord> _eligibleScopePool(GermanPracticeMode mode) {
    final source = List<GermanVocabWord>.from(widget.words);
    if (mode == GermanPracticeMode.artikelSprint) {
      final scopeNouns = source.where((w) => w.article != null).toList();
      if (scopeNouns.length >= _cfg.artikelRoundCount) return scopeNouns;
      // Nếu chủ đề đang chọn có ít hơn `artikelRoundCount` danh từ (VD: 4 danh từ),
      // tự động bổ sung danh từ cùng trình độ CEFR (hoặc toàn bộ kho) để luôn đủ ván đầy đặn!
      final preferredLevel =
          source.isNotEmpty ? source.first.cefrLevel : null;
      final seen = scopeNouns.map((w) => w.id).toSet();
      final combined = <GermanVocabWord>[...scopeNouns];
      for (final w in _wordPool) {
        if (w.article != null &&
            seen.add(w.id) &&
            (preferredLevel == null || w.cefrLevel == preferredLevel)) {
          combined.add(w);
        }
      }
      if (combined.length < _cfg.artikelRoundCount) {
        for (final w in _wordPool) {
          if (w.article != null && seen.add(w.id)) {
            combined.add(w);
          }
        }
      }
      return combined;
    }
    if (mode == GermanPracticeMode.fillInBlank) {
      final withExamples = source.where((w) => w.examples.isNotEmpty).toList();
      if (withExamples.isNotEmpty) return withExamples;
      return _wordPool.where((w) => w.examples.isNotEmpty).toList();
    }
    return source;
  }

  int _remainingUnseenCount(GermanPracticeMode mode) {
    final eligible = _eligibleScopePool(mode);
    final passed = _cycleByMode[mode.key] ?? const <String>{};
    return eligible.where((w) => !passed.contains(w.id)).length;
  }

  int _batchSizeForMode(GermanPracticeMode mode) {
    switch (mode) {
      case GermanPracticeMode.artikelSprint:
        return _cfg.artikelRoundCount;
      case GermanPracticeMode.speedMatch:
        return _cfg.speedMatchPairsPerRound * 5;
      case GermanPracticeMode.flashcard:
        return _cfg.flashcardBatchSize;
      case GermanPracticeMode.typing:
        return _cfg.typingBatchSize;
      case GermanPracticeMode.quiz:
        return _cfg.quizBatchSize;
      case GermanPracticeMode.fillInBlank:
        return _cfg.fillBlankBatchSize;
    }
  }

  List<GermanVocabWord> _buildDeckForMode(
    GermanPracticeMode mode, {
    List<GermanVocabWord>? overrideWords,
  }) {
    _artikelSupplemented = false;
    final isManualReview = overrideWords != null;
    final source = List<GermanVocabWord>.from(overrideWords ?? widget.words);

    if (mode == GermanPracticeMode.artikelSprint) {
      final scopeNouns = source.where((w) => w.article != null).toList();
      final unseenPrimary = _selectUnseenCycleWords(
        mode,
        scopeNouns,
        bypassCycle: isManualReview,
      )..shuffle(_rng);

      final result = <GermanVocabWord>[...unseenPrimary];
      final seenIds = result.map((w) => w.id).toSet();

      if (!isManualReview && result.length < _cfg.artikelRoundCount) {
        final preferredLevel =
            source.isNotEmpty ? source.first.cefrLevel : null;
        final sameLevelExtras = _wordPool
            .where(
              (w) =>
                  w.article != null &&
                  !seenIds.contains(w.id) &&
                  (preferredLevel == null || w.cefrLevel == preferredLevel),
            )
            .toList();
        final unseenExtras = _selectUnseenCycleWords(mode, sameLevelExtras)
          ..shuffle(_rng);
        for (final w in unseenExtras) {
          if (result.length >= _cfg.artikelRoundCount) break;
          if (seenIds.add(w.id)) {
            result.add(w);
            _artikelSupplemented = true;
          }
        }
        if (result.length < _cfg.artikelRoundCount) {
          final allExtras = _wordPool
              .where((w) => w.article != null && !seenIds.contains(w.id))
              .toList();
          final unseenAll = _selectUnseenCycleWords(mode, allExtras)
            ..shuffle(_rng);
          for (final w in unseenAll) {
            if (result.length >= _cfg.artikelRoundCount) break;
            if (seenIds.add(w.id)) {
              result.add(w);
              _artikelSupplemented = true;
            }
          }
        }
      }
      return result.take(_cfg.artikelRoundCount).toList();
    }

    if (mode == GermanPracticeMode.speedMatch) {
      final pairsPerRound = _cfg.speedMatchPairsPerRound;
      final unseen = _selectUnseenCycleWords(
        mode,
        source,
        bypassCycle: isManualReview,
      )..shuffle(_rng);
      if (unseen.length < pairsPerRound) {
        final seenIds = unseen.map((w) => w.id).toSet();
        final extras = _wordPool
            .where((w) => !seenIds.contains(w.id))
            .toList()
          ..shuffle(_rng);
        unseen.addAll(extras.take(pairsPerRound - unseen.length));
      }
      return unseen.take(pairsPerRound * 5).toList();
    }

    if (mode == GermanPracticeMode.fillInBlank) {
      final candidates = source.where((w) => w.examples.isNotEmpty).toList();
      final effective = candidates.isNotEmpty
          ? candidates
          : _wordPool.where((w) => w.examples.isNotEmpty).toList();
      final unseen = _selectUnseenCycleWords(
        mode,
        effective,
        bypassCycle: isManualReview,
      )..shuffle(_rng);
      return unseen.take(_cfg.fillBlankBatchSize).toList();
    }

    // Ưu tiên từ chưa làm đúng trong vòng hiện tại, ưu tiên từ đến hạn SRS trước rồi trộn đều
    final unseen = _selectUnseenCycleWords(
      mode,
      source,
      bypassCycle: isManualReview,
    );
    final now = DateTime.now();
    final due = <GermanVocabWord>[];
    final rest = <GermanVocabWord>[];
    for (final w in unseen) {
      if (widget.progress.isDue(w.id, now)) {
        due.add(w);
      } else {
        rest.add(w);
      }
    }
    due.shuffle(_rng);
    rest.shuffle(_rng);
    final combined = <GermanVocabWord>[...due, ...rest];
    if (mode == GermanPracticeMode.quiz) {
      return combined.take(_cfg.quizBatchSize).toList();
    }
    if (mode == GermanPracticeMode.typing) {
      return combined.take(_cfg.typingBatchSize).toList();
    }
    return combined.take(_cfg.flashcardBatchSize).toList();
  }

  void _startSession({List<GermanVocabWord>? onlyWords}) {
    _matchTimer?.cancel();
    _queue = _buildDeckForMode(_mode, overrideWords: onlyWords);
    _index = 0;
    _reviewedUniqueCount = 0;
    _correctCount = 0;
    _score = 0;
    _combo = 0;
    _bestCombo = 0;
    _countedWordIds.clear();
    _missedWordIds.clear();
    _finished = _queue.isEmpty;
    _sessionLogged = false;
    _isNewHighScore = false;

    _isFlipped = false;
    _flipCtrl.value = 0;

    _hearts = _cfg.artikelHearts;
    _pickedArticle = null;
    _articleAnswered = false;
    _articleCorrect = false;

    _typingCtrl.clear();
    _typingSubmitted = false;
    _typingCorrect = false;
    _hintChars = 0;
    _typingCloze = null;

    _quizSelectedIdx = null;
    _quizAnswered = false;
    _quizOptions = <GermanVocabWord>[];
    _quizExample = null;

    _fillBlankCtrl.clear();
    _fillBlankSelectedIdx = null;
    _fillBlankAnswered = false;
    _fillBlankCorrect = false;
    _fillBlankHintChars = 0;
    _fillBlankExampleIndex = -1;
    _fillBlankTotalExamples = 0;
    _fillBlankOptions = <String>[];

    if (_mode == GermanPracticeMode.speedMatch) {
      _matchSecondsLeft = _cfg.speedMatchSeconds;
      _matchRound = 0;
      _matchTotalPairsCleared = 0;
      _matchTotalAttempts = 0;
      _setupMatchRound();
      _startMatchTimer();
    } else if (_mode == GermanPracticeMode.typing && _queue.isNotEmpty) {
      _prepareTypingQuestion();
    } else if (_mode == GermanPracticeMode.quiz && _queue.isNotEmpty) {
      _prepareQuizQuestion();
    } else if (_mode == GermanPracticeMode.fillInBlank && _queue.isNotEmpty) {
      _prepareFillBlankQuestion();
    }
  }

  void _switchMode(GermanPracticeMode nextMode) {
    if (_mode == nextMode) return;
    setState(() {
      _mode = nextMode;
      _startSession();
    });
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

  void _recordResult(
    GermanVocabWord word,
    bool ok, {
    StudyReviewGrade? manualGrade,
  }) {
    if (_countedWordIds.add(word.id)) {
      _reviewedUniqueCount += 1;
      if (ok) {
        _correctCount += 1;
      } else {
        _missedWordIds.add(word.id);
      }
    } else if (!ok) {
      _missedWordIds.add(word.id);
    }

    if (ok) {
      _combo += 1;
      if (_combo > _bestCombo) _bestCombo = _combo;
      final multiplier = _combo >= 6 ? 3 : (_combo >= 3 ? 2 : 1);
      final basePts = _mode == GermanPracticeMode.artikelSprint
          ? _cfg.artikelPointsPerHit
          : 100;
      _score += basePts * multiplier;

      // Ghi nhận từ đã làm ĐÚNG vào vòng riêng của chế độ hiện tại để KHÔNG lặp lại tới khi xong cả vòng
      final modeSet = _cycleByMode.putIfAbsent(_mode.key, () => <String>{});
      if (modeSet.add(word.id)) {
        widget.onUpdateCycleState?.call(_mode.key, Set<String>.from(modeSet));
      }
    } else {
      _combo = 0;
      // Từ làm SAI bị bỏ khỏi danh sách đã qua để có thể xuất hiện lại cho tới khi làm đúng
      final modeSet = _cycleByMode[_mode.key];
      if (modeSet != null && modeSet.remove(word.id)) {
        widget.onUpdateCycleState?.call(_mode.key, Set<String>.from(modeSet));
      }
    }

    final now = DateTime.now();
    if (manualGrade != null) {
      // Chỉ thay đổi trạng thái Đã thuộc / Cần ôn khi người dùng chủ động thao tác thủ công!
      _localWordProgress[word.id] = _progressForWord(word.id).applyGrade(
        manualGrade,
        now,
      );
      widget.onReviewWord?.call(word, manualGrade);
    } else {
      // Các trò chơi chỉ ghi nhận lượt luyện, TUYỆT ĐỐI giữ nguyên trạng thái Đã thuộc & Cần ôn!
      _localWordProgress[word.id] = _progressForWord(word.id).recordGameAttempt(
        isCorrect: ok,
        now: now,
      );
      widget.onRecordGameAttempt?.call(word, ok);
    }
  }

  Future<void> _finishSession() async {
    _matchTimer?.cancel();
    if (_finished) return;
    final prevHigh = widget.progress.highScoreFor(_mode.key);
    final totalItems = _mode == GermanPracticeMode.speedMatch
        ? _matchTotalPairsCleared
        : _reviewedUniqueCount;
    final finalCorrect = _mode == GermanPracticeMode.speedMatch
        ? _matchTotalPairsCleared
        : _correctCount;

    setState(() {
      _finished = true;
      _isNewHighScore = _score > 0 && _score > prevHigh;
    });
    SoundFeedbackService.instance.playTing();
    if (!_sessionLogged && totalItems > 0) {
      _sessionLogged = true;
      await widget.onSessionComplete?.call(
        _mode,
        totalItems,
        finalCorrect,
        _score,
      );
    }
  }

  // ===========================================================================
  // MODE 1: FLASHCARD 3D + SRS
  // ===========================================================================

  void _toggleFlip() {
    SoundFeedbackService.instance.playPop();
    setState(() {
      _isFlipped = !_isFlipped;
      if (_isFlipped) {
        _flipCtrl.forward();
      } else {
        _flipCtrl.reverse();
      }
    });
  }

  void _gradeFlashcard(StudyReviewGrade grade) {
    if (_index >= _queue.length) return;
    final card = _queue[_index];
    final ok = grade != StudyReviewGrade.again;
    if (ok) {
      SoundFeedbackService.instance.playTing();
    } else {
      SoundFeedbackService.instance.playPop();
    }
    _recordResult(card, ok, manualGrade: grade);

    // Chưa nhớ → đẩy lại về cuối hàng đợi để ôn trong phiên (tối đa 1 lần lặp lại)
    if (grade == StudyReviewGrade.again &&
        _queue.where((w) => w.id == card.id).length < 2) {
      _queue.add(card);
    }

    if (_index + 1 >= _queue.length) {
      _finishSession();
    } else {
      setState(() {
        _index += 1;
        _isFlipped = false;
        _flipCtrl.value = 0;
      });
    }
  }

  /// Chuyển sang thẻ Flashcard tiếp theo nhưng GIỮ NGUYÊN trạng thái Đã thuộc / Cần ôn hiện có.
  void _advanceFlashcardKeepStatus() {
    if (_index >= _queue.length) return;
    final card = _queue[_index];
    SoundFeedbackService.instance.playTing();
    _recordResult(card, true);
    if (_index + 1 >= _queue.length) {
      _finishSession();
    } else {
      setState(() {
        _index += 1;
        _isFlipped = false;
        _flipCtrl.value = 0;
      });
    }
  }

  // ===========================================================================
  // MODE 2: SĂN MẠO TỪ DER / DIE / DAS (ARTIKEL-SPRINT)
  // ===========================================================================

  void _pickArticleAnswer(GermanArticle picked) {
    if (_articleAnswered || _index >= _queue.length) return;
    final card = _queue[_index];
    final ok = card.article == picked;
    if (ok) {
      SoundFeedbackService.instance.playTing();
    } else {
      SoundFeedbackService.instance.playPop();
    }
    _recordResult(card, ok);
    _speakGerman(card.displayWordWithArticle);

    setState(() {
      _pickedArticle = picked;
      _articleAnswered = true;
      _articleCorrect = ok;
      if (!ok) _hearts = (_hearts - 1).clamp(0, _cfg.artikelHearts);
    });
  }

  void _nextArtikelCard() {
    if (_hearts <= 0 || _index + 1 >= _queue.length) {
      _finishSession();
      return;
    }
    setState(() {
      _index += 1;
      _pickedArticle = null;
      _articleAnswered = false;
      _articleCorrect = false;
    });
  }

  // ===========================================================================
  // MODE 3: GHÉP CẶP TỐC ĐỘ 60S (SPEED MATCH)
  // ===========================================================================

  void _startMatchTimer() {
    _matchTimer?.cancel();
    _matchTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _finished || _mode != GermanPracticeMode.speedMatch) {
        timer.cancel();
        return;
      }
      if (_matchSecondsLeft <= 1) {
        timer.cancel();
        setState(() => _matchSecondsLeft = 0);
        _finishSession();
      } else {
        setState(() => _matchSecondsLeft -= 1);
      }
    });
  }

  void _setupMatchRound() {
    final pairsPerRound = _cfg.speedMatchPairsPerRound;
    final start = _matchRound * pairsPerRound;
    if (start >= _queue.length) {
      _finishSession();
      return;
    }
    final slice = _queue.skip(start).take(pairsPerRound).toList();
    _matchLeft = List<GermanVocabWord>.from(slice);
    _matchRight = List<GermanVocabWord>.from(slice)..shuffle(_rng);
    _selectedLeftId = null;
    _selectedRightId = null;
    _matchedRoundIds.clear();
    _wrongFlashLeftId = null;
    _wrongFlashRightId = null;
  }

  void _tapMatchCard({String? leftId, String? rightId}) {
    if (_finished) return;
    if (leftId != null) {
      if (_matchedRoundIds.contains(leftId)) return;
      final word = _matchLeft.firstWhere((w) => w.id == leftId);
      _speakGerman(word.displayWordWithArticle);
      setState(() {
        _selectedLeftId = _selectedLeftId == leftId ? null : leftId;
        _wrongFlashLeftId = null;
        _wrongFlashRightId = null;
      });
    } else if (rightId != null) {
      if (_matchedRoundIds.contains(rightId)) return;
      setState(() {
        _selectedRightId = _selectedRightId == rightId ? null : rightId;
        _wrongFlashLeftId = null;
        _wrongFlashRightId = null;
      });
    }

    if (_selectedLeftId != null && _selectedRightId != null) {
      final lId = _selectedLeftId!;
      final rId = _selectedRightId!;
      _matchTotalAttempts += 1;

      if (lId == rId) {
        SoundFeedbackService.instance.playTing();
        final matchedWord = _matchLeft.firstWhere((w) => w.id == lId);
        _recordResult(matchedWord, true);
        setState(() {
          _matchedRoundIds.add(lId);
          _matchTotalPairsCleared += 1;
          _selectedLeftId = null;
          _selectedRightId = null;
        });

        // Hết vòng hiện tại → mở vòng kế tiếp + thưởng giây theo cấu hình Admin!
        if (_matchedRoundIds.length >= _matchLeft.length) {
          final nextRound = _matchRound + 1;
          if (nextRound * _cfg.speedMatchPairsPerRound >= _queue.length) {
            // Bonus điểm thời gian còn thừa!
            _score += _matchSecondsLeft * 10;
            _finishSession();
          } else {
            setState(() {
              _matchRound = nextRound;
              _matchSecondsLeft =
                  (_matchSecondsLeft + _cfg.speedMatchBonusSeconds)
                      .clamp(1, 240);
              _setupMatchRound();
            });
          }
        }
      } else {
        SoundFeedbackService.instance.playPop();
        final missedWord = _matchLeft.firstWhere((w) => w.id == lId);
        _recordResult(missedWord, false);
        setState(() {
          _wrongFlashLeftId = lId;
          _wrongFlashRightId = rId;
          _selectedLeftId = null;
          _selectedRightId = null;
        });
      }
    }
  }

  // ===========================================================================
  // MODE 4: XEM NGHĨA GÕ CHỮ (TYPING CHALLENGE)
  // ===========================================================================

  void _insertGermanChar(String ch) {
    final text = _typingCtrl.text;
    final sel = _typingCtrl.selection;
    final start = sel.isValid && sel.start >= 0 ? sel.start : text.length;
    final end = sel.isValid && sel.end >= 0 ? sel.end : text.length;
    _typingCtrl.value = TextEditingValue(
      text: text.replaceRange(start, end, ch),
      selection: TextSelection.collapsed(offset: start + ch.length),
    );
    _typingFocus.requestFocus();
  }

  void _submitTyping() {
    if (_typingSubmitted || _index >= _queue.length) return;
    final card = _queue[_index];
    final ok = card.matchesTypedAnswer(
      _typingCtrl.text,
      requireArticle: _requireArticle,
    );
    if (ok) {
      SoundFeedbackService.instance.playTing();
    } else {
      SoundFeedbackService.instance.playPop();
    }
    _recordResult(card, ok);
    _speakGerman(card.displayWordWithArticle);

    setState(() {
      _typingSubmitted = true;
      _typingCorrect = ok;
    });
  }

  void _prepareTypingQuestion() {
    if (_index >= _queue.length) return;
    final card = _queue[_index];
    final cursor = _nextExampleCursor('${card.id}_typing');
    final sel = selectLogicalClozeExample(card, visitIndex: cursor);
    _typingCloze = sel.matchedTargetWord ? sel : null;
  }

  void _nextTypingCard() {
    if (_index + 1 >= _queue.length) {
      _finishSession();
      return;
    }
    setState(() {
      _index += 1;
      _typingCtrl.clear();
      _typingSubmitted = false;
      _typingCorrect = false;
      _hintChars = 0;
      _prepareTypingQuestion();
    });
    _typingFocus.requestFocus();
  }

  String _buildTypingHint(GermanVocabWord card) {
    final target = _requireArticle && card.article != null
        ? card.displayWordWithArticle
        : card.bareWordWithoutArticle;
    if (_hintChars <= 0) return '';
    final reveal = _hintChars.clamp(1, target.length);
    final shown = target.substring(0, reveal);
    final hidden = target
        .substring(reveal)
        .split('')
        .map((c) => c == ' ' ? '  ' : ' _')
        .join();
    return '$shown$hidden';
  }

  // ===========================================================================
  // MODE 5: TRẮC NGHIỆM & NGHE ĐỌC (QUIZ + LISTENING MODE)
  // ===========================================================================

  void _prepareQuizQuestion() {
    if (_index >= _queue.length) return;
    final current = _queue[_index];
    _quizExample = _pickRotatingExample(current);
    final distractors = _wordPool
        .where(
          (w) =>
              w.id != current.id &&
              w.primaryMeaning.toLowerCase() !=
                  current.primaryMeaning.toLowerCase(),
        )
        .toList()
      ..shuffle(_rng);

    // Ưu tiên đáp án nhiễu cùng trình độ & cùng loại từ cho thử thách thật sự
    final sameType = distractors
        .where((w) => w.wordType == current.wordType)
        .take(3)
        .toList();
    final pool = <GermanVocabWord>[...sameType];
    for (final w in distractors) {
      if (pool.length >= 3) break;
      if (!pool.any((e) => e.id == w.id)) pool.add(w);
    }

    _quizOptions = <GermanVocabWord>[current, ...pool.take(3)]..shuffle(_rng);
    _quizSelectedIdx = null;
    _quizAnswered = false;

    if (_listeningOnly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _speakGerman(current.displayWordWithArticle);
      });
    }
  }

  void _selectQuizOption(int optionIndex) {
    if (_quizAnswered || _index >= _queue.length) return;
    final current = _queue[_index];
    final picked = _quizOptions[optionIndex];
    final ok = picked.id == current.id;
    if (ok) {
      SoundFeedbackService.instance.playTing();
    } else {
      SoundFeedbackService.instance.playPop();
    }
    _recordResult(current, ok);
    _speakGerman(current.displayWordWithArticle);

    setState(() {
      _quizSelectedIdx = optionIndex;
      _quizAnswered = true;
    });
  }

  void _nextQuizQuestion() {
    if (_index + 1 >= _queue.length) {
      _finishSession();
      return;
    }
    setState(() {
      _index += 1;
      _prepareQuizQuestion();
    });
  }

  // ===========================================================================
  // MODE 6: ĐIỀN TỪ VÀO CÂU (CLOZE SENTENCE — CHỌN 4 ĐÁP ÁN HOẶC TỰ GÕ)
  // ===========================================================================

  String _matchCaseForOption(String label, {required bool capitalizeStart}) {
    final trimmed = label.trim();
    if (!capitalizeStart || trimmed.isEmpty) return trimmed;
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  void _prepareFillBlankQuestion() {
    if (_index >= _queue.length) return;
    final current = _queue[_index];
    final cursor = _nextExampleCursor('${current.id}_cloze');
    final selection = selectLogicalClozeExample(current, visitIndex: cursor);

    _fillBlankFullSentence = selection.fullSentence;
    _fillBlankTranslation = selection.translation;
    _fillBlankMaskedSentence = selection.maskedSentence;
    _fillBlankExpectedToken = selection.expectedToken;
    _fillBlankExampleIndex = selection.exampleIndex;
    _fillBlankTotalExamples = selection.totalExamples;

    final capitalizeStart = selection.isBlankAtStart &&
        _fillBlankExpectedToken.isNotEmpty &&
        _fillBlankExpectedToken[0] == _fillBlankExpectedToken[0].toUpperCase();

    // Tạo 3 đáp án nhiễu cùng loại từ & cùng trình độ CEFR (khớp kiểu viết hoa đầu câu để không lộ đáp án)
    final expectedLower = _fillBlankExpectedToken.toLowerCase();
    final distractorWords = _wordPool
        .where(
          (w) =>
              w.id != current.id &&
              w.bareWordWithoutArticle.toLowerCase() != expectedLower,
        )
        .toList()
      ..shuffle(_rng);

    final pickedTexts = <String>[];
    final seenLower = <String>{expectedLower};
    void addCandidates(Iterable<GermanVocabWord> source) {
      for (final w in source) {
        if (pickedTexts.length >= 3) break;
        final rawLabel = w.bareWordWithoutArticle
            .replaceAll(RegExp(r'\s*\(.*?\)'), '')
            .trim();
        if (rawLabel.isEmpty) continue;
        final label = _matchCaseForOption(
          rawLabel,
          capitalizeStart: capitalizeStart,
        );
        final lower = label.toLowerCase();
        if (seenLower.add(lower)) {
          pickedTexts.add(label);
        }
      }
    }

    addCandidates(
      distractorWords.where(
        (w) =>
            w.wordType == current.wordType &&
            w.cefrLevel == current.cefrLevel,
      ),
    );
    addCandidates(distractorWords.where((w) => w.wordType == current.wordType));
    addCandidates(distractorWords);

    _fillBlankOptions = <String>[_fillBlankExpectedToken, ...pickedTexts]
      ..shuffle(_rng);
    _fillBlankSelectedIdx = null;
    _fillBlankAnswered = false;
    _fillBlankCorrect = false;
    _fillBlankHintChars = 0;
    _fillBlankCtrl.clear();
  }

  void _selectFillBlankOption(int optionIdx) {
    if (_fillBlankAnswered || _index >= _queue.length) return;
    final current = _queue[_index];
    final picked = _fillBlankOptions[optionIdx];
    final ok = picked.toLowerCase() == _fillBlankExpectedToken.toLowerCase();
    if (ok) {
      SoundFeedbackService.instance.playTing();
    } else {
      SoundFeedbackService.instance.playPop();
    }
    _recordResult(current, ok);
    _speakGerman(_fillBlankFullSentence);
    setState(() {
      _fillBlankSelectedIdx = optionIdx;
      _fillBlankAnswered = true;
      _fillBlankCorrect = ok;
    });
  }

  void _submitFillBlankTyping() {
    if (_fillBlankAnswered || _index >= _queue.length) return;
    final current = _queue[_index];
    final typed = _fillBlankCtrl.text
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .toLowerCase();
    if (typed.isEmpty) return;

    final expectedToken = _fillBlankExpectedToken.trim().toLowerCase();
    final ok = typed == expectedToken ||
        current.matchesTypedAnswer(typed, requireArticle: false);
    if (ok) {
      SoundFeedbackService.instance.playTing();
    } else {
      SoundFeedbackService.instance.playPop();
    }
    _recordResult(current, ok);
    _speakGerman(_fillBlankFullSentence);
    setState(() {
      _fillBlankAnswered = true;
      _fillBlankCorrect = ok;
    });
  }

  void _nextFillBlankQuestion() {
    if (_index + 1 >= _queue.length) {
      _finishSession();
      return;
    }
    setState(() {
      _index += 1;
      _prepareFillBlankQuestion();
    });
  }

  void _insertFillBlankGermanChar(String ch) {
    final text = _fillBlankCtrl.text;
    final sel = _fillBlankCtrl.selection;
    final start = sel.isValid && sel.start >= 0 ? sel.start : text.length;
    final end = sel.isValid && sel.end >= 0 ? sel.end : text.length;
    final next = text.replaceRange(start, end, ch);
    _fillBlankCtrl.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + ch.length),
    );
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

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
              // Dải màu cờ Đức (Schwarz · Rot · Gold) ở đỉnh Đấu trường luyện tập
              const SizedBox(
                height: 4,
                child: Row(
                  children: [
                    Expanded(child: ColoredBox(color: Color(0xFF14161A))),
                    Expanded(child: ColoredBox(color: Color(0xFFDC2626))),
                    Expanded(child: ColoredBox(color: Color(0xFFFACC15))),
                  ],
                ),
              ),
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
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: _mode.color.withValues(alpha: 0.14),
                      child: Icon(_mode.icon, color: _mode.color, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _mode.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            widget.deckTitle,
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
                    if (_score > 0 && !_finished)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: const Color(0xFFD97706).withValues(alpha: 0.14),
                        ),
                        child: Text(
                          '$_score đ',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFD97706),
                          ),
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

              // Thanh chuyển nhanh 6 chế độ luyện tập & trò chơi
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: GermanPracticeMode.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 7),
                  itemBuilder: (context, idx) {
                    final m = GermanPracticeMode.values[idx];
                    final active = _mode == m;
                    return InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: () => _switchMode(m),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: active
                              ? m.color
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.07)
                                  : Colors.grey.shade100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              m.icon,
                              size: 14,
                              color: active ? Colors.white : m.color,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              m.shortLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: active
                                    ? Colors.white
                                    : (isDark
                                        ? Colors.grey.shade200
                                        : Colors.grey.shade800),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Thanh tiến độ (cho các mode theo thẻ)
              if (!_finished &&
                  _queue.isNotEmpty &&
                  _mode != GermanPracticeMode.speedMatch) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Text(
                        'Câu ${_index + 1} / ${_queue.length}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _mode.color,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: ((_index + 1) / _queue.length)
                                .clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.grey.shade200,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(_mode.color),
                          ),
                        ),
                      ),
                      if (_combo >= 2) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            color: const Color(0xFFE11D48)
                                .withValues(alpha: 0.14),
                          ),
                          child: Text(
                            'Combo x$_combo',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFE11D48),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                  child: _finished
                      ? _buildSummaryView(isDark)
                      : switch (_mode) {
                          GermanPracticeMode.flashcard =>
                            _buildFlashcardView(isDark),
                          GermanPracticeMode.artikelSprint =>
                            _buildArtikelSprintView(isDark),
                          GermanPracticeMode.speedMatch =>
                            _buildSpeedMatchView(isDark),
                          GermanPracticeMode.typing =>
                            _buildTypingView(isDark),
                          GermanPracticeMode.quiz => _buildQuizView(isDark),
                          GermanPracticeMode.fillInBlank =>
                            _buildFillBlankView(isDark),
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // VIEW 1: FLASHCARD 3D
  // ===========================================================================

  Widget _buildFlashcardView(bool isDark) {
    final card = _queue[_index];
    final accent = card.accentColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _cefrPill(card.cefrLevel),
                _wordTypePill(card.wordType),
              ],
            ),
            InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () {
                setState(() {
                  _reverseFlashcard = !_reverseFlashcard;
                  _isFlipped = false;
                  _flipCtrl.value = 0;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.grey.shade100,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.swap_horiz_rounded, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      _reverseFlashcard ? 'Việt → Đức' : 'Đức → Việt',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _toggleFlip,
          child: AnimatedBuilder(
            animation: _flipCtrl,
            builder: (context, _) {
              final angle = _flipCtrl.value * math.pi;
              final showBack = angle > (math.pi / 2);
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: Transform(
                  alignment: Alignment.center,
                  transform: showBack
                      ? (Matrix4.identity()..rotateY(math.pi))
                      : Matrix4.identity(),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 270),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: showBack
                            ? (isDark
                                ? [
                                    const Color(0xFF102438),
                                    const Color(0xFF0E2A33),
                                  ]
                                : [
                                    const Color(0xFFF0F9FF),
                                    const Color(0xFFECFDF5),
                                  ])
                            : (isDark
                                ? [
                                    const Color(0xFF122335),
                                    const Color(0xFF182B40),
                                  ]
                                : [
                                    const Color(0xFFFFFFFF),
                                    const Color(0xFFF0F9FF),
                                  ]),
                      ),
                      border: Border.all(
                        color: accent.withValues(alpha: showBack ? 0.55 : 0.35),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: isDark ? 0.28 : 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: showBack
                        ? _buildFlashcardBack(card, accent, isDark)
                        : _buildFlashcardFront(card, accent, isDark),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        if (!_isFlipped)
          FilledButton.icon(
            onPressed: _toggleFlip,
            icon: const Icon(Icons.flip_rounded, size: 18),
            label: const Text(
              'Lật thẻ',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          )
        else ...[
          Builder(
            builder: (_) {
              final wp = _progressForWord(card.id);
              final statusLabel = wp.isMastered
                  ? 'Đang ở: Đã thuộc'
                  : (wp.isDueForReview(DateTime.now())
                      ? 'Đang ở: Cần ôn'
                      : (wp.masteryLevel > 0
                          ? 'Đang ở: Hơi nhớ'
                          : 'Chưa phân loại'));
              return Text(
                '$statusLabel · Tự đổi trạng thái bên dưới hoặc bấm Tiếp theo:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final grade in StudyReviewGrade.values) ...[
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: grade == StudyReviewGrade.mastered ? 0 : 8,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _gradeFlashcard(grade),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: grade.color.withValues(alpha: 0.13),
                          border: Border.all(
                            color: grade.color.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(grade.icon, color: grade.color, size: 19),
                            const SizedBox(height: 3),
                            Text(
                              grade.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: grade.color,
                              ),
                            ),
                            Text(
                              grade.hint,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9.8,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _advanceFlashcardKeepStatus,
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: const Text(
              'Thẻ tiếp theo (Giữ nguyên trạng thái)',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFlashcardFront(
    GermanVocabWord card,
    Color accent,
    bool isDark,
  ) {
    if (_reverseFlashcard) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Nghĩa tiếng Việt',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            card.meanings.join(' · '),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Chạm vào thẻ để kiểm tra từ tiếng Đức',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (card.article != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              color: card.article!.color.withValues(alpha: 0.14),
            ),
            child: Text(
              '${card.article!.label} · ${card.article!.genderVi}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: card.article!.color,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          card.displayWordWithArticle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: accent,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          card.phonetic,
          style: TextStyle(
            fontSize: 13.5,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        if (card.grammarForm != null && card.grammarForm!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.grey.shade100,
            ),
            child: Text(
              card.grammarForm!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _buildTtsButtonRow(card.displayWordWithArticle, accent),
      ],
    );
  }

  Widget _buildFlashcardBack(
    GermanVocabWord card,
    Color accent,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                card.displayWordWithArticle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: accent,
                ),
              ),
            ),
            IconButton(
              onPressed: () => _speakGerman(card.displayWordWithArticle),
              icon: Icon(Icons.volume_up_rounded, color: accent),
              tooltip: 'Nghe phát âm',
            ),
          ],
        ),
        Text(
          card.meanings.join(' · '),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: card.cefrLevel.color.withValues(alpha: 0.10),
          ),
          child: Text(
            card.explanation,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
            ),
          ),
        ),
        if (card.examples.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final ex in card.examples)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _speakGerman(ex.sentence),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 16,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ex.sentence,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            ex.translation,
                            style: TextStyle(
                              fontSize: 12,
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
            ),
        ],
      ],
    );
  }

  // ===========================================================================
  // VIEW 2: SĂN MẠO TỪ DER / DIE / DAS (ARTIKEL-SPRINT)
  // ===========================================================================

  Widget _buildArtikelSprintView(bool isDark) {
    final card = _queue[_index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Thanh trái tim & kỷ lục
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < _cfg.artikelHearts; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      i < _hearts
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: i < _hearts
                          ? const Color(0xFFE11D48)
                          : Colors.grey.shade400,
                    ),
                  ),
              ],
            ),
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _cefrPill(card.cefrLevel),
                if (widget.progress
                        .highScoreFor(GermanPracticeMode.artikelSprint.key) >
                    0)
                  Text(
                    'Kỷ lục: ${widget.progress.highScoreFor(GermanPracticeMode.artikelSprint.key)} đ',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color:
                          isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Thẻ danh từ chưa lộ mạo từ
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFF8FAFC),
            border: Border.all(
              color: _articleAnswered
                  ? (_articleCorrect
                      ? AppTheme.accentEmerald
                      : const Color(0xFFE11D48))
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.grey.shade300),
              width: 1.6,
            ),
          ),
          child: Column(
            children: [
              Text(
                'Chọn mạo từ đúng cho danh từ này',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: _articleAnswered
                          ? card.article!.color.withValues(alpha: 0.16)
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.09)
                              : Colors.grey.shade200),
                    ),
                    child: Text(
                      _articleAnswered ? card.article!.label : '???',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: _articleAnswered
                            ? card.article!.color
                            : (isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      card.bareWordWithoutArticle,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                card.meanings.join(' · '),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _speakGerman(card.bareWordWithoutArticle),
                icon: const Icon(Icons.volume_up_rounded, size: 17),
                label: Text('Nghe phát âm ${card.phonetic}'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3 nút chọn lớn der / die / das
        Row(
          children: [
            for (final art in GermanArticle.values) ...[
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: art == GermanArticle.das ? 0 : 10,
                  ),
                  child: _buildArticleGameButton(art, card, isDark),
                ),
              ),
            ],
          ],
        ),

        if (_articleAnswered) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: (_articleCorrect
                      ? AppTheme.accentEmerald
                      : const Color(0xFFE11D48))
                  .withValues(alpha: 0.11),
              border: Border.all(
                color: (_articleCorrect
                        ? AppTheme.accentEmerald
                        : const Color(0xFFE11D48))
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _articleCorrect
                      ? 'Chính xác! ${card.displayWordWithArticle}${card.grammarForm != null ? " (${card.grammarForm})" : ""}'
                      : 'Đáp án đúng: ${card.displayWordWithArticle} (${card.article!.genderVi})',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: _articleCorrect
                        ? AppTheme.accentEmerald
                        : const Color(0xFFE11D48),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  card.explanation,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                ),
                if (card.examples.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () =>
                            _speakGerman(card.examples.last.sentence),
                        icon: Icon(
                          Icons.volume_up_rounded,
                          size: 18,
                          color: card.accentColor,
                        ),
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Đọc câu ví dụ',
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.examples.last.sentence,
                              style: const TextStyle(
                                fontSize: 12.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              card.examples.last.translation,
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
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _nextArtikelCard,
            icon: Icon(
              _hearts <= 0 || _index + 1 >= _queue.length
                  ? Icons.flag_rounded
                  : Icons.arrow_forward_rounded,
              size: 18,
            ),
            label: Text(
              _hearts <= 0
                  ? 'Hết trái tim · Xem tổng kết'
                  : (_index + 1 >= _queue.length
                      ? 'Hoàn thành & Xem điểm'
                      : 'Danh từ tiếp theo'),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildArticleGameButton(
    GermanArticle art,
    GermanVocabWord card,
    bool isDark,
  ) {
    final isCorrectArt = card.article == art;
    final isPicked = _pickedArticle == art;
    Color bg = art.color.withValues(alpha: 0.12);
    Color fg = art.color;
    Color border = art.color.withValues(alpha: 0.45);

    if (_articleAnswered) {
      if (isCorrectArt) {
        bg = AppTheme.accentEmerald;
        fg = Colors.white;
        border = AppTheme.accentEmerald;
      } else if (isPicked) {
        bg = const Color(0xFFE11D48);
        fg = Colors.white;
        border = const Color(0xFFE11D48);
      } else {
        bg = isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.grey.shade100;
        fg = Colors.grey.shade500;
        border = Colors.transparent;
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: _articleAnswered ? null : () => _pickArticleAnswer(art),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: bg,
          border: Border.all(color: border, width: 1.6),
        ),
        child: Column(
          children: [
            Text(
              art.label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: fg,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              art.genderVi,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: fg.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // VIEW 3: GHÉP CẶP TỐC ĐỘ 60S (SPEED MATCH)
  // ===========================================================================

  Widget _buildSpeedMatchView(bool isDark) {
    final lowTime = _matchSecondsLeft <= 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header đồng hồ đếm ngược + vòng + combo
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: (lowTime ? const Color(0xFFE11D48) : AppTheme.accentEmerald)
                .withValues(alpha: 0.12),
          ),
          child: Row(
            children: [
              Icon(
                Icons.timer_rounded,
                size: 20,
                color:
                    lowTime ? const Color(0xFFE11D48) : AppTheme.accentEmerald,
              ),
              const SizedBox(width: 6),
              Text(
                '${_matchSecondsLeft}s',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: lowTime
                      ? const Color(0xFFE11D48)
                      : AppTheme.accentEmerald,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Vòng ${_matchRound + 1} · Đã ghép $_matchTotalPairsCleared cặp',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                ),
              ),
              const Spacer(),
              if (_combo >= 2)
                Text(
                  'x$_combo',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFD97706),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Chạm 1 từ tiếng Đức (bên trái) rồi chạm nghĩa tiếng Việt tương ứng (bên phải). Hết vòng được thưởng +5 giây!',
          style: TextStyle(
            fontSize: 11.5,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 12),

        // Hai cột ghép cặp
        for (int i = 0; i < _matchLeft.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              children: [
                Expanded(
                  child: _buildMatchTile(
                    word: _matchLeft[i],
                    isGermanSide: true,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMatchTile(
                    word: _matchRight[i],
                    isGermanSide: false,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMatchTile({
    required GermanVocabWord word,
    required bool isGermanSide,
    required bool isDark,
  }) {
    final matched = _matchedRoundIds.contains(word.id);
    final selected = isGermanSide
        ? _selectedLeftId == word.id
        : _selectedRightId == word.id;
    final wrongFlash = isGermanSide
        ? _wrongFlashLeftId == word.id
        : _wrongFlashRightId == word.id;

    Color bg = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFF8FAFC);
    Color border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.grey.shade300;
    Color textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    if (matched) {
      bg = AppTheme.accentEmerald.withValues(alpha: 0.16);
      border = AppTheme.accentEmerald.withValues(alpha: 0.6);
      textColor = AppTheme.accentEmerald;
    } else if (wrongFlash) {
      bg = const Color(0xFFE11D48).withValues(alpha: 0.16);
      border = const Color(0xFFE11D48);
      textColor = const Color(0xFFE11D48);
    } else if (selected) {
      bg = const Color(0xFF0284C7).withValues(alpha: 0.16);
      border = const Color(0xFF0284C7);
      textColor = const Color(0xFF0284C7);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: matched
          ? null
          : () => _tapMatchCard(
                leftId: isGermanSide ? word.id : null,
                rightId: isGermanSide ? null : word.id,
              ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: bg,
          border: Border.all(color: border, width: selected ? 1.8 : 1.2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                isGermanSide ? word.displayWordWithArticle : word.primaryMeaning,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  decoration: matched ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (matched)
              const Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: AppTheme.accentEmerald,
              )
            else if (isGermanSide)
              Icon(
                Icons.volume_up_rounded,
                size: 15,
                color: word.accentColor.withValues(alpha: 0.75),
              ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // VIEW 4: XEM NGHĨA GÕ CHỮ (TYPING CHALLENGE)
  // ===========================================================================

  Widget _buildTypingView(bool isDark) {
    final card = _queue[_index];
    final accent = card.accentColor;
    final cloze = _typingCloze;
    final maskedExample = cloze == null
        ? null
        : (_typingSubmitted ? cloze.fullSentence : cloze.maskedSentence);
    final hintText = _buildTypingHint(card);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFFFFBEB),
            border: Border.all(
              color: const Color(0xFFD97706).withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _cefrPill(card.cefrLevel),
                  const SizedBox(width: 6),
                  _wordTypePill(card.wordType),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                card.meanings.join(' · '),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                ),
              ),
              if (maskedExample != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.white,
                  ),
                  child: Column(
                    children: [
                      Text(
                        maskedExample,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.8,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? Colors.grey.shade200
                              : Colors.grey.shade800,
                        ),
                      ),
                      if (cloze != null && cloze.translation.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          cloze.translation,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (hintText.isNotEmpty && !_typingSubmitted) ...[
                const SizedBox(height: 10),
                Text(
                  'Gợi ý: $hintText',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFD97706),
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tùy chọn bắt buộc gõ mạo từ + nút Gợi ý
        Row(
          children: [
            if (card.article != null)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _typingSubmitted
                      ? null
                      : () => setState(() => _requireArticle = !_requireArticle),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: _requireArticle,
                        onChanged: _typingSubmitted
                            ? null
                            : (v) => setState(() => _requireArticle = v ?? false),
                        visualDensity: VisualDensity.compact,
                      ),
                      const Flexible(
                        child: Text(
                          'Bắt buộc gõ der/die/das',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              const Spacer(),
            TextButton.icon(
              onPressed: _typingSubmitted
                  ? null
                  : () => setState(() => _hintChars += 2),
              icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
              label: const Text('Gợi ý chữ'),
            ),
          ],
        ),

        // Thanh chèn nhanh ký tự Đức ä ö ü ß Ä Ö Ü
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kGermanQuickChars.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, i) {
              final ch = kGermanQuickChars[i];
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _typingSubmitted ? null : () => _insertGermanChar(ch),
                child: Container(
                  width: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.grey.shade100,
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.14)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    ch,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        TextField(
          controller: _typingCtrl,
          focusNode: _typingFocus,
          enabled: !_typingSubmitted,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitTyping(),
          decoration: InputDecoration(
            hintText: _requireArticle && card.article != null
                ? 'Nhập cả mạo từ (VD: der Apfel)...'
                : 'Gõ từ tiếng Đức tương ứng...',
            filled: true,
            fillColor: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 12),

        if (!_typingSubmitted)
          FilledButton.icon(
            onPressed: _submitTyping,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Kiểm tra đáp án'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD97706),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          )
        else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: (_typingCorrect
                      ? AppTheme.accentEmerald
                      : const Color(0xFFE11D48))
                  .withValues(alpha: 0.11),
              border: Border.all(
                color: (_typingCorrect
                        ? AppTheme.accentEmerald
                        : const Color(0xFFE11D48))
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _typingCorrect
                            ? 'Chuẩn xác! ${card.displayWordWithArticle}'
                            : 'Đáp án đúng: ${card.displayWordWithArticle}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: _typingCorrect
                              ? AppTheme.accentEmerald
                              : const Color(0xFFE11D48),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          _speakGerman(card.displayWordWithArticle),
                      icon: Icon(Icons.volume_up_rounded, color: accent),
                    ),
                  ],
                ),
                Text(
                  card.explanation,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _nextTypingCard,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(
              _index + 1 >= _queue.length ? 'Xem kết quả' : 'Từ tiếp theo',
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ===========================================================================
  // VIEW 5: TRẮC NGHIỆM & NGHE ĐỌC (QUIZ + LISTENING MODE)
  // ===========================================================================

  Widget _buildQuizView(bool isDark) {
    final card = _queue[_index];
    final accent = card.accentColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _cefrPill(card.cefrLevel),
                _wordTypePill(card.wordType),
              ],
            ),
            InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () {
                setState(() {
                  _listeningOnly = !_listeningOnly;
                });
                if (_listeningOnly) {
                  _speakGerman(card.displayWordWithArticle);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: _listeningOnly
                      ? const Color(0xFF0284C7).withValues(alpha: 0.16)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.grey.shade100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.headphones_rounded,
                      size: 15,
                      color: _listeningOnly ? const Color(0xFF0284C7) : null,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _listeningOnly ? 'Chế độ Nghe: BẬT' : 'Chế độ Nghe',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color:
                            _listeningOnly ? const Color(0xFF0284C7) : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFF0F9FF),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: [
              if (_listeningOnly && !_quizAnswered) ...[
                const Icon(
                  Icons.graphic_eq_rounded,
                  size: 40,
                  color: Color(0xFF0284C7),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Nghe phát âm tiếng Đức và chọn nghĩa đúng',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ] else ...[
                Text(
                  card.displayWordWithArticle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  card.phonetic,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _buildTtsButtonRow(card.displayWordWithArticle, accent),
            ],
          ),
        ),
        const SizedBox(height: 14),

        for (int i = 0; i < _quizOptions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: _buildQuizOptionCard(i, card, isDark),
          ),

        if (_quizAnswered) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: card.cefrLevel.color.withValues(alpha: 0.10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.explanation,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                ),
                if (_quizExample != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () => _speakGerman(_quizExample!.sentence),
                        icon: Icon(
                          Icons.volume_up_rounded,
                          size: 18,
                          color: card.accentColor,
                        ),
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Đọc câu ví dụ',
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _quizExample!.sentence,
                              style: const TextStyle(
                                fontSize: 12.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              _quizExample!.translation,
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
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _nextQuizQuestion,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(
              _index + 1 >= _queue.length ? 'Xem kết quả' : 'Câu tiếp theo',
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0369A1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuizOptionCard(
    int idx,
    GermanVocabWord current,
    bool isDark,
  ) {
    final option = _quizOptions[idx];
    final isCorrect = option.id == current.id;
    final isPicked = _quizSelectedIdx == idx;

    Color bg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : const Color(0xFFF8FAFC);
    Color border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.grey.shade300;
    Color fg = isDark ? Colors.white : const Color(0xFF0F172A);

    if (_quizAnswered) {
      if (isCorrect) {
        bg = AppTheme.accentEmerald.withValues(alpha: 0.16);
        border = AppTheme.accentEmerald;
        fg = AppTheme.accentEmerald;
      } else if (isPicked) {
        bg = const Color(0xFFE11D48).withValues(alpha: 0.14);
        border = const Color(0xFFE11D48);
        fg = const Color(0xFFE11D48);
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _quizAnswered ? null : () => _selectQuizOption(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: bg,
          border: Border.all(color: border, width: 1.4),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: border.withValues(alpha: 0.22),
              child: Text(
                String.fromCharCode(65 + idx),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: fg,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                option.meanings.join(' · '),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
            ),
            if (_quizAnswered && isCorrect)
              const Icon(
                Icons.check_circle_rounded,
                size: 19,
                color: AppTheme.accentEmerald,
              )
            else if (_quizAnswered && isPicked && !isCorrect)
              const Icon(
                Icons.cancel_rounded,
                size: 19,
                color: Color(0xFFE11D48),
              ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // VIEW 6: ĐIỀN TỪ VÀO CÂU (CLOZE SENTENCE)
  // ===========================================================================

  Widget _buildFillBlankView(bool isDark) {
    final card = _queue[_index];
    final accent = GermanPracticeMode.fillInBlank.color;
    final tokenLen = _fillBlankExpectedToken.length;
    final revealedPrefix = _fillBlankHintChars > 0
        ? _fillBlankExpectedToken.substring(
            0,
            _fillBlankHintChars.clamp(0, tokenLen),
          )
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: 6,
              children: [
                _cefrPill(card.cefrLevel),
                _wordTypePill(card.wordType),
                if (_fillBlankExampleIndex >= 0 && _fillBlankTotalExamples > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: const Color(0xFFCA8A04).withValues(alpha: 0.16),
                    ),
                    child: Text(
                      'Ví dụ ${_fillBlankExampleIndex + 1}/$_fillBlankTotalExamples',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFCA8A04),
                      ),
                    ),
                  ),
              ],
            ),
            InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: _fillBlankAnswered
                  ? null
                  : () => setState(
                        () => _fillBlankTypingMode = !_fillBlankTypingMode,
                      ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: accent.withValues(alpha: 0.13),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _fillBlankTypingMode
                          ? Icons.keyboard_rounded
                          : Icons.checklist_rounded,
                      size: 14,
                      color: accent,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _fillBlankTypingMode ? 'Chế độ: Tự gõ' : 'Chế độ: 4 đáp án',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Thẻ câu tiếng Đức bị che chỗ trống + Nghĩa câu + Gợi ý nghĩa từ cần điền
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: isDark ? const Color(0xFF141824) : Colors.white,
            border: Border.all(
              color: _fillBlankAnswered
                  ? (_fillBlankCorrect
                      ? AppTheme.accentEmerald
                      : const Color(0xFFE11D48))
                  : accent.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _fillBlankAnswered
                    ? _fillBlankFullSentence
                    : _fillBlankMaskedSentence,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : const Color(0xFFF8FAFC),
                ),
                child: Column(
                  children: [
                    Text(
                      _fillBlankTranslation,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.grey.shade200
                            : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Gợi ý từ cần điền: ${card.meanings.join(' · ')}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              if (_fillBlankAnswered) ...[
                const SizedBox(height: 10),
                _buildTtsButtonRow(_fillBlankFullSentence, accent),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (!_fillBlankTypingMode) ...[
          for (int i = 0; i < _fillBlankOptions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _buildFillBlankOptionTile(i, isDark),
            ),
        ] else ...[
          if (revealedPrefix.isNotEmpty && !_fillBlankAnswered) ...[
            Text(
              'Gợi ý chữ cái: $revealedPrefix${'_' * (tokenLen - revealedPrefix.length).clamp(0, 20)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _fillBlankCtrl,
            enabled: !_fillBlankAnswered,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submitFillBlankTyping(),
            decoration: InputDecoration(
              labelText: 'Nhập từ tiếng Đức vào chỗ trống...',
              suffixIcon: !_fillBlankAnswered
                  ? TextButton(
                      onPressed: () {
                        setState(() {
                          _fillBlankHintChars =
                              (_fillBlankHintChars + 1).clamp(0, tokenLen);
                        });
                      },
                      child: const Text('Gợi ý'),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final ch in kGermanQuickChars)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _fillBlankAnswered
                      ? null
                      : () => _insertFillBlankGermanChar(ch),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.grey.shade100,
                    ),
                    child: Text(
                      ch,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!_fillBlankAnswered)
            FilledButton.icon(
              onPressed: _submitFillBlankTyping,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.check_rounded, size: 19),
              label: const Text(
                'Kiểm tra đáp án',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
        ],

        if (_fillBlankAnswered) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: (_fillBlankCorrect
                      ? AppTheme.accentEmerald
                      : const Color(0xFFE11D48))
                  .withValues(alpha: 0.11),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _fillBlankCorrect
                      ? 'Chính xác! "${card.displayWordWithArticle}"'
                      : 'Đáp án đúng: "$_fillBlankExpectedToken" (${card.displayWordWithArticle})',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: _fillBlankCorrect
                        ? AppTheme.accentEmerald
                        : const Color(0xFFE11D48),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  card.explanation,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _nextFillBlankQuestion,
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: Icon(
              _index + 1 >= _queue.length
                  ? Icons.emoji_events_rounded
                  : Icons.arrow_forward_rounded,
              size: 19,
            ),
            label: Text(
              _index + 1 >= _queue.length
                  ? 'Hoàn thành & Xem điểm'
                  : 'Câu tiếp theo',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFillBlankOptionTile(int idx, bool isDark) {
    final option = _fillBlankOptions[idx];
    final isCorrect =
        option.toLowerCase() == _fillBlankExpectedToken.toLowerCase();
    final isPicked = _fillBlankSelectedIdx == idx;

    Color bg = isDark ? const Color(0xFF141824) : Colors.white;
    Color border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.grey.shade300;
    Color fg = isDark ? Colors.white : const Color(0xFF0F172A);

    if (_fillBlankAnswered) {
      if (isCorrect) {
        bg = AppTheme.accentEmerald.withValues(alpha: 0.16);
        border = AppTheme.accentEmerald;
        fg = AppTheme.accentEmerald;
      } else if (isPicked) {
        bg = const Color(0xFFE11D48).withValues(alpha: 0.14);
        border = const Color(0xFFE11D48);
        fg = const Color(0xFFE11D48);
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _fillBlankAnswered ? null : () => _selectFillBlankOption(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: bg,
          border: Border.all(color: border, width: 1.4),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: border.withValues(alpha: 0.22),
              child: Text(
                String.fromCharCode(65 + idx),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: fg,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: fg,
                ),
              ),
            ),
            if (_fillBlankAnswered && isCorrect)
              const Icon(
                Icons.check_circle_rounded,
                size: 19,
                color: AppTheme.accentEmerald,
              )
            else if (_fillBlankAnswered && isPicked && !isCorrect)
              const Icon(
                Icons.cancel_rounded,
                size: 19,
                color: Color(0xFFE11D48),
              ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // SUMMARY VIEW
  // ===========================================================================

  Widget _buildSummaryView(bool isDark) {
    final total = _mode == GermanPracticeMode.speedMatch
        ? _matchTotalPairsCleared
        : _reviewedUniqueCount;
    final correct = _mode == GermanPracticeMode.speedMatch
        ? _matchTotalPairsCleared
        : _correctCount;
    final accuracyPct = _mode == GermanPracticeMode.speedMatch
        ? (_matchTotalAttempts <= 0
            ? 0
            : ((_matchTotalPairsCleared / _matchTotalAttempts) * 100).round())
        : (total <= 0 ? 0 : ((correct / total) * 100).round());
    final xpEligible = total >= _cfg.minCardsForXp;
    final missedWords = _queue
        .where((w) => _missedWordIds.contains(w.id))
        .toList();
    final remainingUnseen = _remainingUnseenCount(_mode);
    final nextBatchPreview = remainingUnseen > 0
        ? math.min(remainingUnseen, _batchSizeForMode(_mode))
        : math.min(
            _eligibleScopePool(_mode).length,
            _batchSizeForMode(_mode),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: CircleAvatar(
            radius: 38,
            backgroundColor: AppTheme.accentEmerald.withValues(alpha: 0.14),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 42,
              color: AppTheme.accentEmerald,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _isNewHighScore
              ? 'Kỷ lục điểm cao mới!'
              : 'Hoàn thành phiên luyện tiếng Đức!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          '${_mode.label} · ${widget.deckTitle}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            _summaryStatTile('Điểm số', '$_score', const Color(0xFFD97706), isDark),
            const SizedBox(width: 8),
            _summaryStatTile('Chính xác', '$accuracyPct%', AppTheme.accentEmerald, isDark),
            const SizedBox(width: 8),
            _summaryStatTile('Combo tối đa', 'x$_bestCombo', const Color(0xFF0284C7), isDark),
          ],
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: (xpEligible
                    ? AppTheme.accentEmerald
                    : const Color(0xFF0284C7))
                .withValues(alpha: 0.11),
          ),
          child: Row(
            children: [
              Icon(
                xpEligible ? Icons.bolt_rounded : Icons.info_outline_rounded,
                size: 20,
                color: xpEligible
                    ? AppTheme.accentEmerald
                    : const Color(0xFF0284C7),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  xpEligible
                      ? 'Phiên đạt $total mục → Ghi nhận +10 XP & giữ chuỗi Streak hôm nay (tối đa 3 phiên XP/ngày).'
                      : 'Hoàn thành từ 5 mục trở lên trong 1 phiên để nhận +10 XP & cộng Streak.',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: const Color(0xFF14161A).withValues(alpha: isDark ? 0.55 : 0.06),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.autorenew_rounded,
                size: 18,
                color: Color(0xFFCA8A04),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  remainingUnseen > 0
                      ? 'Vòng không lặp (${_mode.shortLabel}): còn $remainingUnseen câu chưa vượt qua trong phạm vi này. Các chế độ khác vẫn giữ nguyên đủ phạm vi và từ Đã thuộc / Cần ôn không tự biến mất.'
                      : 'Đã hoàn thành trọn vẹn phạm vi ở chế độ ${_mode.shortLabel}! Bấm chơi vòng mới để tiếp tục ôn đủ $nextBatchPreview câu hoặc chuyển sang chế độ khác.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_artikelSupplemented &&
            _mode == GermanPracticeMode.artikelSprint) ...[
          const SizedBox(height: 6),
          Text(
            'Đã tự động bổ sung thêm danh từ cùng cấp độ để đủ ${_cfg.artikelRoundCount} câu Săn mạo từ.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
        const SizedBox(height: 14),

        if (missedWords.isNotEmpty) ...[
          OutlinedButton.icon(
            onPressed: () {
              setState(() => _startSession(onlyWords: missedWords));
            },
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: Text('Ôn lại ngay ${missedWords.length} từ vừa nhầm'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _startSession()),
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: Text(
                  remainingUnseen > 0
                      ? 'Lượt tiếp ($nextBatchPreview câu)'
                      : 'Chơi vòng mới ($nextBatchPreview câu)',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: _mode.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Xong'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryStatTile(
    String label,
    String value,
    Color color,
    bool isDark,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.withValues(alpha: 0.11),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTtsButtonRow(String text, Color accent) {
    return Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _speakGerman(text, rate: 0.92),
          icon: Icon(Icons.volume_up_rounded, size: 17, color: accent),
          label: const Text('Đọc chuẩn'),
        ),
        OutlinedButton.icon(
          onPressed: () => _speakGerman(text, rate: 0.58),
          icon: Icon(Icons.slow_motion_video_rounded, size: 17, color: accent),
          label: const Text('Đọc chậm'),
        ),
      ],
    );
  }

  Widget _cefrPill(GermanCefrLevel level) {
    final isDarkBadge =
        level == GermanCefrLevel.c1 || level == GermanCefrLevel.c2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: isDarkBadge
            ? (level == GermanCefrLevel.c2
                ? const Color(0xFF7C2D12)
                : const Color(0xFF14161A))
            : level.color.withValues(alpha: 0.15),
      ),
      child: Text(
        level.fullLabel,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: isDarkBadge ? const Color(0xFFFACC15) : level.color,
        ),
      ),
    );
  }

  Widget _wordTypePill(StudyWordType type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: type.color.withValues(alpha: 0.12),
      ),
      child: Text(
        '${type.label} (${type.shortLabel})',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: type.color,
        ),
      ),
    );
  }
}
