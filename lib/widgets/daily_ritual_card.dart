import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/gamification_model.dart';
import '../models/journal_entry_model.dart';
import '../services/sound_feedback_service.dart';
import 'premium_ui.dart';

/// Thẻ Nghi thức 30 giây Đầu ngày & Cuối ngày (tự động ẩn khi đã xong hoặc người dùng bấm "Để sau"):
/// - Sáng / Trưa (trước 17:00) khi hôm nay chưa có Việc cần làm: gợi ý nhập nhanh 1 mục tiêu ưu tiên số 1.
/// - Chiều / Tối (từ 17:00) khi hôm nay chưa viết Nhật ký: tổng kết nhanh số việc đã xong + chọn 1 cảm xúc & ghi nhanh 1 dòng nhật ký (+12 XP).
class DailyRitualCard extends StatefulWidget {
  const DailyRitualCard({
    super.key,
    required this.selectedDate,
    required this.todosTotalToday,
    required this.todosDoneToday,
    required this.journalCountToday,
    this.xpPerJournal = GamificationSummary.kXpPerJournal,
    required this.onAddPriorityTodo,
    required this.onSaveQuickJournal,
    this.nowOverride,
  });

  final String selectedDate;
  final int todosTotalToday;
  final int todosDoneToday;
  final int journalCountToday;
  final int xpPerJournal;
  final Future<void> Function(String title) onAddPriorityTodo;
  final Future<void> Function(String content, JournalMood? mood)
      onSaveQuickJournal;
  final DateTime? nowOverride;

  @override
  State<DailyRitualCard> createState() => _DailyRitualCardState();
}

class _DailyRitualCardState extends State<DailyRitualCard> {
  static final Map<String, bool> _sessionDismissCache = <String, bool>{};

  final _ctrl = TextEditingController();
  JournalMood _mood = JournalMood.happy;
  bool _saving = false;
  bool _dismissed = false;
  bool _prefsLoaded = false;

  DateTime get _now => widget.nowOverride ?? DateTime.now();
  bool get _isEvening => _now.hour >= 17;
  String get _todayIso => AppDateUtils.toIsoDate(_now);

  String get _dismissPrefKey =>
      'lifelog_ritual_dismissed_${_todayIso}_${_isEvening ? 'eve' : 'morn'}';

  @override
  void initState() {
    super.initState();
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final cached = isTest ? null : _sessionDismissCache[_dismissPrefKey];
    if (cached != null) {
      _dismissed = cached;
      _prefsLoaded = true;
    } else {
      _loadDismissed();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadDismissed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final val = prefs.getBool(_dismissPrefKey) ?? false;
      _sessionDismissCache[_dismissPrefKey] = val;
      if (mounted) {
        setState(() {
          _dismissed = val;
          _prefsLoaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _prefsLoaded = true);
    }
  }

  Future<void> _dismissForToday() async {
    HapticFeedback.selectionClick();
    _sessionDismissCache[_dismissPrefKey] = true;
    setState(() => _dismissed = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_dismissPrefKey, true);
    } catch (_) {}
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      if (_isEvening) {
        await widget.onSaveQuickJournal(text, _mood);
        SoundFeedbackService.instance.playChime();
      } else {
        await widget.onAddPriorityTodo(text);
        SoundFeedbackService.instance.playTing();
      }
      _ctrl.clear();
      await _dismissForToday();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selectedDate != _todayIso) return const SizedBox.shrink();
    if (!_prefsLoaded || _dismissed) return const SizedBox.shrink();

    // Sáng chỉ hiện khi hôm nay chưa có việc nào; Tối chỉ hiện khi hôm nay chưa viết nhật ký nào
    if (!_isEvening && widget.todosTotalToday > 0) {
      return const SizedBox.shrink();
    }
    if (_isEvening && widget.journalCountToday > 0) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final evening = _isEvening;
    final accent = evening ? AppTheme.cutePinkDeep : AppTheme.aquaSplashDeep;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: evening
                ? (isDark
                    ? const [Color(0xFF231626), Color(0xFF171E2C)]
                    : const [Color(0xFFFFF5FA), Color(0xFFFFFFFF)])
                : (isDark
                    ? const [Color(0xFF12232B), Color(0xFF141E2B)]
                    : const [Color(0xFFECFAFA), Color(0xFFFFFFFF)]),
          ),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
          ),
          boxShadow: AppTheme.cardShadows(isDark: isDark, intensity: 0.75),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: evening
                        ? AppTheme.cutePinkGradient
                        : AppTheme.aquaSplashGradient,
                  ),
                  child: Icon(
                    evening
                        ? Icons.nights_stay_rounded
                        : Icons.wb_sunny_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        evening
                            ? 'Tổng kết 30 giây cuối ngày'
                            : 'Khởi động 30 giây đầu ngày',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        evening
                            ? (widget.todosTotalToday > 0
                                ? 'Hôm nay bạn đã xong ${widget.todosDoneToday}/${widget.todosTotalToday} việc · Ghi nhanh 1 dòng nhật ký nhé!'
                                : 'Chọn tâm trạng & lưu lại 1 khoảnh khắc đáng nhớ hôm nay (+${widget.xpPerJournal} XP)')
                            : 'Ưu tiên số 1 hôm nay bạn muốn hoàn thành là gì?',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _dismissForToday,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    'Để sau',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
              ],
            ),
            if (evening) ...[
              const SizedBox(height: 10),
              // 10 cảm xúc chỉ hiện biểu tượng (2 hàng x 5 ô gọn gàng, không chữ)
              Column(
                children: [
                  for (int row = 0; row < 2; row++) ...[
                    if (row > 0) const SizedBox(height: 6),
                    Row(
                      children: JournalMood.values
                          .skip(row * 5)
                          .take(5)
                          .map((m) {
                        final active = _mood == m;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2.5),
                            child: Tooltip(
                              message: m.label,
                              child: BouncyTap(
                                scaleDown: 0.90,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _mood = m);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 7,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(13),
                                    color: active
                                        ? m.color.withValues(
                                            alpha: isDark ? 0.30 : 0.18,
                                          )
                                        : (isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.05)
                                            : Colors.white),
                                    border: Border.all(
                                      color: active
                                          ? m.color
                                          : (isDark
                                              ? AppTheme.darkBorder
                                              : AppTheme.lightBorder),
                                      width: active ? 1.6 : 1.0,
                                    ),
                                  ),
                                  child: Text(
                                    m.emoji,
                                    style: TextStyle(
                                      fontSize: active ? 20 : 18,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    maxLength: 200,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      hintText: evening
                          ? 'Hôm nay điều làm mình hài lòng nhất là...'
                          : 'VD: Hoàn thành báo cáo, chạy bộ 3km...',
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 11,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BouncyTap(
                  scaleDown: 0.94,
                  onTap: _saving ? null : _submit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: evening
                          ? AppTheme.cutePinkGradient
                          : AppTheme.aquaSplashGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            evening ? 'Lưu' : 'Thêm',
                            style: const TextStyle(
                              fontSize: 12.5,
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
    );
  }
}
