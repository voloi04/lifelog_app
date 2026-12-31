import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../models/study_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/sound_feedback_service.dart';
import '../../widgets/premium_ui.dart';

/// 4 chế độ ôn tập cốt lõi mang sắc cờ nước Đức + Xanh lục luyện viết:
/// Đen (Flashcard) · Đỏ (Trắc nghiệm) · Vàng kim (Nối từ) · Xanh lục (Gõ từ).
enum StudySessionMode {
  flashcard(
    'Flashcard',
    'Lật thẻ ghi nhớ',
    Icons.style_rounded,
    Color(0xFF18181B),
  ),
  quiz(
    'Trắc nghiệm',
    '4 đáp án thông minh',
    Icons.quiz_rounded,
    Color(0xFFDC2626),
  ),
  matching(
    'Nối từ',
    'Ghép cặp phản xạ nhanh',
    Icons.extension_rounded,
    Color(0xFFCA8A04),
  ),
  typing(
    'Gõ từ',
    'Chính tả & der/die/das',
    Icons.keyboard_rounded,
    Color(0xFF15803D),
  );

  const StudySessionMode(this.label, this.subtitle, this.icon, this.color);

  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
}

/// Mở hộp thoại phiên ôn tập (Flashcard / Trắc nghiệm 4 đáp án / Nối từ).
Future<void> showStudySessionSheet({
  required BuildContext context,
  required StudySessionMode mode,
  required String sessionTitle,
  required Color accent,
  required StudyDeckType primaryDeckType,
  required String ttsLanguageTag,
  required List<StudyCardModel> targetCards,
  required List<StudyCardModel> deckPoolCards,
  List<StudyCardModel> sameTypePoolCards = const <StudyCardModel>[],
  required Future<void> Function(
    StudyCardModel card,
    StudyReviewRating rating,
  ) onRecordReview,
  Future<void> Function(StudyCardModel card, bool starred)? onToggleStarred,
  Future<bool> Function(String text, String languageTag)? onSpeak,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StudySessionSheet(
      initialMode: mode,
      sessionTitle: sessionTitle,
      accent: accent,
      primaryDeckType: primaryDeckType,
      ttsLanguageTag: ttsLanguageTag,
      targetCards: targetCards,
      deckPoolCards: deckPoolCards,
      sameTypePoolCards: sameTypePoolCards,
      onRecordReview: onRecordReview,
      onToggleStarred: onToggleStarred,
      onSpeak: onSpeak,
    ),
  );
}

class _StudySessionSheet extends StatefulWidget {
  const _StudySessionSheet({
    required this.initialMode,
    required this.sessionTitle,
    required this.accent,
    required this.primaryDeckType,
    required this.ttsLanguageTag,
    required this.targetCards,
    required this.deckPoolCards,
    required this.sameTypePoolCards,
    required this.onRecordReview,
    this.onToggleStarred,
    this.onSpeak,
  });

  final StudySessionMode initialMode;
  final String sessionTitle;
  final Color accent;
  final StudyDeckType primaryDeckType;
  final String ttsLanguageTag;
  final List<StudyCardModel> targetCards;
  final List<StudyCardModel> deckPoolCards;
  final List<StudyCardModel> sameTypePoolCards;
  final Future<void> Function(StudyCardModel card, StudyReviewRating rating)
      onRecordReview;
  final Future<void> Function(StudyCardModel card, bool starred)?
      onToggleStarred;
  final Future<bool> Function(String text, String languageTag)? onSpeak;

  @override
  State<_StudySessionSheet> createState() => _StudySessionSheetState();
}

class _StudySessionSheetState extends State<_StudySessionSheet> {
  late StudySessionMode _mode;
  final Map<String, StudyCardModel> _liveCards = <String, StudyCardModel>{};

  // --- Flashcard state ---
  List<StudyCardModel> _flashQueue = const [];
  int _flashIndex = 0;
  bool _flashFlipped = false;
  bool _flashReverse = false;
  bool _autoPlayTts = false;
  int _flashGood = 0;
  int _flashHard = 0;
  int _flashForgot = 0;
  final Set<String> _flashForgotIds = <String>{};
  bool _flashFinished = false;

  // --- Quiz state ---
  StudyQuizDirection _quizDirection = StudyQuizDirection.frontToVi;
  List<StudyQuizQuestion> _quizQueue = const [];
  int _quizIndex = 0;
  int? _quizSelectedOption;
  int _quizCorrect = 0;
  int _quizWrong = 0;
  int _quizCombo = 0;
  int _quizBestCombo = 0;
  final Set<String> _quizRecordedCardIds = <String>{};
  final Set<String> _quizRetriedIds = <String>{};
  bool _quizFinished = false;

  // --- Matching state ---
  bool _matchUseEnglish = false;
  List<StudyMatchingRound> _matchRounds = const [];
  int _matchRoundIndex = 0;
  String? _selectedLeftId;
  String? _selectedRightId;
  String? _wrongLeftId;
  String? _wrongRightId;
  final Set<String> _matchedIdsInRound = <String>{};
  final Set<String> _mistakeCardIdsInMatch = <String>{};
  int _matchMistakes = 0;
  int _matchPairsDone = 0;
  int _matchTotalPairs = 0;
  int _matchElapsedSec = 0;
  Timer? _matchTimer;
  Timer? _mismatchClearTimer;
  bool _matchFinished = false;

  // --- Typing state ---
  final TextEditingController _typingCtrl = TextEditingController();
  final FocusNode _typingFocus = FocusNode();
  final ScrollController _typingScrollCtrl = ScrollController();
  final GlobalKey _typingInputKey = GlobalKey();
  List<StudyCardModel> _typingQueue = const [];
  int _typingIndex = 0;
  String? _typingPickedArticle;
  bool _typingHintShown = false;
  StudyTypingEvaluation? _typingEvaluation;
  int _typingCorrect = 0;
  int _typingWrong = 0;
  int _typingCombo = 0;
  int _typingBestCombo = 0;
  final Set<String> _typingRecordedIds = <String>{};
  final Set<String> _typingRetriedIds = <String>{};
  bool _typingFinished = false;
  double _lastKeyboardInset = 0;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _typingFocus.addListener(_onTypingFocusChanged);
    for (final c in widget.targetCards) {
      _liveCards[c.id] = c;
    }
    _initModeState(_mode);
  }

  @override
  void dispose() {
    _matchTimer?.cancel();
    _mismatchClearTimer?.cancel();
    _typingFocus.removeListener(_onTypingFocusChanged);
    _typingCtrl.dispose();
    _typingFocus.dispose();
    _typingScrollCtrl.dispose();
    DeviceBridgeService.instance.stopSpeaking();
    super.dispose();
  }

  void _onTypingFocusChanged() {
    if (_typingFocus.hasFocus) {
      _scheduleScrollTypingInputIntoView(delayMs: 220);
    }
  }

  void _scheduleScrollTypingInputIntoView({int delayMs = 80}) {
    Future<void>.delayed(Duration(milliseconds: delayMs), () {
      if (!mounted || _mode != StudySessionMode.typing) return;
      final inputCtx = _typingInputKey.currentContext;
      if (inputCtx != null && inputCtx.mounted) {
        Scrollable.ensureVisible(
          inputCtx,
          alignment: 0.45,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      } else if (_typingScrollCtrl.hasClients) {
        _typingScrollCtrl.animateTo(
          _typingScrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  StudyCardModel _liveCard(StudyCardModel card) => _liveCards[card.id] ?? card;

  List<StudyCardModel> get _currentTargets =>
      widget.targetCards.map(_liveCard).toList();

  bool get _hasEnglishCards => _currentTargets.any((c) => c.hasMeaningEn);

  bool get _hasGermanNounCards => _currentTargets
      .any((c) => c.germanArticle != null && c.germanArticle!.isSingularGender);

  Future<void> _speak(String text, {String? languageTag}) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    HapticFeedback.selectionClick();
    final tag = (languageTag ?? widget.ttsLanguageTag).trim();
    if (widget.onSpeak != null) {
      await widget.onSpeak!(clean, tag);
      return;
    }
    await DeviceBridgeService.instance.speakText(
      clean,
      speechRate: tag.startsWith('de') ? 0.88 : 0.92,
      languageTag: tag,
    );
  }

  Future<void> _recordReview(
    StudyCardModel card,
    StudyReviewRating rating,
  ) async {
    final current = _liveCard(card);
    final next = current.applyReviewOutcome(rating);
    if (mounted) {
      setState(() => _liveCards[current.id] = next);
    }
    await widget.onRecordReview(current, rating);
  }

  Future<void> _toggleStar(StudyCardModel card) async {
    if (widget.onToggleStarred == null) return;
    HapticFeedback.selectionClick();
    final current = _liveCard(card);
    final nextStar = !current.isStarred;
    setState(() => _liveCards[current.id] = current.copyWith(isStarred: nextStar));
    await widget.onToggleStarred!(current, nextStar);
  }

  void _switchMode(StudySessionMode next) {
    if (_mode == next) return;
    HapticFeedback.selectionClick();
    FocusManager.instance.primaryFocus?.unfocus();
    _matchTimer?.cancel();
    _mismatchClearTimer?.cancel();
    DeviceBridgeService.instance.stopSpeaking();
    setState(() {
      _mode = next;
      _initModeState(next);
    });
  }

  void _initModeState(StudySessionMode mode) {
    switch (mode) {
      case StudySessionMode.flashcard:
        _startFlashcards(_currentTargets, shuffle: true);
        break;
      case StudySessionMode.quiz:
        _startQuiz(_quizDirection);
        break;
      case StudySessionMode.matching:
        _startMatching(useEnglish: _matchUseEnglish);
        break;
      case StudySessionMode.typing:
        _startTyping(_currentTargets, shuffle: true);
        break;
    }
  }

  // ===========================================================================
  // 1. LOGIC FLASHCARD (LUÔN XÁO TRỘN NGẪU NHIÊN + TỰ ĐỌC TTS)
  // ===========================================================================

  void _triggerAutoSpeakCurrentFlashcard({required bool flipped}) {
    if (!_autoPlayTts || _flashFinished || _flashIndex >= _flashQueue.length) {
      return;
    }
    final card = _liveCard(_flashQueue[_flashIndex]);
    if (!flipped) {
      if (!_flashReverse) {
        _speak(card.spokenFront);
      } else {
        _speak(card.meaningVi, languageTag: 'vi-VN');
      }
    } else {
      if (_flashReverse) {
        _speak(card.spokenFront);
      } else if (card.trimmedExample.isNotEmpty) {
        _speak(card.trimmedExample);
      }
    }
  }

  void _startFlashcards(
    List<StudyCardModel> source, {
    bool shuffle = true,
  }) {
    final list = List<StudyCardModel>.from(source);
    if (shuffle && list.length > 1) {
      list.shuffle(math.Random());
    }
    _flashQueue = list;
    _flashIndex = 0;
    _flashFlipped = false;
    _flashGood = 0;
    _flashHard = 0;
    _flashForgot = 0;
    _flashForgotIds.clear();
    _flashFinished = list.isEmpty;
    if (_autoPlayTts && !_flashFinished) {
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        if (mounted && _mode == StudySessionMode.flashcard) {
          _triggerAutoSpeakCurrentFlashcard(flipped: false);
        }
      });
    }
  }

  Future<void> _rateFlashcard(StudyReviewRating rating) async {
    if (_flashIndex >= _flashQueue.length) return;
    final card = _liveCard(_flashQueue[_flashIndex]);

    switch (rating) {
      case StudyReviewRating.forgot:
        HapticFeedback.mediumImpact();
        _flashForgot++;
        _flashForgotIds.add(card.id);
        break;
      case StudyReviewRating.hard:
        SoundFeedbackService.instance.playPop();
        _flashHard++;
        break;
      case StudyReviewRating.good:
        SoundFeedbackService.instance.playTing();
        _flashGood++;
        break;
    }

    await _recordReview(card, rating);
    if (!mounted) return;

    setState(() {
      if (rating == StudyReviewRating.forgot) {
        // Đẩy thẻ chưa nhớ xuống cuối phiên để ôn lại ngay trong cùng buổi học
        final alreadyQueuedAhead = _flashQueue
            .skip(_flashIndex + 1)
            .any((c) => c.id == card.id);
        if (!alreadyQueuedAhead) {
          _flashQueue = <StudyCardModel>[..._flashQueue, _liveCard(card)];
        }
      }
      _flashFlipped = false;
      if (_flashIndex + 1 >= _flashQueue.length) {
        _flashFinished = true;
        SoundFeedbackService.instance.playLevelUp();
      } else {
        _flashIndex++;
      }
    });
    if (!_flashFinished && _autoPlayTts) {
      _triggerAutoSpeakCurrentFlashcard(flipped: false);
    }
  }

  // ===========================================================================
  // 2. LOGIC TRẮC NGHIỆM 4 ĐÁP ÁN THÔNG MINH
  // ===========================================================================

  void _startQuiz(StudyQuizDirection direction) {
    final questions = StudyQuizEngine.buildQuestions(
      targetCards: _currentTargets,
      deckPoolCards: widget.deckPoolCards.map(_liveCard).toList(),
      sameTypePoolCards: widget.sameTypePoolCards.map(_liveCard).toList(),
      direction: direction,
    );
    _quizDirection = direction;
    _quizQueue = questions;
    _quizIndex = 0;
    _quizSelectedOption = null;
    _quizCorrect = 0;
    _quizWrong = 0;
    _quizCombo = 0;
    _quizBestCombo = 0;
    _quizRecordedCardIds.clear();
    _quizRetriedIds.clear();
    _quizFinished = false;
  }

  Future<void> _selectQuizOption(int idx) async {
    if (_quizSelectedOption != null || _quizIndex >= _quizQueue.length) return;
    final q = _quizQueue[_quizIndex];
    final isCorrect = idx == q.correctIndex;
    final firstTimeForCard = _quizRecordedCardIds.add(q.card.id);

    setState(() {
      _quizSelectedOption = idx;
      if (isCorrect) {
        _quizCorrect++;
        _quizCombo++;
        if (_quizCombo > _quizBestCombo) _quizBestCombo = _quizCombo;
      } else {
        _quizWrong++;
        _quizCombo = 0;
        // Sai đâu nhắc lại cuối phiên (tối đa 1 lần nhắc lại mỗi thẻ để không vòng lặp vô tận)
        if (_quizRetriedIds.add(q.card.id)) {
          _quizQueue = <StudyQuizQuestion>[..._quizQueue, q];
        }
      }
    });

    if (isCorrect) {
      SoundFeedbackService.instance.playTing();
    } else {
      HapticFeedback.mediumImpact();
    }

    if (firstTimeForCard) {
      await _recordReview(
        q.card,
        isCorrect ? StudyReviewRating.good : StudyReviewRating.forgot,
      );
    }
  }

  void _nextQuizQuestion() {
    HapticFeedback.selectionClick();
    setState(() {
      _quizSelectedOption = null;
      if (_quizIndex + 1 >= _quizQueue.length) {
        _quizFinished = true;
        SoundFeedbackService.instance.playLevelUp();
      } else {
        _quizIndex++;
      }
    });
  }

  // ===========================================================================
  // 3. LOGIC NỐI TỪ (MATCHING ROUNDS)
  // ===========================================================================

  void _startMatching({required bool useEnglish}) {
    _matchTimer?.cancel();
    _mismatchClearTimer?.cancel();
    final rounds = StudyMatchingEngine.buildRounds(
      cards: _currentTargets,
      useEnglishSide: useEnglish,
      maxPairsPerRound: 5,
    );
    _matchUseEnglish = useEnglish;
    _matchRounds = rounds;
    _matchRoundIndex = 0;
    _selectedLeftId = null;
    _selectedRightId = null;
    _wrongLeftId = null;
    _wrongRightId = null;
    _matchedIdsInRound.clear();
    _mistakeCardIdsInMatch.clear();
    _matchMistakes = 0;
    _matchPairsDone = 0;
    _matchTotalPairs =
        rounds.fold<int>(0, (sum, r) => sum + r.leftTiles.length);
    _matchElapsedSec = 0;
    _matchFinished = false;

    if (rounds.isNotEmpty) {
      _matchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _mode != StudySessionMode.matching || _matchFinished) {
          return;
        }
        setState(() => _matchElapsedSec++);
      });
    }
  }

  void _tapLeftTile(String cardId) {
    if (_matchedIdsInRound.contains(cardId)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _wrongLeftId = null;
      _wrongRightId = null;
      _selectedLeftId = _selectedLeftId == cardId ? null : cardId;
    });
    _checkMatchPair();
  }

  void _tapRightTile(String cardId) {
    if (_matchedIdsInRound.contains(cardId)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _wrongLeftId = null;
      _wrongRightId = null;
      _selectedRightId = _selectedRightId == cardId ? null : cardId;
    });
    _checkMatchPair();
  }

  void _checkMatchPair() {
    final leftId = _selectedLeftId;
    final rightId = _selectedRightId;
    if (leftId == null || rightId == null) return;
    final round = _matchRounds[_matchRoundIndex];

    if (leftId == rightId) {
      SoundFeedbackService.instance.playPop();
      final card = round.cardsById[leftId];
      setState(() {
        _matchedIdsInRound.add(leftId);
        _selectedLeftId = null;
        _selectedRightId = null;
        _matchPairsDone++;
      });
      if (card != null) {
        final hadMistake = _mistakeCardIdsInMatch.contains(card.id);
        _recordReview(
          card,
          hadMistake ? StudyReviewRating.hard : StudyReviewRating.good,
        );
      }

      if (_matchedIdsInRound.length >= round.leftTiles.length) {
        Future<void>.delayed(const Duration(milliseconds: 360), () {
          if (!mounted || _mode != StudySessionMode.matching) return;
          setState(() {
            if (_matchRoundIndex + 1 >= _matchRounds.length) {
              _matchFinished = true;
              _matchTimer?.cancel();
              SoundFeedbackService.instance.playLevelUp();
            } else {
              _matchRoundIndex++;
              _matchedIdsInRound.clear();
              _selectedLeftId = null;
              _selectedRightId = null;
            }
          });
        });
      }
    } else {
      HapticFeedback.mediumImpact();
      _mismatchClearTimer?.cancel();
      setState(() {
        _wrongLeftId = leftId;
        _wrongRightId = rightId;
        _selectedLeftId = null;
        _selectedRightId = null;
        _matchMistakes++;
        _mistakeCardIdsInMatch.add(leftId);
        _mistakeCardIdsInMatch.add(rightId);
      });
      _mismatchClearTimer = Timer(const Duration(milliseconds: 520), () {
        if (!mounted) return;
        setState(() {
          _wrongLeftId = null;
          _wrongRightId = null;
        });
      });
    }
  }

  String _formatDuration(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  // ===========================================================================
  // 4. LOGIC GÕ TỪ (TYPING RECALL + CHỌN MẠO TỪ DER / DIE / DAS)
  // ===========================================================================

  void _startTyping(List<StudyCardModel> source, {bool shuffle = true}) {
    final list = List<StudyCardModel>.from(source);
    if (shuffle && list.length > 1) {
      list.shuffle(math.Random());
    }
    _typingCtrl.clear();
    _typingQueue = list;
    _typingIndex = 0;
    _typingPickedArticle = null;
    _typingHintShown = false;
    _typingEvaluation = null;
    _typingCorrect = 0;
    _typingWrong = 0;
    _typingCombo = 0;
    _typingBestCombo = 0;
    _typingRecordedIds.clear();
    _typingRetriedIds.clear();
    _typingFinished = list.isEmpty;
  }

  void _insertTypingUmlaut(String ch) {
    final text = _typingCtrl.text;
    final sel = _typingCtrl.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final nextText = text.replaceRange(start, end, ch);
    _typingCtrl.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + ch.length),
    );
    _typingFocus.requestFocus();
  }

  String _buildTypingHintText(StudyCardModel card) {
    final word = card.germanArticle != null
        ? card.plainFrontWithoutArticle
        : card.front.trim();
    if (word.isEmpty) return '';
    final words = word.split(RegExp(r'\s+'));
    return words.map((w) {
      if (w.length <= 2) return w[0];
      return '${w[0]}${'_' * math.min(w.length - 1, 5)} (${w.length})';
    }).join(' ');
  }

  Future<void> _submitTypingAnswer({bool giveUp = false}) async {
    if (_typingEvaluation != null || _typingIndex >= _typingQueue.length) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final card = _liveCard(_typingQueue[_typingIndex]);
    final needsArticle = card.germanArticle != null &&
        card.germanArticle!.isSingularGender;

    final eval = giveUp
        ? StudyTypingEvaluation(
            isCorrect: false,
            isExactMatch: false,
            articleMismatch: needsArticle,
            wordMismatch: true,
            capitalizationNotice: false,
            expectedDisplay: card.displayFront,
          )
        : StudyTypingEvaluator.evaluate(
            card: card,
            typedWord: _typingCtrl.text,
            pickedArticle: _typingPickedArticle,
            requireArticle: needsArticle,
          );

    final firstTime = _typingRecordedIds.add(card.id);
    setState(() {
      _typingEvaluation = eval;
      if (eval.isCorrect) {
        _typingCorrect++;
        _typingCombo++;
        if (_typingCombo > _typingBestCombo) _typingBestCombo = _typingCombo;
      } else {
        _typingWrong++;
        _typingCombo = 0;
        if (_typingRetriedIds.add(card.id)) {
          _typingQueue = <StudyCardModel>[..._typingQueue, card];
        }
      }
    });

    if (eval.isCorrect) {
      SoundFeedbackService.instance.playTing();
    } else {
      HapticFeedback.mediumImpact();
    }

    if (firstTime) {
      await _recordReview(
        card,
        eval.isCorrect
            ? (_typingHintShown
                ? StudyReviewRating.hard
                : StudyReviewRating.good)
            : StudyReviewRating.forgot,
      );
    }
  }

  void _nextTypingCard() {
    HapticFeedback.selectionClick();
    setState(() {
      _typingCtrl.clear();
      _typingPickedArticle = null;
      _typingHintShown = false;
      _typingEvaluation = null;
      if (_typingIndex + 1 >= _typingQueue.length) {
        _typingFinished = true;
        SoundFeedbackService.instance.playLevelUp();
      } else {
        _typingIndex++;
      }
    });
  }

  // ===========================================================================
  // UI BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mq = MediaQuery.of(context);
    final screenH = mq.size.height;
    final keyboardInset = mq.viewInsets.bottom;
    final isKeyboardOpen = keyboardInset > 80;
    final safeTop = mq.viewPadding.top;
    final maxSheetHeight = math.min(
      screenH * 0.94,
      (screenH - safeTop - keyboardInset).clamp(220.0, screenH * 0.94),
    );

    if (_mode == StudySessionMode.typing &&
        _typingFocus.hasFocus &&
        keyboardInset > _lastKeyboardInset + 40) {
      _scheduleScrollTypingInputIntoView(delayMs: 60);
    }
    _lastKeyboardInset = keyboardInset;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            SizedBox(height: isKeyboardOpen ? 6 : 10),
            Container(
              width: 42,
              height: 4.5,
              decoration: BoxDecoration(
                color: Colors.grey.shade400.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            // Thanh tiêu đề + nút chuyển nhanh 4 chế độ
            Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                isKeyboardOpen ? 6 : 12,
                10,
                isKeyboardOpen ? 4 : 8,
              ),
              child: Row(
                children: [
                  Container(
                    width: isKeyboardOpen ? 34 : 40,
                    height: isKeyboardOpen ? 34 : 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      gradient: LinearGradient(
                        colors: [
                          _mode.color,
                          Color.lerp(_mode.color, Colors.black, 0.18)!,
                        ],
                      ),
                    ),
                    child: Icon(
                      _mode.icon,
                      color: Colors.white,
                      size: isKeyboardOpen ? 18 : 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.sessionTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isKeyboardOpen ? 14.5 : 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${_mode.label} · ${widget.targetCards.length} thẻ',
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
                  IconButton(
                    tooltip: 'Đóng phiên ôn tập',
                    visualDensity:
                        isKeyboardOpen ? VisualDensity.compact : null,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            // Thanh chuyển đổi tức thì giữa 4 chế độ: Flashcard / Trắc nghiệm / Nối từ / Gõ từ
            if (!isKeyboardOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: Row(
                  children: [
                    for (int i = 0; i < StudySessionMode.values.length; i++) ...[
                      if (i > 0) const SizedBox(width: 5),
                      Expanded(
                        child: _ModeSwitchPill(
                          mode: StudySessionMode.values[i],
                          active: _mode == StudySessionMode.values[i],
                          isDark: isDark,
                          onTap: () => _switchMode(StudySessionMode.values[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            const Divider(height: 1),
            Expanded(
              child: switch (_mode) {
                StudySessionMode.flashcard => _buildFlashcardBody(isDark),
                StudySessionMode.quiz => _buildQuizBody(isDark),
                StudySessionMode.matching => _buildMatchingBody(isDark),
                StudySessionMode.typing =>
                  _buildTypingBody(isDark, isKeyboardOpen: isKeyboardOpen),
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BODY 1: FLASHCARD 3D FLIP
  // ---------------------------------------------------------------------------

  Widget _buildFlashcardBody(bool isDark) {
    if (_flashQueue.isEmpty) {
      return _buildEmptyModePlaceholder(
        icon: Icons.style_rounded,
        color: StudySessionMode.flashcard.color,
        title: 'Chưa có thẻ nào để ôn',
        message: 'Hãy thêm ít nhất 1 từ vựng hoặc thẻ kiến thức vào Album trước.',
      );
    }
    if (_flashFinished) {
      final forgotCards = _currentTargets
          .where((c) => _flashForgotIds.contains(c.id))
          .toList();
      return _buildSummaryView(
        isDark: isDark,
        color: StudySessionMode.flashcard.color,
        title: 'Hoàn thành phiên Flashcard!',
        subtitle: 'Bạn đã ôn xong ${_flashQueue.length} lượt lật thẻ.',
        stats: [
          _SummaryStat('Đã thuộc', '$_flashGood', StudyReviewRating.good.color),
          _SummaryStat('Hơi quên', '$_flashHard', StudyReviewRating.hard.color),
          _SummaryStat(
            'Chưa nhớ',
            '$_flashForgot',
            StudyReviewRating.forgot.color,
          ),
        ],
        secondaryActionLabel: forgotCards.isNotEmpty
            ? 'Ôn lại ${forgotCards.length} từ chưa nhớ'
            : null,
        onSecondaryAction: forgotCards.isNotEmpty
            ? () => setState(() => _startFlashcards(forgotCards, shuffle: true))
            : null,
        primaryActionLabel: 'Ôn lại ngẫu nhiên',
        onPrimaryAction: () =>
            setState(() => _startFlashcards(_currentTargets, shuffle: true)),
      );
    }

    final card = _liveCard(_flashQueue[_flashIndex]);
    final progress = (_flashIndex + 1) / _flashQueue.length;
    final art = card.germanArticle;
    final flashColor = isDark
        ? const Color(0xFFFACC15)
        : StudySessionMode.flashcard.color;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Thanh tiến độ + Tự đọc TTS + Đảo chiều + Xáo trộn
          Row(
            children: [
              Text(
                'Thẻ ${_flashIndex + 1}/${_flashQueue.length}',
                style: AppTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: flashColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFDC2626)
                        .withValues(alpha: isDark ? 0.22 : 0.14),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFDC2626)),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Nút bật/tắt Tự đọc TTS khi mở thẻ mới / lật xem ví dụ
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  HapticFeedback.selectionClick();
                  final next = !_autoPlayTts;
                  setState(() => _autoPlayTts = next);
                  if (next) {
                    _triggerAutoSpeakCurrentFlashcard(flipped: _flashFlipped);
                  } else {
                    DeviceBridgeService.instance.stopSpeaking();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _autoPlayTts
                        ? const Color(0xFFDC2626)
                            .withValues(alpha: isDark ? 0.28 : 0.14)
                        : (isDark
                            ? const Color(0xFF1F2630)
                            : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _autoPlayTts
                          ? const Color(0xFFDC2626)
                          : (isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFCBD5E1)),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _autoPlayTts
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        size: 13.5,
                        color: _autoPlayTts
                            ? const Color(0xFFDC2626)
                            : Colors.grey.shade500,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Tự đọc',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: _autoPlayTts
                              ? const Color(0xFFDC2626)
                              : (isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 5),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _flashReverse = !_flashReverse;
                    _flashFlipped = false;
                  });
                  if (_autoPlayTts) {
                    _triggerAutoSpeakCurrentFlashcard(flipped: false);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _flashReverse
                        ? flashColor.withValues(alpha: isDark ? 0.25 : 0.14)
                        : (isDark
                            ? const Color(0xFF1F2630)
                            : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _flashReverse
                          ? flashColor
                          : (isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFCBD5E1)),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 13.5,
                        color: flashColor,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        _flashReverse ? 'Nghĩa→Từ' : 'Từ→Nghĩa',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Xáo trộn thẻ',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(
                    () => _startFlashcards(_currentTargets, shuffle: true),
                  );
                },
                icon: const Icon(Icons.shuffle_rounded, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Thẻ lật 3D
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                final nextFlipped = !_flashFlipped;
                setState(() => _flashFlipped = nextFlipped);
                if (_autoPlayTts) {
                  _triggerAutoSpeakCurrentFlashcard(flipped: nextFlipped);
                }
              },
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: _flashFlipped ? 1 : 0),
                duration: const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  final showBackFace = value >= 0.5;
                  final angle = value * math.pi;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(angle),
                    child: showBackFace
                        ? Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()..rotateY(math.pi),
                            child: _buildFlashCardFace(
                              card: card,
                              art: art,
                              showAnswerSide: !_flashReverse,
                              isDark: isDark,
                            ),
                          )
                        : _buildFlashCardFace(
                            card: card,
                            art: art,
                            showAnswerSide: _flashReverse,
                            isDark: isDark,
                          ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Nút thao tác bên dưới thẻ
          if (!_flashFlipped)
            BouncyTap(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _flashFlipped = true);
                if (_autoPlayTts) {
                  _triggerAutoSpeakCurrentFlashcard(flipped: true);
                }
              },
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF18181B), Color(0xFF27272A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFEAB308).withValues(alpha: 0.55),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.flip_rounded,
                      color: Color(0xFFFACC15),
                      size: 19,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Lật thẻ',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: _FlashRatingButton(
                    label: 'Chưa nhớ',
                    sub: 'Ôn lại cuối phiên',
                    icon: Icons.replay_rounded,
                    color: StudyReviewRating.forgot.color,
                    isDark: isDark,
                    onTap: () => _rateFlashcard(StudyReviewRating.forgot),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FlashRatingButton(
                    label: 'Hơi quên',
                    sub: 'Nhắc sau 1 ngày',
                    icon: Icons.schedule_rounded,
                    color: StudyReviewRating.hard.color,
                    isDark: isDark,
                    onTap: () => _rateFlashcard(StudyReviewRating.hard),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FlashRatingButton(
                    label: 'Đã thuộc',
                    sub: 'Tăng bậc nhớ',
                    icon: Icons.check_circle_rounded,
                    color: StudyReviewRating.good.color,
                    isDark: isDark,
                    onTap: () => _rateFlashcard(StudyReviewRating.good),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFlashCardFace({
    required StudyCardModel card,
    required GermanArticle? art,
    required bool showAnswerSide,
    required bool isDark,
  }) {
    final borderAccent = art?.color ??
        (isDark ? const Color(0xFFEAB308) : const Color(0xFF18181B));
    final statusBadge = card.statusBadge;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: showAnswerSide
              ? (isDark
                  ? const [Color(0xFF1D1D22), Color(0xFF141418)]
                  : const [Color(0xFFFFFDF7), Color(0xFFF4F4F5)])
              : (isDark
                  ? const [Color(0xFF1A1A1F), Color(0xFF121216)]
                  : const [Color(0xFFFFFFFF), Color(0xFFFAFAFA)]),
        ),
        border: Border.all(
          color: borderAccent.withValues(alpha: isDark ? 0.50 : 0.32),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.09),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dải 3 màu lá cờ Đức thanh mảnh trên đỉnh thẻ Flashcard
          const Row(
            children: [
              Expanded(child: SizedBox(height: 3.5, child: ColoredBox(color: Color(0xFF18181B)))),
              Expanded(child: SizedBox(height: 3.5, child: ColoredBox(color: Color(0xFFDC2626)))),
              Expanded(child: SizedBox(height: 3.5, child: ColoredBox(color: Color(0xFFEAB308)))),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hàng 1: Nhãn mặt gọn + Trạng thái + Ngôi sao (KHÔNG chèn Từ loại chung hàng để tránh bị cắt "Dan..." / "S...")
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF27272A)
                              : const Color(0xFF18181B),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          showAnswerSide ? 'MẶT SAU' : 'MẶT TRƯỚC',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Color(0xFFFACC15),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBadge.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusBadge.label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: statusBadge.color,
                          ),
                        ),
                      ),
                      if (widget.onToggleStarred != null)
                        IconButton(
                          tooltip:
                              card.isStarred ? 'Bỏ đánh sao' : 'Đánh dấu sao',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _toggleStar(card),
                          icon: Icon(
                            card.isStarred
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 20,
                            color: card.isStarred
                                ? const Color(0xFFCA8A04)
                                : Colors.grey.shade400,
                          ),
                        ),
                    ],
                  ),
                  // Hàng 2 (nếu có Từ loại): Hiển thị trọn vẹn 100% không bao giờ cắt chữ "Danh từ" / "Số từ"
                  if (card.trimmedPartOfSpeech.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF27272A)
                                : const Color(0xFFF4F4F5),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF3F3F46)
                                  : const Color(0xFFD4D4D8),
                            ),
                          ),
                          child: Text(
                            card.trimmedPartOfSpeech,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.grey.shade200
                                  : const Color(0xFF27272A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: showAnswerSide
                            ? _buildFlashAnswerContent(card, isDark)
                            : _buildFlashFrontContent(card, art, isDark),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      showAnswerSide
                          ? 'Chọn mức độ ghi nhớ bên dưới · Chạm thẻ để lật lại'
                          : 'Chạm vào thẻ để lật xem nghĩa & chi tiết',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlashFrontContent(
    StudyCardModel card,
    GermanArticle? art,
    bool isDark,
  ) {
    final wordText =
        art != null ? card.plainFrontWithoutArticle : card.displayFront;
    final bigFontSize = wordText.length > 42
        ? 18.0
        : (wordText.length > 22 ? 22.0 : 28.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (art != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: art.color.withValues(alpha: isDark ? 0.25 : 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: art.color.withValues(alpha: 0.55)),
            ),
            child: Text(
              '${art.badgeText} · ${art.meaningLabel}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: art.color,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          wordText,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: bigFontSize,
            fontWeight: FontWeight.w900,
            height: 1.25,
            letterSpacing: -0.3,
          ),
        ),
        if (card.trimmedExtraForms.isNotEmpty &&
            widget.primaryDeckType == StudyDeckType.language) ...[
          const SizedBox(height: 8),
          Text(
            card.trimmedExtraForms,
            textAlign: TextAlign.center,
            style: AppTheme.monoStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
        ],
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => _speak(card.spokenFront),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
            side: BorderSide(
              color: const Color(0xFFDC2626).withValues(alpha: 0.48),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.volume_up_rounded, size: 18),
          label: Text(
            'Nghe phát âm (${widget.ttsLanguageTag.split('-').first.toUpperCase()})',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _buildFlashAnswerContent(StudyCardModel card, bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          card.displayFront,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: card.germanArticle?.color ?? widget.accent,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          card.meaningVi,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: card.meaningVi.length > 60 ? 18 : 24,
            fontWeight: FontWeight.w900,
            height: 1.3,
          ),
        ),
        if (card.hasMeaningEn) ...[
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: () => _speak(card.trimmedMeaningEn, languageTag: 'en-US'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFCA8A04)
                    .withValues(alpha: isDark ? 0.24 : 0.12),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: const Color(0xFFCA8A04).withValues(alpha: 0.48),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'EN',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFCA8A04),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      card.trimmedMeaningEn,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.volume_up_rounded,
                    size: 15,
                    color: Color(0xFFCA8A04),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (card.trimmedExtraForms.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentAmber
                  .withValues(alpha: isDark ? 0.18 : 0.11),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              card.trimmedExtraForms,
              textAlign: TextAlign.center,
              style: AppTheme.monoStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? Colors.amber.shade200
                    : const Color(0xFF92400E),
              ),
            ),
          ),
        ],
        if (card.trimmedExample.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1F2630)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFCBD5E1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.format_quote_rounded,
                      size: 16,
                      color: Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        card.trimmedExample,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Đọc câu ví dụ',
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: () => _speak(card.trimmedExample),
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        size: 16,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
                if (card.trimmedExampleVi.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 22),
                    child: Text(
                      '→ ${card.trimmedExampleVi}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: isDark
                            ? Colors.grey.shade300
                            : const Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (card.trimmedNote.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Mẹo nhớ: ${card.trimmedNote}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BODY 2: TRẮC NGHIỆM 4 ĐÁP ÁN THÔNG MINH
  // ---------------------------------------------------------------------------

  Widget _buildQuizBody(bool isDark) {
    final availableDirections = <StudyQuizDirection>[
      StudyQuizDirection.frontToVi,
      StudyQuizDirection.viToFront,
      if (_hasEnglishCards) StudyQuizDirection.frontToEn,
      if (_hasEnglishCards) StudyQuizDirection.enToFront,
      if (widget.primaryDeckType == StudyDeckType.german || _hasGermanNounCards)
        StudyQuizDirection.germanArticle,
    ];

    if (_quizFinished) {
      final totalAnswers = _quizCorrect + _quizWrong;
      final accuracy =
          totalAnswers > 0 ? ((_quizCorrect / totalAnswers) * 100).round() : 0;
      return _buildSummaryView(
        isDark: isDark,
        color: StudySessionMode.quiz.color,
        title: 'Hoàn thành Trắc nghiệm!',
        subtitle:
            'Chính xác $accuracy% · Chuỗi đúng dài nhất $_quizBestCombo câu.',
        stats: [
          _SummaryStat('Đúng', '$_quizCorrect', StudyReviewRating.good.color),
          _SummaryStat('Sai', '$_quizWrong', StudyReviewRating.forgot.color),
          _SummaryStat('Combo Max', 'x$_quizBestCombo', StudyReviewRating.hard.color),
        ],
        primaryActionLabel: 'Làm lượt mới',
        onPrimaryAction: () => setState(() => _startQuiz(_quizDirection)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hàng chọn chiều hỏi trắc nghiệm
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final dir in availableDirections)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(
                        dir.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: _quizDirection == dir
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                      selected: _quizDirection == dir,
                      selectedColor: StudySessionMode.quiz.color
                          .withValues(alpha: isDark ? 0.34 : 0.18),
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _startQuiz(dir));
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_quizQueue.isEmpty)
          Expanded(
            child: _buildEmptyModePlaceholder(
              icon: Icons.quiz_rounded,
              color: StudySessionMode.quiz.color,
              title: _quizDirection == StudyQuizDirection.germanArticle
                  ? 'Chưa có danh từ gắn mạo từ der / die / das'
                  : 'Cần ít nhất 2 thẻ khác nghĩa để tạo Trắc nghiệm',
              message: _quizDirection == StudyQuizDirection.germanArticle
                  ? 'Hãy gắn mạo từ der, die hoặc das cho các danh từ tiếng Đức để mở chế độ đoán giống.'
                  : 'Bạn có thể thêm ít nhất 2 từ vào Album (hoặc ôn ngay bằng Flashcard trước!).',
              actionLabel: 'Chuyển sang Flashcard',
              onAction: () => _switchMode(StudySessionMode.flashcard),
            ),
          )
        else
          Expanded(
            child: _buildActiveQuizQuestion(isDark),
          ),
      ],
    );
  }

  Widget _buildActiveQuizQuestion(bool isDark) {
    final q = _quizQueue[_quizIndex];
    final answered = _quizSelectedOption != null;
    final isRetry = _quizRetriedIds.contains(q.card.id) &&
        _quizQueue.take(_quizIndex).any((prev) => prev.card.id == q.card.id);
    final progress = (_quizIndex + 1) / _quizQueue.length;
    final isArticleMode = q.direction == StudyQuizDirection.germanArticle;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Câu ${_quizIndex + 1}/${_quizQueue.length}',
                style: AppTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: StudySessionMode.quiz.color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor:
                        StudySessionMode.quiz.color.withValues(alpha: 0.14),
                    valueColor: AlwaysStoppedAnimation(
                      StudySessionMode.quiz.color,
                    ),
                  ),
                ),
              ),
              if (_quizCombo >= 2) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppTheme.amberGradient,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Combo x$_quizCombo',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (q.borrowedFromOtherDecks || !q.hasFullFourOptions) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF475569)
                    .withValues(alpha: isDark ? 0.24 : 0.09),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                !q.hasFullFourOptions
                    ? 'Đang hiện ${q.options.length} lựa chọn · Thêm tối thiểu 4 từ cùng chủ đề để mở đủ 4 đáp án.'
                    : 'Album có ít hơn 4 từ · Đã tự mượn thêm đáp án nhiễu từ các album khác cùng chủ đề.',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.grey.shade200 : const Color(0xFF334155),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Khung câu hỏi
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: isDark
                  ? const Color(0xFF1F2630)
                  : const Color(0xFFF1F5F9),
              border: Border.all(
                color: StudySessionMode.quiz.color
                    .withValues(alpha: isDark ? 0.45 : 0.30),
              ),
            ),
            child: Column(
              children: [
                if (isRetry)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: StudyReviewRating.forgot.color
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'Ôn lại câu vừa chọn nhầm',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: StudyReviewRating.forgot.color,
                      ),
                    ),
                  ),
                Text(
                  isArticleMode ? 'Chọn mạo từ đúng cho danh từ:' : q.direction.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  q.prompt,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: q.prompt.length > 36 ? 18 : 24,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                if (q.promptSub != null && q.promptSub!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    q.promptSub!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
                if (q.direction == StudyQuizDirection.frontToVi ||
                    q.direction == StudyQuizDirection.frontToEn ||
                    q.direction == StudyQuizDirection.enToFront) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _speak(
                      q.direction == StudyQuizDirection.enToFront
                          ? q.prompt
                          : q.card.spokenFront,
                      languageTag: q.direction == StudyQuizDirection.enToFront
                          ? 'en-US'
                          : widget.ttsLanguageTag,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: StudySessionMode.quiz.color,
                      visualDensity: VisualDensity.compact,
                      side: BorderSide(
                        color:
                            StudySessionMode.quiz.color.withValues(alpha: 0.45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.volume_up_rounded, size: 17),
                    label: const Text(
                      'Nghe phát âm',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Danh sách đáp án (4 đáp án chữ hoặc 3 nút màu der/die/das)
          if (isArticleMode)
            Row(
              children: [
                for (int i = 0; i < q.options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 9),
                  Expanded(
                    child: _buildArticleQuizTile(q, i, answered, isDark),
                  ),
                ],
              ],
            )
          else
            for (int i = 0; i < q.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _buildStandardQuizOptionTile(q, i, answered, isDark),
              ),

          // Thẻ giải thích nhanh sau khi trả lời
          if (answered) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: (_quizSelectedOption == q.correctIndex
                        ? AppTheme.accentEmerald
                        : AppTheme.accentCoral)
                    .withValues(alpha: isDark ? 0.16 : 0.09),
                border: Border.all(
                  color: (_quizSelectedOption == q.correctIndex
                          ? AppTheme.accentEmerald
                          : AppTheme.accentCoral)
                      .withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _quizSelectedOption == q.correctIndex
                            ? Icons.check_circle_rounded
                            : Icons.info_rounded,
                        size: 18,
                        color: _quizSelectedOption == q.correctIndex
                            ? AppTheme.accentEmerald
                            : AppTheme.accentCoral,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          _quizSelectedOption == q.correctIndex
                              ? 'Chính xác!'
                              : 'Đáp án đúng: ${q.correctOption}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: _quizSelectedOption == q.correctIndex
                                ? AppTheme.accentEmerald
                                : AppTheme.accentCoral,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Nghe từ gốc',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _speak(q.card.spokenFront),
                        icon: const Icon(Icons.volume_up_rounded, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${q.card.displayFront} — ${q.card.meaningVi}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (q.card.hasMeaningEn)
                    Text(
                      'Tiếng Anh: ${q.card.trimmedMeaningEn}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppTheme.aquaSplash
                            : AppTheme.aquaSplashDeep,
                      ),
                    ),
                  if (q.card.trimmedExtraForms.isNotEmpty)
                    Text(
                      'Bổ sung: ${q.card.trimmedExtraForms}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  if (q.card.trimmedExample.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '“${q.card.trimmedExample}”',
                            style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (q.card.trimmedExampleVi.isNotEmpty)
                            Text(
                              '→ ${q.card.trimmedExampleVi}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey.shade300
                                    : const Color(0xFF475569),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            BouncyTap(
              onTap: _nextQuizQuestion,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB91C1C), Color(0xFFDC2626)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Text(
                  _quizIndex + 1 >= _quizQueue.length
                      ? 'Xem tổng kết'
                      : 'Câu tiếp theo →',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildArticleQuizTile(
    StudyQuizQuestion q,
    int idx,
    bool answered,
    bool isDark,
  ) {
    final text = q.options[idx];
    final art = GermanArticle.tryParse(text);
    final baseColor = art?.color ?? AppTheme.primaryDeep;
    final isPicked = _quizSelectedOption == idx;
    final isCorrect = idx == q.correctIndex;

    Color border = baseColor.withValues(alpha: 0.45);
    Color bg = baseColor.withValues(alpha: isDark ? 0.16 : 0.08);
    if (answered) {
      if (isCorrect) {
        border = AppTheme.accentEmerald;
        bg = AppTheme.accentEmerald.withValues(alpha: isDark ? 0.28 : 0.16);
      } else if (isPicked) {
        border = AppTheme.accentCoral;
        bg = AppTheme.accentCoral.withValues(alpha: isDark ? 0.28 : 0.16);
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: answered ? null : () => _selectQuizOption(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: answered && (isCorrect || isPicked) ? 2 : 1.2),
        ),
        child: Column(
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: answered
                    ? (isCorrect
                        ? AppTheme.accentEmerald
                        : (isPicked ? AppTheme.accentCoral : baseColor))
                    : baseColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              art?.meaningLabel ?? '',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStandardQuizOptionTile(
    StudyQuizQuestion q,
    int idx,
    bool answered,
    bool isDark,
  ) {
    const letters = <String>['A', 'B', 'C', 'D'];
    final letter = idx < letters.length ? letters[idx] : '${idx + 1}';
    final isPicked = _quizSelectedOption == idx;
    final isCorrect = idx == q.correctIndex;

    Color border = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    Color bg = isDark ? const Color(0xFF1A2029) : Colors.white;
    Color badgeColor = StudySessionMode.quiz.color;

    if (answered) {
      if (isCorrect) {
        border = StudyReviewRating.good.color;
        bg = StudyReviewRating.good.color
            .withValues(alpha: isDark ? 0.24 : 0.13);
        badgeColor = StudyReviewRating.good.color;
      } else if (isPicked) {
        border = StudyReviewRating.forgot.color;
        bg = StudyReviewRating.forgot.color
            .withValues(alpha: isDark ? 0.24 : 0.13);
        badgeColor = StudyReviewRating.forgot.color;
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: answered ? null : () => _selectQuizOption(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: border,
            width: answered && (isCorrect || isPicked) ? 1.8 : 1.1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: isDark ? 0.26 : 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: badgeColor,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                q.options[idx],
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
            if (answered && isCorrect)
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.accentEmerald,
                size: 20,
              )
            else if (answered && isPicked)
              const Icon(
                Icons.cancel_rounded,
                color: AppTheme.accentCoral,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BODY 3: NỐI TỪ (MATCHING BOARD)
  // ---------------------------------------------------------------------------

  Widget _buildMatchingBody(bool isDark) {
    if (_matchFinished) {
      final totalAttempts = _matchPairsDone + _matchMistakes;
      final acc =
          totalAttempts > 0 ? ((_matchPairsDone / totalAttempts) * 100).round() : 100;
      return _buildSummaryView(
        isDark: isDark,
        color: StudySessionMode.matching.color,
        title: 'Nối sạch toàn bộ cặp từ!',
        subtitle:
            'Hoàn thành $_matchPairsDone cặp trong ${_formatDuration(_matchElapsedSec)}.',
        stats: [
          _SummaryStat(
            'Thời gian',
            _formatDuration(_matchElapsedSec),
            const Color(0xFF475569),
          ),
          _SummaryStat('Chính xác', '$acc%', StudyReviewRating.good.color),
          _SummaryStat('Nhầm', '$_matchMistakes', StudyReviewRating.forgot.color),
        ],
        primaryActionLabel: 'Chơi lại phá kỷ lục',
        onPrimaryAction: () =>
            setState(() => _startMatching(useEnglish: _matchUseEnglish)),
      );
    }

    if (_matchRounds.isEmpty) {
      return _buildEmptyModePlaceholder(
        icon: Icons.extension_rounded,
        color: AppTheme.accentEmerald,
        title: 'Cần ít nhất 2 cặp từ khác nhau để Nối từ',
        message: _matchUseEnglish
            ? 'Album này chưa có đủ 2 thẻ điền nghĩa tiếng Anh. Hãy chuyển về nối nghĩa tiếng Việt.'
            : 'Hãy thêm ít nhất 2 từ vào Album rồi quay lại thử thách Nối từ nhé!',
        actionLabel:
            _matchUseEnglish ? 'Chuyển sang nối Nghĩa Việt' : 'Ôn bằng Flashcard',
        onAction: () {
          if (_matchUseEnglish) {
            setState(() => _startMatching(useEnglish: false));
          } else {
            _switchMode(StudySessionMode.flashcard);
          }
        },
      );
    }

    final round = _matchRounds[_matchRoundIndex];
    final progress =
        _matchTotalPairs > 0 ? _matchPairsDone / _matchTotalPairs : 0.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Thanh trạng thái vòng + đồng hồ + chuyển Việt/Anh
          Row(
            children: [
              Text(
                'Vòng ${round.roundIndex + 1}/${round.totalRounds}',
                style: AppTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: StudySessionMode.matching.color,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF475569)
                      .withValues(alpha: isDark ? 0.26 : 0.11),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 13,
                      color: isDark
                          ? Colors.grey.shade200
                          : const Color(0xFF334155),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDuration(_matchElapsedSec),
                      style: AppTheme.monoStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? Colors.grey.shade200
                            : const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (_matchMistakes > 0)
                Text(
                  'Nhầm: $_matchMistakes',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: StudyReviewRating.forgot.color,
                  ),
                ),
              const Spacer(),
              if (_hasEnglishCards)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(
                      () => _startMatching(useEnglish: !_matchUseEnglish),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7E4B8B)
                          .withValues(alpha: isDark ? 0.24 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _matchUseEnglish ? 'Nối: Từ ↔ Anh' : 'Nối: Từ ↔ Việt',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF7E4B8B),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor:
                  StudySessionMode.matching.color.withValues(alpha: 0.14),
              valueColor:
                  AlwaysStoppedAnimation(StudySessionMode.matching.color),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Chạm 1 ô bên trái rồi chạm nghĩa tương ứng bên phải để ghép cặp',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 12),

          // Bảng 2 cột Nối từ
          Expanded(
            child: SingleChildScrollView(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        for (final tile in round.leftTiles)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: _MatchTileWidget(
                              tile: tile,
                              matched: _matchedIdsInRound.contains(tile.cardId),
                              selected: _selectedLeftId == tile.cardId,
                              wrong: _wrongLeftId == tile.cardId,
                              accent: isDark
                                  ? const Color(0xFFFACC15)
                                  : const Color(0xFF18181B),
                              isDark: isDark,
                              onTap: () => _tapLeftTile(tile.cardId),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      children: [
                        for (final tile in round.rightTiles)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: _MatchTileWidget(
                              tile: tile,
                              matched: _matchedIdsInRound.contains(tile.cardId),
                              selected: _selectedRightId == tile.cardId,
                              wrong: _wrongRightId == tile.cardId,
                              accent: const Color(0xFFDC2626),
                              isDark: isDark,
                              onTap: () => _tapRightTile(tile.cardId),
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
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BODY 4: GÕ TỪ (TYPING RECALL + CHỌN MẠO TỪ DER / DIE / DAS)
  // ---------------------------------------------------------------------------

  Widget _buildTypingBody(bool isDark, {required bool isKeyboardOpen}) {
    if (_typingQueue.isEmpty) {
      return _buildEmptyModePlaceholder(
        icon: Icons.keyboard_rounded,
        color: StudySessionMode.typing.color,
        title: 'Chưa có thẻ nào để luyện Gõ từ',
        message: 'Hãy thêm ít nhất 1 từ vựng vào Album rồi thử thách trí nhớ chủ động.',
      );
    }

    if (_typingFinished) {
      final total = _typingCorrect + _typingWrong;
      final acc = total > 0 ? ((_typingCorrect / total) * 100).round() : 0;
      return _buildSummaryView(
        isDark: isDark,
        color: StudySessionMode.typing.color,
        title: 'Hoàn thành luyện Gõ từ!',
        subtitle:
            'Chính xác $acc% · Chuỗi đúng dài nhất $_typingBestCombo thẻ.',
        stats: [
          _SummaryStat('Đúng', '$_typingCorrect', StudyReviewRating.good.color),
          _SummaryStat('Sai', '$_typingWrong', StudyReviewRating.forgot.color),
          _SummaryStat(
            'Combo Max',
            'x$_typingBestCombo',
            StudyReviewRating.hard.color,
          ),
        ],
        primaryActionLabel: 'Gõ lại lượt mới',
        onPrimaryAction: () =>
            setState(() => _startTyping(_currentTargets, shuffle: true)),
      );
    }

    final card = _liveCard(_typingQueue[_typingIndex]);
    final eval = _typingEvaluation;
    final answered = eval != null;
    final needsArticle =
        card.germanArticle != null && card.germanArticle!.isSingularGender;
    final isGermanMode =
        widget.primaryDeckType == StudyDeckType.german || card.germanArticle != null;
    final progress = (_typingIndex + 1) / _typingQueue.length;
    final isRetry = _typingRetriedIds.contains(card.id) &&
        _typingQueue.take(_typingIndex).any((prev) => prev.id == card.id);

    return SingleChildScrollView(
      controller: _typingScrollCtrl,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        18,
        isKeyboardOpen ? 8 : 12,
        18,
        isKeyboardOpen ? 14 : 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tiến độ + Combo + Xáo trộn
          Row(
            children: [
              Text(
                'Thẻ ${_typingIndex + 1}/${_typingQueue.length}',
                style: AppTheme.monoStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: StudySessionMode.typing.color,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: StudySessionMode.typing.color
                        .withValues(alpha: isDark ? 0.22 : 0.14),
                    valueColor: AlwaysStoppedAnimation(
                      StudySessionMode.typing.color,
                    ),
                  ),
                ),
              ),
              if (_typingCombo >= 2) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppTheme.amberGradient,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Combo x$_typingCombo',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
              IconButton(
                tooltip: 'Xáo trộn thẻ',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _startTyping(_currentTargets, shuffle: true));
                },
                icon: const Icon(Icons.shuffle_rounded, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Khung đề bài (Nghĩa Việt + gợi ý EN / Từ loại)
          Container(
            padding: EdgeInsets.all(isKeyboardOpen ? 11 : 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: isDark
                  ? const Color(0xFF1D1E24)
                  : const Color(0xFFF4F4F5),
              border: Border.all(
                color: StudySessionMode.typing.color
                    .withValues(alpha: isDark ? 0.48 : 0.32),
              ),
            ),
            child: Column(
              children: [
                if (isRetry)
                  Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: StudyReviewRating.forgot.color
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'Gõ lại từ vừa sai',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: StudyReviewRating.forgot.color,
                      ),
                    ),
                  ),
                Text(
                  needsArticle
                      ? 'Chọn mạo từ (der/die/das) & gõ từ tiếng Đức:'
                      : 'Gõ lại từ vựng / khái niệm đúng:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  card.meaningVi,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: card.meaningVi.length > 48 ? 17 : 22,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                if (card.hasMeaningEn || card.trimmedPartOfSpeech.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (card.trimmedPartOfSpeech.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF27272A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            card.trimmedPartOfSpeech,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      if (card.hasMeaningEn)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCA8A04)
                                .withValues(alpha: isDark ? 0.24 : 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'EN: ${card.trimmedMeaningEn}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFCA8A04),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (!answered) ...[
                  const SizedBox(height: 8),
                  if (_typingHintShown)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCA8A04)
                            .withValues(alpha: isDark ? 0.24 : 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Gợi ý: ${_buildTypingHintText(card)}',
                        style: AppTheme.monoStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFCA8A04),
                        ),
                      ),
                    )
                  else
                    TextButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() => _typingHintShown = true);
                      },
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.lightbulb_outline_rounded, size: 16),
                      label: const Text(
                        'Gợi ý chữ cái đầu',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Chọn mạo từ der / die / das nếu là danh từ tiếng Đức
          if (needsArticle) ...[
            Row(
              children: [
                for (final art in const [
                  GermanArticle.der,
                  GermanArticle.die,
                  GermanArticle.das,
                ]) ...[
                  if (art != GermanArticle.der) const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: answered
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _typingPickedArticle =
                                    _typingPickedArticle == art.value
                                        ? null
                                        : art.value;
                              });
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: _typingPickedArticle == art.value
                              ? art.color
                              : art.color.withValues(
                                  alpha: isDark ? 0.16 : 0.08,
                                ),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: art.color,
                            width:
                                _typingPickedArticle == art.value ? 2 : 1.1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          art.badgeText,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: _typingPickedArticle == art.value
                                ? Colors.white
                                : art.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
          ],

          // Ô gõ từ (gắn key để tự cuộn hiển thị rõ phía trên bàn phím cùng phím ä ö ü ß & nút Kiểm tra)
          Container(
            key: _typingInputKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _typingCtrl,
                  focusNode: _typingFocus,
                  enabled: !answered,
                  maxLength: 240,
                  textInputAction: TextInputAction.done,
                  scrollPadding: const EdgeInsets.only(bottom: 120),
                  onSubmitted: (_) => _submitTypingAnswer(),
                  decoration: InputDecoration(
                    isDense: isKeyboardOpen,
                    labelText: needsArticle
                        ? 'Gõ danh từ tiếng Đức (không cần gõ lại der/die/das)'
                        : 'Gõ đáp án của bạn...',
                    hintText: isGermanMode
                        ? 'VD: Apfel, verstehen...'
                        : 'Nhập đáp án...',
                    counterText: '',
                    suffixIcon: !answered && _typingCtrl.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Xóa',
                            onPressed: () {
                              _typingCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),

                // Phím nhanh ä ö ü ß Ä Ö Ü cho tiếng Đức
                if (isGermanMode && !answered) ...[
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final ch in const ['ä', 'ö', 'ü', 'ß', 'Ä', 'Ö', 'Ü'])
                        InkWell(
                          borderRadius: BorderRadius.circular(9),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _insertTypingUmlaut(ch);
                          },
                          child: Container(
                            width: 34,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: StudySessionMode.typing.color
                                  .withValues(alpha: isDark ? 0.22 : 0.11),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: StudySessionMode.typing.color
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              ch,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: isDark
                                    ? Colors.white
                                    : StudySessionMode.typing.color,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                SizedBox(height: isKeyboardOpen ? 9 : 12),

                if (!answered)
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () => _submitTypingAnswer(giveUp: true),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: isKeyboardOpen ? 11 : 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Xem đáp án',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _typingCtrl.text.trim().isEmpty
                              ? null
                              : () => _submitTypingAnswer(),
                          style: FilledButton.styleFrom(
                            backgroundColor: StudySessionMode.typing.color,
                            padding: EdgeInsets.symmetric(
                              vertical: isKeyboardOpen ? 11 : 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Kiểm tra',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          if (answered) ...[
            // Hộp phản hồi sau khi chấm điểm
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: (eval.isCorrect
                        ? StudyReviewRating.good.color
                        : StudyReviewRating.forgot.color)
                    .withValues(alpha: isDark ? 0.18 : 0.09),
                border: Border.all(
                  color: (eval.isCorrect
                          ? StudyReviewRating.good.color
                          : StudyReviewRating.forgot.color)
                      .withValues(alpha: 0.48),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        eval.isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 19,
                        color: eval.isCorrect
                            ? StudyReviewRating.good.color
                            : StudyReviewRating.forgot.color,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          eval.isCorrect
                              ? (eval.capitalizationNotice
                                  ? 'Chính xác! (Lưu ý viết hoa danh từ)'
                                  : 'Chính xác tuyệt đối!')
                              : (eval.articleMismatch && !eval.wordMismatch
                                  ? 'Đúng từ nhưng sai mạo từ!'
                                  : 'Chưa chính xác · Đáp án chuẩn:'),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: eval.isCorrect
                                ? StudyReviewRating.good.color
                                : StudyReviewRating.forgot.color,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Nghe phát âm',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _speak(card.spokenFront),
                        icon: const Icon(Icons.volume_up_rounded, size: 19),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${eval.expectedDisplay} — ${card.meaningVi}',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (card.trimmedExtraForms.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        'Bổ sung: ${card.trimmedExtraForms}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                  if (card.trimmedExample.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      '“${card.trimmedExample}”',
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (card.trimmedExampleVi.isNotEmpty)
                      Text(
                        '→ ${card.trimmedExampleVi}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.grey.shade300
                              : const Color(0xFF475569),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            BouncyTap(
              onTap: _nextTypingCard,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF15803D), Color(0xFF16A34A)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Text(
                  _typingIndex + 1 >= _typingQueue.length
                      ? 'Xem tổng kết'
                      : 'Thẻ tiếp theo →',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHARED SUMMARY & EMPTY VIEWS
  // ---------------------------------------------------------------------------

  Widget _buildEmptyModePlaceholder({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: Colors.grey.shade500,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(backgroundColor: color),
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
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

  Widget _buildSummaryView({
    required bool isDark,
    required Color color,
    required String title,
    required String subtitle,
    required List<_SummaryStat> stats,
    required String primaryActionLabel,
    required VoidCallback onPrimaryAction,
    String? secondaryActionLabel,
    VoidCallback? onSecondaryAction,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppTheme.amberGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentAmber.withValues(alpha: 0.34),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (int i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: stats[i]
                            .color
                            .withValues(alpha: isDark ? 0.18 : 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: stats[i].color.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            stats[i].value,
                            style: AppTheme.monoStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: stats[i].color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            stats[i].label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            if (secondaryActionLabel != null && onSecondaryAction != null) ...[
              OutlinedButton.icon(
                onPressed: onSecondaryAction,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppTheme.accentCoral),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: const Icon(
                  Icons.replay_rounded,
                  size: 18,
                  color: AppTheme.accentCoral,
                ),
                label: Text(
                  secondaryActionLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accentCoral,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton(
              onPressed: onPrimaryAction,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                primaryActionLabel,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Đóng phiên ôn tập',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat {
  const _SummaryStat(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;
}

class _ModeSwitchPill extends StatelessWidget {
  const _ModeSwitchPill({
    required this.mode,
    required this.active,
    required this.isDark,
    required this.onTap,
  });

  final StudySessionMode mode;
  final bool active;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBlackMode = mode.color.computeLuminance() < 0.08;
    final effectiveAccent =
        (isDark && isBlackMode) ? const Color(0xFFFACC15) : mode.color;
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? effectiveAccent.withValues(alpha: isDark ? 0.22 : 0.12)
              : (isDark
                  ? const Color(0xFF1F2026)
                  : const Color(0xFFF4F4F5)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? effectiveAccent
                : (isDark
                    ? const Color(0xFF3F3F46)
                    : const Color(0xFFD4D4D8)),
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              mode.icon,
              size: 13.5,
              color: active ? effectiveAccent : Colors.grey.shade500,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                mode.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active
                      ? (isDark ? Colors.white : effectiveAccent)
                      : Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashRatingButton extends StatelessWidget {
  const _FlashRatingButton({
    required this.label,
    required this.sub,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final String sub;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.22 : 0.12),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.48), width: 1.3),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchTileWidget extends StatelessWidget {
  const _MatchTileWidget({
    required this.tile,
    required this.matched,
    required this.selected,
    required this.wrong,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  final StudyMatchTile tile;
  final bool matched;
  final bool selected;
  final bool wrong;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    Color bg = isDark ? AppTheme.darkCardSurface : Colors.white;
    if (matched) {
      border = AppTheme.accentEmerald.withValues(alpha: 0.45);
      bg = AppTheme.accentEmerald.withValues(alpha: isDark ? 0.16 : 0.09);
    } else if (wrong) {
      border = AppTheme.accentCoral;
      bg = AppTheme.accentCoral.withValues(alpha: isDark ? 0.26 : 0.14);
    } else if (selected) {
      border = accent;
      bg = accent.withValues(alpha: isDark ? 0.24 : 0.12);
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: matched ? 0.42 : 1.0,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: matched ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: border,
              width: (selected || wrong) ? 2 : 1.1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (tile.badge != null && tile.badge!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  margin: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(
                    color: (tile.badgeColor ?? accent).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tile.badge!,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: tile.badgeColor ?? accent,
                    ),
                  ),
                ),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (matched) ...[
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppTheme.accentEmerald,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      tile.label,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.8,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHẾ ĐỘ NGHE RẢNH TAY (HANDS-FREE LISTENING PLAYER — ĐỌC TỪ → NGHĨA → VÍ DỤ)
// =============================================================================

/// Mở trình phát Nghe rảnh tay: tự động đọc nối tiếp Từ gốc → Nghĩa Việt → Câu ví dụ
/// cho danh sách thẻ đã chọn (rất hợp khi đi bộ, rửa chén hoặc trước khi ngủ).
Future<void> showStudyHandsFreeListeningSheet({
  required BuildContext context,
  required String sessionTitle,
  required String ttsLanguageTag,
  required List<StudyCardModel> cards,
  Future<bool> Function(String text, String languageTag)? onSpeak,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StudyHandsFreeSheet(
      sessionTitle: sessionTitle,
      ttsLanguageTag: ttsLanguageTag,
      cards: cards,
      onSpeak: onSpeak,
    ),
  );
}

class _StudyHandsFreeSheet extends StatefulWidget {
  const _StudyHandsFreeSheet({
    required this.sessionTitle,
    required this.ttsLanguageTag,
    required this.cards,
    this.onSpeak,
  });

  final String sessionTitle;
  final String ttsLanguageTag;
  final List<StudyCardModel> cards;
  final Future<bool> Function(String text, String languageTag)? onSpeak;

  @override
  State<_StudyHandsFreeSheet> createState() => _StudyHandsFreeSheetState();
}

class _StudyHandsFreeSheetState extends State<_StudyHandsFreeSheet> {
  late List<StudyCardModel> _queue;
  int _index = 0;
  bool _isPlaying = false;
  bool _repeatAll = true;
  bool _speakMeaningVi = true;
  bool _speakExample = true;
  int _pauseMs = 2400; // 1600 (Nhanh), 2400 (Vừa), 3800 (Chậm)
  String _stageLabel = 'Sẵn sàng phát âm tự động';
  int _generation = 0;
  Timer? _stepTimer;

  @override
  void initState() {
    super.initState();
    _queue = List<StudyCardModel>.from(widget.cards)..shuffle(math.Random());
  }

  @override
  void dispose() {
    _generation++;
    _stepTimer?.cancel();
    DeviceBridgeService.instance.stopSpeaking();
    super.dispose();
  }

  Future<void> _speakChunk(String text, String tag) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (widget.onSpeak != null) {
      await widget.onSpeak!(clean, tag);
      return;
    }
    await DeviceBridgeService.instance.speakText(
      clean,
      speechRate: tag.startsWith('de') ? 0.86 : 0.92,
      languageTag: tag,
    );
  }

  int _estimateSpeakMs(String text) {
    // Ước lượng thời lượng đọc dựa theo độ dài chuỗi + khoảng nghỉ cho người nghe nhẩm theo
    final base = (text.trim().length * 72).clamp(1100, 6200);
    return base + _pauseMs;
  }

  void _stopPlayback({String? status}) {
    _generation++;
    _stepTimer?.cancel();
    DeviceBridgeService.instance.stopSpeaking();
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _stageLabel = status ?? 'Đã tạm dừng';
      });
    }
  }

  void _startOrResume() {
    if (_queue.isEmpty) return;
    _generation++;
    _stepTimer?.cancel();
    setState(() => _isPlaying = true);
    _playCardSequence(_generation);
  }

  void _playCardSequence(int gen) {
    if (!mounted || !_isPlaying || gen != _generation || _queue.isEmpty) return;
    final card = _queue[_index];

    // Bước 1: Đọc từ gốc theo ngôn ngữ Album (VD: de-DE)
    final langCode = widget.ttsLanguageTag.split('-').first.toUpperCase();
    setState(() => _stageLabel = 'Đang đọc từ gốc ($langCode)...');
    _speakChunk(card.spokenFront, widget.ttsLanguageTag);

    _stepTimer = Timer(
      Duration(milliseconds: _estimateSpeakMs(card.spokenFront)),
      () {
        if (!mounted || !_isPlaying || gen != _generation) return;
        _playMeaningStep(gen, card);
      },
    );
  }

  void _playMeaningStep(int gen, StudyCardModel card) {
    if (_speakMeaningVi && card.meaningVi.trim().isNotEmpty) {
      setState(() => _stageLabel = 'Đang đọc nghĩa tiếng Việt...');
      _speakChunk(card.meaningVi, 'vi-VN');
      _stepTimer = Timer(
        Duration(milliseconds: _estimateSpeakMs(card.meaningVi)),
        () {
          if (!mounted || !_isPlaying || gen != _generation) return;
          _playExampleStep(gen, card);
        },
      );
    } else {
      _playExampleStep(gen, card);
    }
  }

  void _playExampleStep(int gen, StudyCardModel card) {
    if (_speakExample && card.trimmedExample.isNotEmpty) {
      setState(() => _stageLabel = 'Đang đọc câu ví dụ...');
      _speakChunk(card.trimmedExample, widget.ttsLanguageTag);
      _stepTimer = Timer(
        Duration(milliseconds: _estimateSpeakMs(card.trimmedExample)),
        () {
          if (!mounted || !_isPlaying || gen != _generation) return;
          _advanceToNextCard(gen);
        },
      );
    } else {
      _advanceToNextCard(gen);
    }
  }

  void _advanceToNextCard(int gen) {
    if (!mounted || !_isPlaying || gen != _generation) return;
    if (_index + 1 < _queue.length) {
      setState(() => _index++);
      _playCardSequence(gen);
    } else if (_repeatAll) {
      setState(() {
        _queue = List<StudyCardModel>.from(_queue)..shuffle(math.Random());
        _index = 0;
      });
      _playCardSequence(gen);
    } else {
      _stopPlayback(status: 'Đã phát hết ${_queue.length} thẻ');
    }
  }

  void _jumpBy(int delta) {
    if (_queue.isEmpty) return;
    HapticFeedback.selectionClick();
    final nextIdx = (_index + delta) % _queue.length;
    final resolved = nextIdx < 0 ? _queue.length - 1 : nextIdx;
    _generation++;
    _stepTimer?.cancel();
    DeviceBridgeService.instance.stopSpeaking();
    setState(() => _index = resolved);
    if (_isPlaying) {
      _playCardSequence(_generation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = _queue.isNotEmpty ? _queue[_index] : null;
    final art = card?.germanArticle;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4.5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          // Tiêu đề
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF18181B),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: const Color(0xFFFACC15).withValues(alpha: 0.65),
                    ),
                  ),
                  child: const Icon(
                    Icons.headphones_rounded,
                    color: Color(0xFFFACC15),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nghe rảnh tay',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${widget.sessionTitle} · ${_queue.length} thẻ',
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
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (card != null) ...[
                    Row(
                      children: [
                        Text(
                          'Thẻ ${_index + 1}/${_queue.length}',
                          style: AppTheme.monoStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: (_index + 1) / _queue.length,
                              minHeight: 5,
                              backgroundColor: const Color(0xFFDC2626)
                                  .withValues(alpha: 0.14),
                              valueColor: const AlwaysStoppedAnimation(
                                Color(0xFFDC2626),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Thẻ đang phát âm
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: isDark
                            ? const Color(0xFF1A1A1F)
                            : const Color(0xFFFAFAFA),
                        border: Border.all(
                          color: _isPlaying
                              ? const Color(0xFFDC2626).withValues(alpha: 0.6)
                              : (isDark
                                  ? const Color(0xFF3F3F46)
                                  : const Color(0xFFD4D4D8)),
                          width: _isPlaying ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 3.5,
                                  child: ColoredBox(color: Color(0xFF18181B)),
                                ),
                              ),
                              Expanded(
                                child: SizedBox(
                                  height: 3.5,
                                  child: ColoredBox(color: Color(0xFFDC2626)),
                                ),
                              ),
                              Expanded(
                                child: SizedBox(
                                  height: 3.5,
                                  child: ColoredBox(color: Color(0xFFEAB308)),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (_isPlaying
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFF52525B))
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    _stageLabel,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: _isPlaying
                                          ? const Color(0xFFDC2626)
                                          : Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                if (art != null) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: art.color.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Text(
                                      '${art.badgeText} · ${art.meaningLabel}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        color: art.color,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                Text(
                                  art != null
                                      ? card.plainFrontWithoutArticle
                                      : card.displayFront,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  card.meaningVi,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? Colors.grey.shade200
                                        : const Color(0xFF27272A),
                                  ),
                                ),
                                if (card.hasMeaningEn) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'EN: ${card.trimmedMeaningEn}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFCA8A04),
                                    ),
                                  ),
                                ],
                                if (card.trimmedExample.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    '“${card.trimmedExample}”',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (card.trimmedExampleVi.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(
                                        '→ ${card.trimmedExampleVi}',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.grey.shade500,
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
                    const SizedBox(height: 16),

                    // Hàng điều khiển phát nhạc: Lặp · Lùi · Phát/Tạm dừng · Tiếp · Trộn
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: _repeatAll
                              ? 'Đang bật lặp lại danh sách'
                              : 'Bật lặp lại danh sách',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            setState(() => _repeatAll = !_repeatAll);
                          },
                          icon: Icon(
                            Icons.repeat_rounded,
                            color: _repeatAll
                                ? const Color(0xFFCA8A04)
                                : Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton.filledTonal(
                          tooltip: 'Thẻ trước',
                          onPressed: () => _jumpBy(-1),
                          icon: const Icon(Icons.skip_previous_rounded),
                        ),
                        const SizedBox(width: 12),
                        BouncyTap(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            if (_isPlaying) {
                              _stopPlayback();
                            } else {
                              _startOrResume();
                            }
                          },
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFFB91C1C), Color(0xFFDC2626)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFDC2626)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Icon(
                              _isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton.filledTonal(
                          tooltip: 'Thẻ tiếp theo',
                          onPressed: () => _jumpBy(1),
                          icon: const Icon(Icons.skip_next_rounded),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Xáo trộn thứ tự',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            final wasPlaying = _isPlaying;
                            _stopPlayback(status: 'Đã xáo trộn lại danh sách');
                            setState(() {
                              _queue = List<StudyCardModel>.from(_queue)
                                ..shuffle(math.Random());
                              _index = 0;
                            });
                            if (wasPlaying) _startOrResume();
                          },
                          icon: const Icon(Icons.shuffle_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Tùy chọn nhịp nghỉ & nội dung đọc
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        FilterChip(
                          label: const Text(
                            'Đọc nghĩa Việt',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          selected: _speakMeaningVi,
                          onSelected: (v) =>
                              setState(() => _speakMeaningVi = v),
                        ),
                        FilterChip(
                          label: const Text(
                            'Đọc câu ví dụ',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          selected: _speakExample,
                          onSelected: (v) => setState(() => _speakExample = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Nhịp nghỉ:',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(width: 6),
                        for (final opt in const [
                          (ms: 1600, label: 'Nhanh'),
                          (ms: 2400, label: 'Vừa'),
                          (ms: 3800, label: 'Chậm'),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(
                                opt.label,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              selected: _pauseMs == opt.ms,
                              onSelected: (_) =>
                                  setState(() => _pauseMs = opt.ms),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
