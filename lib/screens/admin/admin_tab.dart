import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/gamification_model.dart';
import '../../models/social_model.dart';
import '../../models/study_model.dart';
import '../../widgets/global_search_sheet.dart' show matchesExactSearchPhrase;
import '../../widgets/media_attachment_widgets.dart';
import '../../widgets/premium_ui.dart';
import '../study/study_admin_config_sheet.dart';
import 'app_cms_studio_sheet.dart';

const Color kAdminRed = Color(0xFFDC2626);
const Color kAdminRedDeep = Color(0xFFB91C1C);
const Color kSuperAdminGold = Color(0xFFD97706);

/// Trang Quản trị Admin riêng biệt (đặt ngay trước Thống kê — CHỈ HIỆN với tài khoản có quyền Admin):
/// 1) Tổng quan 3 cấp phân quyền:
///    - Admin của Admin (`17vovanloi@gmail.com` duy nhất): cấp & gỡ quyền mọi Admin khác
///    - Quản trị viên (Admin): phát thông báo đỏ, cấp quyền Admin cho Thành viên, KHÔNG thể gỡ lẫn nhau
///    - Thành viên (User): sử dụng app bình thường, không hiện trang Admin
/// 2) Soạn & Phát Thông báo Hệ thống (MÀU ĐỎ) tới toàn bộ người dùng
/// 3) Quản lý danh sách Tài khoản & Phân quyền trực tiếp
class AdminTab extends StatefulWidget {
  const AdminTab({
    super.key,
    required this.currentUid,
    required this.currentEmail,
    required this.currentRole,
    required this.accounts,
    required this.systemAnnouncements,
    this.userSupportMessages = const <AdminSupportMessageModel>[],
    required this.onPublishSystemAnnouncement,
    required this.onDeleteSystemAnnouncement,
    required this.onUpdateAccountRole,
    this.onMarkSupportMessageRead,
    this.onToggleSupportMessageDone,
    this.onDeleteSupportMessage,
    this.loadSharedMediaBytes,
    this.studyAdminConfig = GermanStudyAdminConfig.defaults,
    this.onSaveStudyAdminConfig,
    this.onImportCustomWord,
    this.appSystemRules = AppSystemRulesConfig.defaults,
    this.onSaveAppSystemRules,
  });

  final String currentUid;
  final String? currentEmail;
  final UserRole currentRole;
  final List<ManagedAccountModel> accounts;
  final List<SystemAnnouncementModel> systemAnnouncements;
  final List<AdminSupportMessageModel> userSupportMessages;

  final Future<void> Function({
    required String title,
    required String content,
  }) onPublishSystemAnnouncement;
  final Future<void> Function(String announcementId) onDeleteSystemAnnouncement;
  final Future<void> Function({
    required ManagedAccountModel target,
    required UserRole newRole,
  }) onUpdateAccountRole;
  final Future<void> Function(String messageId)? onMarkSupportMessageRead;
  final Future<void> Function(AdminSupportMessageModel message)?
      onToggleSupportMessageDone;
  final Future<void> Function(String messageId)? onDeleteSupportMessage;
  final Future<Uint8List?> Function(String mediaId)? loadSharedMediaBytes;
  final GermanStudyAdminConfig studyAdminConfig;
  final Future<void> Function(GermanStudyAdminConfig next)?
      onSaveStudyAdminConfig;
  final Future<void> Function(GermanVocabWord word)? onImportCustomWord;
  final AppSystemRulesConfig appSystemRules;
  final Future<void> Function(AppSystemRulesConfig next)? onSaveAppSystemRules;

  @override
  State<AdminTab> createState() => _AdminTabState();
}

class _AdminTabState extends State<AdminTab> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  bool _publishing = false;
  String? _busyAccountUid;
  UserRole? _roleFilter; // null = Tất cả | superAdmin | admin | user
  int _supportFilter = 0; // 0: Tất cả | 1: Chờ xử lý | 2: Đã Done

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _publishAnnouncement() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty || content.isEmpty || _publishing) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.heavyImpact();
    setState(() => _publishing = true);
    try {
      await widget.onPublishSystemAnnouncement(title: title, content: content);
      _titleCtrl.clear();
      _contentCtrl.clear();
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  Future<void> _confirmRoleChange(
    ManagedAccountModel target,
    UserRole newRole,
  ) async {
    final granting = newRole == UserRole.admin;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          granting ? 'Cấp quyền Admin?' : 'Gỡ quyền Admin?',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          granting
              ? 'Cấp quyền Quản trị viên (Admin) cho "${target.displayName}" (${target.email})? Tài khoản này sẽ thấy trang Admin và gửi được Thông báo Hệ thống.'
              : 'Gỡ quyền Admin của "${target.displayName}" (${target.email}) về Thành viên thường? Chỉ duy nhất Admin của Admin (17vovanloi@gmail.com) mới thực hiện được thao tác này.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: granting ? AppTheme.accentEmerald : kAdminRed,
            ),
            child: Text(
              granting ? 'Cấp quyền Admin' : 'Gỡ quyền',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busyAccountUid = target.uid);
    try {
      await widget.onUpdateAccountRole(target: target, newRole: newRole);
    } catch (e) {
      if (mounted) {
        XpCelebrationOverlay.show(
          context,
          message: e.toString().replaceFirst('FormatException: ', ''),
          accent: kAdminRed,
        );
      }
    } finally {
      if (mounted) setState(() => _busyAccountUid = null);
    }
  }

  void _openAnnouncementDetail(SystemAnnouncementModel item) {
    showDetailInfoSheet(
      context,
      minHeightFactor: 0.56,
      headerTitle: 'Thông báo Hệ thống',
      headerIcon: Icons.campaign_rounded,
      accent: kAdminRed,
      badgeText: 'THÔNG BÁO ĐỎ TOÀN HỆ THỐNG',
      mainTitle: item.title,
      metaRows: [
        (
          icon: Icons.admin_panel_settings_rounded,
          label: 'Phát bởi',
          value: item.senderName,
          valueColor: kAdminRed,
        ),
        if (item.createdAt != null)
          (
            icon: Icons.schedule_rounded,
            label: 'Thời gian',
            value: AppDateUtils.formatDateTimeVn(item.createdAt!),
            valueColor: null,
          ),
      ],
      bodySectionTitle: 'NỘI DUNG',
      bodyText: item.content,
      extraActionsBuilder: (sheetCtx) => [
        OutlinedButton.icon(
          onPressed: () async {
            Navigator.pop(sheetCtx);
            await widget.onDeleteSystemAnnouncement(item.id);
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: kAdminRed,
            side: BorderSide(color: kAdminRed.withValues(alpha: 0.45)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: const Text(
            'Gỡ thông báo',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  void _openSupportMessageDetail(AdminSupportMessageModel msg) {
    if (!msg.hasReadBy(widget.currentUid)) {
      widget.onMarkSupportMessageRead?.call(msg.id);
    }
    final readers = msg.sortedReaders;
    final readersSummary = readers.isEmpty
        ? 'Chưa có Admin nào khác đọc (đang cập nhật bạn đã đọc)'
        : readers
            .map(
              (r) => r.readAt != null
                  ? '${r.adminName} (${AppDateUtils.formatDateTimeVn(r.readAt!)})'
                  : r.adminName,
            )
            .join('\n');

    showDetailInfoSheet(
      context,
      minHeightFactor: 0.56,
      headerTitle: 'Thư từ Người dùng',
      headerIcon: Icons.support_agent_rounded,
      accent: msg.isDone ? AppTheme.accentEmerald : AppTheme.primaryDeep,
      badgeText: msg.isDone
          ? 'Đã Done bởi ${msg.doneByName ?? 'Admin'}'
          : 'Đang chờ Admin xử lý',
      mainTitle: msg.title,
      metaRows: [
        (
          icon: Icons.person_outline_rounded,
          label: 'Người gửi',
          value:
              '${msg.senderName}${msg.senderUsername != null ? ' (@${msg.senderUsername})' : ''}${msg.senderEmail != null ? ' · ${msg.senderEmail}' : ''}',
          valueColor: AppTheme.primaryDeep,
        ),
        if (msg.createdAt != null)
          (
            icon: Icons.schedule_rounded,
            label: 'Thời gian gửi',
            value: AppDateUtils.formatDateTimeVn(msg.createdAt!),
            valueColor: null,
          ),
        (
          icon: Icons.visibility_rounded,
          label: 'Admin đã đọc',
          value: readersSummary,
          valueColor: AppTheme.accentLavender,
        ),
        if (msg.isDone)
          (
            icon: Icons.task_alt_rounded,
            label: 'Đã Done bởi',
            value:
                '${msg.doneByName ?? 'Admin'}${msg.doneAt != null ? ' · ${AppDateUtils.formatDateTimeVn(msg.doneAt!)}' : ''}',
            valueColor: AppTheme.accentEmerald,
          ),
      ],
      bodySectionTitle: 'NỘI DUNG THƯ',
      bodyText: msg.content,
      extraBodyWidget: msg.hasMedia
          ? MediaAttachmentViewerSection(
              mediaItems: msg.mediaItems,
              loader: widget.loadSharedMediaBytes,
              titlePrefix: 'ĐÍNH KÈM',
              fallbackTitle: msg.title,
            )
          : null,
      extraActionsBuilder: (sheetCtx) => [
        if (widget.onToggleSupportMessageDone != null)
          FilledButton.icon(
            onPressed: () async {
              HapticFeedback.mediumImpact();
              Navigator.pop(sheetCtx);
              await widget.onToggleSupportMessageDone?.call(msg);
            },
            style: FilledButton.styleFrom(
              backgroundColor:
                  msg.isDone ? AppTheme.accentWarm : AppTheme.accentEmerald,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: Icon(
              msg.isDone ? Icons.replay_rounded : Icons.task_alt_rounded,
              size: 17,
              color: Colors.white,
            ),
            label: Text(
              msg.isDone ? 'Mở lại thư' : 'Tick Done',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        if (widget.onDeleteSupportMessage != null)
          OutlinedButton.icon(
            onPressed: () async {
              Navigator.pop(sheetCtx);
              await widget.onDeleteSupportMessage?.call(msg.id);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: kAdminRed,
              side: BorderSide(color: kAdminRed.withValues(alpha: 0.45)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 17),
            label: const Text(
              'Xóa',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSuper = widget.currentRole.isSuperAdmin;

    final superCount = widget.accounts
        .where((a) => a.effectiveRole == UserRole.superAdmin)
        .length;
    final adminCount =
        widget.accounts.where((a) => a.effectiveRole == UserRole.admin).length;
    final userCount =
        widget.accounts.where((a) => a.effectiveRole == UserRole.user).length;

    final q = _searchCtrl.text.trim();
    final filteredAccounts = widget.accounts.where((acc) {
      if (_roleFilter != null && acc.effectiveRole != _roleFilter) return false;
      if (q.isNotEmpty) {
        return matchesExactSearchPhrase(
          [acc.displayName, acc.email, acc.username ?? ''],
          q,
        );
      }
      return true;
    }).toList();

    final pendingSupportCount =
        widget.userSupportMessages.where((m) => !m.isDone).length;
    final doneSupportCount =
        widget.userSupportMessages.where((m) => m.isDone).length;
    final filteredSupportMessages = widget.userSupportMessages.where((m) {
      if (_supportFilter == 1) return !m.isDone;
      if (_supportFilter == 2) return m.isDone;
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        final ta = a.createdAt ?? DateTime(2000);
        final tb = b.createdAt ?? DateTime(2000);
        return tb.compareTo(ta);
      });

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          sliver: SliverList.list(
            children: [
        // =====================================================================
        // 1. BANNER QUYỀN QUẢN TRỊ & TỔNG QUAN 3 CẤP PHÂN QUYỀN
        // =====================================================================
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: isSuper ? kSuperAdminGold : kAdminRed,
            borderColor:
                (isSuper ? kSuperAdminGold : kAdminRed).withValues(alpha: 0.40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: isSuper
                          ? const [Color(0xFFB45309), Color(0xFFDC2626)]
                          : const [kAdminRed, kAdminRedDeep],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        child: Icon(
                          widget.currentRole.icon,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isSuper
                                  ? 'Admin của Admin'
                                  : 'Trung tâm Quản trị Admin',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              isSuper
                                  ? '$kSuperAdminEmail · Toàn quyền cấp & gỡ Admin'
                                  : 'Phát thông báo đỏ & cấp quyền Admin cho thành viên',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _RoleStatTile(
                        label: 'Admin tối cao',
                        count: superCount > 0 ? superCount : 1,
                        color: kSuperAdminGold,
                        icon: Icons.workspace_premium_rounded,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _RoleStatTile(
                        label: 'Admin',
                        count: adminCount,
                        color: kAdminRed,
                        icon: Icons.admin_panel_settings_rounded,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _RoleStatTile(
                        label: 'Thành viên',
                        count: userCount,
                        color: AppTheme.primaryDeep,
                        icon: Icons.people_rounded,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // 1B. QUẢN TRỊ HỌC TIẾNG ĐỨC (CHỈNH LUẬT TRÒ CHƠI & CÂU HỎI A1–C2)
        // =====================================================================
        if (widget.onSaveStudyAdminConfig != null) ...[
          StaggeredFadeSlide(
            index: 1,
            child: DepthCard(
              accentGlow: kAdminRed,
              borderColor: const Color(0xFFCA8A04)
                  .withValues(alpha: isDark ? 0.45 : 0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFF14161A),
                        child: Icon(
                          Icons.school_rounded,
                          color: Color(0xFFFACC15),
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Studio CMS Học Tiếng Đức (Tự chủ 100%)',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${widget.studyAdminConfig.wordOverrides.length} từ đã sửa · ${widget.studyAdminConfig.topicOverrides.length} chủ đề đã sửa · ${widget.studyAdminConfig.customGrammarLessons.length} bài NP mới · ${widget.studyAdminConfig.customQuizQuestions.length} câu thử thách',
                              maxLines: 2,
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
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      FilledButton.icon(
                        onPressed: () => showStudyAdminConfigSheet(
                          context: context,
                          initialConfig: widget.studyAdminConfig,
                          onSaveConfig: widget.onSaveStudyAdminConfig!,
                          onImportCustomWord: widget.onImportCustomWord,
                          initialTab: 0,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF14161A),
                          foregroundColor: const Color(0xFFFACC15),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                        ),
                        icon: const Icon(Icons.sports_esports_rounded, size: 16),
                        label: const Text(
                          'Luật Game',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => showStudyAdminConfigSheet(
                          context: context,
                          initialConfig: widget.studyAdminConfig,
                          onSaveConfig: widget.onSaveStudyAdminConfig!,
                          onImportCustomWord: widget.onImportCustomWord,
                          initialTab: 1,
                        ),
                        icon: const Icon(Icons.menu_book_rounded, size: 16),
                        label: Text(
                          'Sửa Từ vựng (${widget.studyAdminConfig.wordOverrides.length})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showStudyAdminConfigSheet(
                          context: context,
                          initialConfig: widget.studyAdminConfig,
                          onSaveConfig: widget.onSaveStudyAdminConfig!,
                          onImportCustomWord: widget.onImportCustomWord,
                          initialTab: 2,
                        ),
                        icon: const Icon(Icons.topic_rounded, size: 16),
                        label: const Text(
                          'Chủ đề',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showStudyAdminConfigSheet(
                          context: context,
                          initialConfig: widget.studyAdminConfig,
                          onSaveConfig: widget.onSaveStudyAdminConfig!,
                          onImportCustomWord: widget.onImportCustomWord,
                          initialTab: 3,
                        ),
                        icon: const Icon(Icons.auto_stories_rounded, size: 16),
                        label: const Text(
                          'Ngữ pháp',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showStudyAdminConfigSheet(
                          context: context,
                          initialConfig: widget.studyAdminConfig,
                          onSaveConfig: widget.onSaveStudyAdminConfig!,
                          onImportCustomWord: widget.onImportCustomWord,
                          initialTab: 4,
                        ),
                        icon: const Icon(Icons.data_object_rounded, size: 16),
                        label: const Text(
                          'Thử thách & JSON',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // =====================================================================
        // 1C. QUẢN TRỊ QUY TẮC TOÀN APP (XP 8 NGUỒN · KHIÊN BĂNG · SAO LƯU)
        // =====================================================================
        if (widget.onSaveAppSystemRules != null) ...[
          StaggeredFadeSlide(
            index: 1,
            child: DepthCard(
              accentGlow: AppTheme.primaryDeep,
              borderColor:
                  AppTheme.primaryDeep.withValues(alpha: isDark ? 0.42 : 0.30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor:
                            AppTheme.primaryDeep.withValues(alpha: 0.14),
                        child: const Icon(
                          Icons.settings_suggest_rounded,
                          color: AppTheme.primaryDeep,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Quy tắc Hệ thống Toàn App (XP · Streak · Sao lưu)',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Việc +${widget.appSystemRules.xpPerTodo} · Hoạt động +${widget.appSystemRules.xpPerActivity} · Học tập +${widget.appSystemRules.xpPerStudySession} XP · ${widget.appSystemRules.streakDaysPerFreeze} ngày/Khiên (tối đa ${widget.appSystemRules.maxStreakFreezes}) · Nhắc sao lưu ${widget.appSystemRules.backupReminderDays} ngày',
                              maxLines: 2,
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
                    ],
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => showAppSystemRulesCmsSheet(
                      context: context,
                      initialRules: widget.appSystemRules,
                      onSaveRules: widget.onSaveAppSystemRules!,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryDeep,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text(
                      'Mở Bảng Tùy chỉnh Quy tắc Toàn App',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // =====================================================================
        // 2. SOẠN & PHÁT THÔNG BÁO HỆ THỐNG (MÀU ĐỎ)
        // =====================================================================
        StaggeredFadeSlide(
          index: 1,
          child: DepthCard(
            accentGlow: kAdminRed,
            borderColor: kAdminRed.withValues(alpha: isDark ? 0.45 : 0.38),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF231115), Color(0xFF151922)]
                  : const [Color(0xFFFFF5F5), Color(0xFFFFFFFF)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [kAdminRed, kAdminRedDeep],
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.campaign_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gửi Thông báo Hệ thống',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: kAdminRed,
                            ),
                          ),
                          Text(
                            'Hiển thị màu đỏ trong Hộp thư của toàn bộ tài khoản',
                            style: TextStyle(fontSize: 11.5, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleCtrl,
                  maxLength: 100,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề thông báo *',
                    hintText: 'VD: Cập nhật tính năng mới LifeLog...',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _contentCtrl,
                  maxLength: 1500,
                  minLines: 3,
                  maxLines: 5,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Nội dung thông báo đỏ *',
                    hintText:
                        'Nhập nội dung gửi tới hộp thư thông báo của toàn bộ người dùng...',
                    alignLabelWithHint: true,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _publishing ||
                          _titleCtrl.text.trim().isEmpty ||
                          _contentCtrl.text.trim().isEmpty
                      ? null
                      : _publishAnnouncement,
                  style: FilledButton.styleFrom(
                    backgroundColor: kAdminRed,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded,
                      size: 18, color: Colors.white),
                  label: Text(
                    _publishing
                        ? 'Đang phát thông báo...'
                        : 'Phát Thông báo Hệ thống',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (widget.systemAnnouncements.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'THÔNG BÁO ĐÃ PHÁT (${widget.systemAnnouncements.length})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: kAdminRed.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: widget.systemAnnouncements.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final item = widget.systemAnnouncements[i];
                        return InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: () => _openAnnouncementDetail(item),
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: kAdminRed.withValues(
                                alpha: isDark ? 0.16 : 0.08,
                              ),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: kAdminRed.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.campaign_rounded,
                                  color: kAdminRed,
                                  size: 20,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: kAdminRed,
                                        ),
                                      ),
                                      Text(
                                        item.content,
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
                                  onPressed: () =>
                                      widget.onDeleteSystemAnnouncement(
                                    item.id,
                                  ),
                                  tooltip: 'Gỡ thông báo',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: kAdminRed,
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // 2B. HỘP THƯ TỪ NGƯỜI DÙNG (XEM AI ĐÃ ĐỌC & TICK DONE ĐỒNG BỘ MỌI ADMIN)
        // =====================================================================
        StaggeredFadeSlide(
          index: 2,
          child: DepthCard(
            accentGlow: AppTheme.accentLavender,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppTheme.lavenderGradient,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hộp thư từ Người dùng (${widget.userSupportMessages.length})',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            pendingSupportCount > 0
                                ? '$pendingSupportCount thư chờ xử lý · $doneSupportCount đã Done'
                                : 'Tất cả thư người dùng đều đã xử lý xong',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: pendingSupportCount > 0
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: pendingSupportCount > 0
                                  ? AppTheme.accentLavender
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _AdminFilterChip(
                        label: 'Tất cả (${widget.userSupportMessages.length})',
                        color: AppTheme.primaryDeep,
                        active: _supportFilter == 0,
                        onTap: () => setState(() => _supportFilter = 0),
                      ),
                      const SizedBox(width: 6),
                      _AdminFilterChip(
                        label: 'Chờ xử lý ($pendingSupportCount)',
                        color: AppTheme.accentWarm,
                        active: _supportFilter == 1,
                        onTap: () => setState(() => _supportFilter = 1),
                      ),
                      const SizedBox(width: 6),
                      _AdminFilterChip(
                        label: 'Đã Done ($doneSupportCount)',
                        color: AppTheme.accentEmerald,
                        active: _supportFilter == 2,
                        onTap: () => setState(() => _supportFilter = 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (filteredSupportMessages.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkSubtleSurface
                          : AppTheme.lightSubtleSurface,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                    ),
                    child: Text(
                      'Chưa có thư nào từ người dùng trong mục này.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 340),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filteredSupportMessages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final msg = filteredSupportMessages[i];
                        final iRead = msg.hasReadBy(widget.currentUid);
                        final readersText = msg.sortedReaders
                            .map((r) => r.adminName)
                            .join(', ');
                        final accent = msg.isDone
                            ? AppTheme.accentEmerald
                            : AppTheme.accentLavender;

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openSupportMessageDetail(msg),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: msg.isDone
                                  ? AppTheme.accentEmerald.withValues(
                                      alpha: isDark ? 0.12 : 0.06,
                                    )
                                  : (!iRead
                                      ? AppTheme.accentLavender.withValues(
                                          alpha: isDark ? 0.16 : 0.08,
                                        )
                                      : (isDark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: accent.withValues(
                                  alpha: msg.isDone || !iRead ? 0.45 : 0.22,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  msg.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w800,
                                                    decoration: msg.isDone
                                                        ? TextDecoration
                                                            .lineThrough
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                              if (msg.hasMedia) ...[
                                                const SizedBox(width: 5),
                                                Icon(
                                                  Icons.perm_media_rounded,
                                                  size: 13,
                                                  color: accent,
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Từ ${msg.senderName}${msg.senderUsername != null ? ' (@${msg.senderUsername})' : ''}${msg.createdAt != null ? ' · ${AppDateUtils.formatDateTimeVn(msg.createdAt!)}' : ''}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            msg.content,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (widget.onToggleSupportMessageDone !=
                                        null)
                                      FilledButton.icon(
                                        onPressed: () {
                                          HapticFeedback.selectionClick();
                                          widget.onToggleSupportMessageDone
                                              ?.call(msg);
                                        },
                                        style: FilledButton.styleFrom(
                                          backgroundColor: msg.isDone
                                              ? AppTheme.accentEmerald
                                              : AppTheme.primaryDeep,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 7,
                                          ),
                                          minimumSize: Size.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        icon: Icon(
                                          msg.isDone
                                              ? Icons.check_circle_rounded
                                              : Icons.done_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                        label: Text(
                                          msg.isDone ? 'Done' : 'Tick Done',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryDeep
                                            .withValues(alpha: 0.11),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        readersText.isNotEmpty
                                            ? '👁 Đã đọc: $readersText'
                                            : '👁 Chưa có Admin nào đọc',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryDeep,
                                        ),
                                      ),
                                    ),
                                    if (msg.isDone)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.accentEmerald
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              size: 12,
                                              color: AppTheme.accentEmerald,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Done bởi ${msg.doneByName ?? 'Admin'}',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppTheme.accentEmerald,
                                              ),
                                            ),
                                          ],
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
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // 3. QUẢN LÝ TÀI KHOẢN & PHÂN QUYỀN 3 MỤC
        // =====================================================================
        StaggeredFadeSlide(
          index: 3,
          child: DepthCard(
            accentGlow: AppTheme.primaryDeep,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        // unslop-anything-ignore slop-gradient (tách màu biểu tượng Quản lý Tài khoản khác hẳn Hồ sơ Chỉ số)
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.manage_accounts_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Quản lý Tài khoản (${widget.accounts.length})',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded, size: 19),
                    hintText: 'Tìm theo tên, email hoặc @username...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 9),

                // 3 mục phân quyền + Tất cả
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _AdminFilterChip(
                        label: 'Tất cả (${widget.accounts.length})',
                        color: AppTheme.primaryDeep,
                        active: _roleFilter == null,
                        onTap: () => setState(() => _roleFilter = null),
                      ),
                      const SizedBox(width: 6),
                      _AdminFilterChip(
                        label: 'Admin của Admin ($superCount)',
                        color: kSuperAdminGold,
                        active: _roleFilter == UserRole.superAdmin,
                        onTap: () => setState(
                          () => _roleFilter = UserRole.superAdmin,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _AdminFilterChip(
                        label: 'Admin ($adminCount)',
                        color: kAdminRed,
                        active: _roleFilter == UserRole.admin,
                        onTap: () =>
                            setState(() => _roleFilter = UserRole.admin),
                      ),
                      const SizedBox(width: 6),
                      _AdminFilterChip(
                        label: 'Thành viên ($userCount)',
                        color: AppTheme.accentTeal,
                        active: _roleFilter == UserRole.user,
                        onTap: () =>
                            setState(() => _roleFilter = UserRole.user),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (filteredAccounts.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 22,
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkSubtleSurface
                          : AppTheme.lightSubtleSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                      ),
                    ),
                    child: Text(
                      'Không tìm thấy tài khoản nào phù hợp bộ lọc.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 460),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filteredAccounts.length,
                      itemBuilder: (ctx, idx) {
                        final acc = filteredAccounts[idx];
                      final role = acc.effectiveRole;
                      final canGrant = UserRole.canGrantAdmin(
                        actorRole: widget.currentRole,
                        targetRole: role,
                      );
                      final canRevoke = UserRole.canRevokeAdmin(
                        actorRole: widget.currentRole,
                        targetRole: role,
                        targetEmail: acc.email,
                      );
                      final isBusy = _busyAccountUid == acc.uid;
                      final isSelf = acc.uid == widget.currentUid;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 9),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: role == UserRole.superAdmin
                              ? kSuperAdminGold.withValues(
                                  alpha: isDark ? 0.16 : 0.08,
                                )
                              : (isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface),
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: role == UserRole.superAdmin
                                ? kSuperAdminGold.withValues(alpha: 0.45)
                                : (role == UserRole.admin
                                    ? kAdminRed.withValues(alpha: 0.35)
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder)),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 19,
                                  backgroundColor:
                                      role.color.withValues(alpha: 0.16),
                                  child: Icon(
                                    role.icon,
                                    size: 19,
                                    color: role.color,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              isSelf
                                                  ? '${acc.displayName} (Bạn)'
                                                  : acc.displayName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: role.color
                                                  .withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                            child: Text(
                                              role.shortLabel,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: role.color,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        (acc.username ?? '').isNotEmpty
                                            ? '@${acc.username} · ${acc.email}'
                                            : acc.email,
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
                              ],
                            ),
                            if (canGrant || canRevoke || role == UserRole.admin) ...[
                              const SizedBox(height: 9),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (canGrant)
                                    FilledButton.icon(
                                      onPressed: isBusy
                                          ? null
                                          : () => _confirmRoleChange(
                                                acc,
                                                UserRole.admin,
                                              ),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppTheme.accentEmerald,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.add_moderator_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                      label: Text(
                                        isBusy ? '...' : 'Cấp quyền Admin',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  else if (canRevoke)
                                    OutlinedButton.icon(
                                      onPressed: isBusy
                                          ? null
                                          : () => _confirmRoleChange(
                                                acc,
                                                UserRole.user,
                                              ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: kAdminRed,
                                        side: BorderSide(
                                          color:
                                              kAdminRed.withValues(alpha: 0.45),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.remove_moderator_outlined,
                                        size: 15,
                                      ),
                                      label: Text(
                                        isBusy ? '...' : 'Gỡ quyền Admin',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    )
                                  else if (role == UserRole.admin && !isSelf)
                                    Text(
                                      'Chỉ Admin tối cao mới có thể gỡ quyền',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                      },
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
    );
  }
}

class _RoleStatTile extends StatelessWidget {
  const _RoleStatTile({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  final String label;
  final int count;
  final Color color;
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(height: 4),
          Text(
            '$count',
            style: AppTheme.monoStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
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

class _AdminFilterChip extends StatelessWidget {
  const _AdminFilterChip({
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? color
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : color.withValues(alpha: 0.09)),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active ? color : color.withValues(alpha: 0.30),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}
