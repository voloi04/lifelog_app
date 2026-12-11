import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/system_quotes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/quote_model.dart';
import 'premium_ui.dart';

enum _PersonalTrashState { trashed, restored, purged }

/// Phần 1: Khung chào ngày mới & Câu truyền cảm hứng tông Baby Blue trong trẻo.
class QuoteBannerCard extends StatefulWidget {
  const QuoteBannerCard({
    super.key,
    required this.selectedDate,
    required this.personalQuotes,
    this.deletedPersonalQuotes = const <QuoteModel>[],
    this.dismissedSystemQuoteIds = const <String>{},
    this.permanentlyDeletedSystemQuoteIds = const <String>{},
    this.systemQuoteExplanations = const <String, String>{},
    this.quotesStream,
    this.allQuotesStream,
    required this.onAddQuote,
    this.onAddQuoteWithExplanation,
    this.onUpdateQuoteExplanation,
    required this.onDeleteQuote,
    this.onRestorePersonalQuote,
    this.onPermanentlyDeletePersonalQuote,
    this.onDismissSystemQuote,
    this.onRestoreSingleSystemQuote,
    this.onPermanentlyDeleteSystemQuote,
    this.onRestoreSystemQuotes,
    this.onPermanentlyDeleteAllTrashed,
  });

  final String selectedDate;
  final List<QuoteModel> personalQuotes;
  final List<QuoteModel> deletedPersonalQuotes;
  final Set<String> dismissedSystemQuoteIds;
  final Set<String> permanentlyDeletedSystemQuoteIds;
  final Map<String, String> systemQuoteExplanations;
  final Stream<List<QuoteModel>>? quotesStream;
  final Stream<List<QuoteModel>>? allQuotesStream;
  final Future<void> Function(String content, String? author) onAddQuote;
  final Future<void> Function(
    String content,
    String? author,
    String? explanation,
  )? onAddQuoteWithExplanation;
  final Future<void> Function(
    QuoteModel quote,
    String? explanation, {
    bool resetToDefault,
  })? onUpdateQuoteExplanation;
  final Future<void> Function(String quoteId) onDeleteQuote;
  final Future<void> Function(String quoteId)? onRestorePersonalQuote;
  final Future<void> Function(String quoteId)? onPermanentlyDeletePersonalQuote;
  final Future<void> Function(String quoteId)? onDismissSystemQuote;
  final Future<void> Function(String quoteId)? onRestoreSingleSystemQuote;
  final Future<void> Function(String quoteId)? onPermanentlyDeleteSystemQuote;
  final Future<void> Function()? onRestoreSystemQuotes;
  final Future<void> Function()? onPermanentlyDeleteAllTrashed;

  @override
  State<QuoteBannerCard> createState() => _QuoteBannerCardState();
}

class _QuoteBannerCardState extends State<QuoteBannerCard> {
  final _random = math.Random();
  final ValueNotifier<int> _sheetRevision = ValueNotifier<int>(0);
  QuoteModel? _activeQuote;
  final List<String> _deckIds = <String>[];
  late Set<String> _dismissedSystemIds;
  late Set<String> _permanentlyDeletedSystemIds;
  late Map<String, String> _systemExplanationOverrides;
  final Map<String, String?> _localPersonalExplanations = <String, String?>{};
  final Map<String, _PersonalTrashState> _personalTrashOverrides =
      <String, _PersonalTrashState>{};
  final Map<String, QuoteModel> _cachedPersonalById = <String, QuoteModel>{};
  int _shuffleTurns = 0;

  List<QuoteModel> get _visibleSystemQuotes => kSystemFallbackQuotes
      .where(
        (q) =>
            !_dismissedSystemIds.contains(q.id) &&
            !_permanentlyDeletedSystemIds.contains(q.id),
      )
      .toList();

  List<QuoteModel> get _trashedSystemQuotes => kSystemFallbackQuotes
      .where(
        (q) =>
            _dismissedSystemIds.contains(q.id) &&
            !_permanentlyDeletedSystemIds.contains(q.id),
      )
      .toList();

  List<QuoteModel> _computeActivePersonal(
    List<QuoteModel> rawActive,
    List<QuoteModel> rawDeleted,
  ) {
    final result = <QuoteModel>[];
    final seen = <String>{};
    for (final q in rawActive) {
      final ov = _personalTrashOverrides[q.id];
      if (ov == _PersonalTrashState.trashed ||
          ov == _PersonalTrashState.purged) {
        continue;
      }
      if (seen.add(q.id)) result.add(q);
    }
    for (final q in rawDeleted) {
      if (_personalTrashOverrides[q.id] == _PersonalTrashState.restored &&
          seen.add(q.id)) {
        result.add(q.copyWith(clearDeletedAt: true));
      }
    }
    for (final entry in _personalTrashOverrides.entries) {
      if (entry.value == _PersonalTrashState.restored && seen.add(entry.key)) {
        final cached = _cachedPersonalById[entry.key];
        if (cached != null) result.add(cached.copyWith(clearDeletedAt: true));
      }
    }
    return result;
  }

  List<QuoteModel> _computeTrashedPersonal(
    List<QuoteModel> rawActive,
    List<QuoteModel> rawDeleted,
  ) {
    final result = <QuoteModel>[];
    final seen = <String>{};
    for (final q in rawDeleted) {
      final ov = _personalTrashOverrides[q.id];
      if (ov == _PersonalTrashState.restored ||
          ov == _PersonalTrashState.purged) {
        continue;
      }
      if (seen.add(q.id)) result.add(q);
    }
    for (final q in rawActive) {
      if (_personalTrashOverrides[q.id] == _PersonalTrashState.trashed &&
          seen.add(q.id)) {
        result.add(q.copyWith(deletedAt: DateTime.now()));
      }
    }
    for (final entry in _personalTrashOverrides.entries) {
      if (entry.value == _PersonalTrashState.trashed && seen.add(entry.key)) {
        final cached = _cachedPersonalById[entry.key];
        if (cached != null) {
          result.add(cached.copyWith(deletedAt: DateTime.now()));
        }
      }
    }
    return result;
  }

  List<QuoteModel> get _activePersonalQuotes => _computeActivePersonal(
        widget.personalQuotes,
        widget.deletedPersonalQuotes,
      );

  List<QuoteModel> get _pool => <QuoteModel>[
        ..._activePersonalQuotes,
        ..._visibleSystemQuotes,
      ];

  void _scheduleSheetRevision() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _sheetRevision.value += 1;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _dismissedSystemIds = Set<String>.from(widget.dismissedSystemQuoteIds);
    _permanentlyDeletedSystemIds =
        Set<String>.from(widget.permanentlyDeletedSystemQuoteIds);
    _dismissedSystemIds.removeAll(_permanentlyDeletedSystemIds);
    _systemExplanationOverrides =
        Map<String, String>.from(widget.systemQuoteExplanations);
    for (final q in widget.personalQuotes) {
      _cachedPersonalById[q.id] = q;
    }
    for (final q in widget.deletedPersonalQuotes) {
      _cachedPersonalById[q.id] = q;
    }
    _pickInitialIfNeeded();
  }

  @override
  void dispose() {
    _sheetRevision.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant QuoteBannerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    bool notifySheets = false;
    if (!setEquals(
      oldWidget.permanentlyDeletedSystemQuoteIds,
      widget.permanentlyDeletedSystemQuoteIds,
    )) {
      _permanentlyDeletedSystemIds =
          Set<String>.from(widget.permanentlyDeletedSystemQuoteIds);
      _dismissedSystemIds.removeAll(_permanentlyDeletedSystemIds);
      notifySheets = true;
    }
    if (!setEquals(
      oldWidget.dismissedSystemQuoteIds,
      widget.dismissedSystemQuoteIds,
    )) {
      _dismissedSystemIds = Set<String>.from(widget.dismissedSystemQuoteIds)
        ..removeAll(_permanentlyDeletedSystemIds);
      notifySheets = true;
    }
    if (!mapEquals(
      oldWidget.systemQuoteExplanations,
      widget.systemQuoteExplanations,
    )) {
      _systemExplanationOverrides =
          Map<String, String>.from(widget.systemQuoteExplanations);
      notifySheets = true;
    }
    if (oldWidget.personalQuotes != widget.personalQuotes ||
        oldWidget.deletedPersonalQuotes != widget.deletedPersonalQuotes) {
      final activeIds = <String>{};
      final deletedIds = <String>{};
      for (final q in widget.personalQuotes) {
        activeIds.add(q.id);
        _cachedPersonalById[q.id] = q;
      }
      for (final q in widget.deletedPersonalQuotes) {
        deletedIds.add(q.id);
        _cachedPersonalById[q.id] = q;
      }
      _personalTrashOverrides.removeWhere((id, state) {
        switch (state) {
          case _PersonalTrashState.trashed:
            return deletedIds.contains(id) && !activeIds.contains(id);
          case _PersonalTrashState.restored:
            return activeIds.contains(id) && !deletedIds.contains(id);
          case _PersonalTrashState.purged:
            return !activeIds.contains(id) && !deletedIds.contains(id);
        }
      });
      if (_localPersonalExplanations.isNotEmpty) {
        final oldById = {
          for (final q in oldWidget.personalQuotes) q.id: q,
          for (final q in oldWidget.deletedPersonalQuotes) q.id: q,
        };
        final newById = {
          for (final q in widget.personalQuotes) q.id: q,
          for (final q in widget.deletedPersonalQuotes) q.id: q,
        };
        _localPersonalExplanations.removeWhere((id, localVal) {
          final updated = newById[id];
          if (updated == null) return true;
          final prev = oldById[id];
          return updated.explanation == localVal ||
              (prev != null && prev.explanation != updated.explanation);
        });
      }
      notifySheets = true;
    }
    _pickInitialIfNeeded();
    if (notifySheets) {
      _scheduleSheetRevision();
    }
  }

  String _resolveExplanation(QuoteModel quote) {
    if (quote.isSystem) {
      if (_systemExplanationOverrides.containsKey(quote.id)) {
        return _systemExplanationOverrides[quote.id]!.trim();
      }
      return (quote.explanation ?? '').trim();
    }
    if (_localPersonalExplanations.containsKey(quote.id)) {
      return (_localPersonalExplanations[quote.id] ?? '').trim();
    }
    return (quote.explanation ?? '').trim();
  }

  bool _hasCustomSystemExplanation(QuoteModel quote) {
    return quote.isSystem && _systemExplanationOverrides.containsKey(quote.id);
  }

  void _refillDeck(List<QuoteModel> pool, {String? excludeId}) {
    final ids = pool
        .map((q) => q.id)
        .where((id) => excludeId == null || id != excludeId)
        .toList();
    // Fisher-Yates shuffle đảm bảo duyệt hết toàn bộ kho câu nói trước khi lặp lại
    for (int i = ids.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final tmp = ids[i];
      ids[i] = ids[j];
      ids[j] = tmp;
    }
    _deckIds
      ..clear()
      ..addAll(ids);
  }

  void _pickInitialIfNeeded() {
    final pool = _pool;
    if (pool.isEmpty) {
      _activeQuote = null;
      _deckIds.clear();
      return;
    }
    final poolIdSet = pool.map((q) => q.id).toSet();
    _deckIds.removeWhere((id) => !poolIdSet.contains(id));

    if (_activeQuote == null || !poolIdSet.contains(_activeQuote!.id)) {
      _refillDeck(pool);
      final firstId = _deckIds.isNotEmpty ? _deckIds.removeAt(0) : pool.first.id;
      _activeQuote = pool.firstWhere((q) => q.id == firstId, orElse: () => pool.first);
    } else {
      // Cập nhật lại tham chiếu activeQuote nếu dữ liệu câu cá nhân vừa thay đổi
      _activeQuote = pool.firstWhere(
        (q) => q.id == _activeQuote!.id,
        orElse: () => _activeQuote!,
      );
      // Nếu vừa thêm câu cá nhân mới chưa có trong hàng đợi, chèn ngẫu nhiên vào deck hiện tại
      final existingQueued = _deckIds.toSet();
      for (final q in pool) {
        if (q.id != _activeQuote!.id && !existingQueued.contains(q.id)) {
          final insertAt = _deckIds.isEmpty ? 0 : _random.nextInt(_deckIds.length + 1);
          _deckIds.insert(insertAt, q.id);
        }
      }
    }
  }

  Future<void> _handleSoftDeletePersonalQuote(QuoteModel quote) async {
    HapticFeedback.lightImpact();
    setState(() {
      _cachedPersonalById[quote.id] = quote;
      _personalTrashOverrides[quote.id] = _PersonalTrashState.trashed;
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onDeleteQuote(quote.id);
  }

  Future<void> _handleRestorePersonalQuote(QuoteModel quote) async {
    HapticFeedback.selectionClick();
    setState(() {
      _cachedPersonalById[quote.id] = quote;
      _personalTrashOverrides[quote.id] = _PersonalTrashState.restored;
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onRestorePersonalQuote?.call(quote.id);
  }

  Future<void> _handlePermanentlyDeletePersonalQuote(QuoteModel quote) async {
    HapticFeedback.mediumImpact();
    setState(() {
      _cachedPersonalById.remove(quote.id);
      _localPersonalExplanations.remove(quote.id);
      _personalTrashOverrides[quote.id] = _PersonalTrashState.purged;
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onPermanentlyDeletePersonalQuote?.call(quote.id);
  }

  Future<void> _handleDismissSystemQuote(String quoteId) async {
    HapticFeedback.lightImpact();
    setState(() {
      _dismissedSystemIds = {..._dismissedSystemIds, quoteId};
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onDismissSystemQuote?.call(quoteId);
  }

  Future<void> _handleRestoreSingleSystemQuote(String quoteId) async {
    HapticFeedback.selectionClick();
    setState(() {
      _dismissedSystemIds = {
        for (final id in _dismissedSystemIds)
          if (id != quoteId) id,
      };
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onRestoreSingleSystemQuote?.call(quoteId);
  }

  Future<void> _handlePermanentlyDeleteSystemQuote(String quoteId) async {
    HapticFeedback.mediumImpact();
    setState(() {
      _dismissedSystemIds = {
        for (final id in _dismissedSystemIds)
          if (id != quoteId) id,
      };
      _permanentlyDeletedSystemIds = {
        ..._permanentlyDeletedSystemIds,
        quoteId,
      };
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onPermanentlyDeleteSystemQuote?.call(quoteId);
  }

  Future<void> _handleRestoreAllTrashed(
    List<QuoteModel> currentTrashedPersonal,
  ) async {
    HapticFeedback.selectionClick();
    setState(() {
      for (final q in currentTrashedPersonal) {
        _cachedPersonalById[q.id] = q;
        _personalTrashOverrides[q.id] = _PersonalTrashState.restored;
      }
      _dismissedSystemIds = <String>{};
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onRestoreSystemQuotes?.call();
  }

  Future<void> _handlePermanentlyDeleteAllTrashed(
    List<QuoteModel> currentTrashedPersonal,
  ) async {
    HapticFeedback.mediumImpact();
    setState(() {
      for (final q in currentTrashedPersonal) {
        _cachedPersonalById.remove(q.id);
        _localPersonalExplanations.remove(q.id);
        _personalTrashOverrides[q.id] = _PersonalTrashState.purged;
      }
      _permanentlyDeletedSystemIds = {
        ..._permanentlyDeletedSystemIds,
        ..._dismissedSystemIds,
      };
      _dismissedSystemIds = <String>{};
      _pickInitialIfNeeded();
    });
    _sheetRevision.value += 1;
    await widget.onPermanentlyDeleteAllTrashed?.call();
  }

  Future<void> _handleUpdateExplanation(
    QuoteModel quote,
    String? explanation, {
    bool resetToDefault = false,
  }) async {
    final trimmed = (explanation ?? '').trim();
    setState(() {
      if (quote.isSystem) {
        final next = Map<String, String>.from(_systemExplanationOverrides);
        if (resetToDefault) {
          next.remove(quote.id);
        } else {
          next[quote.id] = trimmed;
        }
        _systemExplanationOverrides = next;
      } else {
        _localPersonalExplanations[quote.id] = trimmed.isEmpty ? null : trimmed;
        if (_activeQuote?.id == quote.id) {
          _activeQuote = _activeQuote!.copyWith(
            explanation: trimmed.isEmpty ? null : trimmed,
            clearExplanation: trimmed.isEmpty,
          );
        }
      }
    });
    await widget.onUpdateQuoteExplanation?.call(
      quote,
      resetToDefault ? null : trimmed,
      resetToDefault: resetToDefault,
    );
  }

  void _shuffle() {
    final pool = _pool;
    if (pool.length <= 1) return;
    HapticFeedback.selectionClick();
    final poolById = <String, QuoteModel>{for (final q in pool) q.id: q};
    _deckIds.removeWhere((id) => !poolById.containsKey(id) || id == _activeQuote?.id);
    if (_deckIds.isEmpty) {
      _refillDeck(pool, excludeId: _activeQuote?.id);
    }
    final nextId = _deckIds.isNotEmpty ? _deckIds.removeAt(0) : pool.first.id;
    final nextQuote = poolById[nextId] ?? pool.first;
    setState(() {
      _shuffleTurns += 1;
      _activeQuote = nextQuote;
    });
  }

  IconData _greetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 12) return Icons.wb_sunny_rounded;
    if (hour < 18) return Icons.wb_twilight_rounded;
    return Icons.nights_stay_rounded;
  }

  void _openQuoteDetail(QuoteModel quote) {
    final explanation = _resolveExplanation(quote);
    final hasExplanation = explanation.isNotEmpty;
    final isCustomizedSystem = _hasCustomSystemExplanation(quote);
    showDetailInfoSheet(
      context,
      headerTitle: 'Câu truyền cảm hứng',
      headerIcon: Icons.format_quote_rounded,
      accent: AppTheme.primaryDeep,
      badgeText: quote.isSystem
          ? (isCustomizedSystem
              ? 'Mặc định · Đã sửa giải thích'
              : 'Mặc định hệ thống')
          : 'Từ kho cá nhân của bạn',
      mainTitle: '“${quote.content}”',
      metaRows: [
        if ((quote.author ?? '').isNotEmpty)
          (
            icon: Icons.person_outline_rounded,
            label: 'Tác giả / Nguồn',
            value: quote.author!,
            valueColor: null,
          ),
      ],
      bodySectionTitle: 'LỜI GIẢI THÍCH / Ý NGHĨA',
      bodyText: hasExplanation
          ? explanation
          : 'Chưa có lời giải thích cho câu nói này. Bấm "Thêm giải thích" để tự ghi ý nghĩa hoặc cảm nhận của riêng bạn.',
      extraActionsBuilder: (sheetCtx) => [
        FilledButton.icon(
          onPressed: () async {
            Navigator.pop(sheetCtx);
            final updated = await _openEditExplanationSheet(quote);
            if (updated == true && mounted) {
              _openQuoteDetail(quote);
            }
          },
          icon: const Icon(
            Icons.edit_note_rounded,
            size: 18,
            color: Colors.white,
          ),
          label: Text(
            hasExplanation ? 'Chỉnh sửa giải thích' : 'Thêm giải thích',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryDeep,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      ],
    );
  }

  Future<bool?> _openEditExplanationSheet(QuoteModel quote) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditQuoteExplanationSheet(
        quote: quote,
        initialExplanation: _resolveExplanation(quote),
        canResetToDefault: _hasCustomSystemExplanation(quote),
        onSave: (value) => _handleUpdateExplanation(quote, value),
        onResetToDefault: () => _handleUpdateExplanation(
          quote,
          null,
          resetToDefault: true,
        ),
      ),
    );
  }

  void _openQuoteVaultSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _QuoteVaultSheet(
        stateRevision: _sheetRevision,
        fallbackActivePersonal: widget.personalQuotes,
        fallbackDeletedPersonal: widget.deletedPersonalQuotes,
        quotesStream: widget.quotesStream,
        allQuotesStream: widget.allQuotesStream,
        resolveActivePersonal: _computeActivePersonal,
        resolveTrashedPersonal: _computeTrashedPersonal,
        getVisibleSystemQuotes: () => _visibleSystemQuotes,
        getTrashedSystemQuotes: () => _trashedSystemQuotes,
        onSelectQuote: (q) {
          setState(() => _activeQuote = q);
          Navigator.pop(ctx);
        },
        onViewQuote: (q) {
          HapticFeedback.selectionClick();
          _openQuoteDetail(q);
        },
        onAddQuote: (content, author, explanation) async {
          if (widget.onAddQuoteWithExplanation != null) {
            await widget.onAddQuoteWithExplanation!(
              content,
              author,
              explanation,
            );
          } else {
            await widget.onAddQuote(content, author);
          }
        },
        onSoftDeletePersonalQuote: _handleSoftDeletePersonalQuote,
        onRestorePersonalQuote: _handleRestorePersonalQuote,
        onPermanentlyDeletePersonalQuote: _handlePermanentlyDeletePersonalQuote,
        onDismissSystemQuote: _handleDismissSystemQuote,
        onRestoreSingleSystemQuote: _handleRestoreSingleSystemQuote,
        onPermanentlyDeleteSystemQuote: _handlePermanentlyDeleteSystemQuote,
        onRestoreAllTrashed: _handleRestoreAllTrashed,
        onPermanentlyDeleteAllTrashed: _handlePermanentlyDeleteAllTrashed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activePersonal = _activePersonalQuotes;
    final usingPersonal = activePersonal.isNotEmpty;
    final pool = _pool;
    final QuoteModel? quote =
        _activeQuote ?? (pool.isNotEmpty ? pool.first : null);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  Color(0xFF192331),
                  Color(0xFF231A29),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFF1F7),
                  Color(0xFFE6F8F9),
                ],
        ),
        border: Border.all(
          color: isDark
              ? const Color(0xFF342A3E)
              : AppTheme.cutePink.withValues(alpha: 0.34),
        ),
        boxShadow: AppTheme.cardShadows(
          isDark: isDark,
          tint: AppTheme.cutePink,
          intensity: 0.9,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              right: -34,
              top: -34,
              child: IgnorePointer(
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.cutePink
                            .withValues(alpha: isDark ? 0.20 : 0.28),
                        AppTheme.cutePink.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: -14,
              child: IgnorePointer(
                child: Text(
                  '”',
                  style: TextStyle(
                    fontSize: 96,
                    height: 1.0,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.cutePink
                        .withValues(alpha: isDark ? 0.16 : 0.14),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber
                              .withValues(alpha: isDark ? 0.20 : 0.18),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          _greetingIcon(),
                          size: 18,
                          color: AppTheme.accentWarm,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppDateUtils.greetingByHour(),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Text(
                              AppDateUtils.formatVn(widget.selectedDate),
                              style: AppTheme.monoStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.primaryBrand.withValues(alpha: 0.22)
                              : Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: AppTheme.primaryBrand.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          usingPersonal
                              ? 'Cá nhân (${activePersonal.length})'
                              : 'Hệ thống',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppTheme.babyBlueMid
                                : AppTheme.primaryDeep,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: quote != null ? () => _openQuoteDetail(quote) : null,
                    child: Container(
                      padding: const EdgeInsets.only(left: 13),
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppTheme.cutePink,
                            width: 3.2,
                          ),
                        ),
                      ),
                      child: quote == null
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                'Kho câu nói đang trống — mở Kho câu nói để thêm câu mới hoặc khôi phục câu mặc định.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            )
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, anim) {
                                return FadeTransition(
                                  opacity: anim,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.10),
                                      end: Offset.zero,
                                    ).animate(anim),
                                    child: child,
                                  ),
                                );
                              },
                              child: Column(
                                key: ValueKey(quote.id),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '“${quote.content}”',
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      height: 1.44,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? const Color(0xFFF1F5F9)
                                          : const Color(0xFF0F172A),
                                      letterSpacing: -0.15,
                                    ),
                                  ),
                                  if (quote.author != null &&
                                      quote.author!.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      '— ${quote.author}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppTheme.babyBlueMid
                                            : AppTheme.primaryDeep,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      BouncyTap(
                        onTap: _pool.length > 1 ? _shuffle : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8.5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.aquaSplash.withValues(alpha: 0.14)
                                : AppTheme.aquaSplashSoft,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: isDark
                                  ? AppTheme.aquaSplash.withValues(alpha: 0.45)
                                  : AppTheme.aquaSplash.withValues(alpha: 0.85),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedRotation(
                                turns: _shuffleTurns * 0.5,
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutBack,
                                child: Icon(
                                  Icons.shuffle_rounded,
                                  size: 15,
                                  color: isDark
                                      ? AppTheme.aquaSplash
                                      : AppTheme.aquaSplashDeep,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Đổi câu',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BouncyTap(
                        onTap: _openQuoteVaultSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8.5,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppTheme.cutePinkGradient,
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.cutePinkDeep
                                    .withValues(alpha: 0.28),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bookmarks_rounded,
                                size: 14.5,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Kho câu nói (${pool.length})',
                                style: const TextStyle(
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteVaultSheet extends StatefulWidget {
  const _QuoteVaultSheet({
    required this.stateRevision,
    required this.fallbackActivePersonal,
    required this.fallbackDeletedPersonal,
    this.quotesStream,
    this.allQuotesStream,
    required this.resolveActivePersonal,
    required this.resolveTrashedPersonal,
    required this.getVisibleSystemQuotes,
    required this.getTrashedSystemQuotes,
    required this.onSelectQuote,
    required this.onViewQuote,
    required this.onAddQuote,
    required this.onSoftDeletePersonalQuote,
    required this.onRestorePersonalQuote,
    required this.onPermanentlyDeletePersonalQuote,
    required this.onDismissSystemQuote,
    required this.onRestoreSingleSystemQuote,
    required this.onPermanentlyDeleteSystemQuote,
    required this.onRestoreAllTrashed,
    required this.onPermanentlyDeleteAllTrashed,
  });

  final ValueListenable<int> stateRevision;
  final List<QuoteModel> fallbackActivePersonal;
  final List<QuoteModel> fallbackDeletedPersonal;
  final Stream<List<QuoteModel>>? quotesStream;
  final Stream<List<QuoteModel>>? allQuotesStream;
  final List<QuoteModel> Function(
    List<QuoteModel> rawActive,
    List<QuoteModel> rawDeleted,
  ) resolveActivePersonal;
  final List<QuoteModel> Function(
    List<QuoteModel> rawActive,
    List<QuoteModel> rawDeleted,
  ) resolveTrashedPersonal;
  final List<QuoteModel> Function() getVisibleSystemQuotes;
  final List<QuoteModel> Function() getTrashedSystemQuotes;
  final void Function(QuoteModel quote) onSelectQuote;
  final void Function(QuoteModel quote) onViewQuote;
  final Future<void> Function(
    String content,
    String? author,
    String? explanation,
  ) onAddQuote;
  final Future<void> Function(QuoteModel quote) onSoftDeletePersonalQuote;
  final Future<void> Function(QuoteModel quote) onRestorePersonalQuote;
  final Future<void> Function(QuoteModel quote)
      onPermanentlyDeletePersonalQuote;
  final Future<void> Function(String quoteId) onDismissSystemQuote;
  final Future<void> Function(String quoteId) onRestoreSingleSystemQuote;
  final Future<void> Function(String quoteId) onPermanentlyDeleteSystemQuote;
  final Future<void> Function(List<QuoteModel> trashedPersonal)
      onRestoreAllTrashed;
  final Future<void> Function(List<QuoteModel> trashedPersonal)
      onPermanentlyDeleteAllTrashed;

  @override
  State<_QuoteVaultSheet> createState() => _QuoteVaultSheetState();
}

class _QuoteVaultSheetState extends State<_QuoteVaultSheet> {
  final _contentCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _explanationCtrl = TextEditingController();
  bool _showExplanationInput = false;
  bool _saving = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    _authorCtrl.dispose();
    _explanationCtrl.dispose();
    super.dispose();
  }

  ({List<QuoteModel> rawActive, List<QuoteModel> rawDeleted}) _splitSnapshot(
    List<QuoteModel>? data,
  ) {
    if (widget.allQuotesStream != null) {
      final list = data ??
          <QuoteModel>[
            ...widget.fallbackActivePersonal,
            ...widget.fallbackDeletedPersonal,
          ];
      return (
        rawActive: list.where((q) => !q.isDeleted).toList(),
        rawDeleted: list.where((q) => q.isDeleted).toList(),
      );
    }
    if (widget.quotesStream != null) {
      final list = data ?? widget.fallbackActivePersonal;
      return (
        rawActive: list.where((q) => !q.isDeleted).toList(),
        rawDeleted: widget.fallbackDeletedPersonal,
      );
    }
    return (
      rawActive: widget.fallbackActivePersonal,
      rawDeleted: widget.fallbackDeletedPersonal,
    );
  }

  Future<void> _submit() async {
    final text = _contentCtrl.text.trim();
    if (text.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      final explanation = _explanationCtrl.text.trim();
      await widget.onAddQuote(
        text,
        _authorCtrl.text.trim(),
        explanation.isEmpty ? null : explanation,
      );
      _contentCtrl.clear();
      _authorCtrl.clear();
      _explanationCtrl.clear();
      if (mounted && _showExplanationInput) {
        setState(() => _showExplanationInput = false);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openTrashedQuotesSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TrashedQuotesSheet(
        stateRevision: widget.stateRevision,
        stream: widget.allQuotesStream ?? widget.quotesStream,
        initialData: widget.allQuotesStream != null
            ? <QuoteModel>[
                ...widget.fallbackActivePersonal,
                ...widget.fallbackDeletedPersonal,
              ]
            : widget.fallbackActivePersonal,
        splitSnapshot: _splitSnapshot,
        resolveTrashedPersonal: widget.resolveTrashedPersonal,
        getTrashedSystemQuotes: widget.getTrashedSystemQuotes,
        onViewQuote: widget.onViewQuote,
        onRestoreSingle: (quote) {
          if (quote.isSystem) {
            return widget.onRestoreSingleSystemQuote(quote.id);
          }
          return widget.onRestorePersonalQuote(quote);
        },
        onPermanentDeleteSingle: (quote) {
          if (quote.isSystem) {
            return widget.onPermanentlyDeleteSystemQuote(quote.id);
          }
          return widget.onPermanentlyDeletePersonalQuote(quote);
        },
        onRestoreAll: widget.onRestoreAllTrashed,
        onPermanentDeleteAll: widget.onPermanentlyDeleteAllTrashed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final surface = Theme.of(context).colorScheme.surface;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeStream = widget.allQuotesStream ?? widget.quotesStream;
    final initialStreamData = widget.allQuotesStream != null
        ? <QuoteModel>[
            ...widget.fallbackActivePersonal,
            ...widget.fallbackDeletedPersonal,
          ]
        : widget.fallbackActivePersonal;

    return StreamBuilder<List<QuoteModel>>(
      stream: activeStream,
      initialData: initialStreamData,
      builder: (context, snapshot) {
        return ListenableBuilder(
          listenable: widget.stateRevision,
          builder: (context, _) {
            final split = _splitSnapshot(snapshot.data);
            final personal = widget.resolveActivePersonal(
              split.rawActive,
              split.rawDeleted,
            );
            final trashedPersonal = widget.resolveTrashedPersonal(
              split.rawActive,
              split.rawDeleted,
            );
            final visibleSystem = widget.getVisibleSystemQuotes();
            final trashedSystem = widget.getTrashedSystemQuotes();
            final totalTrashed = trashedPersonal.length + trashedSystem.length;
            final combined = <QuoteModel>[
              ...personal,
              ...visibleSystem,
            ];

            return Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Material(
                color: surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Kho câu truyền cảm hứng của bạn',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (totalTrashed > 0)
                            BouncyTap(
                              scaleDown: 0.94,
                              onTap: _openTrashedQuotesSheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppTheme.aquaSplash
                                          .withValues(alpha: 0.18)
                                      : AppTheme.aquaSplashSoft,
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: AppTheme.aquaSplash
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.restore_rounded,
                                      size: 13.5,
                                      color: isDark
                                          ? AppTheme.aquaSplash
                                          : AppTheme.aquaSplashDeep,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Khôi phục ($totalTrashed)',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? AppTheme.aquaSplash
                                            : AppTheme.aquaSplashDeep,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Chạm câu để chọn, bấm mắt để xem/sửa giải thích. Xóa lần 1 sẽ chuyển vào mục Khôi phục.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _contentCtrl,
                        maxLines: 2,
                        maxLength: 300,
                        decoration: const InputDecoration(
                          hintText:
                              'Viết câu nói truyền động lực cho riêng bạn...',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _authorCtrl,
                              maxLength: 80,
                              decoration: const InputDecoration(
                                hintText: 'Tác giả / Nguồn (tùy chọn)',
                                counterText: '',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: _saving ? null : _submit,
                            icon: const Icon(
                              Icons.add_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Lưu',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.aquaSplashDeep,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () => setState(
                            () =>
                                _showExplanationInput = !_showExplanationInput,
                          ),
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
                                  _showExplanationInput
                                      ? Icons.expand_less_rounded
                                      : Icons.edit_note_rounded,
                                  size: 16,
                                  color: isDark
                                      ? AppTheme.babyBlueMid
                                      : AppTheme.primaryDeep,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _showExplanationInput
                                      ? 'Ẩn ô lời giải thích'
                                      : 'Thêm lời giải thích (tùy chọn)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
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
                      if (_showExplanationInput) ...[
                        const SizedBox(height: 6),
                        TextField(
                          controller: _explanationCtrl,
                          maxLines: 2,
                          maxLength: 600,
                          decoration: const InputDecoration(
                            hintText:
                                'Ý nghĩa hoặc cảm nhận riêng (chỉ hiện khi bấm nút mắt xem)...',
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Flexible(
                        child: combined.isEmpty
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 28,
                                  horizontal: 16,
                                ),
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
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.format_quote_rounded,
                                      size: 30,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Chưa còn câu nói nào trong kho',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      totalTrashed > 0
                                          ? 'Bạn có thể tự viết câu mới phía trên hoặc mở mục Khôi phục để lấy lại câu đã xóa.'
                                          : 'Bạn có thể tự viết câu yêu thích phía trên để lưu vào kho của mình.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: combined.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final q = combined[index];
                                  return InkWell(
                                    onTap: () => widget.onSelectQuote(q),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.fromLTRB(
                                        13,
                                        12,
                                        6,
                                        12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppTheme.darkSubtleSurface
                                            : AppTheme.lightSubtleSurface,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: q.isSystem
                                              ? (isDark
                                                  ? AppTheme.darkBorder
                                                  : AppTheme.lightBorder)
                                              : AppTheme.primaryBrand
                                                  .withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '“${q.content}”',
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    height: 1.38,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    if (q.author != null &&
                                                        q.author!.isNotEmpty)
                                                      Flexible(
                                                        child: Text(
                                                          '— ${q.author}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: q.isSystem
                                                                ? AppTheme
                                                                    .primaryDeep
                                                                : Colors.grey
                                                                    .shade500,
                                                          ),
                                                        ),
                                                      ),
                                                    if (q.isSystem) ...[
                                                      if (q.author != null &&
                                                          q.author!.isNotEmpty)
                                                        const SizedBox(
                                                          width: 6,
                                                        ),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 6,
                                                          vertical: 1.5,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: isDark
                                                              ? Colors.white
                                                                  .withValues(
                                                                    alpha: 0.08,
                                                                  )
                                                              : AppTheme
                                                                  .babyBlueSoft
                                                                  .withValues(
                                                                    alpha: 0.8,
                                                                  ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(99),
                                                        ),
                                                        child: Text(
                                                          'Mặc định',
                                                          style: TextStyle(
                                                            fontSize: 9.5,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: isDark
                                                                ? AppTheme
                                                                    .babyBlueMid
                                                                : AppTheme
                                                                    .primaryDeep,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          IconButton(
                                            tooltip:
                                                'Xem chi tiết & giải thích',
                                            visualDensity:
                                                VisualDensity.compact,
                                            constraints: const BoxConstraints(
                                              minWidth: 36,
                                              minHeight: 36,
                                            ),
                                            onPressed: () =>
                                                widget.onViewQuote(q),
                                            icon: Icon(
                                              Icons.visibility_outlined,
                                              size: 20,
                                              color: isDark
                                                  ? AppTheme.babyBlueMid
                                                  : AppTheme.primaryDeep,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: q.isSystem
                                                ? 'Xóa câu mặc định này'
                                                : 'Xóa câu nói',
                                            visualDensity:
                                                VisualDensity.compact,
                                            constraints: const BoxConstraints(
                                              minWidth: 36,
                                              minHeight: 36,
                                            ),
                                            onPressed: () {
                                              if (q.isSystem) {
                                                widget
                                                    .onDismissSystemQuote(q.id);
                                              } else {
                                                widget
                                                    .onSoftDeletePersonalQuote(
                                                  q,
                                                );
                                              }
                                            },
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 20,
                                              color: AppTheme.accentCoral,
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
            );
          },
        );
      },
    );
  }
}

class _EditQuoteExplanationSheet extends StatefulWidget {
  const _EditQuoteExplanationSheet({
    required this.quote,
    required this.initialExplanation,
    required this.canResetToDefault,
    required this.onSave,
    required this.onResetToDefault,
  });

  final QuoteModel quote;
  final String initialExplanation;
  final bool canResetToDefault;
  final Future<void> Function(String value) onSave;
  final Future<void> Function() onResetToDefault;

  @override
  State<_EditQuoteExplanationSheet> createState() =>
      _EditQuoteExplanationSheetState();
}

class _EditQuoteExplanationSheetState
    extends State<_EditQuoteExplanationSheet> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialExplanation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      await widget.onSave(_controller.text.trim());
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resetDefault() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      await widget.onResetToDefault();
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Material(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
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
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryDeep.withValues(alpha: 0.12),
                    ),
                    child: const Icon(
                      Icons.edit_note_rounded,
                      size: 20,
                      color: AppTheme.primaryDeep,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Chỉnh sửa lời giải thích',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.darkSubtleSurface
                      : AppTheme.lightSubtleSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  ),
                ),
                child: Text(
                  '“${widget.quote.content}”',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                minLines: 3,
                maxLines: 6,
                maxLength: 600,
                decoration: const InputDecoration(
                  hintText:
                      'Viết ý nghĩa, bài học hoặc cảm nhận của riêng bạn...',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _saving ? null : _submit,
                    icon: const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Lưu giải thích',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.aquaSplashDeep,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  if (widget.quote.isSystem && widget.canResetToDefault)
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _resetDefault,
                      icon: const Icon(Icons.restore_rounded, size: 17),
                      label: const Text(
                        'Về mặc định',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text(
                      'Hủy',
                      style: TextStyle(fontWeight: FontWeight.w700),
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

class _TrashedQuotesSheet extends StatelessWidget {
  const _TrashedQuotesSheet({
    required this.stateRevision,
    required this.stream,
    required this.initialData,
    required this.splitSnapshot,
    required this.resolveTrashedPersonal,
    required this.getTrashedSystemQuotes,
    required this.onViewQuote,
    required this.onRestoreSingle,
    required this.onPermanentDeleteSingle,
    required this.onRestoreAll,
    required this.onPermanentDeleteAll,
  });

  final ValueListenable<int> stateRevision;
  final Stream<List<QuoteModel>>? stream;
  final List<QuoteModel> initialData;
  final ({List<QuoteModel> rawActive, List<QuoteModel> rawDeleted}) Function(
    List<QuoteModel>? data,
  ) splitSnapshot;
  final List<QuoteModel> Function(
    List<QuoteModel> rawActive,
    List<QuoteModel> rawDeleted,
  ) resolveTrashedPersonal;
  final List<QuoteModel> Function() getTrashedSystemQuotes;
  final void Function(QuoteModel quote) onViewQuote;
  final Future<void> Function(QuoteModel quote) onRestoreSingle;
  final Future<void> Function(QuoteModel quote) onPermanentDeleteSingle;
  final Future<void> Function(List<QuoteModel> trashedPersonal) onRestoreAll;
  final Future<void> Function(List<QuoteModel> trashedPersonal)
      onPermanentDeleteAll;

  Future<void> _confirmAndDeleteSingle(
    BuildContext context,
    QuoteModel quote,
    int totalBeforeDelete,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Xóa vĩnh viễn câu nói?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: Text(
          '“${quote.content}”\n\nSau khi xóa lần này, câu nói sẽ biến mất hẳn và không còn nằm trong mục Khôi phục.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentCoral,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Xóa vĩnh viễn',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await onPermanentDeleteSingle(quote);
    if (totalBeforeDelete <= 1 && context.mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _confirmAndDeleteAll(
    BuildContext context,
    List<QuoteModel> trashedPersonal,
    int totalCount,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Xóa vĩnh viễn tất cả ($totalCount)?',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Toàn bộ $totalCount câu nói đang nằm trong mục Khôi phục sẽ biến mất hẳn và không thể lấy lại.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentCoral,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Xóa tất cả',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await onPermanentDeleteAll(trashedPersonal);
    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    final maxH = MediaQuery.of(context).size.height * 0.84;

    return StreamBuilder<List<QuoteModel>>(
      stream: stream,
      initialData: initialData,
      builder: (context, snapshot) {
        return ListenableBuilder(
          listenable: stateRevision,
          builder: (context, _) {
            final split = splitSnapshot(snapshot.data);
            final trashedPersonal = resolveTrashedPersonal(
              split.rawActive,
              split.rawDeleted,
            );
            final trashedSystem = getTrashedSystemQuotes();
            final trashedAll = <QuoteModel>[
              ...trashedPersonal,
              ...trashedSystem,
            ];

            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: Material(
                color: surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  AppTheme.aquaSplash.withValues(alpha: 0.16),
                            ),
                            child: Icon(
                              Icons.restore_rounded,
                              size: 19,
                              color: isDark
                                  ? AppTheme.aquaSplash
                                  : AppTheme.aquaSplashDeep,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Khôi phục câu đã xóa (${trashedAll.length})',
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Khôi phục từng câu hoặc bấm Xóa hẳn để xóa vĩnh viễn.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey.shade500,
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
                      const SizedBox(height: 12),
                      Flexible(
                        child: trashedAll.isEmpty
                            ? Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  'Không còn câu nói nào trong mục Khôi phục.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: trashedAll.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final q = trashedAll[index];
                                  return Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      13,
                                      11,
                                      13,
                                      10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: q.isSystem
                                            ? (isDark
                                                ? AppTheme.darkBorder
                                                : AppTheme.lightBorder)
                                            : AppTheme.primaryBrand
                                                .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '“${q.content}”',
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            height: 1.38,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Row(
                                          children: [
                                            if (q.author != null &&
                                                q.author!.isNotEmpty) ...[
                                              Flexible(
                                                child: Text(
                                                  '— ${q.author}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: q.isSystem
                                                        ? AppTheme.primaryDeep
                                                        : Colors.grey.shade500,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                            ],
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: q.isSystem
                                                    ? (isDark
                                                        ? Colors.white
                                                            .withValues(
                                                              alpha: 0.08,
                                                            )
                                                        : AppTheme.babyBlueSoft
                                                            .withValues(
                                                              alpha: 0.85,
                                                            ))
                                                    : AppTheme.cutePink
                                                        .withValues(
                                                          alpha: isDark
                                                              ? 0.22
                                                              : 0.16,
                                                        ),
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                              ),
                                              child: Text(
                                                q.isSystem
                                                    ? 'Mặc định'
                                                    : 'Cá nhân',
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: q.isSystem
                                                      ? (isDark
                                                          ? AppTheme.babyBlueMid
                                                          : AppTheme
                                                              .primaryDeep)
                                                      : (isDark
                                                          ? AppTheme.cutePink
                                                          : AppTheme
                                                              .cutePinkDeep),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              tooltip:
                                                  'Xem chi tiết & giải thích',
                                              visualDensity:
                                                  VisualDensity.compact,
                                              constraints: const BoxConstraints(
                                                minWidth: 34,
                                                minHeight: 34,
                                              ),
                                              onPressed: () => onViewQuote(q),
                                              icon: Icon(
                                                Icons.visibility_outlined,
                                                size: 19,
                                                color: isDark
                                                    ? AppTheme.babyBlueMid
                                                    : AppTheme.primaryDeep,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            OutlinedButton.icon(
                                              onPressed: () async {
                                                await onRestoreSingle(q);
                                                if (trashedAll.length <= 1 &&
                                                    context.mounted) {
                                                  Navigator.pop(context);
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.restore_rounded,
                                                size: 14.5,
                                              ),
                                              label: const Text(
                                                'Khôi phục',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: isDark
                                                    ? AppTheme.aquaSplash
                                                    : AppTheme.aquaSplashDeep,
                                                side: BorderSide(
                                                  color: AppTheme.aquaSplash
                                                      .withValues(alpha: 0.7),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 7,
                                                ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            OutlinedButton.icon(
                                              onPressed: () =>
                                                  _confirmAndDeleteSingle(
                                                context,
                                                q,
                                                trashedAll.length,
                                              ),
                                              icon: const Icon(
                                                Icons.delete_forever_rounded,
                                                size: 15,
                                              ),
                                              label: const Text(
                                                'Xóa hẳn',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    AppTheme.accentCoral,
                                                side: BorderSide(
                                                  color: AppTheme.accentCoral
                                                      .withValues(alpha: 0.6),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 7,
                                                ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                      if (trashedAll.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _confirmAndDeleteAll(
                                  context,
                                  trashedPersonal,
                                  trashedAll.length,
                                ),
                                icon: const Icon(
                                  Icons.delete_sweep_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Xóa tất cả',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.accentCoral,
                                  side: BorderSide(
                                    color: AppTheme.accentCoral
                                        .withValues(alpha: 0.65),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: FilledButton.icon(
                                onPressed: () async {
                                  await onRestoreAll(trashedPersonal);
                                  if (context.mounted) {
                                    Navigator.pop(context);
                                  }
                                },
                                icon: const Icon(
                                  Icons.restore_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  'Khôi phục tất cả (${trashedAll.length})',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.aquaSplashDeep,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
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
              ),
            );
          },
        );
      },
    );
  }
}
