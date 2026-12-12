import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/system_quotes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/quote_model.dart';
import '../services/device_bridge_service.dart';
import 'global_search_sheet.dart';
import 'premium_ui.dart';

enum _PersonalTrashState { trashed, restored, purged }

/// Trạng thái xoay vòng câu nói theo từng ngày:
/// mỗi ngày hiển thị 1 câu chưa xuất hiện trong chu kỳ hiện tại cho đến khi
/// duyệt hết toàn bộ kho câu nói rồi mới tự động xáo trộn chu kỳ mới (không lặp lại
/// liền kề câu của ngày hôm trước).
class DailyQuoteCycleState {
  const DailyQuoteCycleState({
    this.assignedDate,
    this.activeQuoteId,
    this.remainingIds = const <String>[],
    this.seenIds = const <String>[],
  });

  final String? assignedDate;
  final String? activeQuoteId;
  final List<String> remainingIds;
  final List<String> seenIds;

  static List<String> _shufflePool(
    List<String> ids, {
    String? avoidFirstId,
    math.Random? random,
  }) {
    final copy = List<String>.from(ids);
    final rng = random ?? math.Random();
    for (int i = copy.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    if (copy.length > 1 &&
        avoidFirstId != null &&
        copy.first == avoidFirstId) {
      final swapIndex = 1 + rng.nextInt(copy.length - 1);
      final tmp = copy[0];
      copy[0] = copy[swapIndex];
      copy[swapIndex] = tmp;
    }
    return copy;
  }

  /// Đồng bộ câu nói cho ngày [dateIso] theo đúng chu kỳ không trùng lặp.
  DailyQuoteCycleState syncForDate({
    required String dateIso,
    required List<String> poolIds,
    math.Random? random,
  }) {
    final dedupPool = <String>[];
    final poolSet = <String>{};
    for (final id in poolIds) {
      if (poolSet.add(id)) dedupPool.add(id);
    }
    if (dedupPool.isEmpty) {
      return DailyQuoteCycleState(
        assignedDate: dateIso,
        activeQuoteId: null,
        remainingIds: const <String>[],
        seenIds: const <String>[],
      );
    }

    final rng = random ?? math.Random();
    final filteredRemaining =
        remainingIds.where(poolSet.contains).toList();
    final filteredSeen = seenIds.where(poolSet.contains).toList();

    // Vẫn đang trong cùng ngày & câu hôm nay vẫn tồn tại -> giữ nguyên câu của ngày hôm đó
    if (assignedDate == dateIso &&
        activeQuoteId != null &&
        poolSet.contains(activeQuoteId)) {
      final seenSet = filteredSeen.toSet()..add(activeQuoteId!);
      final remainingSet = filteredRemaining.toSet();
      for (final id in dedupPool) {
        if (!seenSet.contains(id) && !remainingSet.contains(id)) {
          final insertAt = filteredRemaining.isEmpty
              ? 0
              : rng.nextInt(filteredRemaining.length + 1);
          filteredRemaining.insert(insertAt, id);
          remainingSet.add(id);
        }
      }
      return DailyQuoteCycleState(
        assignedDate: dateIso,
        activeQuoteId: activeQuoteId,
        remainingIds: filteredRemaining,
        seenIds: seenSet.toList(),
      );
    }

    // Sang ngày mới hoặc câu cũ vừa bị xóa -> rút câu kế tiếp chưa xuất hiện trong chu kỳ
    final prevActiveId = activeQuoteId;
    final seenSet = filteredSeen.toSet();
    final remainingSet = filteredRemaining.toSet();
    for (final id in dedupPool) {
      if (!seenSet.contains(id) && !remainingSet.contains(id)) {
        final insertAt = filteredRemaining.isEmpty
            ? 0
            : rng.nextInt(filteredRemaining.length + 1);
        filteredRemaining.insert(insertAt, id);
        remainingSet.add(id);
      }
    }
    filteredRemaining.removeWhere((id) => id == prevActiveId);

    if (filteredRemaining.isEmpty) {
      // Hết trọn 1 vòng toàn bộ kho câu nói -> xáo trộn chu kỳ mới không lặp liền câu cuối
      final fresh = _shufflePool(
        dedupPool,
        avoidFirstId: prevActiveId,
        random: rng,
      );
      final nextId = fresh.removeAt(0);
      return DailyQuoteCycleState(
        assignedDate: dateIso,
        activeQuoteId: nextId,
        remainingIds: fresh,
        seenIds: <String>[nextId],
      );
    }

    final nextId = filteredRemaining.removeAt(0);
    seenSet.add(nextId);
    return DailyQuoteCycleState(
      assignedDate: dateIso,
      activeQuoteId: nextId,
      remainingIds: filteredRemaining,
      seenIds: seenSet.toList(),
    );
  }

  /// Chuyển nhanh sang câu tiếp theo khi người dùng bấm nút "Đổi câu".
  DailyQuoteCycleState advanceManual({
    required String dateIso,
    required List<String> poolIds,
    math.Random? random,
  }) {
    if (poolIds.length <= 1) {
      return syncForDate(dateIso: dateIso, poolIds: poolIds, random: random);
    }
    // Bỏ ràng buộc cùng ngày để rút ngay câu kế tiếp chưa xuất hiện
    return DailyQuoteCycleState(
      assignedDate: null,
      activeQuoteId: activeQuoteId,
      remainingIds: remainingIds,
      seenIds: seenIds,
    ).syncForDate(dateIso: dateIso, poolIds: poolIds, random: random);
  }

  /// Khi người dùng chủ động chạm chọn 1 câu cụ thể trong Kho câu nói.
  DailyQuoteCycleState selectExplicit({
    required String dateIso,
    required String quoteId,
    required List<String> poolIds,
  }) {
    final poolSet = poolIds.toSet();
    final nextRemaining = remainingIds
        .where((id) => poolSet.contains(id) && id != quoteId)
        .toList();
    final nextSeen = seenIds.where(poolSet.contains).toSet()..add(quoteId);
    return DailyQuoteCycleState(
      assignedDate: dateIso,
      activeQuoteId: quoteId,
      remainingIds: nextRemaining,
      seenIds: nextSeen.toList(),
    );
  }

  String toJsonString() => jsonEncode({
        'assignedDate': assignedDate,
        'activeQuoteId': activeQuoteId,
        'remainingIds': remainingIds,
        'seenIds': seenIds,
      });

  factory DailyQuoteCycleState.fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const DailyQuoteCycleState();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const DailyQuoteCycleState();
      }
      return DailyQuoteCycleState(
        assignedDate: decoded['assignedDate'] as String?,
        activeQuoteId: decoded['activeQuoteId'] as String?,
        remainingIds: (decoded['remainingIds'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(),
        seenIds: (decoded['seenIds'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(),
      );
    } catch (_) {
      return const DailyQuoteCycleState();
    }
  }
}

/// Phần 1: Khung chào ngày mới & Câu truyền cảm hứng tông Baby Blue trong trẻo.
class QuoteBannerCard extends StatefulWidget {
  const QuoteBannerCard({
    super.key,
    required this.selectedDate,
    this.cycleScopeKey,
    this.overrideTodayIso,
    required this.personalQuotes,
    this.deletedPersonalQuotes = const <QuoteModel>[],
    this.dismissedSystemQuoteIds = const <String>{},
    this.permanentlyDeletedSystemQuoteIds = const <String>{},
    this.systemQuoteExplanations = const <String, String>{},
    this.starredSystemQuoteIds = const <String>{},
    this.quotesStream,
    this.allQuotesStream,
    required this.onAddQuote,
    this.onAddQuoteWithExplanation,
    this.onUpdatePersonalQuote,
    this.onUpdateQuoteExplanation,
    this.onToggleQuoteStarred,
    this.onSpeakText,
    this.onStopSpeaking,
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
  final String? cycleScopeKey;
  final String? overrideTodayIso;
  final List<QuoteModel> personalQuotes;
  final List<QuoteModel> deletedPersonalQuotes;
  final Set<String> dismissedSystemQuoteIds;
  final Set<String> permanentlyDeletedSystemQuoteIds;
  final Map<String, String> systemQuoteExplanations;
  final Set<String> starredSystemQuoteIds;
  final Stream<List<QuoteModel>>? quotesStream;
  final Stream<List<QuoteModel>>? allQuotesStream;
  final Future<void> Function(String content, String? author) onAddQuote;
  final Future<void> Function(
    String content,
    String? author,
    String? explanation,
  )? onAddQuoteWithExplanation;
  final Future<void> Function(
    String quoteId,
    String content,
    String? author,
    String? explanation,
  )? onUpdatePersonalQuote;
  final Future<void> Function(
    QuoteModel quote,
    String? explanation, {
    bool resetToDefault,
  })? onUpdateQuoteExplanation;
  final Future<void> Function(QuoteModel quote, bool starred)?
      onToggleQuoteStarred;
  final Future<bool> Function(String text)? onSpeakText;
  final Future<void> Function()? onStopSpeaking;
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
  StreamSubscription<List<QuoteModel>>? _quotesSub;
  List<QuoteModel>? _streamLatestQuotes;
  QuoteModel? _activeQuote;
  DailyQuoteCycleState _cycleState = const DailyQuoteCycleState();
  late Set<String> _dismissedSystemIds;
  late Set<String> _permanentlyDeletedSystemIds;
  late Set<String> _starredSystemIds;
  late Map<String, String> _systemExplanationOverrides;
  final Map<String, String?> _localPersonalExplanations = <String, String?>{};
  final Map<String, QuoteModel> _localPersonalContentOverrides =
      <String, QuoteModel>{};
  final Map<String, bool> _localPersonalStarOverrides = <String, bool>{};
  final Map<String, _PersonalTrashState> _personalTrashOverrides =
      <String, _PersonalTrashState>{};
  final Map<String, QuoteModel> _cachedPersonalById = <String, QuoteModel>{};
  String? _speakingQuoteId;
  Timer? _speakResetTimer;
  int _shuffleTurns = 0;

  String get _effectiveTodayIso =>
      widget.overrideTodayIso ?? AppDateUtils.todayIso();

  String get _cyclePrefsKey =>
      'lifelog_daily_quote_cycle_v1_${(widget.cycleScopeKey ?? 'default').trim()}';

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

  ({List<QuoteModel> rawActive, List<QuoteModel> rawDeleted})
      get _rawPersonalPair {
    final streamed = _streamLatestQuotes;
    if (streamed != null && widget.allQuotesStream != null) {
      return (
        rawActive: streamed.where((q) => !q.isDeleted).toList(),
        rawDeleted: streamed.where((q) => q.isDeleted).toList(),
      );
    }
    if (streamed != null && widget.quotesStream != null) {
      return (
        rawActive: streamed.where((q) => !q.isDeleted).toList(),
        rawDeleted: widget.deletedPersonalQuotes,
      );
    }
    return (
      rawActive: widget.personalQuotes,
      rawDeleted: widget.deletedPersonalQuotes,
    );
  }

  QuoteModel _applyPersonalOverride(QuoteModel q) {
    if (q.isSystem) return q;
    final edited = _localPersonalContentOverrides[q.id];
    final localStar = _localPersonalStarOverrides[q.id];
    if (edited != null) {
      return q.copyWith(
        content: edited.content,
        author: edited.author,
        clearAuthor: (edited.author ?? '').isEmpty,
        explanation: edited.explanation,
        clearExplanation: (edited.explanation ?? '').isEmpty,
        isStarred: localStar ?? q.isStarred,
      );
    }
    if (localStar != null && localStar != q.isStarred) {
      return q.copyWith(isStarred: localStar);
    }
    return q;
  }

  List<QuoteModel> get _activePersonalQuotes {
    final pair = _rawPersonalPair;
    return _computeActivePersonal(pair.rawActive, pair.rawDeleted)
        .map(_applyPersonalOverride)
        .toList();
  }

  List<QuoteModel> get _trashedPersonalQuotes {
    final pair = _rawPersonalPair;
    return _computeTrashedPersonal(pair.rawActive, pair.rawDeleted)
        .map(_applyPersonalOverride)
        .toList();
  }

  List<QuoteModel> get _pool => <QuoteModel>[
        ..._activePersonalQuotes,
        ..._visibleSystemQuotes,
      ];

  void _reconcilePersonalOverrides() {
    final pair = _rawPersonalPair;
    final activeIds = <String>{};
    final deletedIds = <String>{};
    for (final q in pair.rawActive) {
      activeIds.add(q.id);
      _cachedPersonalById[q.id] = q;
    }
    for (final q in pair.rawDeleted) {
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
    if (_localPersonalContentOverrides.isNotEmpty) {
      final allById = <String, QuoteModel>{
        for (final q in pair.rawActive) q.id: q,
        for (final q in pair.rawDeleted) q.id: q,
      };
      _localPersonalContentOverrides.removeWhere((id, local) {
        final remote = allById[id];
        if (remote == null) return true;
        return remote.content == local.content &&
            (remote.author ?? '') == (local.author ?? '') &&
            (remote.explanation ?? '') == (local.explanation ?? '');
      });
    }
    if (_localPersonalStarOverrides.isNotEmpty) {
      final allById = <String, QuoteModel>{
        for (final q in pair.rawActive) q.id: q,
        for (final q in pair.rawDeleted) q.id: q,
      };
      _localPersonalStarOverrides.removeWhere((id, localStar) {
        final remote = allById[id];
        return remote == null || remote.isStarred == localStar;
      });
    }
  }

  void _subscribeQuotesStream() {
    _quotesSub?.cancel();
    _quotesSub = null;
    _streamLatestQuotes = null;
    final stream = widget.allQuotesStream ?? widget.quotesStream;
    if (stream == null) return;
    _quotesSub = stream.listen((items) {
      if (!mounted) return;
      final prevById = Map<String, QuoteModel>.from(_cachedPersonalById);
      setState(() {
        _streamLatestQuotes = items;
        _reconcilePersonalOverrides();
        if (_localPersonalExplanations.isNotEmpty) {
          final newById = {for (final q in items) q.id: q};
          _localPersonalExplanations.removeWhere((id, localVal) {
            final updated = newById[id];
            if (updated == null) return true;
            final prev = prevById[id];
            return updated.explanation == localVal ||
                (prev != null && prev.explanation != updated.explanation);
          });
        }
        _pickInitialIfNeeded();
      });
      _sheetRevision.value += 1;
    }, onError: (_) {});
  }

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
    _starredSystemIds = Set<String>.from(widget.starredSystemQuoteIds);
    _systemExplanationOverrides =
        Map<String, String>.from(widget.systemQuoteExplanations);
    for (final q in widget.personalQuotes) {
      _cachedPersonalById[q.id] = q;
    }
    for (final q in widget.deletedPersonalQuotes) {
      _cachedPersonalById[q.id] = q;
    }
    _subscribeQuotesStream();
    _pickInitialIfNeeded(persist: false);
    unawaited(_loadPersistedCycle());
  }

  @override
  void dispose() {
    _speakResetTimer?.cancel();
    if (_speakingQuoteId != null) {
      final stopper =
          widget.onStopSpeaking ?? DeviceBridgeService.instance.stopSpeaking;
      unawaited(stopper());
    }
    _quotesSub?.cancel();
    _sheetRevision.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant QuoteBannerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    bool notifySheets = false;
    if (oldWidget.allQuotesStream != widget.allQuotesStream ||
        oldWidget.quotesStream != widget.quotesStream) {
      _subscribeQuotesStream();
      notifySheets = true;
    }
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
    if (!setEquals(
      oldWidget.starredSystemQuoteIds,
      widget.starredSystemQuoteIds,
    )) {
      _starredSystemIds = Set<String>.from(widget.starredSystemQuoteIds);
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
    if (oldWidget.cycleScopeKey != widget.cycleScopeKey) {
      unawaited(_loadPersistedCycle());
    }
    if (oldWidget.personalQuotes != widget.personalQuotes ||
        oldWidget.deletedPersonalQuotes != widget.deletedPersonalQuotes) {
      for (final q in widget.personalQuotes) {
        _cachedPersonalById[q.id] = q;
      }
      for (final q in widget.deletedPersonalQuotes) {
        _cachedPersonalById[q.id] = q;
      }
      _reconcilePersonalOverrides();
      if (_localPersonalExplanations.isNotEmpty) {
        final oldById = {
          for (final q in oldWidget.personalQuotes) q.id: q,
          for (final q in oldWidget.deletedPersonalQuotes) q.id: q,
        };
        final pair = _rawPersonalPair;
        final newById = {
          for (final q in pair.rawActive) q.id: q,
          for (final q in pair.rawDeleted) q.id: q,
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

  bool _isQuoteStarred(QuoteModel quote) {
    if (quote.isSystem) {
      return _starredSystemIds.contains(quote.id);
    }
    return _localPersonalStarOverrides[quote.id] ?? quote.isStarred;
  }

  Future<void> _handleToggleStarred(QuoteModel quote) async {
    HapticFeedback.selectionClick();
    final nextStarred = !_isQuoteStarred(quote);
    setState(() {
      if (quote.isSystem) {
        if (nextStarred) {
          _starredSystemIds = {..._starredSystemIds, quote.id};
        } else {
          _starredSystemIds = {
            for (final id in _starredSystemIds)
              if (id != quote.id) id,
          };
        }
      } else {
        _localPersonalStarOverrides[quote.id] = nextStarred;
        if (_activeQuote?.id == quote.id) {
          _activeQuote = _activeQuote!.copyWith(isStarred: nextStarred);
        }
      }
    });
    _sheetRevision.value += 1;
    await widget.onToggleQuoteStarred?.call(quote, nextStarred);
  }

  String _speechPayloadFor(QuoteModel quote) {
    final author = (quote.author ?? '').trim();
    return author.isNotEmpty ? '${quote.content}. $author' : quote.content;
  }

  Future<void> _stopSpeaking() async {
    _speakResetTimer?.cancel();
    _speakResetTimer = null;
    if (_speakingQuoteId != null) {
      if (mounted) {
        setState(() => _speakingQuoteId = null);
      } else {
        _speakingQuoteId = null;
      }
      _sheetRevision.value += 1;
    }
    final stopper =
        widget.onStopSpeaking ?? DeviceBridgeService.instance.stopSpeaking;
    await stopper();
  }

  Future<void> _handleToggleSpeakQuote(QuoteModel quote) async {
    HapticFeedback.selectionClick();
    if (_speakingQuoteId == quote.id) {
      await _stopSpeaking();
      return;
    }
    _speakResetTimer?.cancel();
    setState(() => _speakingQuoteId = quote.id);
    _sheetRevision.value += 1;

    final speechText = _speechPayloadFor(quote);
    final speaker =
        widget.onSpeakText ?? DeviceBridgeService.instance.speakText;
    final ok = await speaker(speechText);
    if (!mounted) return;
    if (!ok) {
      setState(() => _speakingQuoteId = null);
      _sheetRevision.value += 1;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Thiết bị chưa hỗ trợ đọc giọng nói cho câu nói này.',
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    final estMs = (speechText.length * 75).clamp(2600, 14000);
    _speakResetTimer = Timer(Duration(milliseconds: estMs), () {
      if (!mounted) return;
      if (_speakingQuoteId == quote.id) {
        setState(() => _speakingQuoteId = null);
        _sheetRevision.value += 1;
      }
    });
  }

  Future<void> _loadPersistedCycle() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved =
          DailyQuoteCycleState.fromJsonString(prefs.getString(_cyclePrefsKey));
      if (!mounted) return;
      final pool = _pool;
      if (pool.isEmpty) return;
      final synced = saved.syncForDate(
        dateIso: _effectiveTodayIso,
        poolIds: pool.map((q) => q.id).toList(),
        random: _random,
      );
      final poolById = <String, QuoteModel>{for (final q in pool) q.id: q};
      final resolved = synced.activeQuoteId != null
          ? poolById[synced.activeQuoteId!]
          : null;
      setState(() {
        _cycleState = synced;
        if (resolved != null) {
          _activeQuote = resolved;
        }
      });
      await prefs.setString(_cyclePrefsKey, synced.toJsonString());
    } catch (_) {}
  }

  void _persistCycleAsync() {
    final snapshot = _cycleState.toJsonString();
    final key = _cyclePrefsKey;
    unawaited(() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(key, snapshot);
      } catch (_) {}
    }());
  }

  void _pickInitialIfNeeded({bool persist = true}) {
    final pool = _pool;
    if (pool.isEmpty) {
      _activeQuote = null;
      _cycleState = DailyQuoteCycleState(assignedDate: _effectiveTodayIso);
      return;
    }
    final synced = _cycleState.syncForDate(
      dateIso: _effectiveTodayIso,
      poolIds: pool.map((q) => q.id).toList(),
      random: _random,
    );
    final changed = synced.activeQuoteId != _cycleState.activeQuoteId ||
        synced.assignedDate != _cycleState.assignedDate ||
        synced.remainingIds.length != _cycleState.remainingIds.length;
    _cycleState = synced;
    final poolById = <String, QuoteModel>{for (final q in pool) q.id: q};
    _activeQuote = (synced.activeQuoteId != null
            ? poolById[synced.activeQuoteId!]
            : null) ??
        pool.first;
    if (persist && changed) {
      _persistCycleAsync();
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
    final nextState = _cycleState.advanceManual(
      dateIso: _effectiveTodayIso,
      poolIds: pool.map((q) => q.id).toList(),
      random: _random,
    );
    final nextQuote = (nextState.activeQuoteId != null
            ? poolById[nextState.activeQuoteId!]
            : null) ??
        pool.first;
    setState(() {
      _shuffleTurns += 1;
      _cycleState = nextState;
      _activeQuote = nextQuote;
    });
    _persistCycleAsync();
  }

  IconData _greetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 12) return Icons.wb_sunny_rounded;
    if (hour < 18) return Icons.wb_twilight_rounded;
    return Icons.nights_stay_rounded;
  }

  Future<void> _handleUpdatePersonalQuote(
    QuoteModel quote, {
    required String content,
    required String? author,
    required String? explanation,
  }) async {
    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty) return;
    final trimmedAuthor = (author ?? '').trim();
    final trimmedExplanation = (explanation ?? '').trim();
    final updated = quote.copyWith(
      content: trimmedContent,
      author: trimmedAuthor.isEmpty ? null : trimmedAuthor,
      clearAuthor: trimmedAuthor.isEmpty,
      explanation: trimmedExplanation.isEmpty ? null : trimmedExplanation,
      clearExplanation: trimmedExplanation.isEmpty,
    );
    setState(() {
      _cachedPersonalById[quote.id] = updated;
      _localPersonalContentOverrides[quote.id] = updated;
      _localPersonalExplanations[quote.id] =
          trimmedExplanation.isEmpty ? null : trimmedExplanation;
      if (_activeQuote?.id == quote.id) {
        _activeQuote = updated;
      }
    });
    _sheetRevision.value += 1;
    if (widget.onUpdatePersonalQuote != null) {
      await widget.onUpdatePersonalQuote!(
        quote.id,
        trimmedContent,
        trimmedAuthor.isEmpty ? null : trimmedAuthor,
        trimmedExplanation.isEmpty ? null : trimmedExplanation,
      );
    } else {
      await widget.onUpdateQuoteExplanation?.call(
        updated,
        trimmedExplanation,
        resetToDefault: false,
      );
    }
  }

  void _openQuoteDetail(QuoteModel rawQuote) {
    final quote = _applyPersonalOverride(rawQuote);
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
          : (quote.isSystem
              ? 'Chưa có lời giải thích cho câu nói này. Bấm "Thêm giải thích" để tự ghi ý nghĩa hoặc cảm nhận của riêng bạn.'
              : 'Chưa có lời giải thích cho câu nói này. Bấm "Chỉnh sửa câu nói" để tự ghi ý nghĩa hoặc sửa nội dung, tác giả.'),
      extraActionsBuilder: (sheetCtx) => [
        ListenableBuilder(
          listenable: _sheetRevision,
          builder: (_, _) {
            final speakingThis = _speakingQuoteId == quote.id;
            return OutlinedButton.icon(
              onPressed: () => _handleToggleSpeakQuote(quote),
              icon: Icon(
                speakingThis
                    ? Icons.stop_circle_rounded
                    : Icons.volume_up_rounded,
                size: 18,
                color: speakingThis
                    ? AppTheme.accentCoral
                    : AppTheme.aquaSplashDeep,
              ),
              label: Text(
                speakingThis ? 'Dừng đọc' : 'Đọc to',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: speakingThis
                      ? AppTheme.accentCoral
                      : AppTheme.aquaSplashDeep,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                side: BorderSide(
                  color: (speakingThis
                          ? AppTheme.accentCoral
                          : AppTheme.aquaSplashDeep)
                      .withValues(alpha: 0.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            );
          },
        ),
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
            quote.isSystem
                ? (hasExplanation ? 'Chỉnh sửa giải thích' : 'Thêm giải thích')
                : 'Chỉnh sửa câu nói',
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
    final resolved = _applyPersonalOverride(quote);
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditQuoteExplanationSheet(
        quote: resolved,
        allowEditContentAndAuthor: !resolved.isSystem,
        initialExplanation: _resolveExplanation(resolved),
        canResetToDefault: _hasCustomSystemExplanation(resolved),
        onSave: (content, author, explanation) {
          if (!resolved.isSystem) {
            return _handleUpdatePersonalQuote(
              resolved,
              content: content,
              author: author,
              explanation: explanation,
            );
          }
          return _handleUpdateExplanation(resolved, explanation);
        },
        onResetToDefault: () => _handleUpdateExplanation(
          resolved,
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
        getActiveQuoteId: () => _activeQuote?.id,
        getSpeakingQuoteId: () => _speakingQuoteId,
        isQuoteStarred: _isQuoteStarred,
        resolveExplanation: _resolveExplanation,
        getActivePersonalQuotes: () => _activePersonalQuotes,
        getTrashedPersonalQuotes: () => _trashedPersonalQuotes,
        getVisibleSystemQuotes: () => _visibleSystemQuotes,
        getTrashedSystemQuotes: () => _trashedSystemQuotes,
        onSelectQuote: (q) {
          setState(() {
            _activeQuote = q;
            _cycleState = _cycleState.selectExplicit(
              dateIso: _effectiveTodayIso,
              quoteId: q.id,
              poolIds: _pool.map((item) => item.id).toList(),
            );
          });
          _persistCycleAsync();
          Navigator.pop(ctx);
        },
        onViewQuote: (q) {
          HapticFeedback.selectionClick();
          _openQuoteDetail(q);
        },
        onToggleStarred: _handleToggleStarred,
        onToggleSpeakQuote: _handleToggleSpeakQuote,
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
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
                      if (quote != null) ...[
                        Tooltip(
                          message: _speakingQuoteId == quote.id
                              ? 'Dừng đọc'
                              : 'Đọc to câu nói hôm nay',
                          child: BouncyTap(
                            onTap: () => _handleToggleSpeakQuote(quote),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _speakingQuoteId == quote.id
                                    ? AppTheme.accentCoral
                                        .withValues(alpha: isDark ? 0.24 : 0.14)
                                    : (isDark
                                        ? AppTheme.primaryBrand
                                            .withValues(alpha: 0.16)
                                        : Colors.white.withValues(alpha: 0.9)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _speakingQuoteId == quote.id
                                      ? AppTheme.accentCoral
                                          .withValues(alpha: 0.65)
                                      : AppTheme.primaryBrand
                                          .withValues(alpha: 0.4),
                                ),
                              ),
                              child: Icon(
                                _speakingQuoteId == quote.id
                                    ? Icons.stop_circle_rounded
                                    : Icons.volume_up_rounded,
                                size: 18,
                                color: _speakingQuoteId == quote.id
                                    ? AppTheme.accentCoral
                                    : (isDark
                                        ? AppTheme.babyBlueMid
                                        : AppTheme.primaryDeep),
                              ),
                            ),
                          ),
                        ),
                        Tooltip(
                          message: _isQuoteStarred(quote)
                              ? 'Bỏ dấu sao'
                              : 'Đánh dấu sao câu nói',
                          child: BouncyTap(
                            onTap: () => _handleToggleStarred(quote),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: _isQuoteStarred(quote)
                                    ? AppTheme.accentAmber
                                        .withValues(alpha: isDark ? 0.24 : 0.18)
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.06)
                                        : Colors.white.withValues(alpha: 0.9)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _isQuoteStarred(quote)
                                      ? AppTheme.accentAmber
                                          .withValues(alpha: 0.7)
                                      : AppTheme.cutePink
                                          .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Icon(
                                _isQuoteStarred(quote)
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 19,
                                color: _isQuoteStarred(quote)
                                    ? AppTheme.accentWarm
                                    : Colors.grey.shade500,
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
    );
  }
}

class _QuoteVaultSheet extends StatefulWidget {
  const _QuoteVaultSheet({
    required this.stateRevision,
    required this.getActiveQuoteId,
    required this.getSpeakingQuoteId,
    required this.isQuoteStarred,
    required this.resolveExplanation,
    required this.getActivePersonalQuotes,
    required this.getTrashedPersonalQuotes,
    required this.getVisibleSystemQuotes,
    required this.getTrashedSystemQuotes,
    required this.onSelectQuote,
    required this.onViewQuote,
    required this.onToggleStarred,
    required this.onToggleSpeakQuote,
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
  final String? Function() getActiveQuoteId;
  final String? Function() getSpeakingQuoteId;
  final bool Function(QuoteModel quote) isQuoteStarred;
  final String Function(QuoteModel quote) resolveExplanation;
  final List<QuoteModel> Function() getActivePersonalQuotes;
  final List<QuoteModel> Function() getTrashedPersonalQuotes;
  final List<QuoteModel> Function() getVisibleSystemQuotes;
  final List<QuoteModel> Function() getTrashedSystemQuotes;
  final void Function(QuoteModel quote) onSelectQuote;
  final void Function(QuoteModel quote) onViewQuote;
  final Future<void> Function(QuoteModel quote) onToggleStarred;
  final Future<void> Function(QuoteModel quote) onToggleSpeakQuote;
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
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  final Map<String, VoidCallback> _pendingExitActions =
      <String, VoidCallback>{};
  final Map<String, Timer> _pendingExitTimers = <String, Timer>{};
  bool _showExplanationInput = false;
  bool _starredOnly = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _animateOutAndRun(String quoteId, VoidCallback commit) {
    if (_pendingExitActions.containsKey(quoteId)) return;
    HapticFeedback.lightImpact();
    setState(() => _pendingExitActions[quoteId] = commit);
    _pendingExitTimers[quoteId] = Timer(const Duration(milliseconds: 170), () {
      _pendingExitTimers.remove(quoteId);
      final action = _pendingExitActions.remove(quoteId);
      action?.call();
      if (mounted) setState(() {});
    });
  }

  void _flushPendingExits() {
    if (_pendingExitActions.isEmpty && _pendingExitTimers.isEmpty) return;
    for (final timer in _pendingExitTimers.values) {
      timer.cancel();
    }
    _pendingExitTimers.clear();
    final actions = List<VoidCallback>.from(_pendingExitActions.values);
    _pendingExitActions.clear();
    for (final action in actions) {
      action();
    }
  }

  @override
  void dispose() {
    _flushPendingExits();
    _contentCtrl.dispose();
    _authorCtrl.dispose();
    _explanationCtrl.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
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
    _flushPendingExits();
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TrashedQuotesSheet(
        stateRevision: widget.stateRevision,
        getTrashedPersonalQuotes: widget.getTrashedPersonalQuotes,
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

    return ListenableBuilder(
      listenable: widget.stateRevision,
      builder: (context, _) {
        final activeId = widget.getActiveQuoteId();
        final speakingId = widget.getSpeakingQuoteId();
        final personal = widget.getActivePersonalQuotes();
        final trashedPersonal = widget.getTrashedPersonalQuotes();
        final visibleSystem = widget.getVisibleSystemQuotes();
        final trashedSystem = widget.getTrashedSystemQuotes();
        final totalTrashed = trashedPersonal.length + trashedSystem.length;
        final combined = <QuoteModel>[
          ...personal,
          ...visibleSystem,
        ];
        final starredCount =
            combined.where((q) => widget.isQuoteStarred(q)).length;
        final rawQuery = _searchCtrl.text.trim();
        final foldedQuery = foldVietnameseSearch(rawQuery);
        final queryTokens = foldedQuery
            .split(' ')
            .where((t) => t.trim().isNotEmpty)
            .toList();
        final filteredQuotes = combined.where((q) {
          if (_starredOnly && !widget.isQuoteStarred(q)) return false;
          if (queryTokens.isEmpty) return true;
          final hay = foldVietnameseSearch(
            '${q.content} ${q.author ?? ''} ${widget.resolveExplanation(q)}',
          );
          for (final token in queryTokens) {
            if (!hay.contains(token)) return false;
          }
          return true;
        }).toList();
        final collapseAddForm = _searchFocus.hasFocus || rawQuery.isNotEmpty;

        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Material(
            color: surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(30)),
            clipBehavior: Clip.antiAlias,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + bottomInset),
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
                  const SizedBox(height: 10),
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
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.86, end: 1.0)
                                .animate(anim),
                            child: child,
                          ),
                        ),
                        child: totalTrashed > 0
                            ? BouncyTap(
                                key: ValueKey('trash_pill_$totalTrashed'),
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
                              )
                            : const SizedBox.shrink(
                                key: ValueKey('trash_pill_empty'),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chạm câu để chọn, bấm loa để nghe đọc, sao để ghim yêu thích, mắt để xem/sửa giải thích.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: collapseAddForm
                        ? const SizedBox.shrink()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _contentCtrl,
                                minLines: 1,
                                maxLines: 2,
                                maxLength: 300,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  counterText: '',
                                  hintText:
                                      'Viết câu nói truyền động lực cho riêng bạn...',
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _authorCtrl,
                                      maxLength: 80,
                                      decoration: const InputDecoration(
                                        isDense: true,
                                        hintText:
                                            'Tác giả / Nguồn (tùy chọn)',
                                        counterText: '',
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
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
                                        horizontal: 14,
                                        vertical: 11,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: InkWell(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(
                                      () => _showExplanationInput =
                                          !_showExplanationInput,
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 3,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _showExplanationInput
                                              ? Icons.expand_less_rounded
                                              : Icons.edit_note_rounded,
                                          size: 15,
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
                                            fontSize: 11.5,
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
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: _showExplanationInput
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: TextField(
                                          controller: _explanationCtrl,
                                          maxLines: 2,
                                          maxLength: 600,
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            counterText: '',
                                            hintText:
                                                'Ý nghĩa hoặc cảm nhận riêng (chỉ hiện khi bấm nút mắt xem)...',
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                              const SizedBox(height: 6),
                            ],
                          ),
                  ),
                  TextField(
                    controller: _searchCtrl,
                    focusNode: _searchFocus,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Tìm câu nói, tác giả hoặc ý nghĩa...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      suffixIcon: rawQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Xóa từ khóa tìm kiếm',
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded, size: 17),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _VaultFilterChip(
                        label: 'Tất cả (${combined.length})',
                        selected: !_starredOnly,
                        accent: AppTheme.aquaSplashDeep,
                        isDark: isDark,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _starredOnly = false);
                        },
                      ),
                      const SizedBox(width: 8),
                      _VaultFilterChip(
                        label: 'Đánh sao ($starredCount)',
                        icon: Icons.star_rounded,
                        selected: _starredOnly,
                        accent: AppTheme.accentWarm,
                        isDark: isDark,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _starredOnly = true);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: filteredQuotes.isEmpty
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
                                  rawQuery.isNotEmpty || _starredOnly
                                      ? Icons.search_off_rounded
                                      : Icons.format_quote_rounded,
                                  size: 30,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  rawQuery.isNotEmpty
                                      ? 'Không tìm thấy câu nói phù hợp'
                                      : (_starredOnly
                                          ? 'Chưa có câu nói nào được đánh dấu sao'
                                          : 'Chưa còn câu nói nào trong kho'),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  rawQuery.isNotEmpty
                                      ? 'Thử từ khóa ngắn hơn hoặc xóa bộ lọc để xem toàn bộ kho.'
                                      : (_starredOnly
                                          ? 'Bấm biểu tượng ngôi sao ở bất kỳ câu nói nào để ghim vào danh sách yêu thích.'
                                          : (totalTrashed > 0
                                              ? 'Bạn có thể tự viết câu mới phía trên hoặc mở mục Khôi phục để lấy lại câu đã xóa.'
                                              : 'Bạn có thể tự viết câu yêu thích phía trên để lưu vào kho của mình.')),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                if (rawQuery.isNotEmpty || _starredOnly) ...[
                                  const SizedBox(height: 10),
                                  TextButton(
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _starredOnly = false);
                                    },
                                    child: const Text(
                                      'Hiện tất cả câu nói',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const BouncingScrollPhysics(),
                            itemCount: filteredQuotes.length,
                            itemBuilder: (context, index) {
                              final q = filteredQuotes[index];
                              final isExiting =
                                  _pendingExitActions.containsKey(q.id);
                              final isSelected = activeId == q.id;
                              final isStarred = widget.isQuoteStarred(q);
                              final isSpeaking = speakingId == q.id;
                              return _SmoothCollapseRow(
                                key: ValueKey('vault_row_${q.id}'),
                                isExiting: isExiting,
                                bottomSpacing:
                                    index < filteredQuotes.length - 1 ? 8 : 0,
                                child: Material(
                                  color: isSelected
                                      ? (isDark
                                          ? AppTheme.primaryBrand
                                              .withValues(alpha: 0.14)
                                          : AppTheme.babyBlueSoft
                                              .withValues(alpha: 0.42))
                                      : (isDark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface),
                                  borderRadius: BorderRadius.circular(16),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: isExiting
                                        ? null
                                        : () {
                                            _flushPendingExits();
                                            widget.onSelectQuote(q);
                                          },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.fromLTRB(
                                        13,
                                        12,
                                        6,
                                        12,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppTheme.primaryBrand
                                                  .withValues(alpha: 0.65)
                                              : (q.isSystem
                                                  ? (isDark
                                                      ? AppTheme.darkBorder
                                                      : AppTheme.lightBorder)
                                                  : AppTheme.primaryBrand
                                                      .withValues(alpha: 0.35)),
                                          width: isSelected ? 1.4 : 1.0,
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
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          if (q.author !=
                                                                  null &&
                                                              q.author!
                                                                  .isNotEmpty)
                                                            Flexible(
                                                              child: Text(
                                                                '— ${q.author}',
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 11,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: q.isSystem
                                                                      ? AppTheme
                                                                          .primaryDeep
                                                                      : Colors
                                                                          .grey
                                                                          .shade500,
                                                                ),
                                                              ),
                                                            ),
                                                          if (q.isSystem) ...[
                                                            if (q.author !=
                                                                    null &&
                                                                q.author!
                                                                    .isNotEmpty)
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
                                                                    ? Colors
                                                                        .white
                                                                        .withValues(
                                                                          alpha:
                                                                              0.08,
                                                                        )
                                                                    : AppTheme
                                                                        .babyBlueSoft
                                                                        .withValues(
                                                                          alpha:
                                                                              0.8,
                                                                        ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  99,
                                                                ),
                                                              ),
                                                              child: Text(
                                                                'Mặc định',
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 9.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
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
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Tooltip(
                                                      message: isSpeaking
                                                          ? 'Dừng đọc'
                                                          : 'Đọc to câu nói',
                                                      child: InkWell(
                                                        onTap: isExiting
                                                            ? null
                                                            : () => widget
                                                                .onToggleSpeakQuote(
                                                                q,
                                                              ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 5,
                                                            vertical: 3,
                                                          ),
                                                          child: Icon(
                                                            isSpeaking
                                                                ? Icons
                                                                    .stop_circle_rounded
                                                                : Icons
                                                                    .volume_up_rounded,
                                                            size: 17,
                                                            color: isSpeaking
                                                                ? AppTheme
                                                                    .accentCoral
                                                                : (isDark
                                                                    ? AppTheme
                                                                        .aquaSplash
                                                                    : AppTheme
                                                                        .aquaSplashDeep),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Tooltip(
                                                      message: isStarred
                                                          ? 'Bỏ dấu sao'
                                                          : 'Đánh dấu sao',
                                                      child: InkWell(
                                                        onTap: isExiting
                                                            ? null
                                                            : () => widget
                                                                .onToggleStarred(
                                                                q,
                                                              ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 5,
                                                            vertical: 3,
                                                          ),
                                                          child: Icon(
                                                            isStarred
                                                                ? Icons
                                                                    .star_rounded
                                                                : Icons
                                                                    .star_outline_rounded,
                                                            size: 18,
                                                            color: isStarred
                                                                ? AppTheme
                                                                    .accentWarm
                                                                : Colors.grey
                                                                    .shade400,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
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
                                            onPressed: isExiting
                                                ? null
                                                : () => widget.onViewQuote(q),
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
                                            onPressed: isExiting
                                                ? null
                                                : () => _animateOutAndRun(
                                                      q.id,
                                                      () {
                                                        if (q.isSystem) {
                                                          widget
                                                              .onDismissSystemQuote(
                                                            q.id,
                                                          );
                                                        } else {
                                                          widget
                                                              .onSoftDeletePersonalQuote(
                                                            q,
                                                          );
                                                        }
                                                      },
                                                    ),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 20,
                                              color: AppTheme.accentCoral,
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
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VaultFilterChip extends StatelessWidget {
  const _VaultFilterChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      scaleDown: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: isDark ? 0.26 : 0.14)
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : AppTheme.lightSubtleSurface),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.7)
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            width: selected ? 1.2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13.5,
                color: selected ? accent : Colors.grey.shade500,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: selected
                    ? (isDark ? Colors.white : accent)
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmoothCollapseRow extends StatelessWidget {
  const _SmoothCollapseRow({
    super.key,
    required this.isExiting,
    required this.bottomSpacing,
    required this.child,
  });

  final bool isExiting;
  final double bottomSpacing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 170);
    return ClipRect(
      child: AnimatedAlign(
        duration: duration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        heightFactor: isExiting ? 0.0 : 1.0,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          opacity: isExiting ? 0.0 : 1.0,
          child: AnimatedSlide(
            duration: duration,
            curve: Curves.easeOutCubic,
            offset: isExiting ? const Offset(0.06, 0) : Offset.zero,
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomSpacing),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _EditQuoteExplanationSheet extends StatefulWidget {
  const _EditQuoteExplanationSheet({
    required this.quote,
    this.allowEditContentAndAuthor = false,
    required this.initialExplanation,
    required this.canResetToDefault,
    required this.onSave,
    required this.onResetToDefault,
  });

  final QuoteModel quote;
  final bool allowEditContentAndAuthor;
  final String initialExplanation;
  final bool canResetToDefault;
  final Future<void> Function(
    String content,
    String author,
    String explanation,
  ) onSave;
  final Future<void> Function() onResetToDefault;

  @override
  State<_EditQuoteExplanationSheet> createState() =>
      _EditQuoteExplanationSheetState();
}

class _EditQuoteExplanationSheetState
    extends State<_EditQuoteExplanationSheet> {
  late final TextEditingController _contentController;
  late final TextEditingController _authorController;
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _contentController = TextEditingController(text: widget.quote.content);
    _authorController = TextEditingController(text: widget.quote.author ?? '');
    _controller = TextEditingController(text: widget.initialExplanation);
  }

  @override
  void dispose() {
    _contentController.dispose();
    _authorController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final content = widget.allowEditContentAndAuthor
        ? _contentController.text.trim()
        : widget.quote.content;
    if (content.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      await widget.onSave(
        content,
        widget.allowEditContentAndAuthor
            ? _authorController.text.trim()
            : (widget.quote.author ?? ''),
        _controller.text.trim(),
      );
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
                  Expanded(
                    child: Text(
                      widget.allowEditContentAndAuthor
                          ? 'Chỉnh sửa câu nói'
                          : 'Chỉnh sửa lời giải thích',
                      style: const TextStyle(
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
              if (widget.allowEditContentAndAuthor) ...[
                TextField(
                  controller: _contentController,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 300,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Nội dung câu nói',
                    hintText: 'Nhập nội dung câu nói...',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _authorController,
                  maxLength: 80,
                  decoration: const InputDecoration(
                    labelText: 'Tác giả / Nguồn (tùy chọn)',
                    hintText: 'Để trống nếu không có tác giả',
                    counterText: '',
                  ),
                ),
              ] else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkSubtleSurface
                        : AppTheme.lightSubtleSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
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
                autofocus: !widget.allowEditContentAndAuthor,
                minLines: 3,
                maxLines: 6,
                maxLength: 600,
                decoration: InputDecoration(
                  labelText: widget.allowEditContentAndAuthor
                      ? 'Lời giải thích / Ý nghĩa (tùy chọn)'
                      : null,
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
                    onPressed: (_saving ||
                            (widget.allowEditContentAndAuthor &&
                                _contentController.text.trim().isEmpty))
                        ? null
                        : _submit,
                    icon: const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: Text(
                      widget.allowEditContentAndAuthor
                          ? 'Lưu thay đổi'
                          : 'Lưu giải thích',
                      style: const TextStyle(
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
    required this.getTrashedPersonalQuotes,
    required this.getTrashedSystemQuotes,
    required this.onViewQuote,
    required this.onRestoreSingle,
    required this.onPermanentDeleteSingle,
    required this.onRestoreAll,
    required this.onPermanentDeleteAll,
  });

  final ValueListenable<int> stateRevision;
  final List<QuoteModel> Function() getTrashedPersonalQuotes;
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

    return ListenableBuilder(
      listenable: stateRevision,
      builder: (context, _) {
        final trashedPersonal = getTrashedPersonalQuotes();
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
                                physics: const BouncingScrollPhysics(),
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
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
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
        }
      }
