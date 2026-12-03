import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/system_quotes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/quote_model.dart';
import 'premium_ui.dart';

/// Phần 1: Khung chào ngày mới & Câu truyền cảm hứng tông Baby Blue trong trẻo.
class QuoteBannerCard extends StatefulWidget {
  const QuoteBannerCard({
    super.key,
    required this.selectedDate,
    required this.personalQuotes,
    this.dismissedSystemQuoteIds = const <String>{},
    this.quotesStream,
    required this.onAddQuote,
    required this.onDeleteQuote,
    this.onDismissSystemQuote,
    this.onRestoreSystemQuotes,
  });

  final String selectedDate;
  final List<QuoteModel> personalQuotes;
  final Set<String> dismissedSystemQuoteIds;
  final Stream<List<QuoteModel>>? quotesStream;
  final Future<void> Function(String content, String? author) onAddQuote;
  final Future<void> Function(String quoteId) onDeleteQuote;
  final Future<void> Function(String quoteId)? onDismissSystemQuote;
  final Future<void> Function()? onRestoreSystemQuotes;

  @override
  State<QuoteBannerCard> createState() => _QuoteBannerCardState();
}

class _QuoteBannerCardState extends State<QuoteBannerCard> {
  final _random = math.Random();
  QuoteModel? _activeQuote;
  final List<String> _deckIds = <String>[];
  late Set<String> _dismissedSystemIds;
  int _shuffleTurns = 0;

  List<QuoteModel> get _visibleSystemQuotes => kSystemFallbackQuotes
      .where((q) => !_dismissedSystemIds.contains(q.id))
      .toList();

  List<QuoteModel> get _pool => <QuoteModel>[
        ...widget.personalQuotes,
        ..._visibleSystemQuotes,
      ];

  @override
  void initState() {
    super.initState();
    _dismissedSystemIds = Set<String>.from(widget.dismissedSystemQuoteIds);
    _pickInitialIfNeeded();
  }

  @override
  void didUpdateWidget(covariant QuoteBannerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dismissedSystemQuoteIds != widget.dismissedSystemQuoteIds) {
      _dismissedSystemIds = Set<String>.from(widget.dismissedSystemQuoteIds);
    }
    _pickInitialIfNeeded();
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

  Future<void> _handleDismissSystemQuote(String quoteId) async {
    setState(() {
      _dismissedSystemIds = {..._dismissedSystemIds, quoteId};
      _pickInitialIfNeeded();
    });
    await widget.onDismissSystemQuote?.call(quoteId);
  }

  Future<void> _handleRestoreSystemQuotes() async {
    setState(() {
      _dismissedSystemIds = <String>{};
      _pickInitialIfNeeded();
    });
    await widget.onRestoreSystemQuotes?.call();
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
    showDetailInfoSheet(
      context,
      headerTitle: 'Câu truyền cảm hứng',
      headerIcon: Icons.format_quote_rounded,
      accent: AppTheme.primaryDeep,
      badgeText: quote.isSystem ? 'Hệ thống' : 'Từ kho cá nhân của bạn',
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
        personalQuotes: widget.personalQuotes,
        initialDismissedSystemIds: _dismissedSystemIds,
        quotesStream: widget.quotesStream,
        onSelectQuote: (q) {
          setState(() => _activeQuote = q);
          Navigator.pop(ctx);
        },
        onAddQuote: (content, author) async {
          await widget.onAddQuote(content, author);
        },
        onDeleteQuote: widget.onDeleteQuote,
        onDismissSystemQuote: _handleDismissSystemQuote,
        onRestoreSystemQuotes: _handleRestoreSystemQuotes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final usingPersonal = widget.personalQuotes.isNotEmpty;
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
                              ? 'Cá nhân (${widget.personalQuotes.length})'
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
    required this.personalQuotes,
    required this.initialDismissedSystemIds,
    this.quotesStream,
    required this.onSelectQuote,
    required this.onAddQuote,
    required this.onDeleteQuote,
    required this.onDismissSystemQuote,
    required this.onRestoreSystemQuotes,
  });

  final List<QuoteModel> personalQuotes;
  final Set<String> initialDismissedSystemIds;
  final Stream<List<QuoteModel>>? quotesStream;
  final void Function(QuoteModel quote) onSelectQuote;
  final Future<void> Function(String content, String? author) onAddQuote;
  final Future<void> Function(String quoteId) onDeleteQuote;
  final Future<void> Function(String quoteId) onDismissSystemQuote;
  final Future<void> Function() onRestoreSystemQuotes;

  @override
  State<_QuoteVaultSheet> createState() => _QuoteVaultSheetState();
}

class _QuoteVaultSheetState extends State<_QuoteVaultSheet> {
  final _contentCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  late Set<String> _dismissedSystemIds;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _dismissedSystemIds = Set<String>.from(widget.initialDismissedSystemIds);
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _authorCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _contentCtrl.text.trim();
    if (text.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      await widget.onAddQuote(text, _authorCtrl.text.trim());
      _contentCtrl.clear();
      _authorCtrl.clear();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteSystemQuote(String quoteId) async {
    HapticFeedback.lightImpact();
    setState(() {
      _dismissedSystemIds = {..._dismissedSystemIds, quoteId};
    });
    await widget.onDismissSystemQuote(quoteId);
  }

  Future<void> _restoreSystemQuotes() async {
    HapticFeedback.selectionClick();
    setState(() => _dismissedSystemIds = <String>{});
    await widget.onRestoreSystemQuotes();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final surface = Theme.of(context).colorScheme.surface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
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
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              if (_dismissedSystemIds.isNotEmpty)
                BouncyTap(
                  scaleDown: 0.94,
                  onTap: _restoreSystemQuotes,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.aquaSplash.withValues(alpha: 0.18)
                          : AppTheme.aquaSplashSoft,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: AppTheme.aquaSplash.withValues(alpha: 0.65),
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
                          'Khôi phục (${_dismissedSystemIds.length})',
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
            'Viết thêm hoặc xóa bất kỳ câu nào (kể cả câu mặc định) bạn không thích.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 14),

          TextField(
            controller: _contentCtrl,
            maxLines: 2,
            maxLength: 300,
            decoration: const InputDecoration(
              hintText: 'Viết câu nói truyền động lực cho riêng bạn...',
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
                icon:
                    const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                label: const Text(
                  'Lưu',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.aquaSplashDeep,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Flexible(
            child: StreamBuilder<List<QuoteModel>>(
              stream: widget.quotesStream,
              initialData: widget.personalQuotes,
              builder: (context, snapshot) {
                final personal = snapshot.data ?? widget.personalQuotes;
                final visibleSystem = kSystemFallbackQuotes
                    .where((q) => !_dismissedSystemIds.contains(q.id))
                    .toList();
                final combined = <QuoteModel>[
                  ...personal,
                  ...visibleSystem,
                ];
                if (combined.isEmpty) {
                  return Container(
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
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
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
                          'Bạn có thể tự viết câu yêu thích phía trên hoặc khôi phục lại bộ câu mặc định.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: combined.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final q = combined[index];
                    return InkWell(
                      onTap: () => widget.onSelectQuote(q),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(13),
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
                                : AppTheme.primaryBrand.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                          q.author!.isNotEmpty)
                                        Flexible(
                                          child: Text(
                                            '— ${q.author}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: q.isSystem
                                                  ? AppTheme.primaryDeep
                                                  : Colors.grey.shade500,
                                            ),
                                          ),
                                        ),
                                      if (q.isSystem) ...[
                                        if (q.author != null &&
                                            q.author!.isNotEmpty)
                                          const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? Colors.white
                                                    .withValues(alpha: 0.08)
                                                : AppTheme.babyBlueSoft
                                                    .withValues(alpha: 0.8),
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                          child: Text(
                                            'Mặc định',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: isDark
                                                  ? AppTheme.babyBlueMid
                                                  : AppTheme.primaryDeep,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: q.isSystem
                                  ? 'Xóa câu mặc định này'
                                  : 'Xóa câu nói',
                              onPressed: () {
                                if (q.isSystem) {
                                  _deleteSystemQuote(q.id);
                                } else {
                                  widget.onDeleteQuote(q.id);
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
