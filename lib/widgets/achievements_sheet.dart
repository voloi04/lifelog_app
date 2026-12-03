import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/achievement_model.dart';
import '../services/sound_feedback_service.dart';
import 'premium_ui.dart';

/// Mở popup **Kho Huy Hiệu & Thành Tựu Ẩn** (gắn sau biểu tượng Ổ khóa trên thẻ Level).
/// Người dùng có thể lọc nhóm, chạm vào từng huy hiệu (kể cả huy hiệu ẩn) để xem chi tiết
/// cách mở khóa & tiến độ, và chọn gắn 1 huy hiệu đã sở hữu lên thẻ Level.
Future<void> showAchievementsVaultSheet(
  BuildContext context, {
  required List<AchievementStatus> statuses,
  required String? equippedAchievementId,
  required Future<void> Function(String? achievementId) onEquipAchievement,
}) async {
  HapticFeedback.selectionClick();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AchievementsVaultSheet(
      statuses: statuses,
      equippedAchievementId: equippedAchievementId,
      onEquipAchievement: onEquipAchievement,
    ),
  );
}

class _AchievementsVaultSheet extends StatefulWidget {
  const _AchievementsVaultSheet({
    required this.statuses,
    required this.equippedAchievementId,
    required this.onEquipAchievement,
  });

  final List<AchievementStatus> statuses;
  final String? equippedAchievementId;
  final Future<void> Function(String? achievementId) onEquipAchievement;

  @override
  State<_AchievementsVaultSheet> createState() =>
      _AchievementsVaultSheetState();
}

class _AchievementsVaultSheetState extends State<_AchievementsVaultSheet> {
  AchievementCategory _selectedCategory = AchievementCategory.all;
  String? _equippedId;
  bool _savingEquip = false;

  static const Color _secretPurple = Color(0xFF7C3AED);
  static const Color _secretLilac = Color(0xFFC4B5FD);

  @override
  void initState() {
    super.initState();
    _equippedId = widget.equippedAchievementId;
  }

  int _countForCategory(AchievementCategory category) {
    return _filterByCategory(category).length;
  }

  List<AchievementStatus> _filterByCategory(AchievementCategory category) {
    final base = switch (category) {
      AchievementCategory.all => widget.statuses,
      AchievementCategory.unlocked =>
        widget.statuses.where((s) => s.isUnlocked).toList(),
      AchievementCategory.secret =>
        widget.statuses.where((s) => s.definition.isSecret).toList(),
      _ => widget.statuses
          .where((s) => s.definition.category == category)
          .toList(),
    };
    final sorted = List<AchievementStatus>.from(base);
    sorted.sort((a, b) {
      final aEquipped = a.definition.id == _equippedId && a.isUnlocked;
      final bEquipped = b.definition.id == _equippedId && b.isUnlocked;
      if (aEquipped != bEquipped) return aEquipped ? -1 : 1;
      if (a.isUnlocked != b.isUnlocked) return a.isUnlocked ? -1 : 1;
      if (a.isUnlocked && b.isUnlocked) {
        final rarityCmp =
            b.definition.rarity.index.compareTo(a.definition.rarity.index);
        if (rarityCmp != 0) return rarityCmp;
      }
      final ratioCmp = b.progressRatio.compareTo(a.progressRatio);
      if (ratioCmp != 0) return ratioCmp;
      return a.definition.title.compareTo(b.definition.title);
    });
    return sorted;
  }

  AchievementStatus? get _equippedStatus {
    final id = (_equippedId ?? '').trim();
    if (id.isEmpty) return null;
    for (final s in widget.statuses) {
      if (s.definition.id == id && s.isUnlocked) return s;
    }
    return null;
  }

  Future<void> _setEquipped(String? achievementId) async {
    if (_savingEquip) return;
    setState(() {
      _savingEquip = true;
      _equippedId = achievementId;
    });
    try {
      await widget.onEquipAchievement(achievementId);
      await SoundFeedbackService.instance.playTing();
    } finally {
      if (mounted) {
        setState(() => _savingEquip = false);
      }
    }
  }

  Future<void> _openDetailDialog(AchievementStatus status) async {
    HapticFeedback.selectionClick();
    final def = status.definition;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEquipped = status.isUnlocked && _equippedId == def.id;
    final shownProgress = status.currentProgress.clamp(0, status.targetCount);
    final accent =
        def.isSecret && !status.isUnlocked ? _secretPurple : def.rarity.color;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          backgroundColor: Theme.of(dialogCtx).colorScheme.surface,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 24,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Biểu tượng huy hiệu trung tâm
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: status.isUnlocked
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: def.rarity.badgeColors.length > 2
                                ? [
                                    def.rarity.badgeColors.first,
                                    def.rarity.badgeColors.last,
                                  ]
                                : def.rarity.badgeColors,
                          )
                        : null,
                    color: status.isUnlocked
                        ? null
                        : (def.isSecret
                            ? _secretPurple.withValues(
                                alpha: isDark ? 0.28 : 0.14,
                              )
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : const Color(0xFFF1F5F9))),
                    border: Border.all(
                      color: status.isUnlocked
                          ? def.rarity.glowColor.withValues(alpha: 0.90)
                          : accent.withValues(alpha: 0.42),
                      width: status.isUnlocked ? 2.6 : 1.6,
                    ),
                    boxShadow: status.isUnlocked
                        ? [
                            BoxShadow(
                              color: def.rarity.color.withValues(alpha: 0.34),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    status.isUnlocked
                        ? def.icon
                        : (def.isSecret ? Icons.lock_rounded : def.icon),
                    size: 36,
                    color: status.isUnlocked
                        ? Colors.white
                        : (def.isSecret
                            ? (isDark ? _secretLilac : _secretPurple)
                            : Colors.grey.shade500),
                  ),
                ),
                const SizedBox(height: 14),

                // Hàng nhãn độ hiếm + trạng thái
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _MiniTagPill(
                      label: def.rarity.label,
                      color: def.rarity.color,
                      isDark: isDark,
                    ),
                    if (def.isSecret)
                      _MiniTagPill(
                        label: 'Huy hiệu Ẩn',
                        color: _secretPurple,
                        icon: Icons.lock_rounded,
                        isDark: isDark,
                      ),
                    _MiniTagPill(
                      label: status.isUnlocked ? 'Đã sở hữu' : 'Chưa mở khóa',
                      color: status.isUnlocked
                          ? const Color(0xFF059669)
                          : Colors.grey.shade600,
                      icon: status.isUnlocked
                          ? Icons.verified_rounded
                          : Icons.hourglass_bottom_rounded,
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Tên huy hiệu (chạm vào huy hiệu ẩn sẽ giải mã rõ tên & bí kíp mở)
                Text(
                  def.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  def.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.42,
                    color: isDark
                        ? Colors.grey.shade300
                        : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 14),

                // Khung Bí kíp mở khóa & thanh tiến độ thật
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accent.withValues(alpha: isDark ? 0.34 : 0.24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.key_rounded,
                            size: 16,
                            color: isDark && def.isSecret
                                ? _secretLilac
                                : accent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Bí kíp mở khóa',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: isDark && def.isSecret
                                  ? _secretLilac
                                  : accent,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$shownProgress / ${status.targetCount}',
                            style: AppTheme.monoStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isDark && def.isSecret
                                  ? _secretLilac
                                  : accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        def.unlockGuide,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.42,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.grey.shade200
                              : const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: status.progressRatio,
                          minHeight: 7,
                          backgroundColor: isDark
                              ? Colors.white.withValues(alpha: 0.10)
                              : Colors.white.withValues(alpha: 0.85),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            status.isUnlocked
                                ? const Color(0xFF10B981)
                                : accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Nút hành động: Gắn/Gỡ lên thẻ Level nếu đã mở, hoặc Đóng nếu chưa mở
                if (status.isUnlocked)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Đóng',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: _savingEquip
                              ? null
                              : () async {
                                  Navigator.of(dialogCtx).pop();
                                  await _setEquipped(
                                    isEquipped ? null : def.id,
                                  );
                                },
                          icon: Icon(
                            isEquipped
                                ? Icons.remove_circle_outline_rounded
                                : Icons.workspace_premium_rounded,
                            size: 18,
                          ),
                          label: Text(
                            isEquipped
                                ? 'Gỡ khỏi thẻ Level'
                                : 'Gắn lên thẻ Level',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: isEquipped
                                ? Colors.grey.shade700
                                : def.rarity.color,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(dialogCtx).pop(),
                      icon: const Icon(Icons.explore_rounded, size: 18),
                      label: const Text(
                        'Đã hiểu · Tiếp tục khám phá',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalCount = widget.statuses.length;
    final unlockedCount = widget.statuses.where((s) => s.isUnlocked).length;
    final secretAll =
        widget.statuses.where((s) => s.definition.isSecret).toList();
    final secretUnlocked = secretAll.where((s) => s.isUnlocked).length;
    final overallRatio = totalCount <= 0 ? 0.0 : unlockedCount / totalCount;
    final filtered = _filterByCategory(_selectedCategory);
    final equipped = _equippedStatus;

    return FractionallySizedBox(
      heightFactor: 0.90,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Header Kho Huy Hiệu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _secretPurple,
                        border: Border.all(
                          color: _secretLilac.withValues(alpha: 0.72),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _secretPurple.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        unlockedCount > 0
                            ? Icons.lock_open_rounded
                            : Icons.lock_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kho Huy Hiệu & Thành Tựu',
                            style: TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Đã mở $unlockedCount/$totalCount huy hiệu · $secretUnlocked/${secretAll.length} huy hiệu ẩn',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Thanh tiến độ sưu tầm toàn bộ kho
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: overallRatio,
                          minHeight: 7,
                          backgroundColor: isDark
                              ? AppTheme.darkBorder
                              : const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            _secretPurple,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${(overallRatio * 100).round()}%',
                      style: AppTheme.monoStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isDark ? _secretLilac : _secretPurple,
                      ),
                    ),
                  ],
                ),
              ),

              // Thanh xem trước Huy hiệu đang gắn trên thẻ Level
              if (equipped != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: equipped.definition.rarity.color.withValues(
                        alpha: isDark ? 0.18 : 0.10,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: equipped.definition.rarity.color.withValues(
                          alpha: 0.42,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: equipped.definition.rarity.color,
                          ),
                          child: Icon(
                            equipped.definition.icon,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Đang trưng bày trên thẻ Level',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700,
                                ),
                              ),
                              Text(
                                equipped.definition.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed:
                              _savingEquip ? null : () => _setEquipped(null),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text(
                            'Gỡ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Hàng lọc nhóm huy hiệu (ListView.separated ngang)
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: AchievementCategory.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 7),
                  itemBuilder: (context, index) {
                    final cat = AchievementCategory.values[index];
                    final selected = _selectedCategory == cat;
                    final count = _countForCategory(cat);
                    final isSecretTab = cat == AchievementCategory.secret;
                    final tabAccent = isSecretTab
                        ? _secretPurple
                        : AppTheme.aquaSplashDeep;

                    return InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCategory = cat);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? tabAccent
                              : (isSecretTab
                                  ? _secretPurple.withValues(
                                      alpha: isDark ? 0.18 : 0.09,
                                    )
                                  : (isDark
                                      ? AppTheme.darkCardSurface
                                      : const Color(0xFFF1F5F9))),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: selected
                                ? tabAccent
                                : (isSecretTab
                                    ? _secretPurple.withValues(alpha: 0.35)
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : const Color(0xFFE2E8F0))),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              cat.icon,
                              size: 14,
                              color: selected
                                  ? Colors.white
                                  : (isSecretTab
                                      ? (isDark ? _secretLilac : _secretPurple)
                                      : (isDark
                                          ? Colors.grey.shade300
                                          : const Color(0xFF475569))),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${cat.label} ($count)',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: selected
                                    ? Colors.white
                                    : (isSecretTab
                                        ? (isDark
                                            ? _secretLilac
                                            : _secretPurple)
                                        : (isDark
                                            ? Colors.grey.shade200
                                            : const Color(0xFF334155))),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Hướng dẫn nhỏ chạm để giải mã / gắn thẻ
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Icon(
                      Icons.touch_app_rounded,
                      size: 14,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Chạm vào bất kỳ huy hiệu nào (kể cả huy hiệu ẩn) để xem cách mở khóa hoặc gắn lên khung Level.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Lưới Huy hiệu 2 cột ảo hóa
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 42,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _selectedCategory ==
                                        AchievementCategory.unlocked
                                    ? 'Bạn chưa mở khóa huy hiệu nào. Hãy tick việc, viết nhật ký hoặc bấm vào các ô khóa để xem cách săn huy hiệu đầu tiên!'
                                    : 'Chưa có huy hiệu trong nhóm này.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 2, 18, 20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.86,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final status = filtered[index];
                          final isEquipped = status.isUnlocked &&
                              _equippedId == status.definition.id;
                          return _AchievementVaultTile(
                            status: status,
                            isEquipped: isEquipped,
                            isDark: isDark,
                            onTap: () => _openDetailDialog(status),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementVaultTile extends StatelessWidget {
  const _AchievementVaultTile({
    required this.status,
    required this.isEquipped,
    required this.isDark,
    required this.onTap,
  });

  final AchievementStatus status;
  final bool isEquipped;
  final bool isDark;
  final VoidCallback onTap;

  static const Color _secretPurple = Color(0xFF7C3AED);
  static const Color _secretLilac = Color(0xFFC4B5FD);

  @override
  Widget build(BuildContext context) {
    final def = status.definition;
    final unlocked = status.isUnlocked;
    final isLockedSecret = def.isSecret && !unlocked;
    final shownProgress = status.currentProgress.clamp(0, status.targetCount);
    final accent = isLockedSecret ? _secretPurple : def.rarity.color;

    return BouncyTap(
      scaleDown: 0.96,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
        decoration: BoxDecoration(
          color: unlocked
              ? def.rarity.color.withValues(alpha: isDark ? 0.16 : 0.08)
              : (isLockedSecret
                  ? _secretPurple.withValues(alpha: isDark ? 0.15 : 0.07)
                  : (isDark
                      ? AppTheme.darkCardSurface
                      : const Color(0xFFF8FAFC))),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isEquipped
                ? def.rarity.color
                : (unlocked
                    ? def.rarity.color.withValues(alpha: 0.45)
                    : (isLockedSecret
                        ? _secretPurple.withValues(alpha: 0.36)
                        : (isDark
                            ? AppTheme.darkBorder
                            : const Color(0xFFE2E8F0)))),
            width: isEquipped ? 2.0 : 1.1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Hàng trên: độ hiếm / Ẩn + dấu đã mở hoặc đang gắn
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6.5,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: isLockedSecret
                          ? _secretPurple.withValues(
                              alpha: isDark ? 0.28 : 0.14,
                            )
                          : (unlocked
                              ? def.rarity.color.withValues(
                                  alpha: isDark ? 0.26 : 0.15,
                                )
                              : Colors.grey.withValues(alpha: 0.14)),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      isLockedSecret ? 'Ẩn ???' : def.rarity.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: isLockedSecret
                            ? (isDark ? _secretLilac : _secretPurple)
                            : (unlocked
                                ? def.rarity.color
                                : Colors.grey.shade500),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (isEquipped)
                  Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: def.rarity.color,
                  )
                else if (unlocked)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: Color(0xFF10B981),
                  )
                else
                  Icon(
                    isLockedSecret
                        ? Icons.lock_rounded
                        : Icons.lock_outline_rounded,
                    size: 14,
                    color: isLockedSecret
                        ? (isDark ? _secretLilac : _secretPurple)
                        : Colors.grey.shade400,
                  ),
              ],
            ),
            const Spacer(),

            // Huy hiệu tròn trung tâm
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: unlocked
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: def.rarity.badgeColors.length > 2
                            ? [
                                def.rarity.badgeColors.first,
                                def.rarity.badgeColors.last,
                              ]
                            : def.rarity.badgeColors,
                      )
                    : null,
                color: unlocked
                    ? null
                    : (isLockedSecret
                        ? _secretPurple.withValues(alpha: isDark ? 0.28 : 0.14)
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : const Color(0xFFE2E8F0))),
                border: Border.all(
                  color: unlocked
                      ? def.rarity.glowColor.withValues(alpha: 0.85)
                      : accent.withValues(alpha: isLockedSecret ? 0.45 : 0.16),
                  width: unlocked ? 2.0 : 1.1,
                ),
                boxShadow: unlocked
                    ? [
                        BoxShadow(
                          color: def.rarity.color.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                isLockedSecret ? Icons.lock_rounded : def.icon,
                size: 25,
                color: unlocked
                    ? Colors.white
                    : (isLockedSecret
                        ? (isDark ? _secretLilac : _secretPurple)
                        : Colors.grey.shade500),
              ),
            ),
            const SizedBox(height: 9),

            // Tên huy hiệu (ẩn che bằng "Huy hiệu Ẩn ???" cho tới khi chạm xem bí kíp / mở khóa)
            Text(
              isLockedSecret ? 'Huy hiệu Ẩn ???' : def.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.22,
                fontWeight: FontWeight.w800,
                color: unlocked
                    ? (isDark ? Colors.white : const Color(0xFF0F172A))
                    : (isLockedSecret
                        ? (isDark ? _secretLilac : _secretPurple)
                        : (isDark
                            ? Colors.grey.shade300
                            : const Color(0xFF475569))),
              ),
            ),
            const Spacer(),

            // Thanh tiến độ hoặc trạng thái Gắn lên Level
            if (unlocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isEquipped
                      ? def.rarity.color
                      : def.rarity.color.withValues(
                          alpha: isDark ? 0.24 : 0.12,
                        ),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  isEquipped ? 'Đang gắn Level' : 'Gắn lên Level',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isEquipped ? Colors.white : def.rarity.color,
                  ),
                ),
              )
            else
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          isLockedSecret ? 'Chạm giải mã' : 'Tiến độ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isLockedSecret
                                ? (isDark ? _secretLilac : _secretPurple)
                                : Colors.grey.shade500,
                          ),
                        ),
                      ),
                      Text(
                        '$shownProgress/${status.targetCount}',
                        style: AppTheme.monoStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isLockedSecret
                              ? (isDark ? _secretLilac : _secretPurple)
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: status.progressRatio,
                      minHeight: 4.5,
                      backgroundColor: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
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

class _MiniTagPill extends StatelessWidget {
  const _MiniTagPill({
    required this.label,
    required this.color,
    required this.isDark,
    this.icon,
  });

  final String label;
  final Color color;
  final bool isDark;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.45 : 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
