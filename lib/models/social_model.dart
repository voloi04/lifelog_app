import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';
import 'permanent_note_model.dart';

/// Email duy nhất nắm quyền **Admin của Admin** (`super_admin`) toàn hệ thống.
const String kSuperAdminEmail = '17vovanloi@gmail.com';

bool isSuperAdminEmail(String? email) =>
    (email ?? '').trim().toLowerCase() == kSuperAdminEmail;

/// Hệ thống 3 cấp phân quyền tài khoản trong LifeLog:
/// 1) `superAdmin` (Admin của Admin — duy nhất `17vovanloi@gmail.com`): cấp & gỡ quyền mọi Admin khác.
/// 2) `admin` (Quản trị viên): mở trang Admin, gửi Thông báo Hệ thống đỏ, cấp quyền Admin cho Thành viên, KHÔNG thể gỡ lẫn nhau.
/// 3) `user` (Thành viên thường): không hiện trang Admin.
enum UserRole {
  superAdmin(
    'super_admin',
    'Admin của Admin',
    'Tối cao',
    Color(0xFFD97706),
    Icons.workspace_premium_rounded,
  ),
  admin(
    'admin',
    'Quản trị viên (Admin)',
    'Admin',
    Color(0xFFDC2626),
    Icons.admin_panel_settings_rounded,
  ),
  user(
    'user',
    'Thành viên',
    'Thành viên',
    Color(0xFF0284C7),
    Icons.person_rounded,
  );

  const UserRole(
    this.firestoreValue,
    this.label,
    this.shortLabel,
    this.color,
    this.icon,
  );

  final String firestoreValue;
  final String label;
  final String shortLabel;
  final Color color;
  final IconData icon;

  bool get isAdmin => this == UserRole.superAdmin || this == UserRole.admin;
  bool get isSuperAdmin => this == UserRole.superAdmin;

  static UserRole fromFirestore(String? raw, {String? email}) {
    if (isSuperAdminEmail(email)) return UserRole.superAdmin;
    for (final r in UserRole.values) {
      if (r.firestoreValue == raw) {
        // Không bao giờ cho email khác mang vai trò superAdmin
        if (r == UserRole.superAdmin) return UserRole.admin;
        return r;
      }
    }
    return UserRole.user;
  }

  /// Quy tắc cấp quyền Admin: Super Admin hoặc Admin có thể nâng Thành viên lên Admin.
  static bool canGrantAdmin({
    required UserRole actorRole,
    required UserRole targetRole,
  }) =>
      actorRole.isAdmin && targetRole == UserRole.user;

  /// Quy tắc gỡ quyền Admin: CHỈ duy nhất Super Admin (`17vovanloi@gmail.com`)
  /// mới có quyền gỡ Admin khác xuống Thành viên. Các Admin khác tuyệt đối không thể gỡ lẫn nhau.
  static bool canRevokeAdmin({
    required UserRole actorRole,
    required UserRole targetRole,
    String? targetEmail,
  }) =>
      actorRole.isSuperAdmin &&
      targetRole == UserRole.admin &&
      !isSuperAdminEmail(targetEmail);
}

/// Bản ghi tài khoản hiển thị trong Trang Quản trị (`user_roles/{uid}`).
class ManagedAccountModel {
  const ManagedAccountModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.username,
    required this.role,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? username;
  final UserRole role;
  final DateTime? updatedAt;

  UserRole get effectiveRole =>
      isSuperAdminEmail(email) ? UserRole.superAdmin : role;

  factory ManagedAccountModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final email = (data['email'] as String? ?? '').trim();
    return ManagedAccountModel(
      uid: doc.id,
      email: email,
      displayName: (data['displayName'] as String? ?? 'LifeLog User').trim(),
      username: (data['username'] as String?)?.trim(),
      role: UserRole.fromFirestore(data['role'] as String?, email: email),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Hồ sơ công khai tối giản dùng để tìm kiếm bạn bè theo `@username`
/// (tuyệt đối KHÔNG chứa email, ngày sinh hay dữ liệu nhật ký riêng tư).
class PublicProfileModel {
  const PublicProfileModel({
    required this.uid,
    required this.displayName,
    this.username,
    this.avatarBytes,
    this.avatarBase64,
    this.photoUrl,
    this.level = 1,
    this.rankTitle = 'Tân binh Khởi hành',
    this.currentStreak = 0,
    this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String? username;
  final Uint8List? avatarBytes;
  final String? avatarBase64;
  final String? photoUrl;
  final int level;
  final String rankTitle;
  final int currentStreak;
  final DateTime? updatedAt;

  String get handleLabel =>
      (username ?? '').trim().isNotEmpty ? '@${username!.trim()}' : displayName;

  factory PublicProfileModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawBlob = data['avatarBlob'];
    final Uint8List? blobBytes =
        rawBlob is Blob && rawBlob.bytes.isNotEmpty ? rawBlob.bytes : null;
    return PublicProfileModel(
      uid: doc.id,
      displayName: (data['displayName'] as String? ?? 'LifeLog User').trim(),
      username: (data['username'] as String?)?.trim(),
      avatarBytes: blobBytes,
      avatarBase64: (data['avatarBase64'] as String?)?.trim(),
      photoUrl: (data['photoUrl'] as String?)?.trim(),
      level: (data['level'] as num?)?.toInt() ?? 1,
      rankTitle:
          (data['rankTitle'] as String? ?? 'Tân binh Khởi hành').trim(),
      currentStreak: (data['currentStreak'] as num?)?.toInt() ?? 0,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Quan hệ kết bạn giữa 2 người dùng (`friendships/{uidA_uidB}`).
class FriendshipModel {
  const FriendshipModel({
    required this.id,
    required this.users,
    required this.requesterUid,
    required this.requesterName,
    this.requesterUsername,
    required this.recipientUid,
    required this.recipientName,
    this.recipientUsername,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final List<String> users;
  final String requesterUid;
  final String requesterName;
  final String? requesterUsername;
  final String recipientUid;
  final String recipientName;
  final String? recipientUsername;
  final String status; // 'pending' | 'accepted'
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isAccepted => status == 'accepted';
  bool get isPending => status == 'pending';

  bool isIncomingFor(String myUid) => isPending && recipientUid == myUid;
  bool isOutgoingFor(String myUid) => isPending && requesterUid == myUid;

  String otherUid(String myUid) =>
      requesterUid == myUid ? recipientUid : requesterUid;

  String otherName(String myUid) {
    final raw = requesterUid == myUid ? recipientName : requesterName;
    return raw.trim().isNotEmpty ? raw.trim() : 'Bạn bè LifeLog';
  }

  String? otherUsername(String myUid) {
    final raw = requesterUid == myUid ? recipientUsername : requesterUsername;
    return (raw ?? '').trim().isEmpty ? null : raw!.trim();
  }

  /// Khóa cặp định danh duy nhất không phụ thuộc thứ tự gửi lời mời.
  static String pairId(String uidA, String uidB) {
    final list = [uidA.trim(), uidB.trim()]..sort();
    return '${list[0]}_${list[1]}';
  }

  factory FriendshipModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawUsers = data['users'];
    final usersList = rawUsers is List
        ? rawUsers.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    return FriendshipModel(
      id: doc.id,
      users: usersList,
      requesterUid: (data['requesterUid'] as String? ?? '').trim(),
      requesterName: (data['requesterName'] as String? ?? '').trim(),
      requesterUsername: (data['requesterUsername'] as String?)?.trim(),
      recipientUid: (data['recipientUid'] as String? ?? '').trim(),
      recipientName: (data['recipientName'] as String? ?? '').trim(),
      recipientUsername: (data['recipientUsername'] as String?)?.trim(),
      status: (data['status'] as String? ?? 'pending').trim(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Phân loại thông điệp gửi giữa bạn bè:
/// - `letter`: Thư / lời nhắn cá nhân (gửi ngay HOẶC hẹn ngày mở thư)
/// - `activityNudge`: Gợi ý bạn bè thêm 1 hoạt động cụ thể
enum FriendMessageType {
  letter('letter', 'Thư bạn bè'),
  activityNudge('activity_nudge', 'Gợi ý hoạt động');

  const FriendMessageType(this.firestoreValue, this.label);

  final String firestoreValue;
  final String label;

  static FriendMessageType fromFirestore(String? raw) {
    for (final t in FriendMessageType.values) {
      if (t.firestoreValue == raw) return t;
    }
    return FriendMessageType.letter;
  }
}

/// Thư gửi bạn bè (hỗ trợ cả **Thư Hẹn Ngày** niêm phong tới ngày mở)
/// & Lời nhắc / Gợi ý hoạt động (`friend_messages/{id}`).
class FriendMessageModel {
  const FriendMessageModel({
    required this.id,
    required this.fromUid,
    required this.fromName,
    this.fromUsername,
    required this.toUid,
    required this.toName,
    this.toUsername,
    required this.participants,
    required this.type,
    required this.title,
    required this.content,
    this.deliverDate,
    this.suggestedActivityName,
    this.suggestedActivityColor,
    this.suggestedActivityIcon,
    this.mediaItems = const <NoteMediaAttachment>[],
    this.archivedByUids = const <String>[],
    this.deletedByUids = const <String>[],
    this.isRead = false,
    this.createdAt,
  });

  final String id;
  final String fromUid;
  final String fromName;
  final String? fromUsername;
  final String toUid;
  final String toName;
  final String? toUsername;
  final List<String> participants;
  final FriendMessageType type;
  final String title;
  final String content;
  final String? deliverDate; // null = gửi ngay; "YYYY-MM-DD" = thư hẹn ngày
  final String? suggestedActivityName;
  final String? suggestedActivityColor;
  final String? suggestedActivityIcon;
  final List<NoteMediaAttachment> mediaItems;
  final List<String> archivedByUids;
  final List<String> deletedByUids;
  final bool isRead;
  final DateTime? createdAt;

  bool get isActivityNudge => type == FriendMessageType.activityNudge;
  bool get isScheduled => (deliverDate ?? '').trim().isNotEmpty;
  bool get hasMedia => mediaItems.isNotEmpty;
  int get imageCount => mediaItems.where((m) => m.isImage).length;
  int get videoCount => mediaItems.where((m) => m.isVideo).length;
  bool isIncomingFor(String myUid) => toUid == myUid;
  bool isArchivedFor(String myUid) => archivedByUids.contains(myUid);
  bool isDeletedFor(String myUid) => deletedByUids.contains(myUid);

  /// Thư không hẹn ngày luôn mở ngay; thư hẹn ngày chỉ mở khi tới/qua `deliverDate`.
  bool isDelivered([DateTime? now]) {
    if (!isScheduled) return true;
    final ref = now ?? DateTime.now();
    final todayIso = AppDateUtils.toIsoDate(ref);
    return todayIso.compareTo(deliverDate!.trim()) >= 0;
  }

  /// Số ngày còn lại trước khi mở thư hẹn ngày (0 nếu đã tới ngày).
  int daysUntilDelivery([DateTime? now]) {
    if (!isScheduled) return 0;
    final ref = now ?? DateTime.now();
    final todayOnly = DateTime(ref.year, ref.month, ref.day);
    final target = AppDateUtils.parseIsoDate(deliverDate!.trim());
    final diff = target.difference(todayOnly).inDays;
    return diff > 0 ? diff : 0;
  }

  factory FriendMessageModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawPart = data['participants'];
    final parts = rawPart is List
        ? rawPart.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    final rawArchived = data['archivedByUids'];
    final archivedBy = rawArchived is List
        ? rawArchived
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];
    final rawDeleted = data['deletedByUids'];
    final deletedBy = rawDeleted is List
        ? rawDeleted
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];
    final parsedMedia = <NoteMediaAttachment>[];
    final rawMedia = data['mediaItems'];
    if (rawMedia is List) {
      for (final m in rawMedia) {
        if (m is Map) {
          final item =
              NoteMediaAttachment.fromMap(Map<String, dynamic>.from(m));
          if (item.id.isNotEmpty) parsedMedia.add(item);
        }
      }
    }
    final rawDeliver = (data['deliverDate'] as String? ?? '').trim();
    return FriendMessageModel(
      id: doc.id,
      fromUid: (data['fromUid'] as String? ?? '').trim(),
      fromName: (data['fromName'] as String? ?? 'Bạn bè').trim(),
      fromUsername: (data['fromUsername'] as String?)?.trim(),
      toUid: (data['toUid'] as String? ?? '').trim(),
      toName: (data['toName'] as String? ?? 'Bạn bè').trim(),
      toUsername: (data['toUsername'] as String?)?.trim(),
      participants: parts,
      type: FriendMessageType.fromFirestore(data['type'] as String?),
      title: (data['title'] as String? ?? '').trim(),
      content: (data['content'] as String? ?? '').trim(),
      deliverDate: rawDeliver.isEmpty ? null : rawDeliver,
      suggestedActivityName:
          (data['suggestedActivityName'] as String?)?.trim(),
      suggestedActivityColor:
          (data['suggestedActivityColor'] as String?)?.trim(),
      suggestedActivityIcon:
          (data['suggestedActivityIcon'] as String?)?.trim(),
      mediaItems: parsedMedia,
      archivedByUids: archivedBy,
      deletedByUids: deletedBy,
      isRead: data['isRead'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Dữ liệu chi tiết cho 1 ngày check-in trong Nhóm Thử thách Kỷ luật:
/// lưu giờ hoàn thành & tùy chọn Ảnh/Video minh chứng + ghi chú.
class DisciplineCheckInEntry {
  const DisciplineCheckInEntry({
    required this.dateIso,
    this.completedAt,
    this.mediaItems = const <NoteMediaAttachment>[],
    this.note,
  });

  final String dateIso;
  final DateTime? completedAt;
  final List<NoteMediaAttachment> mediaItems;
  final String? note;

  bool get hasMedia => mediaItems.isNotEmpty;

  factory DisciplineCheckInEntry.fromMap(
    String dateIso,
    Map<String, dynamic> map,
  ) {
    final parsedMedia = <NoteMediaAttachment>[];
    final rawMedia = map['mediaItems'];
    if (rawMedia is List) {
      for (final m in rawMedia) {
        if (m is Map) {
          final item =
              NoteMediaAttachment.fromMap(Map<String, dynamic>.from(m));
          if (item.id.isNotEmpty) parsedMedia.add(item);
        }
      }
    }
    final rawTs = map['completedAt'];
    DateTime? completedAt;
    if (rawTs is Timestamp) {
      completedAt = rawTs.toDate();
    } else if (rawTs is String && rawTs.isNotEmpty) {
      completedAt = DateTime.tryParse(rawTs);
    }
    final cleanNote = (map['note'] as String?)?.trim();
    return DisciplineCheckInEntry(
      dateIso: dateIso,
      completedAt: completedAt,
      mediaItems: parsedMedia,
      note: (cleanNote == null || cleanNote.isEmpty) ? null : cleanNote,
    );
  }
}

/// Nhóm Thử thách Kỷ luật nhỏ (Accountability Squad — `discipline_groups/{id}`):
/// Cùng bạn bè rèn luyện 1 thói quen/mục tiêu chung, check-in `+1` mỗi ngày,
/// tùy chọn tải ảnh/video minh chứng & giữ chuỗi streak.
class DisciplineGroupModel {
  const DisciplineGroupModel({
    required this.id,
    required this.title,
    required this.activityName,
    this.description,
    required this.colorHex,
    this.iconKey,
    this.targetDays = 30,
    required this.creatorUid,
    required this.creatorName,
    required this.memberUids,
    required this.memberNames,
    required this.memberCheckIns,
    this.invitedUids = const <String>[],
    this.invitedNames = const <String, String>{},
    this.memberProofs =
        const <String, Map<String, DisciplineCheckInEntry>>{},
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String activityName;
  final String? description;
  final String colorHex;
  final String? iconKey;
  final int targetDays;
  final String creatorUid;
  final String creatorName;
  final List<String> memberUids;
  final Map<String, String> memberNames;
  final Map<String, List<String>> memberCheckIns;
  final List<String> invitedUids;
  final Map<String, String> invitedNames;
  final Map<String, Map<String, DisciplineCheckInEntry>> memberProofs;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String displayNameOf(String uid) =>
      (memberNames[uid] ?? '').trim().isNotEmpty
          ? memberNames[uid]!.trim()
          : 'Thành viên';

  String invitedDisplayNameOf(String uid) =>
      (invitedNames[uid] ?? '').trim().isNotEmpty
          ? invitedNames[uid]!.trim()
          : 'Bạn bè';

  bool isMember(String uid) => memberUids.contains(uid);
  bool isInvited(String uid) =>
      invitedUids.contains(uid) && !memberUids.contains(uid);

  bool hasCheckedInOn(String uid, String dateIso) {
    final dates = memberCheckIns[uid] ?? const <String>[];
    return dates.contains(dateIso);
  }

  DisciplineCheckInEntry? proofOf(String uid, String dateIso) =>
      memberProofs[uid]?[dateIso];

  bool hasProofMediaOn(String uid, String dateIso) =>
      proofOf(uid, dateIso)?.hasMedia ?? false;

  int memberCheckInCount(String uid) =>
      (memberCheckIns[uid] ?? const <String>[]).toSet().length;

  List<String> memberSortedCheckInDatesDesc(String uid) {
    final list = (memberCheckIns[uid] ?? const <String>[]).toSet().toList();
    list.sort((a, b) => b.compareTo(a));
    return list;
  }

  /// Tính chuỗi liên tiếp tính tới đúng ngày `dateIso` (ví dụ: ngày thứ 4 liên tiếp).
  int memberStreakAtDate(String uid, String dateIso) {
    final dateSet = (memberCheckIns[uid] ?? const <String>[]).toSet();
    if (!dateSet.contains(dateIso)) return 0;
    var cursor = AppDateUtils.parseIsoDate(dateIso);
    int streak = 0;
    while (dateSet.contains(AppDateUtils.toIsoDate(cursor))) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Tính chuỗi ngày liên tiếp (streak) hiện tại của 1 thành viên trong nhóm thử thách.
  int memberCurrentStreak(String uid, [DateTime? now]) {
    final dateSet = (memberCheckIns[uid] ?? const <String>[]).toSet();
    if (dateSet.isEmpty) return 0;
    final ref = now ?? DateTime.now();
    var cursor = DateTime(ref.year, ref.month, ref.day);
    if (!dateSet.contains(AppDateUtils.toIsoDate(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (dateSet.contains(AppDateUtils.toIsoDate(cursor))) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Kỷ lục chuỗi ngày liên tiếp dài nhất của thành viên trong nhóm.
  int memberBestStreak(String uid) {
    final sorted = (memberCheckIns[uid] ?? const <String>[]).toSet().toList()
      ..sort();
    if (sorted.isEmpty) return 0;
    int best = 1;
    int cur = 1;
    for (int i = 1; i < sorted.length; i++) {
      final prev = AppDateUtils.parseIsoDate(sorted[i - 1]);
      final curr = AppDateUtils.parseIsoDate(sorted[i]);
      if (curr.difference(prev).inDays == 1) {
        cur += 1;
        if (cur > best) best = cur;
      } else {
        cur = 1;
      }
    }
    return best;
  }

  int todayCheckedInCount([String? todayIso]) {
    final today = todayIso ?? AppDateUtils.todayIso();
    return memberUids.where((u) => hasCheckedInOn(u, today)).length;
  }

  double todayProgress([String? todayIso]) {
    if (memberUids.isEmpty) return 0.0;
    return todayCheckedInCount(todayIso) / memberUids.length;
  }

  factory DisciplineGroupModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawMembers = data['memberUids'];
    final members = rawMembers is List
        ? rawMembers.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final namesMap = <String, String>{};
    final rawNames = data['memberNames'];
    if (rawNames is Map) {
      rawNames.forEach((k, v) {
        namesMap[k.toString()] = v.toString();
      });
    }

    final checkInsMap = <String, List<String>>{};
    final rawChecks = data['memberCheckIns'];
    if (rawChecks is Map) {
      rawChecks.forEach((k, v) {
        if (v is List) {
          checkInsMap[k.toString()] =
              v.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
        }
      });
    }

    final proofsMap = <String, Map<String, DisciplineCheckInEntry>>{};
    final rawProofs = data['memberProofs'];
    if (rawProofs is Map) {
      rawProofs.forEach((memberUid, datesVal) {
        if (datesVal is Map) {
          final byDate = <String, DisciplineCheckInEntry>{};
          datesVal.forEach((dateIso, entryVal) {
            if (entryVal is Map) {
              byDate[dateIso.toString()] = DisciplineCheckInEntry.fromMap(
                dateIso.toString(),
                Map<String, dynamic>.from(entryVal),
              );
            }
          });
          proofsMap[memberUid.toString()] = byDate;
        }
      });
    }

    final rawInvited = data['invitedUids'];
    final invited = rawInvited is List
        ? rawInvited
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    final invitedNamesMap = <String, String>{};
    final rawInvitedNames = data['invitedNames'];
    if (rawInvitedNames is Map) {
      rawInvitedNames.forEach((k, v) {
        invitedNamesMap[k.toString()] = v.toString();
      });
    }

    return DisciplineGroupModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      activityName: (data['activityName'] as String? ?? '').trim(),
      description: (data['description'] as String?)?.trim(),
      colorHex: data['color'] as String? ?? '#10B981',
      iconKey: (data['icon'] as String?)?.trim(),
      targetDays: (data['targetDays'] as num?)?.toInt() ?? 30,
      creatorUid: (data['creatorUid'] as String? ?? '').trim(),
      creatorName: (data['creatorName'] as String? ?? 'Trưởng nhóm').trim(),
      memberUids: members,
      memberNames: namesMap,
      memberCheckIns: checkInsMap,
      invitedUids: invited,
      invitedNames: invitedNamesMap,
      memberProofs: proofsMap,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Dấu xác nhận một Admin đã đọc thư hỗ trợ từ người dùng.
class AdminReadReceipt {
  const AdminReadReceipt({
    required this.adminUid,
    required this.adminName,
    this.adminEmail,
    this.readAt,
  });

  final String adminUid;
  final String adminName;
  final String? adminEmail;
  final DateTime? readAt;

  factory AdminReadReceipt.fromMap(String uid, Map<String, dynamic> map) {
    final rawTs = map['at'];
    return AdminReadReceipt(
      adminUid: uid,
      adminName: (map['name'] as String? ?? 'Admin').trim(),
      adminEmail: (map['email'] as String?)?.trim(),
      readAt: rawTs is Timestamp ? rawTs.toDate() : null,
    );
  }
}

/// Thư / Góp ý / Hỗ trợ do Người dùng gửi tới toàn bộ Admin (`admin_support_messages/{id}`).
/// Cho phép mọi Admin nhìn thấy ai đã đọc (`readBy`) và ai đã tick Done (`isDone`, `doneByName`, `doneAt`).
class AdminSupportMessageModel {
  const AdminSupportMessageModel({
    required this.id,
    required this.senderUid,
    required this.senderName,
    this.senderUsername,
    this.senderEmail,
    required this.title,
    required this.content,
    this.mediaItems = const <NoteMediaAttachment>[],
    this.createdAt,
    this.readBy = const <String, AdminReadReceipt>{},
    this.isDone = false,
    this.doneByUid,
    this.doneByName,
    this.doneByEmail,
    this.doneAt,
  });

  final String id;
  final String senderUid;
  final String senderName;
  final String? senderUsername;
  final String? senderEmail;
  final String title;
  final String content;
  final List<NoteMediaAttachment> mediaItems;
  final DateTime? createdAt;
  final Map<String, AdminReadReceipt> readBy;
  final bool isDone;
  final String? doneByUid;
  final String? doneByName;
  final String? doneByEmail;
  final DateTime? doneAt;

  bool get hasMedia => mediaItems.isNotEmpty;
  bool hasReadBy(String adminUid) => readBy.containsKey(adminUid);

  List<AdminReadReceipt> get sortedReaders {
    final list = readBy.values.toList();
    list.sort((a, b) {
      final ta = a.readAt ?? DateTime(2000);
      final tb = b.readAt ?? DateTime(2000);
      return ta.compareTo(tb);
    });
    return list;
  }

  factory AdminSupportMessageModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final parsedMedia = <NoteMediaAttachment>[];
    final rawMedia = data['mediaItems'];
    if (rawMedia is List) {
      for (final m in rawMedia) {
        if (m is Map) {
          final item =
              NoteMediaAttachment.fromMap(Map<String, dynamic>.from(m));
          if (item.id.isNotEmpty) parsedMedia.add(item);
        }
      }
    }
    final readers = <String, AdminReadReceipt>{};
    final rawReadBy = data['readBy'];
    if (rawReadBy is Map) {
      rawReadBy.forEach((k, v) {
        if (v is Map) {
          readers[k.toString()] = AdminReadReceipt.fromMap(
            k.toString(),
            Map<String, dynamic>.from(v),
          );
        }
      });
    }
    return AdminSupportMessageModel(
      id: doc.id,
      senderUid: (data['senderUid'] as String? ?? '').trim(),
      senderName: (data['senderName'] as String? ?? 'Thành viên').trim(),
      senderUsername: (data['senderUsername'] as String?)?.trim(),
      senderEmail: (data['senderEmail'] as String?)?.trim(),
      title: (data['title'] as String? ?? '').trim(),
      content: (data['content'] as String? ?? '').trim(),
      mediaItems: parsedMedia,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      readBy: readers,
      isDone: data['isDone'] as bool? ?? false,
      doneByUid: (data['doneByUid'] as String?)?.trim(),
      doneByName: (data['doneByName'] as String?)?.trim(),
      doneByEmail: (data['doneByEmail'] as String?)?.trim(),
      doneAt: (data['doneAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Thông báo hệ thống màu đỏ do Admin phát tới toàn bộ người dùng (`system_announcements/{id}`).
class SystemAnnouncementModel {
  const SystemAnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.senderUid,
    required this.senderName,
    this.createdAt,
  });

  final String id;
  final String title;
  final String content;
  final String senderUid;
  final String senderName;
  final DateTime? createdAt;

  factory SystemAnnouncementModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return SystemAnnouncementModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      content: (data['content'] as String? ?? '').trim(),
      senderUid: (data['senderUid'] as String? ?? '').trim(),
      senderName: (data['senderName'] as String? ?? 'Admin LifeLog').trim(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
