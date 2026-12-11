import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/visual_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/activity_model.dart';
import '../../models/permanent_note_model.dart';
import '../../models/social_model.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/media_attachment_widgets.dart';
import '../../widgets/premium_ui.dart';
import '../../widgets/xp_streak_card.dart';
import '../journal/future_mailbox_sheet.dart';

const List<({String name, String color, String icon, String prompt})>
    _kQuickNudgePresets = [
  (
    name: 'Chạy bộ',
    color: '#10B981',
    icon: 'run',
    prompt: 'Hôm nay ra ngoài chạy bộ nhẹ nhàng để nạp năng lượng nhé!',
  ),
  (
    name: 'Đọc sách',
    color: '#F59E0B',
    icon: 'book',
    prompt: 'Dành 15 phút đọc vài trang sách trước khi ngủ cùng mình nha!',
  ),
  (
    name: 'Học Code',
    color: '#0284C7',
    icon: 'code',
    prompt: 'Cùng mở máy luyện code một chút giữ nhịp kỷ luật hôm nay nhé!',
  ),
  (
    name: 'Uống đủ 2L nước',
    color: '#38BDF8',
    icon: 'water',
    prompt: 'Đừng quên uống một ly nước ngay bây giờ nhé!',
  ),
  (
    name: 'Ngủ sớm trước 23h',
    color: '#8B5CF6',
    icon: 'moon',
    prompt: 'Hôm nay thử đi ngủ sớm giữ sức khỏe nha!',
  ),
];

const List<({String title, String act, String color, String icon, int days})>
    _kSquadTemplates = [
  (
    title: 'Chạy bộ 30 ngày',
    act: 'Chạy bộ',
    color: '#10B981',
    icon: 'run',
    days: 30,
  ),
  (
    title: 'Đọc sách 21 ngày',
    act: 'Đọc sách',
    color: '#F59E0B',
    icon: 'book',
    days: 21,
  ),
  (
    title: 'Code mỗi tối 30 ngày',
    act: 'Học Code',
    color: '#0284C7',
    icon: 'code',
    days: 30,
  ),
  (
    title: 'Ngủ trước 23h',
    act: 'Ngủ sớm',
    color: '#8B5CF6',
    icon: 'moon',
    days: 14,
  ),
];

/// Tab Bạn bè & Nhóm Đồng hành Kỷ luật:
/// 1) Tìm kiếm & Kết bạn bằng `@username`, duyệt lời mời
/// 2) Thử thách Nhóm Kỷ luật (tạo nhóm cùng bạn bè, lời mời chờ chấp nhận, check-in `+1` mỗi ngày & minh chứng)
/// 3) Danh sách Bạn bè: Gửi Thư (gửi ngay HOẶC hẹn ngày niêm phong) & Gửi Gợi ý Hoạt động
/// 4) Hộp Thư & Gợi ý Bạn bè (tick đã xem, lưu trữ, xóa, mở đọc hoặc xem phong bì hẹn ngày)
class FriendsTab extends StatefulWidget {
  const FriendsTab({
    super.key,
    required this.currentUid,
    required this.currentDisplayName,
    this.currentUsername,
    required this.friendships,
    this.publicProfiles = const <PublicProfileModel>[],
    required this.friendMessages,
    this.disciplineGroups = const <DisciplineGroupModel>[],
    this.invitedDisciplineGroups = const <DisciplineGroupModel>[],
    required this.myActivities,
    required this.onFindUserByUsername,
    required this.onSendFriendRequest,
    required this.onAcceptFriendRequest,
    required this.onRemoveFriendship,
    required this.onSendFriendMessage,
    required this.onMarkFriendMessageRead,
    this.onArchiveFriendMessage,
    required this.onDeleteFriendMessage,
    required this.onAdoptSuggestedActivity,
    this.loadSharedMediaBytes,
    this.onCreateDisciplineGroup,
    this.onToggleDisciplineGroupCheckIn,
    this.onSaveDisciplineCheckInProof,
    this.onAddMemberToDisciplineGroup,
    this.onCancelDisciplineGroupInvite,
    this.onAcceptDisciplineGroupInvite,
    this.onDeclineDisciplineGroupInvite,
    this.onLeaveDisciplineGroup,
    this.onDeleteDisciplineGroup,
    this.onSendMessageToAdmins,
    this.mySentAdminMessages = const <AdminSupportMessageModel>[],
  });

  final String currentUid;
  final String currentDisplayName;
  final String? currentUsername;

  final List<FriendshipModel> friendships;
  final List<PublicProfileModel> publicProfiles;
  final List<FriendMessageModel> friendMessages;
  final List<DisciplineGroupModel> disciplineGroups;
  final List<DisciplineGroupModel> invitedDisciplineGroups;
  final List<ActivityModel> myActivities;
  final List<AdminSupportMessageModel> mySentAdminMessages;

  final Future<PublicProfileModel?> Function(String username)
      onFindUserByUsername;
  final Future<void> Function(PublicProfileModel target) onSendFriendRequest;
  final Future<void> Function(String friendshipId) onAcceptFriendRequest;
  final Future<void> Function(String friendshipId) onRemoveFriendship;

  final Future<void> Function({
    required String toUid,
    required String toName,
    String? toUsername,
    required FriendMessageType type,
    required String title,
    required String content,
    String? deliverDate,
    String? suggestedActivityName,
    String? suggestedActivityColor,
    String? suggestedActivityIcon,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  }) onSendFriendMessage;
  final Future<void> Function(String messageId) onMarkFriendMessageRead;
  final Future<void> Function(String messageId, bool archived)?
      onArchiveFriendMessage;
  final Future<void> Function(String messageId) onDeleteFriendMessage;
  final Future<void> Function({
    required String name,
    required String colorHex,
    String? iconKey,
  }) onAdoptSuggestedActivity;
  final Future<Uint8List?> Function(String mediaId)? loadSharedMediaBytes;

  final Future<void> Function({
    required String title,
    required String activityName,
    String? description,
    required String colorHex,
    String? iconKey,
    required int targetDays,
    required Map<String, String> invitedMembers,
  })? onCreateDisciplineGroup;
  final Future<void> Function(DisciplineGroupModel group)?
      onToggleDisciplineGroupCheckIn;
  final Future<void> Function({
    required DisciplineGroupModel group,
    required List<NoteMediaAttachment> mediaItems,
    required Map<String, Uint8List> mediaBytesToSave,
    String? note,
  })? onSaveDisciplineCheckInProof;
  final Future<void> Function({
    required String groupId,
    required String friendUid,
    required String friendName,
  })? onAddMemberToDisciplineGroup;
  final Future<void> Function({
    required String groupId,
    required String friendUid,
    required String friendName,
  })? onCancelDisciplineGroupInvite;
  final Future<void> Function(DisciplineGroupModel group)?
      onAcceptDisciplineGroupInvite;
  final Future<void> Function(String groupId)? onDeclineDisciplineGroupInvite;
  final Future<void> Function(DisciplineGroupModel group)?
      onLeaveDisciplineGroup;
  final Future<void> Function(String groupId)? onDeleteDisciplineGroup;
  final Future<void> Function({
    required String title,
    required String content,
    List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave,
  })? onSendMessageToAdmins;

  @override
  State<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<FriendsTab> {
  final _searchCtrl = TextEditingController();
  bool _searching = false;
  bool _sendingReq = false;
  PublicProfileModel? _foundUser;
  String? _searchStatus;
  bool _showSentMessages = false;
  bool _expandGroups = false;
  bool _expandFriends = false;
  bool _expandSuggestions = false;
  final Set<String> _sendingSuggestionUids = <String>{};
  final Map<String, Uint8List> _avatarCache = <String, Uint8List>{};

  static const int _kGroupsPreviewLimit = 3;
  static const int _kFriendsPreviewLimit = 5;
  static const int _kSuggestionsPreviewLimit = 4;

  Widget _buildSectionExpandButton({
    required bool expanded,
    required int hiddenCount,
    required String unitLabel,
    required Color accent,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: 0.28)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                size: 17,
                color: accent,
              ),
              const SizedBox(width: 4),
              Text(
                expanded ? 'Thu gọn bớt' : 'Xem thêm $hiddenCount $unitLabel',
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
    );
  }

  ImageProvider<Object>? _resolveProfileAvatar(PublicProfileModel? profile) {
    if (profile == null) return null;
    final rawBytes = profile.avatarBytes;
    if (rawBytes != null && rawBytes.isNotEmpty) {
      return MemoryImage(rawBytes);
    }
    final b64 = (profile.avatarBase64 ?? '').trim();
    if (b64.isNotEmpty) {
      final cacheKey = '${profile.uid}_${b64.length}_${b64.hashCode}';
      var bytes = _avatarCache[cacheKey];
      if (bytes == null) {
        try {
          bytes = base64Decode(b64);
          if (bytes.isNotEmpty) {
            _avatarCache[cacheKey] = bytes;
          }
        } catch (_) {
          bytes = null;
        }
      }
      if (bytes != null && bytes.isNotEmpty) {
        return MemoryImage(bytes);
      }
    }
    final url = AuthService.upgradeGooglePhotoUrl(profile.photoUrl);
    if (url != null && url.isNotEmpty) {
      return NetworkImage(url);
    }
    return null;
  }

  Widget _buildTierAvatar({
    required String displayName,
    required PublicProfileModel? profile,
    required RankTierVisual tier,
    required bool isDark,
    double radius = 22,
  }) {
    final avatarProvider = _resolveProfileAvatar(profile);
    final initial = displayName.trim().isNotEmpty
        ? displayName.trim()[0].toUpperCase()
        : '?';
    final level = profile?.level ?? 1;
    final diameter = radius * 2;

    Widget buildFallbackInitial() => Center(
          child: Text(
            initial,
            style: TextStyle(
              fontSize: radius * 0.68,
              fontWeight: FontWeight.w800,
              color: tier.accentColor,
            ),
          ),
        );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(tier.isLegendary ? 2.8 : 2.2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // unslop-anything-ignore slop-gradient (vòng khung Avatar theo 8 cấp bậc Level, tím cho Huyền thoại)
            gradient: LinearGradient(
              colors: tier.badgeColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: tier.auraIntensity >= 0.45
                ? [
                    // unslop-anything-ignore glow-shadow (hào quang vòng viền cấp độ bạn bè)
                    BoxShadow(
                      color: tier.accentColor.withValues(alpha: 0.34),
                      blurRadius: tier.isLegendary ? 10 : 6,
                    ),
                  ]
                : null,
          ),
          child: SizedBox(
            width: diameter,
            height: diameter,
            child: ClipOval(
              child: Container(
                color: isDark ? AppTheme.darkCardSurface : Colors.white,
                child: avatarProvider != null
                    ? Image(
                        image: avatarProvider,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.high,
                        gaplessPlayback: true,
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return buildFallbackInitial();
                        },
                        errorBuilder: (_, _, _) => buildFallbackInitial(),
                      )
                    : buildFallbackInitial(),
              ),
            ),
          ),
        ),
        Positioned(
          right: -4,
          bottom: -3,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
            decoration: BoxDecoration(
              // unslop-anything-ignore slop-gradient (nhãn LV nhỏ trên góc avatar bạn bè)
              gradient: LinearGradient(
                colors: tier.badgeColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: isDark ? AppTheme.darkCardSurface : Colors.white,
                width: 1.5,
              ),
            ),
            child: Text(
              'Lv$level',
              style: AppTheme.monoStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchFriend() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty || _searching) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _searching = true;
      _foundUser = null;
      _searchStatus = null;
    });
    try {
      final user = await widget.onFindUserByUsername(query);
      if (!mounted) return;
      setState(() {
        _foundUser = user;
        _searchStatus = user == null
            ? 'Không tìm thấy người dùng nào có username "$query".'
            : null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _searchStatus = 'Không thể tra cứu lúc này. Hãy thử lại sau.';
        });
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _sendRequestToFoundUser(PublicProfileModel target) async {
    if (_sendingReq) return;
    setState(() => _sendingReq = true);
    try {
      await widget.onSendFriendRequest(target);
      if (mounted) {
        setState(() {
          _foundUser = null;
          _searchCtrl.clear();
          _searchStatus = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchStatus = e.toString().replaceFirst('FormatException: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _sendingReq = false);
    }
  }

  // ===========================================================================
  // 1. GỬI THƯ BẠN BÈ (GỬI NGAY HOẶC THƯ HẸN NGÀY MỞ NIÊM PHONG)
  // ===========================================================================

  void _openSendLetterSheet({
    required String toUid,
    required String toName,
    String? toUsername,
    String? initialTitle,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    final titleCtrl = TextEditingController(text: initialTitle ?? '');
    final contentCtrl = TextEditingController();
    final now = DateTime.now();
    final minFuture = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
    bool scheduleEnabled = false;
    DateTime scheduledDate = minFuture.add(const Duration(days: 6));
    final mediaItems = <NoteMediaAttachment>[];
    final stagedBytes = <String, Uint8List>{};
    bool sending = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final presets = <({String label, DateTime target})>[
            (label: '+3 ngày', target: minFuture.add(const Duration(days: 2))),
            (label: '+7 ngày', target: minFuture.add(const Duration(days: 6))),
            (
              label: '+1 tháng',
              target: DateTime(now.year, now.month + 1, now.day),
            ),
            (
              label: '+1 năm',
              target: DateTime(now.year + 1, now.month, now.day),
            ),
          ];

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form gửi thư/gợi ý/tạo nhóm với vài lựa chọn cố định)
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
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: scheduleEnabled
                                ? AppTheme.lavenderGradient
                                : AppTheme.pinkGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            scheduleEnabled
                                ? Icons.mail_lock_rounded
                                : Icons.mark_email_unread_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                scheduleEnabled
                                    ? 'Thư Hẹn Ngày cho Bạn bè'
                                    : 'Gửi thư cho bạn bè',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                toUsername != null
                                    ? 'Tới: $toName (@$toUsername)'
                                    : 'Tới: $toName',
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
                    const SizedBox(height: 12),

                    // Chuyển đổi: Gửi ngay vs Hẹn ngày mở thư
                    Row(
                      children: [
                        Expanded(
                          child: _ModeChoiceChip(
                            icon: Icons.send_rounded,
                            label: 'Gửi ngay',
                            active: !scheduleEnabled,
                            color: AppTheme.accentPink,
                            onTap: () =>
                                setModalState(() => scheduleEnabled = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ModeChoiceChip(
                            icon: Icons.schedule_send_rounded,
                            label: 'Hẹn ngày mở',
                            active: scheduleEnabled,
                            color: AppTheme.accentLavender,
                            onTap: () async {
                              setModalState(() => scheduleEnabled = true);
                              await NotificationService.instance
                                  .ensurePermissionForTimedFeature(
                                ctx,
                                featureName: 'Thư hẹn ngày cho bạn bè',
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    if (scheduleEnabled) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: AppTheme.accentLavender.withValues(
                            alpha: isDark ? 0.16 : 0.08,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                AppTheme.accentLavender.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showCuteDatePicker(
                                  context: ctx,
                                  initialDate: scheduledDate,
                                  firstDate: minFuture,
                                  lastDate: DateTime(2100, 12, 31),
                                  helpText: 'Chọn ngày bạn bè được mở thư',
                                );
                                if (picked != null) {
                                  setModalState(() => scheduledDate = picked);
                                }
                              },
                              icon: const Icon(
                                Icons.event_available_rounded,
                                size: 17,
                                color: AppTheme.accentLavender,
                              ),
                              label: Text(
                                'Mở thư vào: ${AppDateUtils.formatVn(AppDateUtils.toIsoDate(scheduledDate))}',
                                style: AppTheme.monoStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.accentLavender,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: AppTheme.accentLavender
                                      .withValues(alpha: 0.45),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: presets.map((p) {
                                final active =
                                    AppDateUtils.toIsoDate(p.target) ==
                                        AppDateUtils.toIsoDate(scheduledDate);
                                return InkWell(
                                  borderRadius: BorderRadius.circular(99),
                                  onTap: () => setModalState(
                                    () => scheduledDate = p.target,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AppTheme.accentLavender
                                          : (isDark
                                              ? AppTheme.darkSubtleSurface
                                              : Colors.white),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      p.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: active
                                            ? Colors.white
                                            : AppTheme.accentLavender,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Nội dung sẽ được niêm phong bí mật cho tới đúng ngày hẹn mới mở khóa cho $toName đọc!',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),

                    TextField(
                      controller: titleCtrl,
                      maxLength: 100,
                      onChanged: (_) => setModalState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Tiêu đề bức thư *',
                        hintText: scheduleEnabled
                            ? 'VD: Chúc mừng sinh nhật bạn thân!'
                            : 'VD: Chúc ngày mới nhiều năng lượng nhé!',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: contentCtrl,
                      maxLength: 2000,
                      minLines: 4,
                      maxLines: 8,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Nội dung gửi bạn bè *',
                        hintText: 'Viết lời hỏi thăm, chúc mừng hoặc động viên...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    MediaAttachmentPickerBar(
                      items: mediaItems,
                      stagedBytes: stagedBytes,
                      onChanged: () => setModalState(() {}),
                      label: 'Đính kèm Ảnh / Video (tùy chọn)',
                      maxItems: 4,
                      maxBytesPerFile: kMaxSharedMediaBytes,
                      idPrefix: 'fm',
                      accent: scheduleEnabled
                          ? AppTheme.accentLavender
                          : AppTheme.accentPink,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: sending ||
                              titleCtrl.text.trim().isEmpty ||
                              contentCtrl.text.trim().isEmpty
                          ? null
                          : () async {
                              setModalState(() => sending = true);
                              HapticFeedback.mediumImpact();
                              try {
                                await widget.onSendFriendMessage(
                                  toUid: toUid,
                                  toName: toName,
                                  toUsername: toUsername,
                                  type: FriendMessageType.letter,
                                  title: titleCtrl.text.trim(),
                                  content: contentCtrl.text.trim(),
                                  deliverDate: scheduleEnabled
                                      ? AppDateUtils.toIsoDate(scheduledDate)
                                      : null,
                                  mediaItems:
                                      List<NoteMediaAttachment>.from(mediaItems),
                                  mediaBytesToSave:
                                      Map<String, Uint8List>.from(stagedBytes),
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => sending = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: scheduleEnabled
                            ? AppTheme.accentLavender
                            : AppTheme.accentPink,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: Icon(
                        scheduleEnabled
                            ? Icons.lock_clock_rounded
                            : Icons.send_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        sending
                            ? 'Đang gửi...'
                            : (scheduleEnabled
                                ? 'Niêm phong & Hẹn ngày gửi'
                                : 'Gửi thư ngay'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // 2. GỬI GỢI Ý HOẠT ĐỘNG
  // ===========================================================================

  void _openSendActivityNudgeSheet({
    required String toUid,
    required String toName,
    String? toUsername,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    final actNameCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String colorHex = '#10B981';
    String iconKey = 'run';
    bool sending = false;

    final activeMine =
        widget.myActivities.where((a) => !a.isArchived).take(8).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final accent = colorFromHex(colorHex);
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form gửi thư/gợi ý/tạo nhóm với vài lựa chọn cố định)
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
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        VisualIconBadge(
                          preset: VisualIcons.resolve(
                            iconKey: iconKey,
                            defaultKey: 'run',
                          ),
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Gợi ý Hoạt động',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Gửi tới $toName · bạn ấy có thể thêm 1 chạm',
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
                    const SizedBox(height: 12),

                    if (activeMine.isNotEmpty) ...[
                      Text(
                        'Chọn nhanh từ hoạt động của bạn:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: activeMine.map((a) {
                          final c = colorFromHex(a.colorHex);
                          final picked = actNameCtrl.text.trim() == a.name;
                          return InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () => setModalState(() {
                              actNameCtrl.text = a.name;
                              colorHex = a.colorHex;
                              iconKey = VisualIcons.resolve(
                                iconKey: a.iconKey,
                                fallbackText: a.name,
                                defaultKey: 'flame',
                              ).key;
                              if (noteCtrl.text.trim().isEmpty) {
                                noteCtrl.text =
                                    'Cùng mình thực hiện "${a.name}" hôm nay để giữ Streak nhé! 🔥';
                              }
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: picked
                                    ? c
                                    : c.withValues(alpha: isDark ? 0.16 : 0.10),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: picked ? c : c.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                a.name,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: picked ? Colors.white : c,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                    ],

                    Text(
                      'Gợi ý nhanh:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _kQuickNudgePresets.map((p) {
                        final c = colorFromHex(p.color);
                        final picked = actNameCtrl.text.trim() == p.name;
                        return InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => setModalState(() {
                            actNameCtrl.text = p.name;
                            colorHex = p.color;
                            iconKey = p.icon;
                            noteCtrl.text = p.prompt;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: picked
                                  ? c
                                  : (isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: picked
                                    ? c
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                              ),
                            ),
                            child: Text(
                              p.name,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: picked ? Colors.white : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: actNameCtrl,
                      maxLength: 30,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Tên hoạt động gợi ý *',
                        hintText: 'VD: Chạy bộ 20 phút, Đọc sách...',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteCtrl,
                      maxLength: 300,
                      minLines: 2,
                      maxLines: 4,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Lời nhắn cổ vũ',
                        hintText: 'VD: Cùng nhau giữ chuỗi kỷ luật mỗi ngày nhé!',
                      ),
                    ),
                    const SizedBox(height: 10),
                    ColorPickerRow(
                      selectedHex: colorHex,
                      label: 'Màu hoạt động gợi ý:',
                      onChanged: (hex) => setModalState(() => colorHex = hex),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: sending || actNameCtrl.text.trim().isEmpty
                          ? null
                          : () async {
                              setModalState(() => sending = true);
                              HapticFeedback.mediumImpact();
                              final actName = actNameCtrl.text.trim();
                              final msgText = noteCtrl.text.trim().isNotEmpty
                                  ? noteCtrl.text.trim()
                                  : 'Gợi ý bạn cùng thực hiện "$actName" hôm nay nhé!';
                              try {
                                await widget.onSendFriendMessage(
                                  toUid: toUid,
                                  toName: toName,
                                  toUsername: toUsername,
                                  type: FriendMessageType.activityNudge,
                                  title: 'Gợi ý hoạt động: $actName',
                                  content: msgText,
                                  suggestedActivityName: actName,
                                  suggestedActivityColor: colorHex,
                                  suggestedActivityIcon: iconKey,
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => sending = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        sending ? 'Đang gửi...' : 'Gửi gợi ý hoạt động',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // 3. NHÓM THỬ THÁCH KỶ LUẬT (ACCOUNTABILITY SQUAD)
  // ===========================================================================

  void _openCreateDisciplineGroupSheet(List<FriendshipModel> acceptedFriends) {
    FocusManager.instance.primaryFocus?.unfocus();
    final titleCtrl = TextEditingController();
    final actCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String colorHex = '#10B981';
    String iconKey = 'run';
    int targetDays = 30;
    final selectedFriendUids = <String, String>{};
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final accent = colorFromHex(colorHex);
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.90,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form gửi thư/gợi ý/tạo nhóm với vài lựa chọn cố định)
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
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        VisualIconBadge(
                          preset: VisualIcons.resolve(
                            iconKey: iconKey,
                            defaultKey: 'run',
                          ),
                          size: 38,
                          overrideColor: accent,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tạo Nhóm Thử thách Kỷ luật',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Cùng bạn bè check-in mỗi ngày & giữ chuỗi Streak',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey,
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

                    // Mẫu thử thách nhanh
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _kSquadTemplates.map((t) {
                        final c = colorFromHex(t.color);
                        final picked = titleCtrl.text.trim() == t.title;
                        return InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => setModalState(() {
                            titleCtrl.text = t.title;
                            actCtrl.text = t.act;
                            colorHex = t.color;
                            iconKey = t.icon;
                            targetDays = t.days;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: picked
                                  ? c
                                  : (isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: picked
                                    ? c
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                              ),
                            ),
                            child: Text(
                              t.title,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: picked ? Colors.white : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: titleCtrl,
                      maxLength: 60,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Tên nhóm thử thách *',
                        hintText: 'VD: Team Chạy bộ 30 ngày',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: actCtrl,
                      maxLength: 30,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Thói quen / Hoạt động chung *',
                        hintText: 'VD: Chạy bộ 20 phút, Đọc sách...',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descCtrl,
                      maxLength: 200,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Mô tả quy định nhóm (tùy chọn)',
                        hintText: 'VD: Check-in trước 22h mỗi ngày!',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Chọn mục tiêu số ngày
                    Text(
                      'Mục tiêu thử thách ($targetDays ngày):',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [7, 14, 21, 30, 60, 100].map((d) {
                        final picked = targetDays == d;
                        return InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => setModalState(() => targetDays = d),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: picked
                                  ? accent
                                  : (isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: picked
                                    ? accent
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                              ),
                            ),
                            child: Text(
                              '$d ngày',
                              style: AppTheme.monoStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: picked ? Colors.white : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    // Mời bạn bè tham gia (đối phương cần chấp nhận mới vào nhóm)
                    if (acceptedFriends.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Mời bạn bè tham gia (${selectedFriendUids.length} đã chọn · cần chấp nhận):',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: acceptedFriends.map((f) {
                          final uid = f.otherUid(widget.currentUid);
                          final name = f.otherName(widget.currentUid);
                          final picked = selectedFriendUids.containsKey(uid);
                          return InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () => setModalState(() {
                              if (picked) {
                                selectedFriendUids.remove(uid);
                              } else {
                                selectedFriendUids[uid] = name;
                              }
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: picked
                                    ? AppTheme.primaryDeep
                                    : (isDark
                                        ? AppTheme.darkSubtleSurface
                                        : AppTheme.lightSubtleSurface),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: picked
                                      ? AppTheme.primaryDeep
                                      : (isDark
                                          ? AppTheme.darkBorder
                                          : AppTheme.lightBorder),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    picked
                                        ? Icons.check_circle_rounded
                                        : Icons.person_add_alt_1_rounded,
                                    size: 14,
                                    color: picked
                                        ? Colors.white
                                        : AppTheme.primaryDeep,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: picked ? Colors.white : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    VisualIconPicker(
                      selectedKey: iconKey,
                      onSelected: (p) => setModalState(() => iconKey = p.key),
                    ),
                    const SizedBox(height: 12),
                    ColorPickerRow(
                      selectedHex: colorHex,
                      label: 'Màu sắc nhóm:',
                      onChanged: (hex) => setModalState(() => colorHex = hex),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: saving ||
                              titleCtrl.text.trim().isEmpty ||
                              actCtrl.text.trim().isEmpty
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              HapticFeedback.mediumImpact();
                              try {
                                await widget.onCreateDisciplineGroup?.call(
                                  title: titleCtrl.text.trim(),
                                  activityName: actCtrl.text.trim(),
                                  description: descCtrl.text.trim(),
                                  colorHex: colorHex,
                                  iconKey: iconKey,
                                  targetDays: targetDays,
                                  invitedMembers: selectedFriendUids,
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => saving = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.groups_rounded, color: Colors.white),
                      label: Text(
                        saving ? 'Đang tạo...' : 'Khởi tạo Nhóm Thử thách',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openDisciplineProofUploadSheet(DisciplineGroupModel group) {
    FocusManager.instance.primaryFocus?.unfocus();
    final todayIso = AppDateUtils.todayIso();
    final existingProof = group.proofOf(widget.currentUid, todayIso);
    final accent = colorFromHex(group.colorHex);
    final noteCtrl = TextEditingController(text: existingProof?.note ?? '');
    final mediaItems = <NoteMediaAttachment>[
      if (existingProof != null) ...existingProof.mediaItems,
    ];
    final stagedBytes = <String, Uint8List>{};
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.86,
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              // unslop-anything-ignore unvirtualized-list (form gửi thư/gợi ý/tạo nhóm với vài lựa chọn cố định)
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
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(alpha: 0.14),
                          ),
                          child: Icon(
                            Icons.verified_outlined,
                            color: accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Minh chứng hoàn thành hôm nay',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${group.title} · ${AppDateUtils.formatVn(todayIso)} (tùy chọn)',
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
                    const SizedBox(height: 12),
                    MediaAttachmentPickerBar(
                      items: mediaItems,
                      stagedBytes: stagedBytes,
                      existingLoader: widget.loadSharedMediaBytes,
                      onChanged: () => setModalState(() {}),
                      label: 'Ảnh / Video minh chứng (tùy chọn)',
                      maxItems: 4,
                      maxBytesPerFile: kMaxSharedMediaBytes,
                      idPrefix: 'proof',
                      accent: accent,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteCtrl,
                      maxLength: 200,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú minh chứng (tùy chọn)',
                        hintText: 'VD: Đã chạy xong 5km lúc 6h30 sáng!',
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: saving ||
                              (mediaItems.isEmpty &&
                                  noteCtrl.text.trim().isEmpty)
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              HapticFeedback.mediumImpact();
                              try {
                                await widget.onSaveDisciplineCheckInProof?.call(
                                  group: group,
                                  mediaItems:
                                      List<NoteMediaAttachment>.from(mediaItems),
                                  mediaBytesToSave:
                                      Map<String, Uint8List>.from(stagedBytes),
                                  note: noteCtrl.text.trim(),
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => saving = false);
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(
                        Icons.cloud_upload_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        saving ? 'Đang tải minh chứng...' : 'Lưu minh chứng',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Khi bấm vào từng thành viên trong Nhóm Kỷ luật:
  /// hiện đầy đủ lịch sử ngày giờ hoàn thành, chuỗi liên tiếp & minh chứng Ảnh/Video!
  void _openDisciplineMemberHistorySheet(
    DisciplineGroupModel group,
    String memberUid,
  ) {
    FocusManager.instance.primaryFocus?.unfocus();
    final name = group.displayNameOf(memberUid);
    final isMe = memberUid == widget.currentUid;
    final accent = colorFromHex(group.colorHex);
    final datesDesc = group.memberSortedCheckInDatesDesc(memberUid);
    final currentStreak = group.memberCurrentStreak(memberUid);
    final bestStreak = group.memberBestStreak(memberUid);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.88,
          ),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 21,
                      backgroundColor: accent.withValues(alpha: 0.16),
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'T',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMe ? '$name (Bạn)' : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${datesDesc.length}/${group.targetDays} ngày · 🔥 $currentStreak liên tiếp · Kỷ lục $bestStreak ngày',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.monoStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: accent,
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
              ),
              const Divider(height: 1),
              Flexible(
                child: datesDesc.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 34,
                          horizontal: 24,
                        ),
                        child: Text(
                          '$name chưa check-in ngày nào trong nhóm "${group.title}".',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: datesDesc.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final dayIso = datesDesc[idx];
                          final proof = group.proofOf(memberUid, dayIso);
                          final streakAtDay =
                              group.memberStreakAtDate(memberUid, dayIso);
                          final completedLabel = proof?.completedAt != null
                              ? AppDateUtils.formatDateTimeVn(
                                  proof!.completedAt!,
                                )
                              : AppDateUtils.formatVn(dayIso);

                          return Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.30),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: AppTheme.accentEmerald,
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        completedLabel,
                                        style: AppTheme.monoStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.accentWarm
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.local_fire_department_rounded,
                                            size: 12,
                                            color: AppTheme.accentWarm,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            'Liên tiếp $streakAtDay ngày',
                                            style: AppTheme.monoStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.accentWarm,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if ((proof?.note ?? '').isNotEmpty) ...[
                                  const SizedBox(height: 7),
                                  Text(
                                    proof!.note!,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                if (proof != null && proof.hasMedia) ...[
                                  const SizedBox(height: 10),
                                  MediaAttachmentViewerSection(
                                    mediaItems: proof.mediaItems,
                                    loader: widget.loadSharedMediaBytes,
                                    titlePrefix: 'MINH CHỨNG',
                                    fallbackTitle: '$name · $completedLabel',
                                  ),
                                ] else ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Đã hoàn thành Check-in (không kèm ảnh/video minh chứng)',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.grey.shade500,
                                    ),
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
        );
      },
    );
  }

  void _openInviteFriendsToGroupSheet(
    DisciplineGroupModel group,
    List<FriendshipModel> acceptedFriends,
  ) {
    FocusManager.instance.primaryFocus?.unfocus();
    final invitable = acceptedFriends
        .where((f) => !group.memberUids.contains(f.otherUid(widget.currentUid)))
        .toList();
    final localInvited = Set<String>.from(group.invitedUids);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          gradient: AppTheme.streakDuoGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mời bạn bè vào nhóm',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${group.title} · Bạn bè cần chấp nhận để vào nhóm',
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
                ),
                const Divider(height: 1),
                Flexible(
                  child: invitable.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 32,
                            horizontal: 24,
                          ),
                          child: Text(
                            acceptedFriends.isEmpty
                                ? 'Bạn chưa có bạn bè nào để mời. Hãy kết bạn bằng @username trước nhé!'
                                : 'Tất cả bạn bè của bạn đều đã tham gia nhóm "${group.title}" rồi!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: invitable.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final f = invitable[i];
                            final fUid = f.otherUid(widget.currentUid);
                            final fName = f.otherName(widget.currentUid);
                            final fUser = f.otherUsername(widget.currentUid);
                            final isPending = localInvited.contains(fUid);

                            return Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppTheme.primaryBrand
                                        .withValues(alpha: 0.16),
                                    child: Text(
                                      fName[0].toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryDeep,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (fUser != null)
                                          Text(
                                            '@$fUser',
                                            style: AppTheme.monoStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.primaryDeep,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (isPending)
                                    OutlinedButton.icon(
                                      onPressed: () async {
                                        setModalState(
                                          () => localInvited.remove(fUid),
                                        );
                                        await widget
                                            .onCancelDisciplineGroupInvite
                                            ?.call(
                                          groupId: group.id,
                                          friendUid: fUid,
                                          friendName: fName,
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppTheme.accentWarm,
                                        side: BorderSide(
                                          color: AppTheme.accentWarm
                                              .withValues(alpha: 0.55),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 15,
                                      ),
                                      label: const Text(
                                        'Đang chờ · Hủy',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    )
                                  else
                                    FilledButton.icon(
                                      onPressed: () async {
                                        setModalState(
                                          () => localInvited.add(fUid),
                                        );
                                        await widget
                                            .onAddMemberToDisciplineGroup
                                            ?.call(
                                          groupId: group.id,
                                          friendUid: fUid,
                                          friendName: fName,
                                        );
                                      },
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            AppTheme.accentLavender,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(11),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.person_add_alt_1_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                      label: const Text(
                                        'Gửi lời mời',
                                        style: TextStyle(
                                          fontSize: 11.5,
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
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDisciplineGroupDetail(
    DisciplineGroupModel group,
    List<FriendshipModel> acceptedFriends,
  ) {
    FocusManager.instance.primaryFocus?.unfocus();
    final todayIso = AppDateUtils.todayIso();
    final accent = colorFromHex(group.colorHex);
    final isCreator = group.creatorUid == widget.currentUid;
    final localMyCheckIns = List<String>.from(
      group.memberCheckIns[widget.currentUid] ?? const <String>[],
    );
    final localInvitedUids = List<String>.from(group.invitedUids);
    final todayProof = group.proofOf(widget.currentUid, todayIso);
    final createdDateText = group.createdAt != null
        ? AppDateUtils.formatVn(AppDateUtils.toIsoDate(group.createdAt!))
        : null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final localCheckedToday = localMyCheckIns.contains(todayIso);
          final liveCheckIns = <String, List<String>>{
            ...group.memberCheckIns,
            widget.currentUid: List<String>.from(localMyCheckIns),
          };
          final liveGroup = DisciplineGroupModel(
            id: group.id,
            title: group.title,
            activityName: group.activityName,
            description: group.description,
            colorHex: group.colorHex,
            iconKey: group.iconKey,
            targetDays: group.targetDays,
            creatorUid: group.creatorUid,
            creatorName: group.creatorName,
            memberUids: group.memberUids,
            memberNames: group.memberNames,
            invitedUids: List<String>.from(localInvitedUids),
            invitedNames: group.invitedNames,
            memberCheckIns: liveCheckIns,
            memberProofs: group.memberProofs,
            createdAt: group.createdAt,
            updatedAt: group.updatedAt,
          );

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
            ),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      VisualIconBadge(
                        preset: VisualIcons.resolve(
                          iconKey: group.iconKey,
                          fallbackText: group.activityName,
                          defaultKey: 'run',
                        ),
                        size: 40,
                        overrideColor: accent,
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${group.activityName} · Mục tiêu ${group.targetDays} ngày · ${group.memberUids.length} thành viên',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            if (createdDateText != null)
                              Text(
                                'Ngày tạo nhóm: $createdDateText · Trưởng nhóm: ${group.creatorName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.monoStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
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
                ),
                const Divider(height: 1),
                Flexible(
                  // unslop-anything-ignore unvirtualized-list (popup chi tiết nhóm kỷ luật giới hạn thành viên nhỏ)
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if ((group.description ?? '').isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: accent.withValues(
                                alpha: isDark ? 0.14 : 0.08,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              group.description!,
                              style: const TextStyle(fontSize: 13, height: 1.4),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        FilledButton.icon(
                          onPressed: () async {
                            HapticFeedback.lightImpact();
                            final prevGroup = liveGroup;
                            setModalState(() {
                              if (localMyCheckIns.contains(todayIso)) {
                                localMyCheckIns.remove(todayIso);
                              } else {
                                localMyCheckIns.add(todayIso);
                              }
                            });
                            await widget.onToggleDisciplineGroupCheckIn
                                ?.call(prevGroup);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: localCheckedToday
                                ? AppTheme.accentEmerald
                                : accent,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          icon: Icon(
                            localCheckedToday
                                ? Icons.check_circle_rounded
                                : Icons.add_task_rounded,
                            color: Colors.white,
                          ),
                          label: Text(
                            localCheckedToday
                                ? 'Đã Check-in hoàn thành hôm nay'
                                : '+1 Check-in hoàn thành hôm nay',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Nút Tải minh chứng Ảnh/Video (TÙY CHỌN — chỉ hiện khi đã Check-in hôm nay)
                        if (localCheckedToday &&
                            widget.onSaveDisciplineCheckInProof != null) ...[
                          const SizedBox(height: 9),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _openDisciplineProofUploadSheet(liveGroup);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: accent,
                              side: BorderSide(
                                color: accent.withValues(alpha: 0.45),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.add_a_photo_outlined,
                              size: 18,
                            ),
                            label: Text(
                              todayProof != null && todayProof.hasMedia
                                  ? 'Đã gửi ${todayProof.mediaItems.length} minh chứng hôm nay · Cập nhật'
                                  : 'Tải minh chứng Ảnh / Video (tùy chọn)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'THÀNH VIÊN (${liveGroup.todayCheckedInCount(todayIso)}/${liveGroup.memberUids.length}) · CHẠM ĐỂ XEM MINH CHỨNG',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        for (final memberUid in liveGroup.memberUids) ...[
                          Builder(
                            builder: (_) {
                              final name = liveGroup.displayNameOf(memberUid);
                              final doneToday =
                                  liveGroup.hasCheckedInOn(memberUid, todayIso);
                              final daysDone =
                                  liveGroup.memberCheckInCount(memberUid);
                              final streak =
                                  liveGroup.memberCurrentStreak(memberUid);
                              final hasProofToday =
                                  liveGroup.hasProofMediaOn(memberUid, todayIso);
                              final isMe = memberUid == widget.currentUid;
                              return InkWell(
                                borderRadius: BorderRadius.circular(15),
                                onTap: () => _openDisciplineMemberHistorySheet(
                                  liveGroup,
                                  memberUid,
                                ),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: doneToday
                                        ? AppTheme.accentEmerald.withValues(
                                            alpha: isDark ? 0.14 : 0.08,
                                          )
                                        : (isDark
                                            ? AppTheme.darkSubtleSurface
                                            : AppTheme.lightSubtleSurface),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: doneToday
                                          ? AppTheme.accentEmerald
                                              .withValues(alpha: 0.4)
                                          : (isDark
                                              ? AppTheme.darkBorder
                                              : AppTheme.lightBorder),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        doneToday
                                            ? Icons.check_circle_rounded
                                            : Icons.radio_button_unchecked,
                                        color: doneToday
                                            ? AppTheme.accentEmerald
                                            : Colors.grey.shade400,
                                        size: 21,
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    isMe ? '$name (Bạn)' : name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                                if (hasProofToday) ...[
                                                  const SizedBox(width: 6),
                                                  Icon(
                                                    Icons.verified_rounded,
                                                    size: 14,
                                                    color: accent,
                                                  ),
                                                ],
                                              ],
                                            ),
                                            Text(
                                              '$daysDone/${group.targetDays} ngày · 🔥 $streak ngày liên tiếp',
                                              style: AppTheme.monoStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!isMe && !doneToday)
                                        TextButton.icon(
                                          onPressed: () async {
                                            await widget.onSendFriendMessage(
                                              toUid: memberUid,
                                              toName: name,
                                              type: FriendMessageType
                                                  .activityNudge,
                                              title:
                                                  'Gợi ý check-in từ nhóm "${group.title}"',
                                              content:
                                                  'Hôm nay bạn chưa check-in "${group.activityName}" trong nhóm "${group.title}" — cố lên giữ chuỗi cùng cả nhóm nhé! 🔥',
                                              suggestedActivityName:
                                                  group.activityName,
                                              suggestedActivityColor:
                                                  group.colorHex,
                                              suggestedActivityIcon:
                                                  group.iconKey,
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                          icon: const Icon(
                                            Icons.local_fire_department_outlined,
                                            size: 15,
                                          ),
                                          label: const Text(
                                            'Cổ vũ',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: Colors.grey.shade400,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                        if (liveGroup.invitedUids.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            'ĐANG CHỜ CHẤP NHẬN LỜI MỜI (${liveGroup.invitedUids.length}) · CHẠM × ĐỂ HỦY',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                              color: AppTheme.accentWarm,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: liveGroup.invitedUids.map((u) {
                              final invName = liveGroup.invitedDisplayNameOf(u);
                              return Container(
                                padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentWarm.withValues(
                                    alpha: isDark ? 0.16 : 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: AppTheme.accentWarm
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.hourglass_top_rounded,
                                      size: 12.5,
                                      color: AppTheme.accentWarm,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      invName,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.accentWarm,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(99),
                                      onTap: () async {
                                        setModalState(
                                          () => localInvitedUids.remove(u),
                                        );
                                        await widget
                                            .onCancelDisciplineGroupInvite
                                            ?.call(
                                          groupId: group.id,
                                          friendUid: u,
                                          friendName: invName,
                                        );
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.all(2),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 14,
                                          color: AppTheme.accentWarm,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 14),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _openInviteFriendsToGroupSheet(
                                  liveGroup,
                                  acceptedFriends,
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.accentLavender,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(
                                Icons.person_add_alt_1_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Mời bạn bè',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                if (isCreator) {
                                  await widget.onDeleteDisciplineGroup
                                      ?.call(group.id);
                                } else {
                                  await widget.onLeaveDisciplineGroup
                                      ?.call(group);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.accentCoral,
                                side: BorderSide(
                                  color: AppTheme.accentCoral
                                      .withValues(alpha: 0.45),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: Icon(
                                isCreator
                                    ? Icons.delete_outline_rounded
                                    : Icons.exit_to_app_rounded,
                                size: 17,
                              ),
                              label: Text(
                                isCreator ? 'Giải tán nhóm' : 'Rời nhóm',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: FilledButton.styleFrom(
                                backgroundColor: isDark
                                    ? const Color(0xFF1F3040)
                                    : const Color(0xFFE2EFF7),
                                foregroundColor: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Đóng',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  /// Kho lưu trữ Thư & Gợi ý Bạn bè.
  void _openArchivedFriendMessagesSheet(List<FriendMessageModel> archived) {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(ctx).size.height * 0.56,
            maxHeight: MediaQuery.of(ctx).size.height * 0.80,
          ),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppTheme.amberGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.archive_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Thư & Gợi ý đã lưu trữ (${archived.length})',
                        style: const TextStyle(
                          fontSize: 15.5,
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
              ),
              const Divider(height: 1),
              Flexible(
                child: archived.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 34,
                          horizontal: 24,
                        ),
                        child: Text(
                          'Chưa có thư hoặc gợi ý bạn bè nào trong kho lưu trữ.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: archived.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final msg = archived[i];
                          final isIncoming =
                              msg.isIncomingFor(widget.currentUid);
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.pop(ctx);
                              _openFriendMessageDetail(msg);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.accentWarm
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    msg.isActivityNudge
                                        ? Icons.local_fire_department_rounded
                                        : Icons.drafts_rounded,
                                    color: AppTheme.accentWarm,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          msg.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          isIncoming
                                              ? 'Từ ${msg.fromName}'
                                              : 'Tới ${msg.toName}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      await widget.onArchiveFriendMessage
                                          ?.call(msg.id, false);
                                    },
                                    child: const Text(
                                      'Khôi phục',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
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
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // 4. XEM CHI TIẾT THƯ BẠN BÈ (BẢO VỆ NIÊM PHONG THƯ HẸN NGÀY + MEDIA + LƯU TRỮ)
  // ===========================================================================

  void _openFriendMessageDetail(FriendMessageModel msg) {
    final isIncoming = msg.isIncomingFor(widget.currentUid);
    final isArchived = msg.isArchivedFor(widget.currentUid);

    // Nếu là Thư Hẹn Ngày CHƯA TỚI NGÀY -> TUYỆT ĐỐI KHÔNG lộ nội dung hay ảnh/video!
    if (isIncoming && msg.isScheduled && !msg.isDelivered()) {
      showDetailInfoSheet(
        context,
        minHeightFactor: 0.56,
        headerTitle: 'Thư Hẹn Ngày đang niêm phong',
        headerIcon: Icons.mail_lock_rounded,
        accent: AppTheme.accentLavender,
        badgeText: 'Còn ${msg.daysUntilDelivery()} ngày nữa mới mở khóa',
        mainTitle: msg.title,
        metaRows: [
          (
            icon: Icons.person_outline_rounded,
            label: 'Người gửi',
            value:
                '${msg.fromName}${msg.fromUsername != null ? ' (@${msg.fromUsername})' : ''}',
            valueColor: AppTheme.primaryDeep,
          ),
          (
            icon: Icons.event_available_rounded,
            label: 'Ngày mở thư',
            value: AppDateUtils.formatVn(msg.deliverDate!),
            valueColor: AppTheme.accentLavender,
          ),
        ],
        bodySectionTitle: 'TRẠNG THÁI BỨC THƯ',
        bodyText:
            'Nội dung bức thư này được ${msg.fromName} hẹn mở vào ngày ${AppDateUtils.formatVn(msg.deliverDate!)}. Hãy quay lại đúng ngày đó để mở đọc trọn vẹn nhé!',
      );
      return;
    }

    if (isIncoming && !msg.isRead) {
      widget.onMarkFriendMessageRead(msg.id);
    }
    final accent = msg.isActivityNudge
        ? colorFromHex(msg.suggestedActivityColor ?? '#10B981')
        : (msg.isScheduled ? AppTheme.accentLavender : AppTheme.accentPink);

    showDetailInfoSheet(
      context,
      minHeightFactor: 0.56,
      headerTitle: msg.isActivityNudge
          ? 'Gợi ý Hoạt động từ Bạn bè'
          : (msg.isScheduled ? 'Thư Hẹn Ngày từ Bạn bè' : 'Thư từ Bạn bè'),
      headerIcon: msg.isActivityNudge
          ? Icons.local_fire_department_rounded
          : (msg.isScheduled ? Icons.drafts_rounded : Icons.mail_rounded),
      accent: accent,
      badgeText: isIncoming
          ? 'Từ ${msg.fromName}${msg.fromUsername != null ? ' (@${msg.fromUsername})' : ''}${isArchived ? ' · Đã lưu trữ' : ''}'
          : 'Đã gửi tới ${msg.toName}${msg.toUsername != null ? ' (@${msg.toUsername})' : ''}${isArchived ? ' · Đã lưu trữ' : ''}',
      mainTitle: msg.title,
      metaRows: [
        if (msg.isScheduled)
          (
            icon: Icons.event_available_rounded,
            label: 'Ngày hẹn mở thư',
            value: AppDateUtils.formatVn(msg.deliverDate!),
            valueColor: AppTheme.accentLavender,
          ),
        if ((msg.suggestedActivityName ?? '').isNotEmpty)
          (
            icon: Icons.bolt_rounded,
            label: 'Hoạt động gợi ý',
            value: msg.suggestedActivityName!,
            valueColor: accent,
          ),
        if (msg.createdAt != null)
          (
            icon: Icons.schedule_rounded,
            label: 'Thời gian gửi',
            value: AppDateUtils.formatDateTimeVn(msg.createdAt!),
            valueColor: null,
          ),
      ],
      bodySectionTitle: 'NỘI DUNG',
      bodyText: msg.content,
      extraBodyWidget: msg.hasMedia
          ? MediaAttachmentViewerSection(
              mediaItems: msg.mediaItems,
              loader: widget.loadSharedMediaBytes,
              titlePrefix: 'TRONG THƯ',
              fallbackTitle: msg.title,
            )
          : null,
      extraActionsBuilder: (sheetCtx) => [
        if (isIncoming &&
            msg.isActivityNudge &&
            (msg.suggestedActivityName ?? '').isNotEmpty)
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(sheetCtx);
              await widget.onAdoptSuggestedActivity(
                name: msg.suggestedActivityName!,
                colorHex: msg.suggestedActivityColor ?? '#10B981',
                iconKey: msg.suggestedActivityIcon,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: const Icon(Icons.add_task_rounded,
                size: 17, color: Colors.white),
            label: const Text(
              'Thêm vào Hoạt động',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        if (isIncoming)
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(sheetCtx);
              _openSendLetterSheet(
                toUid: msg.fromUid,
                toName: msg.fromName,
                toUsername: msg.fromUsername,
                initialTitle: 'Trả lời: ${msg.title}',
              );
            },
            icon: const Icon(Icons.reply_rounded, size: 17),
            label: const Text(
              'Trả lời',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        if (widget.onArchiveFriendMessage != null)
          OutlinedButton.icon(
            onPressed: () async {
              Navigator.pop(sheetCtx);
              await widget.onArchiveFriendMessage?.call(msg.id, !isArchived);
            },
            icon: Icon(
              isArchived ? Icons.unarchive_rounded : Icons.archive_outlined,
              size: 17,
            ),
            label: Text(
              isArchived ? 'Khôi phục' : 'Lưu trữ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentWarm,
              side: BorderSide(
                color: AppTheme.accentWarm.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(sheetCtx);
            widget.onDeleteFriendMessage(msg.id);
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.accentCoral,
            side: BorderSide(color: AppTheme.accentCoral.withValues(alpha: 0.4)),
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

  Future<void> _confirmUnfriend(FriendshipModel f) async {
    final friendName = f.otherName(widget.currentUid);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Hủy kết bạn?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Bạn muốn hủy kết bạn với "$friendName"? Sau này hai bạn vẫn có thể kết bạn lại bằng username.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCoral),
            child: const Text(
              'Hủy kết bạn',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.onRemoveFriendship(f.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todayIso = AppDateUtils.todayIso();

    final acceptedFriends =
        widget.friendships.where((f) => f.isAccepted).toList();
    final incomingRequests = widget.friendships
        .where((f) => f.isIncomingFor(widget.currentUid))
        .toList();
    final outgoingRequests = widget.friendships
        .where((f) => f.isOutgoingFor(widget.currentUid))
        .toList();

    final activeMessages = widget.friendMessages
        .where((m) => !m.isArchivedFor(widget.currentUid))
        .toList();
    final archivedMessages = widget.friendMessages
        .where((m) => m.isArchivedFor(widget.currentUid))
        .toList();
    final incomingMessages = activeMessages
        .where((m) => m.isIncomingFor(widget.currentUid))
        .toList();
    final sentMessages = activeMessages
        .where((m) => !m.isIncomingFor(widget.currentUid))
        .toList();
    final unreadMsgCount = incomingMessages
        .where((m) => m.isDelivered() && !m.isRead)
        .length;
    final visibleMessages = _showSentMessages ? sentMessages : incomingMessages;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          sliver: SliverList.list(
            children: [
        // =====================================================================
        // 1. KẾT BẠN THEO @USERNAME
        // =====================================================================
        StaggeredFadeSlide(
          index: 0,
          child: DepthCard(
            accentGlow: AppTheme.primaryBrand,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: AppTheme.brandButtonGradient,
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bạn bè LifeLog',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          Text(
                            '${acceptedFriends.length} bạn bè · ${widget.disciplineGroups.length} nhóm kỷ luật',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if ((widget.currentUsername ?? '').isNotEmpty)
                      InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: '@${widget.currentUsername}'),
                          );
                          XpCelebrationOverlay.show(
                            context,
                            message:
                                'Đã sao chép @${widget.currentUsername} để gửi bạn bè',
                            accent: AppTheme.primaryDeep,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBrand.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '@${widget.currentUsername}',
                            style: AppTheme.monoStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppTheme.babyBlueMid
                                  : AppTheme.primaryDeep,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        maxLength: 30,
                        autocorrect: false,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _searchFriend(),
                        decoration: const InputDecoration(
                          prefixIcon:
                              Icon(Icons.alternate_email_rounded, size: 19),
                          hintText: 'Nhập username bạn bè để kết bạn...',
                          counterText: '',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      onTap: _searching ? null : _searchFriend,
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          gradient: AppTheme.brandButtonGradient,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        alignment: Alignment.center,
                        child: _searching
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Tìm',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                if (_searchStatus != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _searchStatus!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentWarm,
                    ),
                  ),
                ],
                if (_foundUser != null) ...[
                  const SizedBox(height: 10),
                  _buildFoundUserCard(_foundUser!, isDark),
                ],
              ],
            ),
          ),
        ),

        // =====================================================================
        // 2. LỜI MỜI KẾT BẠN (ĐẾN & ĐÃ GỬI)
        // =====================================================================
        if (incomingRequests.isNotEmpty || outgoingRequests.isNotEmpty) ...[
          const SizedBox(height: 14),
          StaggeredFadeSlide(
            index: 1,
            child: DepthCard(
              accentGlow: AppTheme.accentWarm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.group_add_rounded,
                        color: AppTheme.accentWarm,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Lời mời kết bạn (${incomingRequests.length + outgoingRequests.length})',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final req in incomingRequests) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: AppTheme.accentWarm.withValues(
                          alpha: isDark ? 0.14 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.accentWarm.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor:
                                AppTheme.accentWarm.withValues(alpha: 0.2),
                            child: Text(
                              req.otherName(widget.currentUid)[0].toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.accentWarm,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  req.otherName(widget.currentUid),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (req.otherUsername(widget.currentUid) != null)
                                  Text(
                                    '@${req.otherUsername(widget.currentUid)} muốn kết bạn',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          FilledButton(
                            onPressed: () =>
                                widget.onAcceptFriendRequest(req.id),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accentEmerald,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            child: const Text(
                              'Đồng ý',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          IconButton(
                            onPressed: () => widget.onRemoveFriendship(req.id),
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close_rounded, size: 19),
                          ),
                        ],
                      ),
                    ),
                  ],
                  for (final out in outgoingRequests)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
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
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Đã gửi lời mời tới ${out.otherName(widget.currentUid)}${out.otherUsername(widget.currentUid) != null ? ' (@${out.otherUsername(widget.currentUid)})' : ''}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => widget.onRemoveFriendship(out.id),
                            child: const Text(
                              'Hủy',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.accentCoral,
                                fontWeight: FontWeight.w700,
                              ),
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
        const SizedBox(height: 14),

        // =====================================================================
        // 3. THỬ THÁCH NHÓM KỶ LUẬT (ACCOUNTABILITY SQUADS)
        // =====================================================================
        StaggeredFadeSlide(
          index: 2,
          child: DepthCard(
            accentGlow: AppTheme.streakDuoOrange,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppTheme.streakDuoGradient,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Thử thách Nhóm Kỷ luật',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            widget.invitedDisciplineGroups.isNotEmpty
                                ? '${widget.disciplineGroups.length} nhóm · ${widget.invitedDisciplineGroups.length} lời mời chờ'
                                : '${widget.disciplineGroups.length} nhóm',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  widget.invitedDisciplineGroups.isNotEmpty
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                              color: widget.invitedDisciplineGroups.isNotEmpty
                                  ? AppTheme.accentWarm
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    BouncyTap(
                      onTap: () =>
                          _openCreateDisciplineGroupSheet(acceptedFriends),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppTheme.streakDuoGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded,
                                size: 15, color: Colors.white),
                            SizedBox(width: 3),
                            Text(
                              'Tạo nhóm',
                              style: TextStyle(
                                fontSize: 11.5,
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

                if (widget.invitedDisciplineGroups.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppTheme.accentWarm.withValues(
                        alpha: isDark ? 0.14 : 0.08,
                      ),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: AppTheme.accentWarm.withValues(alpha: 0.40),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.mark_email_unread_rounded,
                              size: 16,
                              color: AppTheme.accentWarm,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Lời mời tham gia nhóm (${widget.invitedDisciplineGroups.length})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.accentWarm,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final inv in widget.invitedDisciplineGroups) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 7),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkCardSurface
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: colorFromHex(inv.colorHex)
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    VisualIconBadge(
                                      preset: VisualIcons.resolve(
                                        iconKey: inv.iconKey,
                                        fallbackText: inv.activityName,
                                        defaultKey: 'run',
                                      ),
                                      size: 34,
                                      overrideColor: colorFromHex(inv.colorHex),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            inv.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            '${inv.activityName} · ${inv.targetDays} ngày · Mời bởi ${inv.creatorName}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () {
                                          HapticFeedback.mediumImpact();
                                          widget.onAcceptDisciplineGroupInvite
                                              ?.call(inv);
                                        },
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              AppTheme.accentEmerald,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(11),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.check_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          'Chấp nhận',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          HapticFeedback.selectionClick();
                                          widget.onDeclineDisciplineGroupInvite
                                              ?.call(inv.id);
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppTheme.accentCoral,
                                          side: BorderSide(
                                            color: AppTheme.accentCoral
                                                .withValues(alpha: 0.45),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(11),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 15,
                                        ),
                                        label: const Text(
                                          'Từ chối',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                if (widget.disciplineGroups.isEmpty &&
                    widget.invitedDisciplineGroups.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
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
                      'Tạo nhóm nhỏ cùng bạn bè (VD: Chạy bộ 30 ngày, Đọc sách mỗi tối...) để giữ chuỗi Streak và đồng hành không bỏ cuộc!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  )
                else if (widget.disciplineGroups.isNotEmpty) ...[
                  ListView.builder(
                    primary: false,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: (!_expandGroups &&
                            widget.disciplineGroups.length >
                                _kGroupsPreviewLimit)
                        ? _kGroupsPreviewLimit
                        : widget.disciplineGroups.length,
                    itemBuilder: (ctx, idx) {
                      final g = widget.disciplineGroups[idx];
                      final accent = colorFromHex(g.colorHex);
                      final doneToday =
                          g.hasCheckedInOn(widget.currentUid, todayIso);
                      final myStreak =
                          g.memberCurrentStreak(widget.currentUid);
                      final todayCount = g.todayCheckedInCount(todayIso);
                      final ratio = g.todayProgress(todayIso);

                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () =>
                            _openDisciplineGroupDetail(g, acceptedFriends),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 9),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                accent.withValues(alpha: isDark ? 0.16 : 0.09),
                                isDark
                                    ? AppTheme.darkSubtleSurface
                                    : Colors.white,
                              ],
                            ),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.36),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  VisualIconBadge(
                                    preset: VisualIcons.resolve(
                                      iconKey: g.iconKey,
                                      fallbackText: g.activityName,
                                      defaultKey: 'run',
                                    ),
                                    size: 38,
                                    overrideColor: accent,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          g.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          '${g.activityName} · ${g.memberUids.length} TV · 🔥 $myStreak ngày',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                        if (g.createdAt != null)
                                          Text(
                                            'Tạo ngày ${AppDateUtils.formatVn(AppDateUtils.toIsoDate(g.createdAt!))}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.monoStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: accent,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  FilledButton(
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      widget.onToggleDisciplineGroupCheckIn
                                          ?.call(g);
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: doneToday
                                          ? AppTheme.accentEmerald
                                          : accent,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 8,
                                      ),
                                      minimumSize: Size.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                    ),
                                    child: Text(
                                      doneToday ? '✓ Đã xong' : '+1 Hôm nay',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 9),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 5.5,
                                        backgroundColor:
                                            accent.withValues(alpha: 0.16),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$todayCount/${g.memberUids.length} hôm nay',
                                    style: AppTheme.monoStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 9),
                              Wrap(
                                spacing: 7,
                                runSpacing: 6,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => _openInviteFriendsToGroupSheet(
                                      g,
                                      acceptedFriends,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 5.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.accentLavender
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppTheme.accentLavender
                                              .withValues(alpha: 0.32),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.person_add_alt_1_rounded,
                                            size: 13.5,
                                            color: AppTheme.accentLavender,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Mời bạn bè',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.accentLavender,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (doneToday &&
                                      widget.onSaveDisciplineCheckInProof !=
                                          null)
                                    InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () =>
                                          _openDisciplineProofUploadSheet(g),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 5.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color:
                                                accent.withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              g.hasProofMediaOn(
                                                widget.currentUid,
                                                todayIso,
                                              )
                                                  ? Icons.verified_rounded
                                                  : Icons.add_a_photo_outlined,
                                              size: 13.5,
                                              color: accent,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              g.hasProofMediaOn(
                                                widget.currentUid,
                                                todayIso,
                                              )
                                                  ? 'Đã tải minh chứng'
                                                  : 'Tải minh chứng',
                                              style: TextStyle(
                                                fontSize: 11,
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
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  if (widget.disciplineGroups.length > _kGroupsPreviewLimit)
                    _buildSectionExpandButton(
                      expanded: _expandGroups,
                      hiddenCount: widget.disciplineGroups.length -
                          _kGroupsPreviewLimit,
                      unitLabel: 'nhóm',
                      accent: AppTheme.aquaSplashDeep,
                      isDark: isDark,
                      onTap: () =>
                          setState(() => _expandGroups = !_expandGroups),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // 4. DANH SÁCH BẠN BÈ (GỬI THƯ & GỢI Ý HOẠT ĐỘNG)
        // =====================================================================
        StaggeredFadeSlide(
          index: 3,
          child: DepthCard(
            accentGlow: AppTheme.accentEmerald,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppTheme.emeraldGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.people_alt_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Danh sách bạn bè (${acceptedFriends.length})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (acceptedFriends.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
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
                      'Chưa có bạn bè nào. Hãy nhập @username của bạn bè ở ô tìm kiếm phía trên để kết nối, gửi thư và gợi ý hoạt động cùng nhau!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  )
                else ...[
                  ListView.builder(
                    primary: false,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: (!_expandFriends &&
                            acceptedFriends.length > _kFriendsPreviewLimit)
                        ? _kFriendsPreviewLimit
                        : acceptedFriends.length,
                    itemBuilder: (ctx, idx) {
                      final f = acceptedFriends[idx];
                      final fUid = f.otherUid(widget.currentUid);
                      final profile = widget.publicProfiles
                          .cast<PublicProfileModel?>()
                          .firstWhere(
                            (p) => p?.uid == fUid,
                            orElse: () => null,
                          );
                      final fName = (profile?.displayName ?? '').trim().isNotEmpty
                          ? profile!.displayName
                          : f.otherName(widget.currentUid);
                      final fUser = (profile?.username ?? '').trim().isNotEmpty
                          ? profile!.username
                          : f.otherUsername(widget.currentUid);
                      final fLevel = profile?.level ?? 1;
                      final fStreak = profile?.currentStreak ?? 0;
                      final tier = RankTierVisual.forLevel(fLevel);
                      final darkCard = isDark || tier.usesDarkLuxurySurface;
                      final titleColor =
                          darkCard ? Colors.white : const Color(0xFF0F172A);
                      final handleColor =
                          darkCard ? tier.accentLightText : tier.accentColor;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          // unslop-anything-ignore slop-gradient (khung bạn bè theo cấp bậc: nền nhung tím cho Huyền thoại)
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? tier.darkSurfaceColors
                                : tier.lightSurfaceColors,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: tier.tierNumber >= 2
                                ? tier.accentColor.withValues(
                                    alpha: tier.isLegendary ? 0.85 : 0.55,
                                  )
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder),
                            width: tier.isLegendary
                                ? 2.2
                                : (tier.tierNumber >= 4 ? 1.8 : 1.3),
                          ),
                          boxShadow: tier.auraIntensity >= 0.45
                              ? [
                                  // unslop-anything-ignore glow-shadow (hào quang viền theo cấp bậc của bạn bè)
                                  BoxShadow(
                                    color: tier.auraColors.first.withValues(
                                      alpha: tier.isLegendary ? 0.30 : 0.16,
                                    ),
                                    blurRadius: tier.isLegendary ? 14 : 9,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _buildTierAvatar(
                                  displayName: fName,
                                  profile: profile,
                                  tier: tier,
                                  isDark: darkCard,
                                  radius: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        fName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: titleColor,
                                        ),
                                      ),
                                      if (fUser != null)
                                        Text(
                                          '@$fUser',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTheme.monoStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: handleColor,
                                          ),
                                        ),
                                      const SizedBox(height: 5),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7.5,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: tier.usesDarkLuxurySurface
                                                  ? Colors.white
                                                      .withValues(alpha: 0.14)
                                                  : tier.accentColor.withValues(
                                                      alpha:
                                                          isDark ? 0.22 : 0.12,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                              border: Border.all(
                                                color:
                                                    tier.usesDarkLuxurySurface
                                                        ? tier.accentLightText
                                                            .withValues(
                                                              alpha: 0.42,
                                                            )
                                                        : tier.accentColor
                                                            .withValues(
                                                              alpha: 0.28,
                                                            ),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  tier.badgeIcon,
                                                  size: 11,
                                                  color: handleColor,
                                                ),
                                                const SizedBox(width: 3),
                                                Text(
                                                  'LV.$fLevel · ${tier.title}',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    color: handleColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7.5,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: fStreak > 0
                                                  ? AppTheme.streakDuoGradient
                                                  : null,
                                              color: fStreak > 0
                                                  ? null
                                                  : (darkCard
                                                      ? Colors.white.withValues(
                                                          alpha: 0.10,
                                                        )
                                                      : Colors.grey.shade200),
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons
                                                      .local_fire_department_rounded,
                                                  size: 11.5,
                                                  color: fStreak > 0
                                                      ? Colors.white
                                                      : Colors.grey.shade500,
                                                ),
                                                const SizedBox(width: 2.5),
                                                Text(
                                                  '$fStreak ngày',
                                                  style: AppTheme.monoStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    color: fStreak > 0
                                                        ? Colors.white
                                                        : (darkCard
                                                            ? Colors.white70
                                                            : Colors
                                                                .grey.shade600),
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
                                IconButton(
                                  onPressed: () => _confirmUnfriend(f),
                                  tooltip: 'Hủy kết bạn',
                                  icon: Icon(
                                    Icons.person_remove_outlined,
                                    size: 19,
                                    color: tier.usesDarkLuxurySurface
                                        ? Colors.white70
                                        : Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _openSendLetterSheet(
                                      toUid: fUid,
                                      toName: fName,
                                      toUsername: fUser,
                                    ),
                                    icon: Icon(
                                      Icons.mail_outline_rounded,
                                      size: 16,
                                      color: tier.usesDarkLuxurySurface
                                          ? const Color(0xFFF5D0FE)
                                          : AppTheme.accentPink,
                                    ),
                                    label: Text(
                                      'Gửi thư',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: tier.usesDarkLuxurySurface
                                            ? Colors.white
                                            : null,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: tier.usesDarkLuxurySurface
                                          ? BorderSide(
                                              color: Colors.white
                                                  .withValues(alpha: 0.32),
                                            )
                                          : null,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 9,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () =>
                                        _openSendActivityNudgeSheet(
                                      toUid: fUid,
                                      toName: fName,
                                      toUsername: fUser,
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.accentEmerald,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 9,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      'Gợi ý hoạt động',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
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
                      );
                    },
                  ),
                  if (acceptedFriends.length > _kFriendsPreviewLimit)
                    _buildSectionExpandButton(
                      expanded: _expandFriends,
                      hiddenCount:
                          acceptedFriends.length - _kFriendsPreviewLimit,
                      unitLabel: 'bạn bè',
                      accent: AppTheme.accentEmerald,
                      isDark: isDark,
                      onTap: () =>
                          setState(() => _expandFriends = !_expandFriends),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // =====================================================================
        // 4B. ĐỀ XUẤT KẾT BẠN (GỢI Ý NGƯỜI DÙNG LIFELOG CHƯA KẾT BẠN)
        // =====================================================================
        Builder(
          builder: (ctx) {
            final connectedUids = <String>{
              widget.currentUid,
              for (final fs in widget.friendships)
                fs.otherUid(widget.currentUid),
            };
            final suggestions = widget.publicProfiles
                .where((p) => !connectedUids.contains(p.uid))
                .take(10)
                .toList();
            if (suggestions.isEmpty) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: StaggeredFadeSlide(
                index: 4,
                child: DepthCard(
                  accentGlow: AppTheme.aquaSplashDeep,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: AppTheme.aquaSplashGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person_add_alt_1_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Đề xuất kết bạn (${suggestions.length})',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Những người bạn đang rèn kỷ luật trên LifeLog',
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
                      const SizedBox(height: 12),
                      ListView.builder(
                        primary: false,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: (!_expandSuggestions &&
                                suggestions.length > _kSuggestionsPreviewLimit)
                            ? _kSuggestionsPreviewLimit
                            : suggestions.length,
                        itemBuilder: (ctx, idx) {
                          final p = suggestions[idx];
                          final tier = RankTierVisual.forLevel(p.level);
                          final sending =
                              _sendingSuggestionUids.contains(p.uid);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: tier.tierNumber >= 2
                                    ? tier.accentColor.withValues(alpha: 0.40)
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                                width: tier.isLegendary ? 1.7 : 1.1,
                              ),
                            ),
                            child: Row(
                              children: [
                                _buildTierAvatar(
                                  displayName: p.displayName,
                                  profile: p,
                                  tier: tier,
                                  isDark: isDark,
                                  radius: 19,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          if ((p.username ?? '').isNotEmpty)
                                            Flexible(
                                              child: Text(
                                                '@${p.username}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTheme.monoStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: tier.accentColor,
                                                ),
                                              ),
                                            ),
                                          if ((p.username ?? '').isNotEmpty)
                                            const SizedBox(width: 6),
                                          Icon(
                                            Icons.local_fire_department_rounded,
                                            size: 12,
                                            color: p.currentStreak > 0
                                                ? AppTheme.streakDuoRedOrange
                                                : Colors.grey.shade400,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            '${p.currentStreak} ngày',
                                            style: AppTheme.monoStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: p.currentStreak > 0
                                                  ? AppTheme.streakDuoRedOrange
                                                  : Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  onPressed: sending
                                      ? null
                                      : () async {
                                          setState(() => _sendingSuggestionUids
                                              .add(p.uid));
                                          try {
                                            await widget.onSendFriendRequest(p);
                                          } finally {
                                            if (mounted) {
                                              setState(() =>
                                                  _sendingSuggestionUids
                                                      .remove(p.uid));
                                            }
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.aquaSplashDeep,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                  ),
                                  icon: Icon(
                                    sending
                                        ? Icons.hourglass_top_rounded
                                        : Icons.person_add_rounded,
                                    size: 14.5,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    sending ? 'Đang gửi' : 'Kết bạn',
                                    style: const TextStyle(
                                      fontSize: 11.5,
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
                      if (suggestions.length > _kSuggestionsPreviewLimit)
                        _buildSectionExpandButton(
                          expanded: _expandSuggestions,
                          hiddenCount:
                              suggestions.length - _kSuggestionsPreviewLimit,
                          unitLabel: 'gợi ý',
                          accent: AppTheme.primaryDeep,
                          isDark: isDark,
                          onTap: () => setState(
                            () => _expandSuggestions = !_expandSuggestions,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        // =====================================================================
        // 5. THƯ & GỢI Ý TỪ BẠN BÈ (TICK ĐÃ XEM / LƯU TRỮ / XÓA / PHONG BÌ HẸN NGÀY)
        // =====================================================================
        StaggeredFadeSlide(
          index: 4,
          child: DepthCard(
            accentGlow: AppTheme.accentPink,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppTheme.pinkGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.forum_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Thư & Gợi ý bạn bè',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            unreadMsgCount > 0
                                ? '$unreadMsgCount tin mới chưa đọc'
                                : '${incomingMessages.length} nhận · ${sentMessages.length} đã gửi',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: unreadMsgCount > 0
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: unreadMsgCount > 0
                                  ? AppTheme.accentPink
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          _openArchivedFriendMessagesSheet(archivedMessages),
                      tooltip: 'Thư & gợi ý đã lưu trữ',
                      visualDensity: VisualDensity.compact,
                      icon: Badge(
                        isLabelVisible: archivedMessages.isNotEmpty,
                        label: Text('${archivedMessages.length}'),
                        child: const Icon(Icons.archive_outlined, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _FriendsPill(
                      label: 'Đã nhận (${incomingMessages.length})',
                      active: !_showSentMessages,
                      color: AppTheme.accentPink,
                      onTap: () => setState(() => _showSentMessages = false),
                    ),
                    const SizedBox(width: 7),
                    _FriendsPill(
                      label: 'Đã gửi (${sentMessages.length})',
                      active: _showSentMessages,
                      color: AppTheme.primaryDeep,
                      onTap: () => setState(() => _showSentMessages = true),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (visibleMessages.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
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
                      _showSentMessages
                          ? 'Bạn chưa gửi thư hay gợi ý hoạt động nào cho bạn bè.'
                          : 'Chưa có thư hoặc gợi ý hoạt động mới từ bạn bè.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: visibleMessages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final msg = visibleMessages[i];
                        final isIncoming = msg.isIncomingFor(widget.currentUid);
                        final isLockedFuture =
                            isIncoming && msg.isScheduled && !msg.isDelivered();
                        final unread =
                            isIncoming && !isLockedFuture && !msg.isRead;
                        final accent = msg.isActivityNudge
                            ? colorFromHex(
                                msg.suggestedActivityColor ?? '#10B981',
                              )
                            : (msg.isScheduled
                                ? AppTheme.accentLavender
                                : AppTheme.accentPink);

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openFriendMessageDetail(msg),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: unread
                                  ? accent.withValues(
                                      alpha: isDark ? 0.16 : 0.08,
                                    )
                                  : (isDark
                                      ? AppTheme.darkSubtleSurface
                                      : AppTheme.lightSubtleSurface),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: unread || isLockedFuture
                                    ? accent.withValues(alpha: 0.45)
                                    : (isDark
                                        ? AppTheme.darkBorder
                                        : AppTheme.lightBorder),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent.withValues(alpha: 0.14),
                                  ),
                                  child: Icon(
                                    isLockedFuture
                                        ? Icons.lock_clock_rounded
                                        : (msg.isActivityNudge
                                            ? Icons
                                                .local_fire_department_rounded
                                            : (unread
                                                ? Icons
                                                    .mark_email_unread_rounded
                                                : Icons.drafts_rounded)),
                                    color: accent,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        msg.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: unread
                                              ? FontWeight.w800
                                              : FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isLockedFuture
                                            ? 'Thư hẹn ngày từ ${msg.fromName} · Mở ${AppDateUtils.formatVn(msg.deliverDate!)} (còn ${msg.daysUntilDelivery()} ngày)'
                                            : (isIncoming
                                                ? 'Từ ${msg.fromName} · ${msg.content}'
                                                : (msg.isScheduled
                                                    ? 'Tới ${msg.toName} · Hẹn mở ${AppDateUtils.formatVn(msg.deliverDate!)}'
                                                    : 'Tới ${msg.toName} · ${msg.content}')),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: isLockedFuture
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                          color: isLockedFuture
                                              ? AppTheme.accentLavender
                                              : Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (unread)
                                  IconButton(
                                    onPressed: () =>
                                        widget.onMarkFriendMessageRead(msg.id),
                                    tooltip: 'Đánh dấu đã xem',
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.done_rounded,
                                      size: 18,
                                      color: accent,
                                    ),
                                  ),
                                if (!isLockedFuture)
                                  IconButton(
                                    onPressed: () =>
                                        widget.onDeleteFriendMessage(msg.id),
                                    tooltip: 'Xóa',
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: Colors.grey.shade500,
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

        if (widget.onSendMessageToAdmins != null) ...[
          const SizedBox(height: 14),
          StaggeredFadeSlide(
            index: 5,
            child: DepthCard(
              accentGlow: const Color(0xFFDC2626),
              borderColor:
                  const Color(0xFFDC2626).withValues(alpha: isDark ? 0.35 : 0.28),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFDC2626), Color(0xFFEA580C)],
                      ),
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
                        const Text(
                          'Liên hệ đội ngũ Admin',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'Gửi góp ý, báo lỗi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => showSendToAdminSheet(
                      context,
                      onSendMessageToAdmins: widget.onSendMessageToAdmins!,
                      mySentMessages: widget.mySentAdminMessages,
                      loadSharedMediaBytes: widget.loadSharedMediaBytes,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.mail_outline_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Gửi thư Admin',
                      style: TextStyle(
                        fontSize: 11.5,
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
          ),
        ),
      ],
    );
  }

  Widget _buildFoundUserCard(PublicProfileModel user, bool isDark) {
    final isSelf = user.uid == widget.currentUid;
    final existingRel = widget.friendships
        .where((f) => f.otherUid(widget.currentUid) == user.uid)
        .firstOrNull;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryBrand.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryBrand.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: AppTheme.primaryDeep.withValues(alpha: 0.16),
            child: Text(
              user.displayName[0].toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDeep,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${user.handleLabel} · LV.${user.level} · 🔥 ${user.currentStreak}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.monoStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryDeep,
                  ),
                ),
              ],
            ),
          ),
          if (isSelf)
            const Text(
              'Bạn',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.grey,
              ),
            )
          else if (existingRel != null)
            Text(
              existingRel.isAccepted ? 'Đã kết bạn' : 'Đang chờ',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: existingRel.isAccepted
                    ? AppTheme.accentEmerald
                    : AppTheme.accentWarm,
              ),
            )
          else
            FilledButton.icon(
              onPressed: _sendingReq
                  ? null
                  : () => _sendRequestToFoundUser(user),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryDeep,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(
                Icons.person_add_rounded,
                size: 15,
                color: Colors.white,
              ),
              label: Text(
                _sendingReq ? '...' : 'Kết bạn',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeChoiceChip extends StatelessWidget {
  const _ModeChoiceChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? color
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : color.withValues(alpha: 0.08)),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: active ? color : color.withValues(alpha: 0.30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: active ? Colors.white : color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendsPill extends StatelessWidget {
  const _FriendsPill({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color color;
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
                  : color.withValues(alpha: 0.08)),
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
