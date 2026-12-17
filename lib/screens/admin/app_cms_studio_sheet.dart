import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../models/gamification_model.dart';
import '../../services/sound_feedback_service.dart';
import '../../widgets/premium_ui.dart';

/// Bảng **Quản trị Quy tắc Hệ thống LifeLog (Admin CMS toàn app)**:
/// Cho phép Admin tự điều chỉnh XP cho cả 8 nguồn kỷ luật, nhịp tặng Khiên băng,
/// chu kỳ nhắc sao lưu JSON, email liên hệ Admin & khẩu hiệu app — không cần sửa mã nguồn.
Future<void> showAppSystemRulesCmsSheet({
  required BuildContext context,
  required AppSystemRulesConfig initialRules,
  required Future<void> Function(AppSystemRulesConfig nextRules) onSaveRules,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AppSystemRulesCmsSheet(
      initialRules: initialRules,
      onSaveRules: onSaveRules,
    ),
  );
}

class _AppSystemRulesCmsSheet extends StatefulWidget {
  const _AppSystemRulesCmsSheet({
    required this.initialRules,
    required this.onSaveRules,
  });

  final AppSystemRulesConfig initialRules;
  final Future<void> Function(AppSystemRulesConfig nextRules) onSaveRules;

  @override
  State<_AppSystemRulesCmsSheet> createState() =>
      _AppSystemRulesCmsSheetState();
}

class _AppSystemRulesCmsSheetState extends State<_AppSystemRulesCmsSheet> {
  late AppSystemRulesConfig _draft;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _taglineCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialRules;
    _emailCtrl = TextEditingController(text: _draft.adminContactEmail);
    _taglineCtrl = TextEditingController(text: _draft.appTagline);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _taglineCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(AppSystemRulesConfig rules, String notice) async {
    setState(() => _saving = true);
    try {
      await widget.onSaveRules(rules);
      SoundFeedbackService.instance.playTing();
      if (!mounted) return;
      XpCelebrationOverlay.show(
        context,
        message: notice,
        accent: AppTheme.primaryDeep,
      );
      Navigator.pop(context);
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
            maxHeight: MediaQuery.of(context).size.height * 0.91,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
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
                      backgroundColor:
                          AppTheme.primaryDeep.withValues(alpha: 0.14),
                      child: const Icon(
                        Icons.settings_suggest_rounded,
                        color: AppTheme.primaryDeep,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quy tắc Hệ thống Toàn App',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Admin tự chủ chỉnh XP 8 nguồn, Khiên băng, Sao lưu & Thông tin app',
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
              Flexible(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                      sliver: SliverList.list(
                        children: [
                          _sectionHeading('1. Điểm Kinh nghiệm XP (8 nguồn kỷ luật)'),
                          _stepperRow(
                            label: 'Hoàn thành 1 Việc cần làm',
                            valueText: '+${_draft.xpPerTodo} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerTodo: _draft.xpPerTodo - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerTodo: _draft.xpPerTodo + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Chạm +1 Hoạt động / Thói quen',
                            valueText: '+${_draft.xpPerActivity} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerActivity: _draft.xpPerActivity - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerActivity: _draft.xpPerActivity + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Xong 1 việc Ma trận Eisenhower',
                            valueText: '+${_draft.xpPerGoal} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerGoal: _draft.xpPerGoal - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerGoal: _draft.xpPerGoal + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Ghi 1 dòng Nhật ký hằng ngày',
                            valueText: '+${_draft.xpPerJournal} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerJournal: _draft.xpPerJournal - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerJournal: _draft.xpPerJournal + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Lưu 1 Khoảnh khắc kỷ niệm',
                            valueText: '+${_draft.xpPerMoment} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerMoment: _draft.xpPerMoment - 2,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerMoment: _draft.xpPerMoment + 2,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Cập nhật 1 Chỉ số cơ thể / tài chính',
                            valueText: '+${_draft.xpPerMetricLog} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerMetricLog: _draft.xpPerMetricLog - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerMetricLog: _draft.xpPerMetricLog + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Hoàn thành 1 Mục tiêu lớn',
                            valueText: '+${_draft.xpPerLifeGoal} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerLifeGoal: _draft.xpPerLifeGoal - 5,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerLifeGoal: _draft.xpPerLifeGoal + 5,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Hoàn thành 1 phiên Học Tiếng Đức',
                            valueText: '+${_draft.xpPerStudySession} XP',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerStudySession:
                                    _draft.xpPerStudySession - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                xpPerStudySession:
                                    _draft.xpPerStudySession + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 12),

                          _sectionHeading('2. Chuỗi Streak, Khiên băng & Nhắc sao lưu'),
                          _stepperRow(
                            label: 'Số ngày streak tích 1 Khiên băng',
                            valueText: '${_draft.streakDaysPerFreeze} ngày',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                streakDaysPerFreeze:
                                    _draft.streakDaysPerFreeze - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                streakDaysPerFreeze:
                                    _draft.streakDaysPerFreeze + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Số Khiên băng tối đa có thể giữ',
                            valueText: '${_draft.maxStreakFreezes} khiên',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                maxStreakFreezes: _draft.maxStreakFreezes - 1,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                maxStreakFreezes: _draft.maxStreakFreezes + 1,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          _stepperRow(
                            label: 'Chu kỳ nhắc xuất Sao lưu JSON',
                            valueText: '${_draft.backupReminderDays} ngày',
                            onDec: () => setState(
                              () => _draft = _draft.copyWith(
                                backupReminderDays:
                                    _draft.backupReminderDays - 5,
                              ),
                            ),
                            onInc: () => setState(
                              () => _draft = _draft.copyWith(
                                backupReminderDays:
                                    _draft.backupReminderDays + 5,
                              ),
                            ),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 12),

                          _sectionHeading('3. Thông tin giới thiệu & Liên hệ Admin'),
                          TextField(
                            controller: _emailCtrl,
                            maxLength: 80,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email liên hệ Admin (hiển thị ở Cài đặt)',
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _taglineCtrl,
                            maxLength: 100,
                            decoration: const InputDecoration(
                              labelText: 'Khẩu hiệu / mô tả ngắn của LifeLog',
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () => _save(
                                            AppSystemRulesConfig.defaults,
                                            'Đã khôi phục Quy tắc Hệ thống về mặc định!',
                                          ),
                                  icon: const Icon(
                                    Icons.restore_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Mặc định'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: FilledButton.icon(
                                  onPressed: _saving
                                      ? null
                                      : () {
                                          final email = _emailCtrl.text.trim();
                                          final tag = _taglineCtrl.text.trim();
                                          final next = _draft.copyWith(
                                            adminContactEmail: email.isEmpty
                                                ? AppSystemRulesConfig
                                                    .defaults.adminContactEmail
                                                : email,
                                            appTagline: tag.isEmpty
                                                ? AppSystemRulesConfig
                                                    .defaults.appTagline
                                                : tag,
                                          );
                                          _save(
                                            next,
                                            'Đã cập nhật Quy tắc Hệ thống toàn app!',
                                          );
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.primaryDeep,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                  ),
                                  icon: const Icon(Icons.save_rounded, size: 18),
                                  label: Text(
                                    _saving ? 'Đang lưu...' : 'Lưu Quy tắc App',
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

  Widget _sectionHeading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w900,
          color: AppTheme.primaryDeep,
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
                fontSize: 12.8,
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
                fontSize: 12.8,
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
}
