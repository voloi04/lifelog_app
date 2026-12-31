import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/visual_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/study_model.dart';
import '../../services/device_bridge_service.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/global_search_sheet.dart'
    show foldVietnameseSearch, matchesExactSearchPhrase;
import '../../widgets/premium_ui.dart';
import 'study_session_sheet.dart';

/// Bảng màu chủ đề lá cờ nước Đức (Schwarz Đen · Rot Đỏ · Gold Vàng kim) cho trang Học tập.
/// Màu chính trên thanh điều hướng phía dưới là Đen (`#18181B`).
const Color kStudyAccent = Color(0xFF18181B);
const Color _kGermanBlack = Color(0xFF18181B);
const Color _kGermanRed = Color(0xFFDC2626);
const Color _kGermanGold = Color(0xFFCA8A04);
const Color _kGermanGoldBright = Color(0xFFFACC15);
const Color _kGermanGreen = Color(0xFF15803D);

enum _StudyCardFilter {
  all,
  needReview,
  newlyAdded,
  known,
  hard,
  forgot,
  starred,
  olderThan30Days,
  hasEnglish,
  der,
  die,
  das,
}

enum _StudyCardSort {
  random('Ngẫu nhiên'),
  newest('Mới nhất'),
  oldest('Cũ nhất'),
  weakFirst('Chưa thuộc trước'),
  wrongFirst('Hay sai trước'),
  starredFirst('Sao ưu tiên'),
  alphaAsc('A → Z');

  const _StudyCardSort(this.label);
  final String label;
}

enum _StudySessionScope {
  all,
  needReview,
  newlyAdded,
  known,
  hard,
  forgot,
  starred,
}

/// Trang Học tập & Album Từ vựng (Tiếng Đức làm trung tâm + hỗ trợ Ngoại ngữ khác & Đa chủ đề):
/// - Quản lý cuốn Album phân loại (Tiếng Đức / Ngoại ngữ / Đa chủ đề), kéo-thả sắp xếp, nhóm chủ đề.
/// - Thêm thẻ từ vựng chi tiết (mạo từ der/die/das màu chuẩn, nghĩa Việt, nghĩa Anh, từ loại, số nhiều/chia động từ, ví dụ, mẹo nhớ, bẫy trắc nghiệm) + dán hàng loạt (Bulk Paste).
/// - 3 chế độ ôn tập cốt lõi: Flashcard lật 3D + TTS phát âm, Trắc nghiệm 4 đáp án thông minh (+ đố mạo từ der/die/das), Nối từ theo vòng.
class StudyTab extends StatefulWidget {
  const StudyTab({
    super.key,
    required this.decks,
    required this.cards,
    this.focusDeckId,
    this.focusVersion = 0,
    required this.onCreateDeck,
    required this.onUpdateDeck,
    required this.onReorderDecks,
    required this.onDeleteDeck,
    required this.onCreateCard,
    required this.onCreateCardsBatch,
    this.onMergeDuplicateCardsBatch,
    required this.onUpdateCard,
    required this.onToggleCardStarred,
    required this.onRecordCardReview,
    this.onBatchRecordCardReview,
    this.onMoveCardsBatch,
    required this.onResetDeckProgress,
    required this.onDeleteCard,
    this.onDeleteCardsBatch,
    this.onExportStudyJson,
    this.onImportStudyJson,
    this.onSpeak,
  });

  final List<StudyDeckModel> decks;
  final List<StudyCardModel> cards;
  final String? focusDeckId;
  final int focusVersion;

  final Future<String?> Function({
    required String title,
    String? description,
    required StudyDeckType deckType,
    String? groupName,
    required String colorHex,
    String? iconKey,
    String? ttsLanguageTag,
  }) onCreateDeck;

  final Future<void> Function({
    required String deckId,
    required String title,
    String? description,
    required StudyDeckType deckType,
    String? groupName,
    required String colorHex,
    String? iconKey,
    String? ttsLanguageTag,
  }) onUpdateDeck;

  final Future<void> Function(List<String> orderedIds) onReorderDecks;
  final Future<void> Function(StudyDeckModel deck) onDeleteDeck;

  final Future<void> Function({
    required String deckId,
    required String front,
    required String meaningVi,
    String? meaningEn,
    String? article,
    String? partOfSpeech,
    String? extraForms,
    String? example,
    String? exampleVi,
    String? note,
    List<String> customDistractors,
  }) onCreateCard;

  final Future<int> Function({
    required String deckId,
    required List<StudyBulkCardDraft> drafts,
  }) onCreateCardsBatch;

  final Future<int> Function({
    required List<({StudyCardModel existing, StudyBulkCardDraft draft})> pairs,
  })? onMergeDuplicateCardsBatch;

  final Future<void> Function({
    required String cardId,
    required String deckId,
    required String front,
    required String meaningVi,
    String? meaningEn,
    String? article,
    String? partOfSpeech,
    String? extraForms,
    String? example,
    String? exampleVi,
    String? note,
    List<String> customDistractors,
  }) onUpdateCard;

  final Future<void> Function(String cardId, bool starred) onToggleCardStarred;
  final Future<void> Function(StudyCardModel card, StudyReviewRating rating)
      onRecordCardReview;
  final Future<int> Function(
    List<StudyCardModel> cards,
    StudyReviewRating rating,
  )? onBatchRecordCardReview;
  final Future<int> Function({
    required List<String> cardIds,
    required String targetDeckId,
  })? onMoveCardsBatch;
  final Future<void> Function(String deckId) onResetDeckProgress;
  final Future<void> Function(StudyCardModel card) onDeleteCard;
  final Future<int> Function(List<String> cardIds)? onDeleteCardsBatch;
  final Future<void> Function({
    required List<StudyDeckModel> decks,
    required List<StudyCardModel> cards,
    String? label,
  })? onExportStudyJson;
  final Future<void> Function()? onImportStudyJson;
  final Future<bool> Function(String text, String languageTag)? onSpeak;

  @override
  State<StudyTab> createState() => _StudyTabState();
}

class _StudyTabState extends State<StudyTab> {
  static const int _kInitialCardLimit = 6;
  static const int _kCardPageStep = 10;

  final TextEditingController _searchCtrl = TextEditingController();

  StudyDeckType? _typeFilter;
  String? _groupFilter;
  String? _selectedDeckId; // null = Tất cả Album (trong bộ lọc hiện tại)
  final Set<String> _mergedDeckIds = <String>{}; // Ôn gộp nhiều Album tùy chọn

  _StudySessionScope _sessionScope = _StudySessionScope.all;
  int? _sessionSizeLimit; // null = Tất cả, hoặc 10 / 20 / 30 thẻ mỗi phiên
  _StudyCardFilter _cardFilter = _StudyCardFilter.all;
  _StudyCardSort _cardSort = _StudyCardSort.random;
  int _randomSeed = DateTime.now().millisecondsSinceEpoch;
  int _visibleCardLimit = _kInitialCardLimit;
  bool _selectionMode = false;
  final Set<String> _selectedCardIds = <String>{};

  final Map<String, bool> _localStarOverrides = <String, bool>{};

  @override
  void initState() {
    super.initState();
    _applyFocusDeck(widget.focusDeckId);
  }

  @override
  void didUpdateWidget(covariant StudyTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusVersion != oldWidget.focusVersion &&
        widget.focusDeckId != null) {
      _applyFocusDeck(widget.focusDeckId);
    }
    if (_selectedDeckId != null &&
        !widget.decks.any((d) => d.id == _selectedDeckId)) {
      _selectedDeckId = null;
    }
    _mergedDeckIds.removeWhere((id) => !widget.decks.any((d) => d.id == id));
    if (_selectedCardIds.isNotEmpty) {
      final existingCardIds = <String>{for (final c in widget.cards) c.id};
      _selectedCardIds.removeWhere((id) => !existingCardIds.contains(id));
      if (_selectedCardIds.isEmpty && _selectionMode) {
        _selectionMode = false;
      }
    }
    if (_localStarOverrides.isNotEmpty) {
      final byId = <String, StudyCardModel>{
        for (final c in widget.cards) c.id: c,
      };
      _localStarOverrides.removeWhere((id, localStar) {
        final remote = byId[id];
        return remote == null || remote.isStarred == localStar;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applyFocusDeck(String? deckId) {
    final clean = (deckId ?? '').trim();
    if (clean.isEmpty) return;
    if (widget.decks.any((d) => d.id == clean)) {
      _selectedDeckId = clean;
      _typeFilter = null;
      _groupFilter = null;
      _mergedDeckIds.clear();
    }
  }

  StudyDeckModel? _findDeckById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final d in widget.decks) {
      if (d.id == id) return d;
    }
    return null;
  }

  bool _isCardStarred(StudyCardModel card) =>
      _localStarOverrides[card.id] ?? card.isStarred;

  Future<void> _handleToggleStar(StudyCardModel card, [bool? explicit]) async {
    HapticFeedback.selectionClick();
    final next = explicit ?? !_isCardStarred(card);
    setState(() => _localStarOverrides[card.id] = next);
    await widget.onToggleCardStarred(card.id, next);
  }

  Future<void> _speakCard(StudyCardModel card, {String? overrideLocale}) async {
    final deck = _findDeckById(card.deckId);
    final locale = overrideLocale ?? deck?.effectiveTtsLocale ?? 'de-DE';
    final text = overrideLocale == 'en-US' ? card.trimmedMeaningEn : card.spokenFront;
    if (text.trim().isEmpty) return;
    HapticFeedback.selectionClick();
    if (widget.onSpeak != null) {
      await widget.onSpeak!(text, locale);
      return;
    }
    await DeviceBridgeService.instance.speakText(
      text,
      speechRate: locale.startsWith('de') ? 0.88 : 0.92,
      languageTag: locale,
    );
  }

  void _launchSession(
    StudySessionMode mode, {
    required List<StudyCardModel> scopeCards,
    required List<StudyCardModel> deckPoolCards,
    required StudyDeckModel? activeDeck,
  }) {
    if (scopeCards.isEmpty) {
      XpCelebrationOverlay.show(
        context,
        message: 'Chưa có thẻ phù hợp trong phạm vi ôn hiện tại.',
        accent: AppTheme.accentWarm,
      );
      return;
    }

    final pickedCards = StudySessionSampler.pickCards(
      cards: scopeCards,
      limit: _sessionSizeLimit,
    );

    final primaryType = activeDeck?.deckType ??
        _typeFilter ??
        _findDeckById(pickedCards.first.deckId)?.deckType ??
        StudyDeckType.german;
    final ttsLocale = activeDeck?.effectiveTtsLocale ??
        _findDeckById(pickedCards.first.deckId)?.effectiveTtsLocale ??
        primaryType.defaultTtsLocale;
    final accent = activeDeck != null
        ? colorFromHex(activeDeck.colorHex)
        : primaryType.color;

    // Kho thẻ cùng loại chủ đề trên toàn bộ các Album khác (dùng cho Tầng 3 Smart Quiz 4 đáp án)
    final sameTypeDeckIds = <String>{
      for (final d in widget.decks)
        if (d.deckType == primaryType) d.id,
    };
    final sameTypePool = widget.cards
        .where((c) => sameTypeDeckIds.contains(c.deckId))
        .toList();

    final title = activeDeck != null
        ? activeDeck.title
        : (_mergedDeckIds.isNotEmpty
            ? 'Ôn gộp ${_mergedDeckIds.length} Album'
            : (_typeFilter != null
                ? 'Tất cả ${_typeFilter!.label}'
                : 'Tất cả Album'));

    showStudySessionSheet(
      context: context,
      mode: mode,
      sessionTitle: title,
      accent: accent,
      primaryDeckType: primaryType,
      ttsLanguageTag: ttsLocale,
      targetCards: pickedCards,
      deckPoolCards: deckPoolCards,
      sameTypePoolCards: sameTypePool,
      onRecordReview: widget.onRecordCardReview,
      onToggleStarred: (card, starred) => _handleToggleStar(card, starred),
      onSpeak: widget.onSpeak,
    );
  }

  void _launchHandsFree({
    required List<StudyCardModel> scopeCards,
    required StudyDeckModel? activeDeck,
  }) {
    if (scopeCards.isEmpty) {
      XpCelebrationOverlay.show(
        context,
        message: 'Chưa có thẻ phù hợp để phát Nghe rảnh tay.',
        accent: AppTheme.accentWarm,
      );
      return;
    }
    final pickedCards = StudySessionSampler.pickCards(
      cards: scopeCards,
      limit: _sessionSizeLimit,
    );
    final primaryType = activeDeck?.deckType ??
        _typeFilter ??
        _findDeckById(pickedCards.first.deckId)?.deckType ??
        StudyDeckType.german;
    final ttsLocale = activeDeck?.effectiveTtsLocale ??
        _findDeckById(pickedCards.first.deckId)?.effectiveTtsLocale ??
        primaryType.defaultTtsLocale;
    final title = activeDeck != null
        ? activeDeck.title
        : (_mergedDeckIds.isNotEmpty
            ? 'Ôn gộp ${_mergedDeckIds.length} Album'
            : 'Tất cả Album');

    showStudyHandsFreeListeningSheet(
      context: context,
      sessionTitle: title,
      ttsLanguageTag: ttsLocale,
      cards: pickedCards,
      onSpeak: widget.onSpeak,
    );
  }

  Future<void> _copyCardsAsPipeText(
    List<StudyCardModel> cards,
    String label,
  ) async {
    if (cards.isEmpty) {
      XpCelebrationOverlay.show(
        context,
        message: 'Chưa có thẻ nào để xuất văn bản "|".',
        accent: AppTheme.accentWarm,
      );
      return;
    }
    final exported = StudyBulkExporter.exportDeckToPipeText(cards);
    await Clipboard.setData(ClipboardData(text: exported));
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    XpCelebrationOverlay.show(
      context,
      message: 'Đã sao chép ${cards.length} thẻ ($label) dạng "|"',
      accent: _kGermanGreen,
    );
  }

  void _openStatusGuideDialog() {
    showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: _kGermanGold, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Cách phân loại & Quản lý từ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '• Cần ôn: Gồm các từ chưa ôn lần nào, từ bấm "Chưa nhớ", và các từ đã đến hẹn nhắc lại theo lịch giãn dần (1 → 3 → 7 → 14 → 30 ngày). Khi bạn bấm "Đã thuộc", từ sẽ rời khỏi "Cần ôn" ngay lập tức cho tới ngày hẹn kế tiếp.',
                style: TextStyle(fontSize: 12.5, height: 1.45),
              ),
              SizedBox(height: 8),
              Text(
                '• Mới thêm: Giữ lại mẻ từ vừa nhập trong 3 ngày để bạn cày kỹ (nếu làm đúng 3 lần liên tiếp sẽ tự tốt nghiệp sớm). Riêng từ chưa ôn lần nào sẽ luôn nằm ở "Mới thêm" để không bị trôi.',
                style: TextStyle(fontSize: 12.5, height: 1.45),
              ),
              SizedBox(height: 8),
              Text(
                '• Đã thuộc / Hơi quên / Chưa nhớ: Phản ánh đúng đánh giá gần nhất của bạn trên từng thẻ.',
                style: TextStyle(fontSize: 12.5, height: 1.45),
              ),
              SizedBox(height: 8),
              Text(
                '• Quản lý khi quá nhiều từ: Bấm "Chọn" ở đầu Danh sách (có thể lọc trước theo "Đã thuộc" hoặc "Cũ >30 ngày"), rồi bấm "Chuyển Album" để tách sang Album chủ đề hoặc Album Lưu trữ chỉ trong 1 chạm!',
                style: TextStyle(fontSize: 12.5, height: 1.45),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _kGermanBlack),
            onPressed: () => Navigator.pop(dCtx),
            child: const Text(
              'Đã hiểu',
              style: TextStyle(color: _kGermanGoldBright),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openBatchMoveDeckSheet(List<String> cardIds) async {
    if (cardIds.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final sortedDecks = StudyDeckModel.sortDecks(widget.decks);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.78,
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                const Icon(
                  Icons.drive_file_move_rounded,
                  color: _kGermanGold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chuyển ${cardIds.length} thẻ sang Album',
                    style: const TextStyle(
                      fontSize: 16,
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
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _openQuickCreateDeckAndMove(cardIds);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _kGermanRed,
                side: BorderSide(color: _kGermanRed.withValues(alpha: 0.55)),
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.create_new_folder_rounded, size: 18),
              label: const Text(
                '+ Tạo Album mới & chuyển ngay vào đó',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: sortedDecks.length,
                itemBuilder: (_, i) {
                  final d = sortedDecks[i];
                  final count =
                      widget.cards.where((c) => c.deckId == d.id).length;
                  final isCurrent = d.id == _selectedDeckId;
                  return Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: VisualIconBadge(
                        preset: VisualIcons.resolve(
                          iconKey: d.iconKey,
                          fallbackText: d.title,
                          defaultKey: 'study',
                        ),
                        size: 36,
                        overrideColor: colorFromHex(d.colorHex),
                      ),
                      title: Text(
                        d.title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        '${d.deckType.shortLabel}${d.normalizedGroupName.isNotEmpty ? ' · ${d.normalizedGroupName}' : ''} · $count thẻ${isCurrent ? ' (Đang mở)' : ''}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      trailing: isCurrent
                          ? const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: _kGermanGold,
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: isCurrent
                          ? null
                          : () async {
                              Navigator.pop(ctx);
                              await _executeMoveCardsBatch(cardIds, d.id);
                            },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openQuickCreateDeckAndMove(List<String> cardIds) async {
    final titleCtrl = TextEditingController();
    final groupCtrl = TextEditingController();
    bool saving = false;
    final activeDeck = _findDeckById(_selectedDeckId);
    final baseType = activeDeck?.deckType ?? _typeFilter ?? StudyDeckType.german;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SheetControllersOwner(
        controllers: [titleCtrl, groupCtrl],
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Container(
              padding: EdgeInsets.fromLTRB(18, 14, 18, 18 + bottomInset),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Tạo Album mới & chuyển ${cardIds.length} thẻ',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleCtrl,
                    maxLength: 60,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Tên Album mới *',
                      hintText: 'VD: Từ đã thuộc (Lưu trữ) hoặc A1 · Đồ ăn',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: groupCtrl,
                    maxLength: 36,
                    decoration: const InputDecoration(
                      labelText: 'Nhóm chủ đề (tùy chọn)',
                      hintText: 'VD: Tiếng Đức A1',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _kGermanRed,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            final title = titleCtrl.text.trim();
                            if (title.isEmpty) return;
                            setModalState(() => saving = true);
                            try {
                              final newDeckId = await widget.onCreateDeck(
                                title: title,
                                deckType: baseType,
                                groupName: groupCtrl.text.trim(),
                                colorHex: colorToHex(baseType.color),
                                iconKey: 'study',
                                ttsLanguageTag: baseType.defaultTtsLocale,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (newDeckId != null && newDeckId.isNotEmpty) {
                                await _executeMoveCardsBatch(
                                  cardIds,
                                  newDeckId,
                                );
                              }
                            } finally {
                              if (ctx.mounted) {
                                setModalState(() => saving = false);
                              }
                            }
                          },
                    child: Text(
                      saving
                          ? 'Đang tạo & chuyển...'
                          : 'Tạo & chuyển ${cardIds.length} thẻ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _executeMoveCardsBatch(
    List<String> cardIds,
    String targetDeckId,
  ) async {
    if (widget.onMoveCardsBatch != null) {
      await widget.onMoveCardsBatch!(
        cardIds: cardIds,
        targetDeckId: targetDeckId,
      );
    } else {
      final byId = <String, StudyCardModel>{
        for (final c in widget.cards) c.id: c,
      };
      for (final id in cardIds) {
        final c = byId[id];
        if (c == null) continue;
        await widget.onUpdateCard(
          cardId: c.id,
          deckId: targetDeckId,
          front: c.front,
          meaningVi: c.meaningVi,
          meaningEn: c.meaningEn,
          article: c.article,
          partOfSpeech: c.partOfSpeech,
          extraForms: c.extraForms,
          example: c.example,
          exampleVi: c.exampleVi,
          note: c.note,
          customDistractors: c.customDistractors,
        );
      }
    }
    if (mounted) {
      setState(() {
        _selectionMode = false;
        _selectedCardIds.clear();
      });
    }
  }

  Future<void> _executeBatchRate(
    List<StudyCardModel> cards,
    StudyReviewRating rating,
  ) async {
    if (cards.isEmpty) return;
    if (widget.onBatchRecordCardReview != null) {
      await widget.onBatchRecordCardReview!(cards, rating);
    } else {
      for (final c in cards) {
        await widget.onRecordCardReview(c, rating);
      }
    }
    if (mounted) {
      setState(() {
        _selectionMode = false;
        _selectedCardIds.clear();
      });
    }
  }

  Future<void> _confirmBatchDeleteCards(List<String> cardIds) async {
    if (cardIds.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text(
          'Xóa các thẻ đã chọn?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Sẽ xóa vĩnh viễn ${cardIds.length} thẻ từ vựng khỏi Album và trên Firestore. Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _kGermanRed),
            onPressed: () => Navigator.pop(dCtx, true),
            child: Text(
              'Xóa ${cardIds.length} thẻ',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (widget.onDeleteCardsBatch != null) {
      await widget.onDeleteCardsBatch!(cardIds);
    } else {
      final byId = <String, StudyCardModel>{
        for (final c in widget.cards) c.id: c,
      };
      for (final id in cardIds) {
        final c = byId[id];
        if (c != null) await widget.onDeleteCard(c);
      }
    }
    if (mounted) {
      setState(() {
        _selectionMode = false;
        _selectedCardIds.clear();
      });
    }
  }

  // ===========================================================================
  // HỘP THOẠI TẠO / SỬA ALBUM (DECK)
  // ===========================================================================

  void _openDeckEditorSheet({
    StudyDeckModel? existing,
    StudyDeckType initialType = StudyDeckType.german,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final groupCtrl = TextEditingController(text: existing?.groupName ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    StudyDeckType deckType = existing?.deckType ?? initialType;
    String colorHex = existing?.colorHex ??
        (deckType == StudyDeckType.german
            ? '#18181B'
            : (deckType == StudyDeckType.language ? '#DC2626' : '#CA8A04'));
    String iconKey = existing?.iconKey ??
        (deckType == StudyDeckType.german
            ? 'study'
            : (deckType == StudyDeckType.language ? 'book' : 'code'));
    String ttsTag = existing?.effectiveTtsLocale ?? deckType.defaultTtsLocale;
    bool saving = false;

    final existingGroups = <String>{
      for (final d in widget.decks)
        if (d.normalizedGroupName.isNotEmpty) d.normalizedGroupName,
      'Tiếng Đức A1',
      'Tiếng Đức A2',
      'Tiếng Đức B1',
      'Tiếng Anh',
      'Chuyên ngành / IT',
    }.toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SheetControllersOwner(
        controllers: [titleCtrl, groupCtrl, descCtrl],
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final deckCardsCount = isEdit
                ? widget.cards.where((c) => c.deckId == existing.id).length
                : 0;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + bottomInset),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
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
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        VisualIconBadge(
                          preset: VisualIcons.resolve(
                            iconKey: iconKey,
                            defaultKey: 'study',
                          ),
                          size: 38,
                          overrideColor: colorFromHex(colorHex),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isEdit
                                ? 'Chỉnh sửa Album học tập'
                                : 'Tạo Album học tập mới',
                            style: const TextStyle(
                              fontSize: 16.5,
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

                    Text(
                      'Loại chủ đề',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (int i = 0; i < StudyDeckType.values.length; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(13),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                final nextType = StudyDeckType.values[i];
                                setModalState(() {
                                  deckType = nextType;
                                  ttsTag = nextType.defaultTtsLocale;
                                  if (!isEdit) {
                                    colorHex = colorToHex(nextType.color);
                                  }
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: deckType == StudyDeckType.values[i]
                                      ? StudyDeckType.values[i].color.withValues(
                                          alpha: isDark ? 0.25 : 0.13,
                                        )
                                      : (isDark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: deckType == StudyDeckType.values[i]
                                        ? StudyDeckType.values[i].color
                                        : (isDark
                                            ? AppTheme.darkBorder
                                            : AppTheme.lightBorder),
                                    width: deckType == StudyDeckType.values[i]
                                        ? 1.5
                                        : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      StudyDeckType.values[i].colorIcon,
                                      size: 18,
                                      color: StudyDeckType.values[i].color,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      StudyDeckType.values[i].shortLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight:
                                            deckType == StudyDeckType.values[i]
                                                ? FontWeight.w800
                                                : FontWeight.w600,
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
                    const SizedBox(height: 12),

                    TextField(
                      controller: titleCtrl,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: 'Tên Album *',
                        hintText: deckType == StudyDeckType.german
                            ? 'VD: Tiếng Đức A1 · Đồ ăn & Nhà bếp'
                            : (deckType == StudyDeckType.language
                                ? 'VD: IELTS Writing Band 7.0'
                                : 'VD: Java OOP & Design Patterns'),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: groupCtrl,
                      maxLength: 36,
                      decoration: const InputDecoration(
                        labelText: 'Nhóm chủ đề (tùy chọn — để lọc nhanh)',
                        hintText: 'VD: Tiếng Đức A1, Tiếng Anh, Java...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: [
                        for (final g in existingGroups.take(6))
                          ActionChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              g,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () {
                              groupCtrl.text = g;
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: descCtrl,
                      maxLength: 240,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả ngắn (tùy chọn)',
                        hintText: 'Mục tiêu học hoặc ghi chú cho cuốn album này...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      'Giọng phát âm mặc định (TTS)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final opt in kStudyTtsLanguageOptions)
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
                                selected: ttsTag == opt.tag,
                                onSelected: (_) =>
                                    setModalState(() => ttsTag = opt.tag),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'Biểu tượng Album',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    VisualIconPicker(
                      selectedKey: iconKey,
                      onSelected: (preset) =>
                          setModalState(() => iconKey = preset.key),
                    ),
                    const SizedBox(height: 10),
                    ColorPickerRow(
                      label: 'Màu sắc Album',
                      selectedHex: colorHex,
                      onChanged: (hex) => setModalState(() => colorHex = hex),
                    ),
                    const SizedBox(height: 16),

                    FilledButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final title = titleCtrl.text.trim();
                              if (title.isEmpty) return;
                              setModalState(() => saving = true);
                              try {
                                if (isEdit) {
                                  await widget.onUpdateDeck(
                                    deckId: existing.id,
                                    title: title,
                                    description: descCtrl.text.trim(),
                                    deckType: deckType,
                                    groupName: groupCtrl.text.trim(),
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                    ttsLanguageTag: ttsTag,
                                  );
                                } else {
                                  final newId = await widget.onCreateDeck(
                                    title: title,
                                    description: descCtrl.text.trim(),
                                    deckType: deckType,
                                    groupName: groupCtrl.text.trim(),
                                    colorHex: colorHex,
                                    iconKey: iconKey,
                                    ttsLanguageTag: ttsTag,
                                  );
                                  if (newId != null && mounted) {
                                    setState(() {
                                      _selectedDeckId = newId;
                                      _mergedDeckIds.clear();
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
                        backgroundColor: colorFromHex(colorHex),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        saving
                            ? 'Đang lưu...'
                            : (isEdit ? 'Lưu thay đổi Album' : 'Tạo Album'),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    if (isEdit) ...[
                      if (deckCardsCount > 0) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final deckCards = widget.cards
                                .where((c) => c.deckId == existing.id)
                                .toList();
                            Navigator.pop(ctx);
                            await _copyCardsAsPipeText(
                              deckCards,
                              existing.title,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _kGermanGold,
                            side: BorderSide(
                              color: _kGermanGold.withValues(alpha: 0.6),
                            ),
                          ),
                          icon: const Icon(Icons.copy_all_rounded, size: 17),
                          label: Text(
                            'Sao chép $deckCardsCount thẻ dạng "|"',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (deckCardsCount > 0)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await _confirmResetDeckProgress(existing);
                                },
                                icon: const Icon(Icons.refresh_rounded, size: 17),
                                label: const Text(
                                  'Reset tiến độ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          if (deckCardsCount > 0) const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await _confirmDeleteDeck(
                                  existing,
                                  deckCardsCount,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.accentCoral,
                                side: const BorderSide(
                                  color: AppTheme.accentCoral,
                                ),
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 17,
                              ),
                              label: const Text(
                                'Xóa Album',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmResetDeckProgress(StudyDeckModel deck) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text(
          'Đặt lại tiến độ ghi nhớ?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Toàn bộ thẻ trong Album "${deck.title}" sẽ về trạng thái "Mới" để bạn ôn lại từ đầu (không xóa thẻ).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dCtx, true),
            child: const Text('Đặt lại'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onResetDeckProgress(deck.id);
    }
  }

  Future<void> _confirmDeleteDeck(StudyDeckModel deck, int cardCount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text(
          'Xóa Album học tập?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Xóa Album "${deck.title}" sẽ xóa luôn $cardCount thẻ bên trong. Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentCoral,
            ),
            onPressed: () => Navigator.pop(dCtx, true),
            child: const Text(
              'Xóa Album',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      if (_selectedDeckId == deck.id && mounted) {
        setState(() => _selectedDeckId = null);
      }
      await widget.onDeleteDeck(deck);
    }
  }

  // ===========================================================================
  // HỘP THOẠI THÊM / SỬA THẺ TỪ VỰNG (CARD EDITOR + PHÍM NHANH ä ö ü ß)
  // ===========================================================================

  void _insertTextAtCursor(TextEditingController ctrl, String insertion) {
    final text = ctrl.text;
    final sel = ctrl.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final nextText = text.replaceRange(start, end, insertion);
    ctrl.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + insertion.length),
    );
  }

  void _openCardEditorSheet({
    StudyCardModel? existing,
    StudyDeckModel? defaultDeck,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (widget.decks.isEmpty) {
      _openDeckEditorSheet();
      return;
    }

    final isEdit = existing != null;
    String targetDeckId = existing?.deckId ??
        defaultDeck?.id ??
        _selectedDeckId ??
        widget.decks.first.id;
    if (!widget.decks.any((d) => d.id == targetDeckId)) {
      targetDeckId = widget.decks.first.id;
    }

    final frontCtrl = TextEditingController(text: existing?.front ?? '');
    final viCtrl = TextEditingController(text: existing?.meaningVi ?? '');
    final enCtrl = TextEditingController(text: existing?.meaningEn ?? '');
    final posCtrl = TextEditingController(text: existing?.partOfSpeech ?? '');
    final extraCtrl = TextEditingController(text: existing?.extraForms ?? '');
    final exampleCtrl = TextEditingController(text: existing?.example ?? '');
    final exampleViCtrl = TextEditingController(text: existing?.exampleVi ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    final trapCtrl = TextEditingController(
      text: existing != null ? existing.customDistractors.join(', ') : '',
    );

    String? selectedArticle = existing?.article;
    bool showAdvanced = (existing?.customDistractors.isNotEmpty ?? false) ||
        (existing?.trimmedNote.isNotEmpty ?? false);
    bool saving = false;
    int addedInSession = 0;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SheetControllersOwner(
        controllers: [
          frontCtrl,
          viCtrl,
          enCtrl,
          posCtrl,
          extraCtrl,
          exampleCtrl,
          exampleViCtrl,
          noteCtrl,
          trapCtrl,
        ],
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final currentDeck =
                _findDeckById(targetDeckId) ?? widget.decks.first;
            final deckType = currentDeck.deckType;
            final accent = colorFromHex(currentDeck.colorHex);
            final targetDeckCards = widget.cards
                .where((c) => c.deckId == targetDeckId)
                .toList();
            final duplicateMatch = StudyDuplicateFinder.findDuplicateInDeck(
              front: frontCtrl.text,
              article: deckType.isGerman ? selectedArticle : null,
              deckType: deckType,
              deckCards: targetDeckCards,
              excludeCardId: existing?.id,
            );

            Future<bool> submitCard({required bool keepOpen}) async {
              var rawFront = frontCtrl.text.trim();
              final rawVi = viCtrl.text.trim();
              if (rawFront.isEmpty || rawVi.isEmpty) return false;

              String? artToSave = deckType.isGerman ? selectedArticle : null;
              String? posToSave = posCtrl.text.trim();

              // Tự tách nếu người dùng gõ "der Apfel" trực tiếp mà chưa bấm nút mạo từ
              if (deckType.isGerman && artToSave == null) {
                final extracted = GermanArticle.extractLeading(rawFront);
                if (extracted.article != null) {
                  artToSave = extracted.article!.value;
                  rawFront = extracted.word;
                  if (posToSave.isEmpty) posToSave = 'Danh từ';
                }
              }

              final traps = trapCtrl.text
                  .split(RegExp(r'[,;\n]'))
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toSet()
                  .take(3)
                  .toList();

              // Chống thêm trùng: hỏi người dùng cập nhật thẻ cũ hay vẫn thêm mới
              StudyCardModel? overwriteExisting;
              if (!isEdit) {
                final dup = StudyDuplicateFinder.findDuplicateInDeck(
                  front: rawFront,
                  article: artToSave,
                  deckType: deckType,
                  deckCards: targetDeckCards,
                );
                if (dup != null) {
                  final choice = await showDialog<String>(
                    context: ctx,
                    builder: (dCtx) => AlertDialog(
                      title: const Text(
                        'Từ này đã có trong Album',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      content: Text(
                        'Thẻ hiện có: "${dup.displayFront}" — ${dup.meaningVi}.\n\nBạn muốn cập nhật đè nội dung mới vào thẻ cũ hay vẫn tạo thêm thẻ mới?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx, 'cancel'),
                          child: const Text('Hủy'),
                        ),
                        OutlinedButton(
                          onPressed: () => Navigator.pop(dCtx, 'add_new'),
                          child: const Text('Vẫn thêm mới'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _kGermanRed,
                          ),
                          onPressed: () => Navigator.pop(dCtx, 'update'),
                          child: const Text(
                            'Cập nhật thẻ cũ',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (choice == null || choice == 'cancel') return false;
                  if (choice == 'update') overwriteExisting = dup;
                }
              }

              setModalState(() => saving = true);
              try {
                if (isEdit || overwriteExisting != null) {
                  final targetId = isEdit ? existing.id : overwriteExisting!.id;
                  await widget.onUpdateCard(
                    cardId: targetId,
                    deckId: targetDeckId,
                    front: rawFront,
                    meaningVi: rawVi,
                    meaningEn: enCtrl.text.trim(),
                    article: artToSave,
                    partOfSpeech: posToSave,
                    extraForms: extraCtrl.text.trim(),
                    example: exampleCtrl.text.trim(),
                    exampleVi: exampleViCtrl.text.trim(),
                    note: noteCtrl.text.trim(),
                    customDistractors: traps,
                  );
                } else {
                  await widget.onCreateCard(
                    deckId: targetDeckId,
                    front: rawFront,
                    meaningVi: rawVi,
                    meaningEn: enCtrl.text.trim(),
                    article: artToSave,
                    partOfSpeech: posToSave,
                    extraForms: extraCtrl.text.trim(),
                    example: exampleCtrl.text.trim(),
                    exampleVi: exampleViCtrl.text.trim(),
                    note: noteCtrl.text.trim(),
                    customDistractors: traps,
                  );
                }

                if (!keepOpen) {
                  if (ctx.mounted) Navigator.pop(ctx);
                } else if (ctx.mounted) {
                  setModalState(() {
                    addedInSession++;
                    frontCtrl.clear();
                    viCtrl.clear();
                    enCtrl.clear();
                    extraCtrl.clear();
                    exampleCtrl.clear();
                    exampleViCtrl.clear();
                    noteCtrl.clear();
                    trapCtrl.clear();
                    selectedArticle = null;
                  });
                }
                return true;
              } finally {
                if (ctx.mounted) setModalState(() => saving = false);
              }
            }

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.92,
              ),
              padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + bottomInset),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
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
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            deckType.colorIcon,
                            color: accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEdit ? 'Chỉnh sửa thẻ học' : 'Thêm thẻ mới',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                addedInSession > 0
                                    ? 'Đã thêm $addedInSession thẻ trong lượt này · ${currentDeck.title}'
                                    : '${currentDeck.title} (${deckType.label})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                    const SizedBox(height: 10),

                    // Chọn Album đích (khi có từ 2 Album trở lên)
                    if (widget.decks.length > 1) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final d in widget.decks)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(
                                    d.title,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  selected: d.id == targetDeckId,
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    setModalState(() => targetDeckId = d.id);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Bộ chọn mạo từ der / die / das dành riêng cho Tiếng Đức
                    if (deckType.isGerman) ...[
                      Text(
                        'Mạo từ danh từ tiếng Đức (nếu là Danh từ)',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: const Text(
                              'Không có',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            selected: selectedArticle == null,
                            onSelected: (_) =>
                                setModalState(() => selectedArticle = null),
                          ),
                          for (final art in GermanArticle.values)
                            ChoiceChip(
                              label: Text(
                                art.badgeText,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: selectedArticle == art.value
                                      ? Colors.white
                                      : art.color,
                                ),
                              ),
                              selected: selectedArticle == art.value,
                              selectedColor: art.color,
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setModalState(() {
                                  selectedArticle = art.value;
                                  if (posCtrl.text.trim().isEmpty) {
                                    posCtrl.text = 'Danh từ';
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Ô Từ chính / Mặt trước
                    TextField(
                      controller: frontCtrl,
                      onChanged: (_) => setModalState(() {}),
                      maxLength: 240,
                      maxLines: deckType == StudyDeckType.general ? 3 : 2,
                      minLines: 1,
                      decoration: InputDecoration(
                        labelText: '${deckType.frontFieldLabel} *',
                        hintText: deckType == StudyDeckType.german
                            ? 'VD: Apfel, verstehen, gemütlich...'
                            : (deckType == StudyDeckType.language
                                ? 'VD: resilient, 食べる...'
                                : 'VD: Polymorphism là gì?'),
                        counterText: '',
                      ),
                    ),
                    if (duplicateMatch != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: _kGermanGold
                              .withValues(alpha: isDark ? 0.22 : 0.12),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: _kGermanGold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: _kGermanGold,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Đã có trong Album: "${duplicateMatch.displayFront}" — ${duplicateMatch.meaningVi}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: _kGermanGold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Thanh phím tắt ký tự đặc biệt tiếng Đức ä ö ü ß
                    if (deckType.isGerman) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            'Phím nhanh:',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(width: 6),
                          for (final ch in const [
                            'ä',
                            'ö',
                            'ü',
                            'ß',
                            'Ä',
                            'Ö',
                            'Ü',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _insertTextAtCursor(frontCtrl, ch);
                                },
                                child: Container(
                                  width: 30,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(
                                      alpha: isDark ? 0.22 : 0.11,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Text(
                                    ch,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : accent,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),

                    // Ô Nghĩa tiếng Việt / Đáp án chính
                    TextField(
                      controller: viCtrl,
                      maxLength: 400,
                      maxLines: deckType == StudyDeckType.general ? 4 : 2,
                      minLines: 1,
                      decoration: InputDecoration(
                        labelText: '${deckType.meaningViFieldLabel} *',
                        hintText: deckType == StudyDeckType.german
                            ? 'VD: Quả táo, hiểu, ấm cúng...'
                            : 'Nhập nghĩa tiếng Việt hoặc đáp án chính...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Ô Nghĩa tiếng Anh (tùy chọn)
                    TextField(
                      controller: enCtrl,
                      maxLength: 300,
                      decoration: InputDecoration(
                        labelText: deckType.meaningEnFieldLabel,
                        hintText: deckType == StudyDeckType.german
                            ? 'VD: Apple, to understand, cozy...'
                            : 'Nghĩa tiếng Anh hoặc tóm tắt ngắn...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Từ loại / Nhãn phân loại + Chip chọn nhanh
                    TextField(
                      controller: posCtrl,
                      maxLength: 40,
                      decoration: InputDecoration(
                        labelText: '${deckType.partOfSpeechFieldLabel} (tùy chọn)',
                        hintText: 'Chọn nhanh bên dưới hoặc tự nhập...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: [
                        for (final pos in deckType.suggestedPartsOfSpeech)
                          ActionChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              pos,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              setModalState(() => posCtrl.text = pos);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Dạng bổ sung (Số nhiều / Chia động từ / Phiên âm / Công thức)
                    TextField(
                      controller: extraCtrl,
                      maxLength: 200,
                      decoration: InputDecoration(
                        labelText: deckType.extraFormsFieldLabel,
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Câu ví dụ
                    TextField(
                      controller: exampleCtrl,
                      maxLength: 500,
                      maxLines: 2,
                      minLines: 1,
                      decoration: InputDecoration(
                        labelText: 'Câu ví dụ (tùy chọn)',
                        hintText: deckType == StudyDeckType.german
                            ? 'VD: Ich esse jeden Tag einen Apfel.'
                            : 'Ví dụ minh họa cách dùng thực tế...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Nghĩa tiếng Việt cho câu ví dụ
                    TextField(
                      controller: exampleViCtrl,
                      maxLength: 500,
                      maxLines: 2,
                      minLines: 1,
                      decoration: InputDecoration(
                        labelText: 'Nghĩa tiếng Việt câu ví dụ (tùy chọn)',
                        hintText: deckType == StudyDeckType.german
                            ? 'VD: Tôi ăn một quả táo mỗi ngày.'
                            : 'Bản dịch hoặc giải thích tiếng Việt cho ví dụ trên...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Mở rộng: Mẹo nhớ + Bẫy đáp án nhiễu cho Trắc nghiệm
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () =>
                          setModalState(() => showAdvanced = !showAdvanced),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              showAdvanced
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 18,
                              color: accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              showAdvanced
                                  ? 'Ẩn Mẹo nhớ & Bẫy trắc nghiệm'
                                  : 'Thêm Mẹo nhớ & Bẫy đáp án nhiễu (tùy chọn)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showAdvanced) ...[
                      const SizedBox(height: 6),
                      TextField(
                        controller: noteCtrl,
                        maxLength: 800,
                        maxLines: 2,
                        minLines: 1,
                        decoration: const InputDecoration(
                          labelText: 'Ghi chú / Mẹo nhớ riêng',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: trapCtrl,
                        maxLength: 240,
                        decoration: const InputDecoration(
                          labelText: 'Bẫy đáp án nhiễu (tối đa 3, cách bằng dấu phẩy)',
                          hintText: 'VD với "bekommen": trở thành, quay lại, rời đi',
                          counterText: '',
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    if (!isEdit)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: saving
                                  ? null
                                  : () => submitCard(keepOpen: true),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                side: BorderSide(color: accent),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                'Lưu & thêm tiếp',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: saving
                                  ? null
                                  : () => submitCard(keepOpen: false),
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                saving ? 'Đang lưu...' : 'Lưu thẻ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      FilledButton(
                        onPressed: saving
                            ? null
                            : () => submitCard(keepOpen: false),
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          saving ? 'Đang lưu...' : 'Cập nhật thẻ',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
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
    );
  }

  // ===========================================================================
  // HỘP THOẠI DÁN HÀNG LOẠT (BULK PASTE)
  // ===========================================================================

  void _openBulkImportSheet({StudyDeckModel? defaultDeck}) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (widget.decks.isEmpty) {
      _openDeckEditorSheet();
      return;
    }

    String targetDeckId =
        defaultDeck?.id ?? _selectedDeckId ?? widget.decks.first.id;
    if (!widget.decks.any((d) => d.id == targetDeckId)) {
      targetDeckId = widget.decks.first.id;
    }
    final bulkCtrl = TextEditingController();
    bool skipDuplicates = true;
    bool importing = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SheetControllersOwner(
        controllers: [bulkCtrl],
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final deck = _findDeckById(targetDeckId) ?? widget.decks.first;
            final accent = colorFromHex(deck.colorHex);
            final parsed = StudyBulkImportParser.parse(
              bulkCtrl.text,
              deckType: deck.deckType,
            );
            final deckCards = widget.cards
                .where((c) => c.deckId == targetDeckId)
                .toList();
            final partition = StudyDuplicateFinder.partitionBulkDrafts(
              drafts: parsed.drafts,
              deckType: deck.deckType,
              existingDeckCards: deckCards,
            );
            final actionCardCount = skipDuplicates
                ? partition.uniqueDrafts.length
                : partition.uniqueDrafts.length +
                    partition.duplicatesWithExisting.length;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + bottomInset),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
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
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.playlist_add_rounded,
                            color: accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dán nhanh hàng loạt',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Mỗi dòng 1 thẻ · Tách cột bằng dấu "|" hoặc Tab',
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
                    const SizedBox(height: 10),
                    if (widget.decks.length > 1) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final d in widget.decks)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(
                                    d.title,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  selected: d.id == targetDeckId,
                                  onSelected: (_) =>
                                      setModalState(() => targetDeckId = d.id),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : AppTheme.lightSubtleSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Định dạng (2 cột đầu bắt buộc, các cột sau tùy chọn):',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            deck.deckType == StudyDeckType.german
                                ? 'der Apfel | Quả táo | Apple | Danh từ | die Äpfel | Ich esse einen Apfel. | Tôi ăn một quả táo.\nverstehen | Hiểu | Understand | Động từ'
                                : 'Từ / Khái niệm | Nghĩa Việt | Nghĩa Anh | Nhãn | Bổ sung | Ví dụ | Nghĩa ví dụ',
                            style: AppTheme.monoStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (deck.deckType == StudyDeckType.german) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Mẹo: Gõ sẵn "der / die / das" ở đầu dòng, app sẽ tự tách mạo từ màu chuẩn & gắn nhãn Danh từ!',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: bulkCtrl,
                      onChanged: (_) => setModalState(() {}),
                      minLines: 5,
                      maxLines: 10,
                      maxLength: 20000,
                      decoration: const InputDecoration(
                        hintText:
                            'Dán danh sách từ vựng vào đây (mỗi dòng 1 thẻ)...',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          parsed.drafts.isNotEmpty
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          size: 16,
                          color: parsed.drafts.isNotEmpty
                              ? AppTheme.accentEmerald
                              : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            parsed.drafts.isEmpty
                                ? 'Chưa nhận diện được dòng hợp lệ nào.'
                                : 'Nhận diện ${partition.uniqueDrafts.length} thẻ mới'
                                    '${partition.duplicatesWithExisting.isNotEmpty ? ' · ${partition.duplicatesWithExisting.length} từ trùng đã có' : ''}'
                                    '${partition.internalDuplicateCount > 0 ? ' · bỏ ${partition.internalDuplicateCount} dòng lặp' : ''}'
                                    '${parsed.skippedLines > 0 ? ' (bỏ qua ${parsed.skippedLines} dòng thiếu cột)' : ''}.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: parsed.drafts.isNotEmpty
                                  ? AppTheme.accentEmerald
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (partition.duplicatesWithExisting.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _kGermanGold
                              .withValues(alpha: isDark ? 0.18 : 0.10),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: _kGermanGold.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Phát hiện ${partition.duplicatesWithExisting.length} từ đã tồn tại trong "${deck.title}":',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: _kGermanGold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                ChoiceChip(
                                  label: const Text(
                                    'Bỏ qua từ trùng',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  selected: skipDuplicates,
                                  onSelected: (_) =>
                                      setModalState(() => skipDuplicates = true),
                                ),
                                if (widget.onMergeDuplicateCardsBatch != null)
                                  ChoiceChip(
                                    label: const Text(
                                      'Gộp & cập nhật vào từ cũ',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    selected: !skipDuplicates,
                                    onSelected: (_) => setModalState(
                                      () => skipDuplicates = false,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (parsed.drafts.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final d in (partition.uniqueDrafts.isNotEmpty
                                    ? partition.uniqueDrafts
                                    : parsed.drafts)
                                .take(4))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    if (d.article != null) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1.5,
                                        ),
                                        margin: const EdgeInsets.only(right: 5),
                                        decoration: BoxDecoration(
                                          color: (GermanArticle.tryParse(
                                                    d.article,
                                                  )?.color ??
                                                  accent)
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          d.article!,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            color: GermanArticle.tryParse(
                                                  d.article,
                                                )?.color ??
                                                accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                    Expanded(
                                      child: Text(
                                        '${d.front} → ${d.meaningVi}${d.meaningEn != null ? ' (${d.meaningEn})' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (partition.uniqueDrafts.length > 4)
                              Text(
                                '+${partition.uniqueDrafts.length - 4} thẻ mới khác...',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: (importing || actionCardCount == 0)
                          ? null
                          : () async {
                              setModalState(() => importing = true);
                              try {
                                if (partition.uniqueDrafts.isNotEmpty) {
                                  await widget.onCreateCardsBatch(
                                    deckId: targetDeckId,
                                    drafts: partition.uniqueDrafts,
                                  );
                                }
                                if (!skipDuplicates &&
                                    partition
                                        .duplicatesWithExisting.isNotEmpty &&
                                    widget.onMergeDuplicateCardsBatch != null) {
                                  await widget.onMergeDuplicateCardsBatch!(
                                    pairs: partition.duplicatesWithExisting,
                                  );
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => importing = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        importing
                            ? 'Đang xử lý thẻ...'
                            : (skipDuplicates
                                ? 'Thêm ${partition.uniqueDrafts.length} thẻ mới vào "${deck.title}"'
                                : 'Thêm ${partition.uniqueDrafts.length} mới & gộp ${partition.duplicatesWithExisting.length} trùng'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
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
    );
  }

  // ===========================================================================
  // HỘP THOẠI CHỌN ÔN GỘP NHIỀU ALBUM
  // ===========================================================================

  void _openMultiDeckPickerSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final tempSelected = Set<String>.from(_mergedDeckIds);
    if (tempSelected.isEmpty && _selectedDeckId != null) {
      tempSelected.add(_selectedDeckId!);
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final selectedCount = widget.cards
              .where((c) => tempSelected.contains(c.deckId))
              .length;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.80,
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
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
                    const Icon(
                      Icons.layers_rounded,
                      color: _kGermanGold,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Ôn gộp nhiều Album cùng lúc',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          if (tempSelected.length == widget.decks.length) {
                            tempSelected.clear();
                          } else {
                            tempSelected
                              ..clear()
                              ..addAll(widget.decks.map((d) => d.id));
                          }
                        });
                      },
                      child: Text(
                        tempSelected.length == widget.decks.length
                            ? 'Bỏ chọn hết'
                            : 'Chọn tất cả',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: widget.decks.length,
                    itemBuilder: (_, i) {
                      final d = widget.decks[i];
                      final count =
                          widget.cards.where((c) => c.deckId == d.id).length;
                      final checked = tempSelected.contains(d.id);
                      return Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile(
                          value: checked,
                          activeThumbColor: colorFromHex(d.colorHex),
                          title: Text(
                            d.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: Text(
                            '${d.deckType.shortLabel}${d.normalizedGroupName.isNotEmpty ? ' · ${d.normalizedGroupName}' : ''} · $count thẻ',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setModalState(() {
                              if (v) {
                                tempSelected.add(d.id);
                              } else {
                                tempSelected.remove(d.id);
                              }
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _mergedDeckIds
                        ..clear()
                        ..addAll(tempSelected);
                      if (_mergedDeckIds.isNotEmpty) {
                        _selectedDeckId = null;
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: _kGermanRed,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    tempSelected.isEmpty
                        ? 'Hủy chế độ ôn gộp'
                        : 'Áp dụng (${tempSelected.length} Album · $selectedCount thẻ)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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

  // ===========================================================================
  // XEM CHI TIẾT THẺ TỪ VỰNG + TÙY BIẾN NHANH TRẠNG THÁI (ĐÃ THUỘC / HƠI QUÊN / CHƯA NHỚ)
  // ===========================================================================

  void _openCardDetailSheet(StudyCardModel card) {
    FocusManager.instance.primaryFocus?.unfocus();
    final deck = _findDeckById(card.deckId);
    final accent =
        card.germanArticle?.color ?? colorFromHex(deck?.colorHex ?? '#18181B');
    final nextReviewLabel = card.nextReviewAt != null
        ? AppDateUtils.formatVn(AppDateUtils.toIsoDate(card.nextReviewAt!))
        : 'Sẵn sàng ôn ngay';

    final bodyLines = <String>[
      'Nghĩa chính: ${card.meaningVi}',
      if (card.hasMeaningEn) 'Tiếng Anh: ${card.trimmedMeaningEn}',
      if (card.trimmedPartOfSpeech.isNotEmpty)
        'Từ loại / Nhãn: ${card.trimmedPartOfSpeech}',
      if (card.trimmedExtraForms.isNotEmpty)
        'Bổ sung: ${card.trimmedExtraForms}',
      if (card.trimmedExample.isNotEmpty)
        card.trimmedExampleVi.isNotEmpty
            ? 'Ví dụ: “${card.trimmedExample}”\n→ Nghĩa ví dụ: ${card.trimmedExampleVi}'
            : 'Ví dụ: “${card.trimmedExample}”',
      if (card.trimmedExample.isEmpty && card.trimmedExampleVi.isNotEmpty)
        'Nghĩa ví dụ: ${card.trimmedExampleVi}',
      if (card.trimmedNote.isNotEmpty) 'Mẹo nhớ: ${card.trimmedNote}',
      if (card.customDistractors.isNotEmpty)
        'Bẫy trắc nghiệm: ${card.customDistractors.join(', ')}',
      'Trạng thái: ${card.statusBadge.label} · Chuỗi đúng ${card.correctStreak} · Nhầm ${card.wrongCount} · Hẹn ôn: $nextReviewLabel',
    ];

    showDetailInfoSheet(
      context,
      headerTitle: deck?.title ?? 'Thẻ học tập',
      headerIcon: deck?.deckType.colorIcon ?? Icons.school_rounded,
      accent: accent,
      badgeText: card.statusBadge.label,
      mainTitle: card.displayFront,
      bodySectionTitle: 'Chi tiết từ vựng & Ghi nhớ',
      bodyText: bodyLines.join('\n\n'),
      extraActionsBuilder: (detailCtx) => [
        for (final r in StudyReviewRating.values)
          OutlinedButton.icon(
            onPressed: () async {
              HapticFeedback.selectionClick();
              Navigator.pop(detailCtx);
              await widget.onRecordCardReview(card, r);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: r.color,
              backgroundColor: card.lastRating == r
                  ? r.color.withValues(alpha: 0.14)
                  : null,
              side: BorderSide(
                color: r.color.withValues(
                  alpha: card.lastRating == r ? 0.9 : 0.45,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
            icon: Icon(r.icon, size: 15),
            label: Text(
              r.label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => _speakCard(card),
          style: OutlinedButton.styleFrom(
            foregroundColor: _kGermanRed,
            side: BorderSide(color: _kGermanRed.withValues(alpha: 0.45)),
          ),
          icon: const Icon(Icons.volume_up_rounded, size: 17),
          label: const Text(
            'Đọc',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        if (card.hasMeaningEn)
          OutlinedButton.icon(
            onPressed: () => _speakCard(card, overrideLocale: 'en-US'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _kGermanGold,
              side: BorderSide(color: _kGermanGold.withValues(alpha: 0.5)),
            ),
            icon: const Icon(Icons.volume_up_rounded, size: 17),
            label: const Text(
              'EN',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(detailCtx);
            _openCardEditorSheet(existing: card);
          },
          style: FilledButton.styleFrom(backgroundColor: _kGermanBlack),
          icon: const Icon(
            Icons.edit_rounded,
            size: 16,
            color: _kGermanGoldBright,
          ),
          label: const Text(
            'Chỉnh sửa',
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () async {
            Navigator.pop(detailCtx);
            await widget.onDeleteCard(card);
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: _kGermanRed,
            side: const BorderSide(color: _kGermanRed),
          ),
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: const Text(
            'Xóa',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // MAIN BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    final sortedDecks = StudyDeckModel.sortDecks(widget.decks);
    final deckById = <String, StudyDeckModel>{
      for (final d in sortedDecks) d.id: d,
    };

    // Tập hợp nhóm chủ đề có sẵn
    final availableGroups = <String>{
      for (final d in sortedDecks)
        if (d.normalizedGroupName.isNotEmpty) d.normalizedGroupName,
    }.toList();

    // Lọc danh sách Album theo loại chủ đề & nhóm
    final filteredDecks = sortedDecks.where((d) {
      if (_typeFilter != null && d.deckType != _typeFilter) return false;
      if (_groupFilter != null && d.normalizedGroupName != _groupFilter) {
        return false;
      }
      return true;
    }).toList();

    final activeDeck = _findDeckById(_selectedDeckId);
    final filteredDeckIds = <String>{for (final d in filteredDecks) d.id};

    // Tập thẻ thuộc phạm vi Album đang chọn (1 Album, Ôn gộp nhiều Album, hoặc Tất cả trong bộ lọc)
    final scopedAllCards = activeDeck != null
        ? widget.cards.where((c) => c.deckId == activeDeck.id).toList()
        : (_mergedDeckIds.isNotEmpty
            ? widget.cards
                .where((c) => _mergedDeckIds.contains(c.deckId))
                .toList()
            : widget.cards
                .where((c) => filteredDeckIds.contains(c.deckId))
                .toList());

    final dueInScope = scopedAllCards
        .where((c) => c.needsReview(now))
        .toList();
    final newlyAddedInScope = scopedAllCards
        .where((c) => c.isNewlyAdded(now))
        .toList();
    final knownInScope = scopedAllCards.where((c) => c.isKnown).toList();
    final hardInScope = scopedAllCards.where((c) => c.isHard).toList();
    final forgotInScope = scopedAllCards.where((c) => c.isForgot).toList();
    final starredInScope = scopedAllCards.where(_isCardStarred).toList();
    final olderThan30InScope = scopedAllCards
        .where((c) => c.isOlderThanDays(30, now))
        .toList();

    final sessionCards = switch (_sessionScope) {
      _StudySessionScope.all => scopedAllCards,
      _StudySessionScope.needReview => dueInScope,
      _StudySessionScope.newlyAdded => newlyAddedInScope,
      _StudySessionScope.known => knownInScope,
      _StudySessionScope.hard => hardInScope,
      _StudySessionScope.forgot => forgotInScope,
      _StudySessionScope.starred => starredInScope,
    };

    // Tổng chỉ số toàn trang Học tập
    final totalDueAll = widget.cards.where((c) => c.needsReview(now)).length;
    final totalKnownAll = widget.cards.where((c) => c.isKnown).length;

    // Lọc & sắp xếp danh sách hiển thị thẻ
    final rawQuery = _searchCtrl.text.trim();
    final isGermanContext = activeDeck?.deckType == StudyDeckType.german ||
        (activeDeck == null &&
            (_typeFilter == StudyDeckType.german ||
                scopedAllCards.any((c) => c.germanArticle != null)));

    final visibleCards = scopedAllCards.where((c) {
      switch (_cardFilter) {
        case _StudyCardFilter.all:
          break;
        case _StudyCardFilter.needReview:
          if (!c.needsReview(now)) return false;
          break;
        case _StudyCardFilter.newlyAdded:
          if (!c.isNewlyAdded(now)) return false;
          break;
        case _StudyCardFilter.known:
          if (!c.isKnown) return false;
          break;
        case _StudyCardFilter.hard:
          if (!c.isHard) return false;
          break;
        case _StudyCardFilter.forgot:
          if (!c.isForgot) return false;
          break;
        case _StudyCardFilter.starred:
          if (!_isCardStarred(c)) return false;
          break;
        case _StudyCardFilter.olderThan30Days:
          if (!c.isOlderThanDays(30, now)) return false;
          break;
        case _StudyCardFilter.hasEnglish:
          if (!c.hasMeaningEn) return false;
          break;
        case _StudyCardFilter.der:
          if (c.germanArticle != GermanArticle.der) return false;
          break;
        case _StudyCardFilter.die:
          if (c.germanArticle != GermanArticle.die &&
              c.germanArticle != GermanArticle.plural) {
            return false;
          }
          break;
        case _StudyCardFilter.das:
          if (c.germanArticle != GermanArticle.das) return false;
          break;
      }
      if (rawQuery.isEmpty) return true;
      final dTitle = deckById[c.deckId]?.title ?? '';
      return matchesExactSearchPhrase(
        [
          c.displayFront,
          c.front,
          c.meaningVi,
          c.trimmedMeaningEn,
          c.trimmedPartOfSpeech,
          c.trimmedExtraForms,
          c.trimmedExample,
          c.trimmedExampleVi,
          c.trimmedNote,
          dTitle,
        ],
        rawQuery,
      );
    }).toList();

    DateTime cardTs(StudyCardModel c) =>
        c.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    switch (_cardSort) {
      case _StudyCardSort.random:
        final rng = math.Random(_randomSeed);
        final weightById = <String, int>{
          for (final c in visibleCards) c.id: rng.nextInt(1 << 30),
        };
        visibleCards.sort(
          (a, b) => (weightById[a.id] ?? 0).compareTo(weightById[b.id] ?? 0),
        );
        break;
      case _StudyCardSort.newest:
        visibleCards.sort((a, b) => cardTs(b).compareTo(cardTs(a)));
        break;
      case _StudyCardSort.oldest:
        visibleCards.sort((a, b) => cardTs(a).compareTo(cardTs(b)));
        break;
      case _StudyCardSort.weakFirst:
        visibleCards.sort((a, b) {
          final m = a.masteryLevel.compareTo(b.masteryLevel);
          if (m != 0) return m;
          return b.wrongCount.compareTo(a.wrongCount);
        });
        break;
      case _StudyCardSort.wrongFirst:
        visibleCards.sort((a, b) {
          final w = b.wrongCount.compareTo(a.wrongCount);
          if (w != 0) return w;
          return a.masteryLevel.compareTo(b.masteryLevel);
        });
        break;
      case _StudyCardSort.starredFirst:
        visibleCards.sort((a, b) {
          final sa = _isCardStarred(a);
          final sb = _isCardStarred(b);
          if (sa != sb) return sa ? -1 : 1;
          return cardTs(b).compareTo(cardTs(a));
        });
        break;
      case _StudyCardSort.alphaAsc:
        visibleCards.sort(
          (a, b) => foldVietnameseSearch(a.plainFrontWithoutArticle)
              .compareTo(foldVietnameseSearch(b.plainFrontWithoutArticle)),
        );
        break;
    }

    // Hiển thị từ từ theo từng đợt (6 thẻ đầu, mỗi lần bấm "Xem thêm" hiện thêm 10 thẻ; có nút "Thu gọn" ở đầu danh sách sau khi đã mở rộng)
    final hasPagination =
        rawQuery.isEmpty && visibleCards.length > _visibleCardLimit;
    final canCollapseCards = rawQuery.isEmpty &&
        _visibleCardLimit > _kInitialCardLimit &&
        visibleCards.length > _kInitialCardLimit;
    final displayedCards = hasPagination
        ? visibleCards.take(_visibleCardLimit).toList()
        : visibleCards;
    final hiddenCardCount = visibleCards.length - displayedCards.length;
    final nextRevealCount = math.min(_kCardPageStep, hiddenCardCount);

    // Chủ đề Lá cờ nước Đức (Schwarz Đen · Rot Đỏ · Gold Vàng kim) trên bề mặt trung tính sắc nét
    final primaryInk = isDark ? _kGermanGoldBright : _kGermanBlack;
    final germanCardGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFF1A1A1F), Color(0xFF121216)]
          : const [Color(0xFFFFFFFF), Color(0xFFFAFAFA)],
    );
    final germanCardBorder = isDark
        ? const Color(0xFF3F3F46)
        : const Color(0xFFD4D4D8);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
      children: [
        // =====================================================================
        // KHỐI 1: TIÊU ĐỀ HỌC TẬP (CHỦ ĐỀ LÁ CỜ ĐỨC: ĐEN · ĐỎ · VÀNG KIM)
        // =====================================================================
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: _kGermanGold,
            borderColor: germanCardBorder,
            gradient: germanCardGradient,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Dải màu lá cờ nước Đức tinh tế (Đen · Đỏ · Vàng kim)
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 4,
                          child: ColoredBox(color: _kGermanBlack),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 4,
                          child: ColoredBox(color: _kGermanRed),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 4,
                          child: ColoredBox(color: _kGermanGoldBright),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF18181B), Color(0xFF27272A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: _kGermanGoldBright.withValues(alpha: 0.65),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: _kGermanGoldBright,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Học tập & Từ vựng',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            '${sortedDecks.length} album · ${widget.cards.length} thẻ · $totalKnownAll đã thuộc',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Xuất / Nhập dữ liệu Học tập',
                      onSelected: (action) async {
                        HapticFeedback.selectionClick();
                        if (action == 'copy_pipe') {
                          await _copyCardsAsPipeText(
                            scopedAllCards,
                            activeDeck?.title ?? 'Tất cả Album',
                          );
                        } else if (action == 'export_json' &&
                            widget.onExportStudyJson != null) {
                          final exportDecks = activeDeck != null
                              ? <StudyDeckModel>[activeDeck]
                              : sortedDecks;
                          final exportCards = activeDeck != null
                              ? scopedAllCards
                              : widget.cards;
                          await widget.onExportStudyJson!(
                            decks: exportDecks,
                            cards: exportCards,
                            label: activeDeck?.title,
                          );
                        } else if (action == 'import_json' &&
                            widget.onImportStudyJson != null) {
                          await widget.onImportStudyJson!();
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem<String>(
                          value: 'copy_pipe',
                          enabled: scopedAllCards.isNotEmpty,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.copy_all_rounded,
                                size: 17,
                                color: _kGermanGold,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Sao chép dạng "|" (${scopedAllCards.length} thẻ)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.onExportStudyJson != null)
                          PopupMenuItem<String>(
                            value: 'export_json',
                            enabled: sortedDecks.isNotEmpty,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.file_upload_outlined,
                                  size: 17,
                                  color: _kGermanRed,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  activeDeck != null
                                      ? 'Xuất Album này (.json)'
                                      : 'Xuất toàn bộ Học tập (.json)',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (widget.onImportStudyJson != null)
                          const PopupMenuItem<String>(
                            value: 'import_json',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.file_download_outlined,
                                  size: 17,
                                  color: _kGermanGreen,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Nhập sao lưu Học tập (.json)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: isDark
                              ? const Color(0xFF27272A)
                              : const Color(0xFFF4F4F5),
                          border: Border.all(color: germanCardBorder),
                        ),
                        child: const Icon(
                          Icons.import_export_rounded,
                          size: 18,
                          color: _kGermanGold,
                        ),
                      ),
                    ),
                    BouncyTap(
                      onTap: () => _openDeckEditorSheet(
                        initialType: _typeFilter ?? StudyDeckType.german,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(13),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFB91C1C), Color(0xFFDC2626)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _kGermanRed.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Album',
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

                // 3 ô tổng quan mang sắc Đen · Đỏ · Vàng kim cờ Đức
                Row(
                  children: [
                    Expanded(
                      child: _StudyStatTile(
                        label: 'Tổng thẻ',
                        value: '${widget.cards.length}',
                        color: primaryInk,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StudyStatTile(
                        label: 'Cần ôn tập',
                        value: '$totalDueAll',
                        color: _kGermanRed,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StudyStatTile(
                        label: 'Đã thuộc',
                        value: '$totalKnownAll',
                        color: _kGermanGold,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Bộ lọc loại chủ đề: Tất cả / Tiếng Đức / Ngoại ngữ / Đa chủ đề
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _StudyMiniPill(
                        label: 'Tất cả (${sortedDecks.length})',
                        active: _typeFilter == null && _groupFilter == null,
                        color: primaryInk,
                        isDark: isDark,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _typeFilter = null;
                            _groupFilter = null;
                            _visibleCardLimit = _kInitialCardLimit;
                          });
                        },
                      ),
                      for (final t in StudyDeckType.values) ...[
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label:
                              '${t.shortLabel} (${sortedDecks.where((d) => d.deckType == t).length})',
                          icon: t.colorIcon,
                          active: _typeFilter == t,
                          color: (isDark && t == StudyDeckType.german)
                              ? _kGermanGoldBright
                              : t.color,
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _typeFilter = _typeFilter == t ? null : t;
                              _selectedDeckId = null;
                              _mergedDeckIds.clear();
                              _visibleCardLimit = _kInitialCardLimit;
                            });
                          },
                        ),
                      ],
                      for (final grp in availableGroups) ...[
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: '#$grp',
                          active: _groupFilter == grp,
                          color: _kGermanGold,
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _groupFilter = _groupFilter == grp ? null : grp;
                              _selectedDeckId = null;
                              _mergedDeckIds.clear();
                              _visibleCardLimit = _kInitialCardLimit;
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                if (sortedDecks.isNotEmpty) ...[
                  const SizedBox(height: 11),
                  // Thanh chọn Album kéo-thả sắp xếp
                  SizedBox(
                    height: 44,
                    child: ReorderableListView.builder(
                      scrollDirection: Axis.horizontal,
                      buildDefaultDragHandles: false,
                      header: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: _DeckTabChip(
                            title: _mergedDeckIds.isNotEmpty
                                ? 'Gộp ${_mergedDeckIds.length} Album'
                                : 'Tất cả Album',
                            count: _mergedDeckIds.isNotEmpty
                                ? widget.cards
                                    .where(
                                      (c) => _mergedDeckIds.contains(c.deckId),
                                    )
                                    .length
                                : widget.cards
                                    .where(
                                      (c) => filteredDeckIds.contains(c.deckId),
                                    )
                                    .length,
                            icon: _mergedDeckIds.isNotEmpty
                                ? Icons.layers_rounded
                                : Icons.collections_bookmark_rounded,
                            color: _kGermanBlack,
                            active: activeDeck == null,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedDeckId = null;
                                _mergedDeckIds.clear();
                                _visibleCardLimit = _kInitialCardLimit;
                              });
                            },
                          ),
                        ),
                      ),
                      footer: Center(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openDeckEditorSheet(
                            initialType: _typeFilter ?? StudyDeckType.german,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: _kGermanGold.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              border: Border.all(
                                color: _kGermanGold.withValues(alpha: 0.55),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 14,
                                  color: _kGermanGold,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  '+ Album mới',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: _kGermanGold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      itemCount: filteredDecks.length,
                      onReorderItem: (oldIdx, newIdx) {
                        if (oldIdx == newIdx ||
                            oldIdx < 0 ||
                            oldIdx >= filteredDecks.length ||
                            newIdx < 0 ||
                            newIdx >= filteredDecks.length) {
                          return;
                        }
                        HapticFeedback.mediumImpact();
                        final reordered = List<StudyDeckModel>.from(
                          filteredDecks,
                        );
                        final moved = reordered.removeAt(oldIdx);
                        reordered.insert(newIdx, moved);
                        final remainingIds = sortedDecks
                            .where(
                              (d) => !reordered.any((r) => r.id == d.id),
                            )
                            .map((d) => d.id);
                        widget.onReorderDecks(<String>[
                          ...reordered.map((d) => d.id),
                          ...remainingIds,
                        ]);
                      },
                      itemBuilder: (context, idx) {
                        final deck = filteredDecks[idx];
                        final count = widget.cards
                            .where((c) => c.deckId == deck.id)
                            .length;
                        final isActive = activeDeck?.id == deck.id;
                        final iconData = VisualIcons.resolve(
                          iconKey: deck.iconKey,
                          fallbackText: deck.title,
                          defaultKey: 'study',
                        ).icon;
                        return ReorderableDelayedDragStartListener(
                          key: ValueKey('study_deck_${deck.id}'),
                          index: idx,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 7),
                            child: Center(
                              child: _DeckTabChip(
                                title: deck.title,
                                count: count,
                                icon: iconData,
                                color: colorFromHex(deck.colorHex),
                                active: isActive,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _selectedDeckId = deck.id;
                                    _mergedDeckIds.clear();
                                    _visibleCardLimit = _kInitialCardLimit;
                                  });
                                },
                                onManageTap: isActive
                                    ? () =>
                                        _openDeckEditorSheet(existing: deck)
                                    : null,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Nếu chưa có cuốn Album nào -> Màn hình chào mừng tạo nhanh
        if (sortedDecks.isEmpty)
          StaggeredFadeSlide(
            index: 1,
            child: DepthCard(
              accentGlow: _kGermanGold,
              borderColor: germanCardBorder,
              gradient: germanCardGradient,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                child: Column(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF18181B), Color(0xFF27272A)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _kGermanGoldBright.withValues(alpha: 0.7),
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        color: _kGermanGoldBright,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Tạo cuốn Album học tập đầu tiên',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Thêm từ vựng tiếng Đức (mạo từ der/die/das, nghĩa Việt, nghĩa Anh, số nhiều, ví dụ + nghĩa ví dụ) hoặc bất kỳ chủ đề nào rồi ôn ngay bằng Flashcard, Trắc nghiệm 4 đáp án và Nối từ!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _openDeckEditorSheet(
                              initialType: StudyDeckType.german,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: _kGermanRed,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.translate_rounded,
                              size: 17,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Album Tiếng Đức',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openDeckEditorSheet(
                              initialType: StudyDeckType.general,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _kGermanGold,
                              side: const BorderSide(color: _kGermanGold),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.lightbulb_rounded, size: 17),
                            label: const Text(
                              'Chủ đề khác',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        else ...[
          // ===================================================================
          // KHỐI 2: PHÒNG ÔN TẬP — FLASHCARD (ĐEN) / TRẮC NGHIỆM (ĐỎ) / NỐI TỪ (VÀNG)
          // ===================================================================
          StaggeredFadeSlide(
            index: 1,
            child: DepthCard(
              accentGlow: _kGermanRed,
              borderColor: germanCardBorder,
              gradient: germanCardGradient,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    activeDeck != null
                                        ? activeDeck.title
                                        : (_mergedDeckIds.isNotEmpty
                                            ? 'Ôn gộp ${_mergedDeckIds.length} Album'
                                            : 'Tất cả Album'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                if (activeDeck != null) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _kGermanBlack,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _kGermanGoldBright
                                            .withValues(alpha: 0.55),
                                      ),
                                    ),
                                    child: Text(
                                      '${activeDeck.deckType.shortLabel} · ${activeDeck.effectiveTtsLocale.split('-').first.toUpperCase()}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: _kGermanGoldBright,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (activeDeck?.description != null &&
                                activeDeck!.description!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  activeDeck.description!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              )
                            else
                              Text(
                                '${scopedAllCards.length} thẻ · ${knownInScope.length} đã thuộc · ${dueInScope.length} cần ôn',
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
                        tooltip: 'Giải thích trạng thái & quản lý từ',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        onPressed: _openStatusGuideDialog,
                        icon: Icon(
                          Icons.help_outline_rounded,
                          size: 18,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      if (sortedDecks.length >= 2)
                        OutlinedButton.icon(
                          onPressed: _openMultiDeckPickerSheet,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _kGermanGold,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            visualDensity: VisualDensity.compact,
                            side: BorderSide(
                              color: _mergedDeckIds.isNotEmpty
                                  ? _kGermanGold
                                  : _kGermanGold.withValues(alpha: 0.50),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          icon: const Icon(Icons.layers_rounded, size: 14),
                          label: Text(
                            _mergedDeckIds.isNotEmpty
                                ? 'Gộp (${_mergedDeckIds.length})'
                                : 'Ôn gộp',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Phạm vi thẻ cho phiên ôn tập: Tất cả / Cần ôn / Mới thêm / Đã thuộc / Hơi quên / Chưa nhớ / Đánh sao
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StudyMiniPill(
                          label: 'Tất cả (${scopedAllCards.length})',
                          active: _sessionScope == _StudySessionScope.all,
                          color: primaryInk,
                          isDark: isDark,
                          onTap: () => setState(
                            () => _sessionScope = _StudySessionScope.all,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Cần ôn (${dueInScope.length})',
                          active:
                              _sessionScope == _StudySessionScope.needReview,
                          color: _kGermanRed,
                          isDark: isDark,
                          onTap: () => setState(
                            () => _sessionScope = _StudySessionScope.needReview,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Mới thêm (${newlyAddedInScope.length})',
                          icon: Icons.auto_awesome_rounded,
                          active:
                              _sessionScope == _StudySessionScope.newlyAdded,
                          color: const Color(0xFF0F766E),
                          isDark: isDark,
                          onTap: () => setState(
                            () => _sessionScope = _StudySessionScope.newlyAdded,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Đã thuộc (${knownInScope.length})',
                          active: _sessionScope == _StudySessionScope.known,
                          color: _kGermanGreen,
                          isDark: isDark,
                          onTap: () => setState(
                            () => _sessionScope = _StudySessionScope.known,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Hơi quên (${hardInScope.length})',
                          active: _sessionScope == _StudySessionScope.hard,
                          color: _kGermanGold,
                          isDark: isDark,
                          onTap: () => setState(
                            () => _sessionScope = _StudySessionScope.hard,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Chưa nhớ (${forgotInScope.length})',
                          active: _sessionScope == _StudySessionScope.forgot,
                          color: _kGermanRed,
                          isDark: isDark,
                          onTap: () => setState(
                            () => _sessionScope = _StudySessionScope.forgot,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Đánh sao (${starredInScope.length})',
                          active: _sessionScope == _StudySessionScope.starred,
                          color: _kGermanGold,
                          isDark: isDark,
                          onTap: () => setState(
                            () => _sessionScope = _StudySessionScope.starred,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 9),

                  // Chọn số lượng thẻ mỗi phiên (10 / 20 / 30 / Tất cả) + Nghe rảnh tay
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Text(
                                'Phiên:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(width: 6),
                              for (final opt
                                  in StudySessionSampler.kSizeOptions) ...[
                                _StudyMiniPill(
                                  label: opt == null ? 'Tất cả' : '$opt thẻ',
                                  active: _sessionSizeLimit == opt,
                                  color: opt == null
                                      ? primaryInk
                                      : _kGermanGreen,
                                  isDark: isDark,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _sessionSizeLimit = opt);
                                  },
                                ),
                                const SizedBox(width: 5),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: sessionCards.isEmpty
                            ? null
                            : () => _launchHandsFree(
                                  scopeCards: sessionCards,
                                  activeDeck: activeDeck,
                                ),
                        child: Opacity(
                          opacity: sessionCards.isEmpty ? 0.45 : 1.0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _kGermanBlack,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color:
                                    _kGermanGoldBright.withValues(alpha: 0.55),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.headphones_rounded,
                                  size: 14,
                                  color: _kGermanGoldBright,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Nghe',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 4 nút khởi chạy chế độ ôn tập theo lưới 2×2 gọn gàng (Flashcard · Trắc nghiệm · Nối từ · Gõ từ)
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StudyModeLaunchCard(
                              mode: StudySessionMode.flashcard,
                              enabled: sessionCards.isNotEmpty,
                              isDark: isDark,
                              onTap: () => _launchSession(
                                StudySessionMode.flashcard,
                                scopeCards: sessionCards,
                                deckPoolCards: scopedAllCards,
                                activeDeck: activeDeck,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StudyModeLaunchCard(
                              mode: StudySessionMode.quiz,
                              enabled: sessionCards.isNotEmpty,
                              isDark: isDark,
                              onTap: () => _launchSession(
                                StudySessionMode.quiz,
                                scopeCards: sessionCards,
                                deckPoolCards: scopedAllCards,
                                activeDeck: activeDeck,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _StudyModeLaunchCard(
                              mode: StudySessionMode.matching,
                              enabled: sessionCards.isNotEmpty,
                              isDark: isDark,
                              onTap: () => _launchSession(
                                StudySessionMode.matching,
                                scopeCards: sessionCards,
                                deckPoolCards: scopedAllCards,
                                activeDeck: activeDeck,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StudyModeLaunchCard(
                              mode: StudySessionMode.typing,
                              enabled: sessionCards.isNotEmpty,
                              isDark: isDark,
                              onTap: () => _launchSession(
                                StudySessionMode.typing,
                                scopeCards: sessionCards,
                                deckPoolCards: scopedAllCards,
                                activeDeck: activeDeck,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ===================================================================
          // KHỐI 3: DANH SÁCH THẺ + XEM THÊM TỪ TỪ + THU GỌN KHI ĐÃ MỞ RỘNG
          // ===================================================================
          StaggeredFadeSlide(
            index: 2,
            child: DepthCard(
              accentGlow: _kGermanBlack,
              borderColor: germanCardBorder,
              gradient: germanCardGradient,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_selectionMode)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Đã chọn ${_selectedCardIds.length}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: visibleCards.isEmpty
                              ? null
                              : () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    final allVisibleIds = visibleCards
                                        .map((c) => c.id)
                                        .toSet();
                                    final allPicked = allVisibleIds.every(
                                      _selectedCardIds.contains,
                                    );
                                    if (allPicked) {
                                      _selectedCardIds.removeAll(allVisibleIds);
                                    } else {
                                      _selectedCardIds.addAll(allVisibleIds);
                                    }
                                  });
                                },
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          child: Text(
                            visibleCards.isNotEmpty &&
                                    visibleCards.every(
                                      (c) => _selectedCardIds.contains(c.id),
                                    )
                                ? 'Bỏ chọn'
                                : 'Chọn hết (${visibleCards.length})',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectionMode = false;
                              _selectedCardIds.clear();
                            });
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _kGermanBlack,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          child: const Text(
                            'Xong',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: _kGermanGoldBright,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 32,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Danh sách',
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.0,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 6),
                              SizedBox(
                                height: 32,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'từ vựng',
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.0,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Hàng trên: [Thu gọn*] · [Chọn] (cố định chiều cao 32px để không bao giờ đẩy 2 nút dưới)
                            SizedBox(
                              height: 32,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (canCollapseCards) ...[
                                    InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(
                                          () => _visibleCardLimit =
                                              _kInitialCardLimit,
                                        );
                                      },
                                      child: Container(
                                        height: 32,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: _kGermanBlack,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: _kGermanGoldBright
                                                .withValues(alpha: 0.55),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.keyboard_arrow_up_rounded,
                                              size: 15,
                                              color: _kGermanGoldBright,
                                            ),
                                            SizedBox(width: 2),
                                            Text(
                                              'Thu gọn',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (scopedAllCards.isNotEmpty)
                                      const SizedBox(width: 6),
                                  ],
                                  if (scopedAllCards.isNotEmpty)
                                    InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(() {
                                          _selectionMode = true;
                                          _selectedCardIds.clear();
                                        });
                                      },
                                      child: Container(
                                        height: 32,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF27272A)
                                              : const Color(0xFFF4F4F5),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: germanCardBorder,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.checklist_rounded,
                                              size: 14,
                                              color: primaryInk,
                                            ),
                                            const SizedBox(width: 3),
                                            const Text(
                                              'Chọn',
                                              style: TextStyle(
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
                            ),
                            const SizedBox(height: 6),
                            // Hàng dưới: [Dán loạt] · [+ Thêm từ] (cố định sát bên phải ngay dưới hàng trên)
                            SizedBox(
                              height: 32,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => _openBulkImportSheet(
                                      defaultDeck: activeDeck,
                                    ),
                                    child: Container(
                                      height: 32,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: _kGermanGold
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.playlist_add_rounded,
                                            size: 14,
                                            color: _kGermanGold,
                                          ),
                                          SizedBox(width: 3),
                                          Text(
                                            'Dán loạt',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: _kGermanGold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  BouncyTap(
                                    onTap: () => _openCardEditorSheet(
                                      defaultDeck: activeDeck,
                                    ),
                                    child: Container(
                                      height: 32,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFB91C1C),
                                            Color(0xFFDC2626),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.add_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 2),
                                          Text(
                                            'Thêm từ',
                                            style: TextStyle(
                                              fontSize: 11,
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
                            ),
                          ],
                        ),
                      ],
                    ),
                  if (_selectionMode) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _kGermanBlack,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _kGermanGoldBright.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Builder(
                        builder: (_) {
                          final selectedIds = _selectedCardIds.toList();
                          final selectedCards = widget.cards
                              .where((c) => _selectedCardIds.contains(c.id))
                              .toList();
                          final hasSelected = selectedIds.isNotEmpty;
                          return Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                onPressed: hasSelected
                                    ? () => _openBatchMoveDeckSheet(selectedIds)
                                    : null,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _kGermanGoldBright,
                                  visualDensity: VisualDensity.compact,
                                  side: BorderSide(
                                    color: _kGermanGoldBright.withValues(
                                      alpha: hasSelected ? 0.75 : 0.25,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.drive_file_move_rounded,
                                  size: 15,
                                ),
                                label: const Text(
                                  'Chuyển Album',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              for (final r in StudyReviewRating.values)
                                OutlinedButton(
                                  onPressed: hasSelected
                                      ? () =>
                                          _executeBatchRate(selectedCards, r)
                                      : null,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: r.color,
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 6,
                                    ),
                                    side: BorderSide(
                                      color: r.color.withValues(
                                        alpha: hasSelected ? 0.75 : 0.25,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    r.label,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              OutlinedButton.icon(
                                onPressed: hasSelected
                                    ? () =>
                                        _confirmBatchDeleteCards(selectedIds)
                                    : null,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _kGermanRed,
                                  visualDensity: VisualDensity.compact,
                                  side: BorderSide(
                                    color: _kGermanRed.withValues(
                                      alpha: hasSelected ? 0.85 : 0.25,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 15,
                                ),
                                label: Text(
                                  'Xóa (${selectedIds.length})',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Tìm kiếm + Xáo trộn nhanh + Sắp xếp
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Tìm từ, nghĩa Việt, Anh, ví dụ...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 18,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 34,
                            ),
                            suffixIcon: rawQuery.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Xóa từ khóa',
                                    onPressed: () {
                                      _searchCtrl.clear();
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
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'Xáo trộn ngẫu nhiên danh sách',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _cardSort = _StudyCardSort.random;
                            _randomSeed =
                                DateTime.now().microsecondsSinceEpoch;
                          });
                        },
                        icon: const Icon(
                          Icons.shuffle_rounded,
                          size: 19,
                          color: _kGermanRed,
                        ),
                      ),
                      PopupMenuButton<_StudyCardSort>(
                        tooltip: 'Sắp xếp thẻ',
                        initialValue: _cardSort,
                        onSelected: (next) {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _cardSort = next;
                            if (next == _StudyCardSort.random) {
                              _randomSeed =
                                  DateTime.now().microsecondsSinceEpoch;
                            }
                          });
                        },
                        itemBuilder: (_) => [
                          for (final s in _StudyCardSort.values)
                            PopupMenuItem<_StudyCardSort>(
                              value: s,
                              child: Row(
                                children: [
                                  Icon(
                                    s == _cardSort
                                        ? Icons.check_rounded
                                        : Icons.sort_rounded,
                                    size: 16,
                                    color: s == _cardSort
                                        ? _kGermanRed
                                        : Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    s.label,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: s == _cardSort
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
                                ? const Color(0xFF1F2026)
                                : const Color(0xFFF4F4F5),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: germanCardBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.swap_vert_rounded,
                                size: 15,
                                color: _kGermanRed,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _cardSort.label,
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

                  // Hàng lọc nhanh thẻ (đầy đủ Đã thuộc / Hơi quên / Chưa nhớ)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StudyMiniPill(
                          label: 'Tất cả',
                          active: _cardFilter == _StudyCardFilter.all,
                          color: primaryInk,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.all;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Cần ôn',
                          active: _cardFilter == _StudyCardFilter.needReview,
                          color: _kGermanRed,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.needReview;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Mới thêm',
                          icon: Icons.auto_awesome_rounded,
                          active: _cardFilter == _StudyCardFilter.newlyAdded,
                          color: const Color(0xFF0F766E),
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.newlyAdded;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Đã thuộc',
                          active: _cardFilter == _StudyCardFilter.known,
                          color: _kGermanGreen,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.known;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Hơi quên',
                          active: _cardFilter == _StudyCardFilter.hard,
                          color: _kGermanGold,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.hard;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Chưa nhớ',
                          active: _cardFilter == _StudyCardFilter.forgot,
                          color: _kGermanRed,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.forgot;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Đánh sao',
                          active: _cardFilter == _StudyCardFilter.starred,
                          color: _kGermanGold,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.starred;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: olderThan30InScope.isNotEmpty
                              ? 'Cũ >30 ngày (${olderThan30InScope.length})'
                              : 'Cũ >30 ngày',
                          active:
                              _cardFilter == _StudyCardFilter.olderThan30Days,
                          color: primaryInk,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.olderThan30Days;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        const SizedBox(width: 6),
                        _StudyMiniPill(
                          label: 'Có Tiếng Anh',
                          active: _cardFilter == _StudyCardFilter.hasEnglish,
                          color: primaryInk,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _cardFilter = _StudyCardFilter.hasEnglish;
                            _visibleCardLimit = _kInitialCardLimit;
                          }),
                        ),
                        if (isGermanContext) ...[
                          const SizedBox(width: 6),
                          _StudyMiniPill(
                            label: 'der',
                            active: _cardFilter == _StudyCardFilter.der,
                            color: GermanArticle.der.color,
                            isDark: isDark,
                            onTap: () => setState(() {
                              _cardFilter = _StudyCardFilter.der;
                              _visibleCardLimit = _kInitialCardLimit;
                            }),
                          ),
                          const SizedBox(width: 6),
                          _StudyMiniPill(
                            label: 'die',
                            active: _cardFilter == _StudyCardFilter.die,
                            color: GermanArticle.die.color,
                            isDark: isDark,
                            onTap: () => setState(() {
                              _cardFilter = _StudyCardFilter.die;
                              _visibleCardLimit = _kInitialCardLimit;
                            }),
                          ),
                          const SizedBox(width: 6),
                          _StudyMiniPill(
                            label: 'das',
                            active: _cardFilter == _StudyCardFilter.das,
                            color: GermanArticle.das.color,
                            isDark: isDark,
                            onTap: () => setState(() {
                              _cardFilter = _StudyCardFilter.das;
                              _visibleCardLimit = _kInitialCardLimit;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 11),

                  if (displayedCards.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 22,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: isDark
                            ? const Color(0xFF1F2026)
                            : const Color(0xFFF4F4F5),
                        border: Border.all(color: germanCardBorder),
                      ),
                      child: Column(
                        children: [
                          Text(
                            rawQuery.isNotEmpty ||
                                    _cardFilter != _StudyCardFilter.all
                                ? 'Không có thẻ nào khớp bộ lọc / từ khóa hiện tại.'
                                : 'Album này chưa có thẻ nào.\nBấm "+ Thêm từ" để nhập chi tiết hoặc "Dán loạt" để thêm nhanh nhiều dòng cùng lúc!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          if (rawQuery.isNotEmpty ||
                              _cardFilter != _StudyCardFilter.all) ...[
                            const SizedBox(height: 6),
                            TextButton(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _cardFilter = _StudyCardFilter.all;
                                  _visibleCardLimit = _kInitialCardLimit;
                                });
                              },
                              child: const Text(
                                'Xóa bộ lọc',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  else ...[
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayedCards.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final card = displayedCards[idx];
                        final cardDeck = deckById[card.deckId];
                        final art = card.germanArticle;
                        final cardAccent = art?.color ?? primaryInk;
                        final badge = card.statusBadge;
                        final starred = _isCardStarred(card);
                        final isSelected = _selectedCardIds.contains(card.id);
                        final showNewPill = card.isNewlyAdded(now) &&
                            badge.label != StudyMasteryLevel.fresh.label;

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _selectionMode
                              ? () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    if (isSelected) {
                                      _selectedCardIds.remove(card.id);
                                    } else {
                                      _selectedCardIds.add(card.id);
                                    }
                                  });
                                }
                              : () => _openCardDetailSheet(card),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: isSelected
                                  ? _kGermanGold
                                      .withValues(alpha: isDark ? 0.16 : 0.08)
                                  : (isDark
                                      ? const Color(0xFF1D1E24)
                                      : Colors.white),
                              border: Border.all(
                                color: isSelected
                                    ? _kGermanGold
                                    : (isDark
                                        ? const Color(0xFF3F3F46)
                                        : const Color(0xFFE4E4E7)),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_selectionMode)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: 8,
                                      top: 2,
                                    ),
                                    child: Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      size: 22,
                                      color: isSelected
                                          ? _kGermanGold
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          if (art != null) ...[
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              margin: const EdgeInsets.only(
                                                right: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: art.color.withValues(
                                                  alpha: isDark ? 0.26 : 0.14,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(7),
                                                border: Border.all(
                                                  color: art.color
                                                      .withValues(alpha: 0.45),
                                                ),
                                              ),
                                              child: Text(
                                                art.badgeText,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w900,
                                                  color: art.color,
                                                ),
                                              ),
                                            ),
                                          ],
                                          Expanded(
                                            child: Text(
                                              art != null
                                                  ? card.plainFrontWithoutArticle
                                                  : card.displayFront,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w900,
                                                height: 1.25,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        card.meaningVi,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: isDark
                                              ? Colors.grey.shade200
                                              : const Color(0xFF18181B),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 5,
                                        runSpacing: 4,
                                        children: [
                                          if (card.hasMeaningEn)
                                            _CardMetaChip(
                                              label:
                                                  'EN: ${card.trimmedMeaningEn}',
                                              color: _kGermanGold,
                                            ),
                                          if (card
                                              .trimmedPartOfSpeech.isNotEmpty)
                                            _CardMetaChip(
                                              label: card.trimmedPartOfSpeech,
                                              color: primaryInk,
                                            ),
                                          if (card.trimmedExtraForms.isNotEmpty)
                                            _CardMetaChip(
                                              label: card.trimmedExtraForms,
                                              color: _kGermanRed,
                                            ),
                                          _CardMetaChip(
                                            label: badge.label,
                                            color: badge.color,
                                          ),
                                          if (showNewPill)
                                            const _CardMetaChip(
                                              label: 'Mới thêm',
                                              color: Color(0xFF0F766E),
                                            ),
                                          if (activeDeck == null &&
                                              cardDeck != null)
                                            _CardMetaChip(
                                              label: cardDeck.title,
                                              color: colorFromHex(
                                                cardDeck.colorHex,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Nghe phát âm',
                                      visualDensity: VisualDensity.compact,
                                      constraints: const BoxConstraints(
                                        minWidth: 34,
                                        minHeight: 34,
                                      ),
                                      onPressed: () => _speakCard(card),
                                      icon: Icon(
                                        Icons.volume_up_rounded,
                                        size: 18,
                                        color: cardAccent,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: starred
                                          ? 'Bỏ đánh sao'
                                          : 'Đánh dấu sao',
                                      visualDensity: VisualDensity.compact,
                                      constraints: const BoxConstraints(
                                        minWidth: 34,
                                        minHeight: 34,
                                      ),
                                      onPressed: () => _handleToggleStar(card),
                                      icon: Icon(
                                        starred
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        size: 18,
                                        color: starred
                                            ? _kGermanGold
                                            : Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (hiddenCardCount > 0) ...[
                      const SizedBox(height: 10),
                      InkWell(
                        borderRadius: BorderRadius.circular(13),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _visibleCardLimit += _kCardPageStep);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 14,
                          ),
                          decoration: BoxDecoration(
                            color: _kGermanBlack,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: _kGermanGoldBright.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: _kGermanGoldBright,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Xem thêm $nextRevealCount thẻ (${displayedCards.length}/${visibleCards.length})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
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
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StudyStatTile extends StatelessWidget {
  const _StudyStatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String value;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTheme.monoStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudyMiniPill extends StatelessWidget {
  const _StudyMiniPill({
    required this.label,
    required this.active,
    required this.color,
    required this.isDark,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool active;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? color.withValues(alpha: isDark ? 0.28 : 0.15)
              : (isDark
                  ? const Color(0xFF1F2630)
                  : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active
                ? color
                : (isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFCBD5E1)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: active ? color : Colors.grey.shade500,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active
                    ? (isDark ? Colors.white : color)
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckTabChip extends StatelessWidget {
  const _DeckTabChip({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.active,
    required this.onTap,
    this.onManageTap,
  });

  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onManageTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBlack = color.computeLuminance() < 0.08;
    final inactiveAccent = (isDark && isBlack) ? _kGermanGoldBright : color;
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? color
              : (isDark
                  ? const Color(0xFF1F2026)
                  : const Color(0xFFF4F4F5)),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: active
                ? (isBlack
                    ? _kGermanGoldBright.withValues(alpha: 0.70)
                    : color)
                : (isDark
                    ? const Color(0xFF3F3F46)
                    : const Color(0xFFD4D4D8)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active
                  ? (isBlack ? _kGermanGoldBright : Colors.white)
                  : inactiveAccent,
            ),
            const SizedBox(width: 5),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : null,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1),
              decoration: BoxDecoration(
                color: active
                    ? Colors.white.withValues(alpha: 0.22)
                    : inactiveAccent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '$count',
                style: AppTheme.monoStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : inactiveAccent,
                ),
              ),
            ),
            if (onManageTap != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onManageTap,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(
                    Icons.edit_rounded,
                    size: 13.5,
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

class _StudyModeLaunchCard extends StatelessWidget {
  const _StudyModeLaunchCard({
    required this.mode,
    required this.enabled,
    required this.isDark,
    required this.onTap,
  });

  final StudySessionMode mode;
  final bool enabled;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBlackMode = mode.color.computeLuminance() < 0.08;
    final effectiveAccent =
        (isDark && isBlackMode) ? _kGermanGoldBright : mode.color;
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: BouncyTap(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                effectiveAccent.withValues(alpha: isDark ? 0.22 : 0.11),
                effectiveAccent.withValues(alpha: isDark ? 0.10 : 0.04),
              ],
            ),
            border: Border.all(
              color: effectiveAccent.withValues(alpha: isDark ? 0.55 : 0.34),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: mode.color,
                  borderRadius: BorderRadius.circular(11),
                  border: isBlackMode
                      ? Border.all(
                          color: _kGermanGoldBright.withValues(alpha: 0.65),
                        )
                      : null,
                ),
                child: Icon(
                  mode.icon,
                  color: isBlackMode ? _kGermanGoldBright : Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                mode.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : mode.color,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                mode.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardMetaChip extends StatelessWidget {
  const _CardMetaChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 165),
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
    );
  }
}

/// Giữ & giải phóng các controller của BottomSheet sau khi hiệu ứng đóng hoàn tất hẳn,
/// tránh lỗi `TextEditingController was used after being disposed` trong lúc route đang trượt xuống.
class _SheetControllersOwner extends StatefulWidget {
  const _SheetControllersOwner({
    required this.controllers,
    required this.builder,
  });

  final List<ChangeNotifier> controllers;
  final WidgetBuilder builder;

  @override
  State<_SheetControllersOwner> createState() => _SheetControllersOwnerState();
}

class _SheetControllersOwnerState extends State<_SheetControllersOwner> {
  @override
  void dispose() {
    for (final c in widget.controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
