import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/date_utils.dart';
import '../models/activity_model.dart';
import '../models/calendar_model.dart';
import '../models/daily_todo_model.dart';
import '../models/day_counter_model.dart';
import '../models/eisenhower_goal_model.dart';
import '../models/future_letter_model.dart';
import '../models/gamification_model.dart';
import '../models/journal_entry_model.dart';
import '../models/life_goal_model.dart';
import '../models/metric_model.dart';
import '../models/moment_model.dart';
import '../models/permanent_note_model.dart';
import '../models/personal_bio_model.dart';
import '../models/quote_model.dart';
import '../models/social_model.dart';
import '../models/study_model.dart';
import 'auth_service.dart';
import 'device_bridge_service.dart';
import 'local_media_store.dart';
import 'moment_photo_cache.dart';

/// Repository tập trung toàn bộ thao tác Cloud Firestore dưới không gian riêng `users/{uid}`.
/// Mọi truy vấn đều gắn chặt vào `uid` của người dùng hiện tại để khớp 100% Firestore Rules
/// và chỉ dùng single-field ordering để không đòi hỏi Composite Index thủ công trên Firebase.
class LifeLogRepository {
  LifeLogRepository({required this.uid});

  final String uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> get _quotesCol =>
      _userDoc.collection('quotes');

  CollectionReference<Map<String, dynamic>> get _todosCol =>
      _userDoc.collection('daily_todos');

  CollectionReference<Map<String, dynamic>> get _recurringTodosCol =>
      _userDoc.collection('recurring_todos');

  CollectionReference<Map<String, dynamic>> get _activitiesCol =>
      _userDoc.collection('activities');

  CollectionReference<Map<String, dynamic>> get _activityLogsCol =>
      _userDoc.collection('activity_logs');

  CollectionReference<Map<String, dynamic>> get _goalsCol =>
      _userDoc.collection('goals');

  CollectionReference<Map<String, dynamic>> get _countersCol =>
      _userDoc.collection('day_counters');

  CollectionReference<Map<String, dynamic>> get _metricsCol =>
      _userDoc.collection('metrics');

  CollectionReference<Map<String, dynamic>> get _metricLogsCol =>
      _userDoc.collection('metric_logs');

  CollectionReference<Map<String, dynamic>> get _calendarEventsCol =>
      _userDoc.collection('calendar_events');

  CollectionReference<Map<String, dynamic>> get _starredDaysCol =>
      _userDoc.collection('starred_days');

  CollectionReference<Map<String, dynamic>> get _systemHolidayOverridesCol =>
      _userDoc.collection('system_holiday_overrides');

  CollectionReference<Map<String, dynamic>> get _journalEntriesCol =>
      _userDoc.collection('journal_entries');

  CollectionReference<Map<String, dynamic>> get _futureLettersCol =>
      _userDoc.collection('future_letters');

  CollectionReference<Map<String, dynamic>> get _lifeGoalsCol =>
      _userDoc.collection('life_goals');

  CollectionReference<Map<String, dynamic>> get _lifeGoalSectionsCol =>
      _userDoc.collection('life_goal_sections');

  CollectionReference<Map<String, dynamic>> get _permanentNotesCol =>
      _userDoc.collection('permanent_notes');

  CollectionReference<Map<String, dynamic>> get _permanentNoteSectionsCol =>
      _userDoc.collection('permanent_note_sections');

  CollectionReference<Map<String, dynamic>> get _momentsCol =>
      _userDoc.collection('moments');

  CollectionReference<Map<String, dynamic>> get _studyDecksCol =>
      _userDoc.collection('study_decks');

  CollectionReference<Map<String, dynamic>> get _studyCardsCol =>
      _userDoc.collection('study_cards');

  // Lưu Quy tắc Hệ thống toàn app (XP, Khiên băng, Sao lưu, Liên hệ Admin) trên doc path sẵn có
  // để tương thích 100% Firestore Rules đã triển khai (`study_system_config/app_rules`).
  DocumentReference<Map<String, dynamic>> get _userAppRulesDoc =>
      _userDoc.collection('study_state').doc('app_rules');

  DocumentReference<Map<String, dynamic>> get _systemAppRulesDoc =>
      _db.collection('study_system_config').doc('app_rules');

  CollectionReference<Map<String, dynamic>> get _momentPhotosCol =>
      _userDoc.collection('moment_photos');

  CollectionReference<Map<String, dynamic>> get _momentPhotoChunksCol =>
      _userDoc.collection('moment_photo_chunks');

  CollectionReference<Map<String, dynamic>> get _readAnnouncementsCol =>
      _userDoc.collection('read_announcements');

  CollectionReference<Map<String, dynamic>> get _dismissedAnnouncementsCol =>
      _userDoc.collection('dismissed_announcements');

  CollectionReference<Map<String, dynamic>> get _dismissedSystemQuotesCol =>
      _userDoc.collection('dismissed_system_quotes');

  CollectionReference<Map<String, dynamic>> get _systemQuoteExplanationsCol =>
      _userDoc.collection('system_quote_explanations');

  CollectionReference<Map<String, dynamic>> get _starredSystemQuotesCol =>
      _userDoc.collection('starred_system_quotes');

  CollectionReference<Map<String, dynamic>> get _userRolesCol =>
      _db.collection('user_roles');

  CollectionReference<Map<String, dynamic>> get _publicProfilesCol =>
      _db.collection('public_profiles');

  CollectionReference<Map<String, dynamic>> get _friendshipsCol =>
      _db.collection('friendships');

  CollectionReference<Map<String, dynamic>> get _friendMessagesCol =>
      _db.collection('friend_messages');

  CollectionReference<Map<String, dynamic>> get _disciplineGroupsCol =>
      _db.collection('discipline_groups');

  CollectionReference<Map<String, dynamic>> get _systemAnnouncementsCol =>
      _db.collection('system_announcements');

  CollectionReference<Map<String, dynamic>> get _adminSupportMessagesCol =>
      _db.collection('admin_support_messages');

  CollectionReference<Map<String, dynamic>> get _sharedMediaCol =>
      _db.collection('shared_media');

  /// Kho lưu ảnh & video gốc HD cho Thư gửi Tương lai (1 cấp dưới `users/{uid}`, riêng tư tuyệt đối).
  CollectionReference<Map<String, dynamic>> get _futureLetterMediaCol =>
      _userDoc.collection('future_letter_media');

  CollectionReference<Map<String, dynamic>> get _futureLetterMediaChunksCol =>
      _userDoc.collection('future_letter_media_chunks');

  /// Kích thước mỗi mảnh binary `Blob` thô trên Cloud Firestore (750 KB < trần 1 MiB/document).
  /// Lưu `Blob` gốc HD không qua Base64 giúp giảm ~25% dung lượng lưu trữ & ~40% số mảnh reads/writes.
  static const int cloudMediaChunkRawBytes = 750 * 1024;

  /// Tách dữ liệu gốc HD thành các mảnh nhị phân giữ nguyên 100% từng byte (lossless).
  static List<Uint8List> splitBinaryChunks(
    Uint8List bytes, {
    int chunkSize = cloudMediaChunkRawBytes,
  }) {
    if (bytes.isEmpty) return const <Uint8List>[];
    if (bytes.length <= chunkSize) return <Uint8List>[bytes];
    final count = (bytes.length + chunkSize - 1) ~/ chunkSize;
    return List<Uint8List>.generate(count, (i) {
      final start = i * chunkSize;
      final end = (start + chunkSize > bytes.length)
          ? bytes.length
          : start + chunkSize;
      return Uint8List.sublistView(bytes, start, end);
    });
  }

  /// Giải mã byte từ Firestore: ưu tiên `Blob` nhị phân mới, tương thích ngược `base64` cũ.
  static Uint8List? decodeFirestoreBytes({
    Object? blobField,
    Object? base64Field,
  }) {
    if (blobField is Blob && blobField.bytes.isNotEmpty) {
      return blobField.bytes;
    }
    if (base64Field is String) {
      final trimmed = base64Field.trim();
      if (trimmed.isNotEmpty) {
        try {
          final decoded = base64Decode(trimmed);
          if (decoded.isNotEmpty) return decoded;
        } catch (_) {}
      }
    }
    return null;
  }

  /// Trích xuất danh sách `mediaId` duy nhất từ trường `mediaItems` trong document Firestore.
  static List<String> extractMediaIds(dynamic rawMediaItems) {
    if (rawMediaItems is! List) return const <String>[];
    final ids = <String>{};
    for (final item in rawMediaItems) {
      if (item is Map) {
        final id = (item['id'] ?? '').toString().trim();
        if (id.isNotEmpty) ids.add(id);
      }
    }
    return ids.toList();
  }

  /// Trích xuất toàn bộ `mediaId` minh chứng ảnh/video từ `memberProofs` của Nhóm Kỷ luật.
  static List<String> extractDisciplineProofMediaIds(dynamic rawMemberProofs) {
    if (rawMemberProofs is! Map) return const <String>[];
    final ids = <String>{};
    for (final memberEntry in rawMemberProofs.values) {
      if (memberEntry is! Map) continue;
      for (final dayEntry in memberEntry.values) {
        if (dayEntry is! Map) continue;
        ids.addAll(extractMediaIds(dayEntry['mediaItems']));
      }
    }
    return ids.toList();
  }

  Future<void> _deleteDocRefsInBatches(
    Iterable<DocumentReference<Map<String, dynamic>>> refs,
  ) async {
    final list = refs.toList();
    for (int start = 0; start < list.length; start += 400) {
      final end = (start + 400 > list.length) ? list.length : start + 400;
      final batch = _db.batch();
      for (int i = start; i < end; i++) {
        batch.delete(list[i]);
      }
      await batch.commit();
    }
  }

  /// Chuẩn bị avatar binary `Blob` cho `public_profiles/{uid}` (hiển thị cho bạn bè).
  /// Giữ nguyên 100% file gốc HD nếu `<= 750 KB`; chỉ nén nhẹ HD khi vượt ngưỡng 1 MiB của 1 document Firestore.
  Future<Uint8List?> _preparePublicAvatarBlobBytes(Uint8List rawBytes) async {
    if (rawBytes.isEmpty) return null;
    if (rawBytes.length <= cloudMediaChunkRawBytes) return rawBytes;
    final compressed =
        await DeviceBridgeService.instance.compressAvatarForCloud(rawBytes);
    if (compressed.isNotEmpty && compressed.length <= cloudMediaChunkRawBytes) {
      return compressed;
    }
    return null;
  }

  String get _momentsNamespace => 'moments_$uid';
  String get _noteMediaNamespace => 'note_media_$uid';
  String get _futureLetterMediaNamespace => 'future_letter_media_$uid';
  String get _sharedMediaNamespace => 'shared_media_cache';
  String get _avatarNamespace => 'avatar_$uid';

  /// Theo dõi username của tài khoản hiện tại (nếu đăng ký có username).
  Stream<String?> watchUsername() {
    return _userDoc.snapshots().map((snap) {
      final raw = (snap.data()?['username'] as String? ?? '').trim();
      return raw.isEmpty ? null : raw;
    });
  }

  /// Theo dõi Huy hiệu Thành tựu người dùng đang chọn gắn lên khung Level.
  Stream<String?> watchEquippedAchievementId() {
    return _userDoc.snapshots().map((snap) {
      final raw =
          (snap.data()?['equippedAchievementId'] as String? ?? '').trim();
      return raw.isEmpty ? null : raw;
    });
  }

  /// Chọn hoặc gỡ Huy hiệu Thành tựu hiển thị trên khung Level ở Trang Tổng quan.
  Future<void> setEquippedAchievementId(String? achievementId) async {
    final clean = (achievementId ?? '').trim();
    await _userDoc.set(
      {
        'equippedAchievementId': clean.isEmpty ? null : clean,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Đọc Hồ sơ Lý lịch cá nhân + danh sách các mục tùy chỉnh từ `users/{uid}`.
  Future<PersonalBioModel> loadPersonalBio() async {
    final snap = await _userDoc.get();
    return PersonalBioModel.fromUserData(snap.data());
  }

  /// Lưu Hồ sơ Lý lịch cá nhân + các mục tùy chỉnh lên `users/{uid}`.
  Future<void> savePersonalBio(PersonalBioModel bio) async {
    final cleanBirth = bio.birthDate.trim();
    await _userDoc.set(
      {
        'personalBio': bio.toBioMap(),
        'customBioFields': bio.toCustomFieldsList(),
        if (cleanBirth.isNotEmpty) 'birthDate': cleanBirth,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Theo dõi ảnh đại diện tùy chỉnh của người dùng:
  /// - Luôn ưu tiên 100% bản ảnh gốc HD lưu trên bộ nhớ máy cá nhân.
  /// - Nếu thiết bị mới chưa có file local, thử khôi phục từ dữ liệu hồ sơ (`avatarBlob` hoặc `avatarBase64` cũ).
  Stream<Uint8List?> watchAvatarBytes() {
    return _userDoc.snapshots().asyncMap((snap) async {
      final data = snap.data();
      final localBytes =
          await LocalMediaStore.instance.readBytes(_avatarNamespace, 'avatar');
      if (localBytes != null && localBytes.isNotEmpty) {
        return localBytes;
      }

      Uint8List? recovered = decodeFirestoreBytes(
        blobField: data?['avatarBlob'],
        base64Field: data?['avatarBase64'],
      );
      if (recovered == null) {
        try {
          final pubSnap = await _publicProfilesCol.doc(uid).get();
          final pubData = pubSnap.data();
          recovered = decodeFirestoreBytes(
            blobField: pubData?['avatarBlob'],
            base64Field: pubData?['avatarBase64'],
          );
        } catch (_) {}
      }
      if (recovered != null && recovered.isNotEmpty) {
        try {
          await LocalMediaStore.instance
              .writeBytes(_avatarNamespace, 'avatar', recovered);
        } catch (_) {}
        return recovered;
      }
      return null;
    });
  }

  /// Cập nhật ảnh đại diện cá nhân:
  /// - Lưu 100% ảnh gốc HD không nén trực tiếp trên bộ nhớ điện thoại (`avatar_{uid}`).
  /// - Không lưu trùng bản sao trên `users/{uid}`; chỉ cập nhật 1 bản binary `Blob` tối ưu trên
  ///   `public_profiles/{uid}` để bạn bè thấy đúng avatar (giữ nguyên gốc HD nếu <= 750 KB).
  Future<void> updateAvatarBytes(Uint8List? bytes) async {
    final now = FieldValue.serverTimestamp();
    if (bytes == null || bytes.isEmpty) {
      await LocalMediaStore.instance.deleteBytes(_avatarNamespace, 'avatar');
      await LocalMediaStore.instance.deleteBytes(_avatarNamespace, 'avatar_rev');
      await _userDoc.set(
        {
          'avatarBlob': FieldValue.delete(),
          'avatarBase64': FieldValue.delete(),
          'avatarRevision': FieldValue.delete(),
          'updatedAt': now,
        },
        SetOptions(merge: true),
      );
      try {
        await _publicProfilesCol.doc(uid).set(
          {
            'avatarBlob': null,
            'avatarBase64': FieldValue.delete(),
            'updatedAt': now,
          },
          SetOptions(merge: true),
        );
      } catch (_) {}
      return;
    }

    final rev = 'av_${DateTime.now().millisecondsSinceEpoch}_${bytes.length}';
    await LocalMediaStore.instance
        .writeBytes(_avatarNamespace, 'avatar', bytes);
    await LocalMediaStore.instance.writeBytes(
      _avatarNamespace,
      'avatar_rev',
      Uint8List.fromList(utf8.encode(rev)),
    );

    await _userDoc.set(
      {
        'avatarBlob': FieldValue.delete(),
        'avatarBase64': FieldValue.delete(),
        'avatarRevision': rev,
        'updatedAt': now,
      },
      SetOptions(merge: true),
    );

    final publicBlobBytes = await _preparePublicAvatarBlobBytes(bytes);
    if (publicBlobBytes != null) {
      try {
        await _publicProfilesCol.doc(uid).set(
          {
            'uid': uid,
            'avatarBlob': Blob(publicBlobBytes),
            'avatarBase64': FieldValue.delete(),
            'updatedAt': now,
          },
          SetOptions(merge: true),
        );
      } catch (_) {}
    }
  }

  static const Set<String> _legacySeedQuotes = {
    'Kỷ luật nhỏ mỗi ngày tạo nên sự thay đổi lớn trong một năm.',
    'Mỗi ngày tiến bộ 1%, sau một năm bạn đã khác hoàn toàn.',
  };
  static const String _legacyStreakTodoTitle =
      'Bấm +1 cho hoạt động hôm nay để tăng chuỗi Streak';
  static const String _legacyLifeLogGoalTitle =
      'Hoàn thiện dự án LifeLog đưa vào CV';

  /// Khởi tạo hồ sơ người dùng & nạp dữ liệu mẫu ban đầu đúng 1 lần cho tài khoản mới
  /// (đồng thời dọn 1 lần duy nhất các mục mẫu cũ không còn dùng cho tài khoản đã tạo trước đó).
  Future<void> ensureUserInitialized(User user) async {
    final snap = await _userDoc.get();
    final now = FieldValue.serverTimestamp();
    final alreadySeeded = (snap.data()?['seeded'] as bool?) ?? false;
    final legacyCleaned = (snap.data()?['legacySeedCleaned'] as bool?) ?? false;

    final bestPhoto = AuthService.resolveBestPhotoUrl(user);
    if (!snap.exists || !alreadySeeded) {
      final isSuper = isSuperAdminEmail(user.email);
      await _userDoc.set({
        'displayName': user.displayName ??
            snap.data()?['displayName'] ??
            user.email?.split('@').first ??
            'LifeLog User',
        'email': user.email,
        'photoUrl': ?bestPhoto,
        'isAdmin': isSuper,
        'role': isSuper ? UserRole.superAdmin.firestoreValue : UserRole.user.firestoreValue,
        'seeded': true,
        'legacySeedCleaned': true,
        if (!snap.exists) 'createdAt': now,
        'updatedAt': now,
      }, SetOptions(merge: true));

      final batch = _db.batch();
      final today = AppDateUtils.todayIso();

      // 1 việc cần làm mẫu cho hôm nay (đã bỏ nhiệm vụ mẫu +1 Streak)
      batch.set(_todosCol.doc(), {
        'title':
            'Khám phá giao diện LifeLog Mobile & đánh dấu hoàn thành',
        'isCompleted': false,
        'targetDate': today,
        'completedAt': null,
        'createdAt': now,
      });

      // 2 hoạt động mẫu (mặc định Tháng + Năm + Tổng)
      batch.set(_activitiesCol.doc(), {
        'name': 'Đọc sách',
        'color': '#F59E0B',
        'showWeek': false,
        'showMonth': true,
        'showYear': true,
        'showTotal': true,
        'isArchived': false,
        'createdAt': now,
      });
      batch.set(_activitiesCol.doc(), {
        'name': 'Chạy bộ',
        'color': '#10B981',
        'showWeek': false,
        'showMonth': true,
        'showYear': true,
        'showTotal': true,
        'isArchived': false,
        'createdAt': now,
      });

      final storedBirthDate = (snap.data()?['birthDate'] as String? ?? '').trim();
      final pendingBirthDate =
          (AuthService.instance.consumePendingBirthDate() ?? '').trim();
      final effectiveBirthDate =
          storedBirthDate.isNotEmpty ? storedBirthDate : pendingBirthDate;

      if (effectiveBirthDate.isNotEmpty && storedBirthDate.isEmpty) {
        await _userDoc.set(
          {'birthDate': effectiveBirthDate},
          SetOptions(merge: true),
        );
      }

      // 1 mốc đếm ngày mặc định: tính số ngày trôi qua từ ngày sinh (gọn 1 dòng)
      batch.set(_countersCol.doc(), {
        'title': effectiveBirthDate.isNotEmpty
            ? 'Số ngày đã sống'
            : 'Chuỗi sống kỷ luật cùng LifeLog',
        'referenceDate':
            effectiveBirthDate.isNotEmpty ? effectiveBirthDate : today,
        'mode': CounterMode.since.firestoreValue,
        'color': effectiveBirthDate.isNotEmpty ? '#F43F5E' : '#6366F1',
        'icon': effectiveBirthDate.isNotEmpty ? 'cake' : 'flag',
        'isArchived': false,
        'createdAt': now,
      });

      // 1 chỉ số mẫu hài hước thay vì tự bịa Cân nặng / Chiều cao gây nhầm lẫn
      final balanceRef = _metricsCol.doc();
      batch.set(balanceRef, {
        'name': 'Số dư tài khoản',
        'unit': 'VND',
        'color': '#10B981',
        'isArchived': false,
        'createdAt': now,
      });
      batch.set(_metricLogsCol.doc(), {
        'metricId': balanceRef.id,
        'value': 0.0,
        'recordedDate': today,
        'note': 'Khởi nghiệp từ con số 0 tròn trĩnh',
        'createdAt': now,
      });

      await batch.commit();
    } else {
      await _userDoc.set({
        'displayName': user.displayName ??
            snap.data()?['displayName'] ??
            'LifeLog User',
        'email': user.email,
        'photoUrl': ?bestPhoto,
        'updatedAt': now,
      }, SetOptions(merge: true));

      // Rút gọn tiêu đề cũ "Số ngày đã sống từ ngày sinh" -> "Số ngày đã sống" cho tài khoản đã tạo
      try {
        final legacyCounters = await _countersCol
            .where('title', isEqualTo: 'Số ngày đã sống từ ngày sinh')
            .get();
        for (final doc in legacyCounters.docs) {
          await doc.reference.update({'title': 'Số ngày đã sống'});
        }
      } catch (_) {}

      // Dọn 1 lần duy nhất 2 câu quote mẫu cũ + nhiệm vụ mẫu +1 Streak + mục tiêu mẫu LifeLog trong Ma trận
      if (!legacyCleaned) {
        try {
          final cleanBatch = _db.batch();
          int ops = 0;

          final qSnap = await _quotesCol.get();
          for (final doc in qSnap.docs) {
            final text = (doc.data()['content'] as String? ?? '').trim();
            if (_legacySeedQuotes.contains(text)) {
              cleanBatch.delete(doc.reference);
              ops += 1;
            }
          }

          final tSnap = await _todosCol
              .where('title', isEqualTo: _legacyStreakTodoTitle)
              .get();
          for (final doc in tSnap.docs) {
            cleanBatch.delete(doc.reference);
            ops += 1;
          }

          final gSnap = await _goalsCol
              .where('title', isEqualTo: _legacyLifeLogGoalTitle)
              .get();
          for (final doc in gSnap.docs) {
            cleanBatch.delete(doc.reference);
            ops += 1;
          }

          cleanBatch.set(
            _userDoc,
            {'legacySeedCleaned': true},
            SetOptions(merge: true),
          );
          if (ops >= 0) {
            await cleanBatch.commit();
          }
        } catch (_) {}
      }
    }
  }

  // ===========================================================================
  // PHẦN 1: KHO CÂU TRUYỀN CẢM HỨNG CÁ NHÂN
  // ===========================================================================

  Stream<List<QuoteModel>> watchAllQuotes() {
    return _quotesCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(QuoteModel.fromDoc).toList());
  }

  Stream<List<QuoteModel>> watchQuotes() {
    return watchAllQuotes()
        .map((items) => items.where((q) => !q.isDeleted).toList());
  }

  Future<void> addQuote({
    required String content,
    String? author,
    String? explanation,
  }) async {
    final trimmedAuthor = (author ?? '').trim();
    final trimmedExplanation = (explanation ?? '').trim();
    await _quotesCol.add({
      'content': content.trim(),
      'author': trimmedAuthor.isEmpty ? null : trimmedAuthor,
      if (trimmedExplanation.isNotEmpty) 'explanation': trimmedExplanation,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePersonalQuote({
    required String quoteId,
    required String content,
    String? author,
    String? explanation,
  }) async {
    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty) return;
    final trimmedAuthor = (author ?? '').trim();
    final trimmedExplanation = (explanation ?? '').trim();
    await _quotesCol.doc(quoteId).update({
      'content': trimmedContent,
      'author': trimmedAuthor.isEmpty ? null : trimmedAuthor,
      'explanation': trimmedExplanation.isEmpty
          ? FieldValue.delete()
          : trimmedExplanation,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePersonalQuoteExplanation({
    required String quoteId,
    required String? explanation,
  }) async {
    final trimmed = (explanation ?? '').trim();
    await _quotesCol.doc(quoteId).update({
      'explanation': trimmed.isEmpty ? FieldValue.delete() : trimmed,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Đánh dấu hoặc bỏ dấu sao cho 1 câu nói cá nhân.
  Future<void> togglePersonalQuoteStarred({
    required String quoteId,
    required bool starred,
  }) async {
    await _quotesCol.doc(quoteId).update({
      'isStarred': starred,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<Set<String>> watchStarredSystemQuoteIds() {
    return _starredSystemQuotesCol
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toSet());
  }

  /// Đánh dấu hoặc bỏ dấu sao cho 1 câu nói mặc định hệ thống.
  Future<void> toggleSystemQuoteStarred({
    required String quoteId,
    required bool starred,
  }) async {
    if (starred) {
      await _starredSystemQuotesCol.doc(quoteId).set({
        'starredAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _starredSystemQuotesCol.doc(quoteId).delete();
    }
  }

  /// Xóa lần 1: đưa câu nói cá nhân vào mục Khôi phục (xóa mềm).
  Future<void> softDeleteQuote(String quoteId) async {
    await _quotesCol.doc(quoteId).update({
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Khôi phục 1 câu nói cá nhân từ mục Khôi phục trở lại kho chính.
  Future<void> restorePersonalQuote(String quoteId) async {
    await _quotesCol.doc(quoteId).update({
      'deletedAt': FieldValue.delete(),
    });
  }

  /// Xóa lần 2: xóa vĩnh viễn câu nói cá nhân khỏi Firestore.
  Future<void> deleteQuote(String quoteId) async {
    await _quotesCol.doc(quoteId).delete();
  }

  Stream<Map<String, String>> watchSystemQuoteExplanations() {
    return _systemQuoteExplanationsCol.snapshots().map((snap) {
      final result = <String, String>{};
      for (final doc in snap.docs) {
        final raw = doc.data()['explanation'];
        if (raw is String) {
          result[doc.id] = raw.trim();
        }
      }
      return result;
    });
  }

  Future<void> setSystemQuoteExplanationOverride({
    required String quoteId,
    required String? explanation,
    bool resetToDefault = false,
  }) async {
    if (resetToDefault) {
      await _systemQuoteExplanationsCol.doc(quoteId).delete();
      return;
    }
    final trimmed = (explanation ?? '').trim();
    await _systemQuoteExplanationsCol.doc(quoteId).set({
      'explanation': trimmed,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Theo dõi 2 trạng thái câu mặc định bị ẩn: đang ở Khôi phục (`trashedIds`)
  /// và đã xóa vĩnh viễn ở lần xóa 2 (`permanentlyDeletedIds`).
  Stream<({Set<String> trashedIds, Set<String> permanentlyDeletedIds})>
      watchSystemQuoteDeletionStates() {
    return _dismissedSystemQuotesCol.snapshots().map((snap) {
      final trashed = <String>{};
      final permanent = <String>{};
      for (final doc in snap.docs) {
        if (doc.data()['permanent'] == true) {
          permanent.add(doc.id);
        } else {
          trashed.add(doc.id);
        }
      }
      return (trashedIds: trashed, permanentlyDeletedIds: permanent);
    });
  }

  Stream<Set<String>> watchDismissedSystemQuoteIds() {
    return _dismissedSystemQuotesCol
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toSet());
  }

  /// Xóa lần 1: đưa câu nói mặc định vào mục Khôi phục.
  Future<void> dismissSystemQuote(String quoteId) async {
    await _dismissedSystemQuotesCol.doc(quoteId).set({
      'dismissedAt': FieldValue.serverTimestamp(),
      'permanent': false,
    });
  }

  /// Xóa lần 2: ẩn vĩnh viễn câu nói mặc định khỏi cả kho chính lẫn mục Khôi phục.
  Future<void> permanentlyDeleteSystemQuote(String quoteId) async {
    await _dismissedSystemQuotesCol.doc(quoteId).set(
      {
        'permanent': true,
        'permanentlyDeletedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> restoreSingleSystemQuote(String quoteId) async {
    await _dismissedSystemQuotesCol.doc(quoteId).delete();
  }

  /// Khôi phục toàn bộ câu nói đang nằm trong mục Khôi phục (cả cá nhân lẫn mặc định chưa xóa vĩnh viễn).
  Future<void> restoreAllTrashedQuotes() async {
    final sysSnap = await _dismissedSystemQuotesCol.get();
    final personalSnap = await _quotesCol.get();
    final batch = _db.batch();
    bool hasOps = false;
    for (final doc in sysSnap.docs) {
      if (doc.data()['permanent'] != true) {
        batch.delete(doc.reference);
        hasOps = true;
      }
    }
    for (final doc in personalSnap.docs) {
      if (doc.data()['deletedAt'] != null) {
        batch.update(doc.reference, {'deletedAt': FieldValue.delete()});
        hasOps = true;
      }
    }
    if (hasOps) {
      await batch.commit();
    }
  }

  /// Xóa vĩnh viễn toàn bộ câu nói đang nằm trong mục Khôi phục.
  Future<void> permanentlyDeleteAllTrashedQuotes() async {
    final sysSnap = await _dismissedSystemQuotesCol.get();
    final personalSnap = await _quotesCol.get();
    final batch = _db.batch();
    bool hasOps = false;
    for (final doc in sysSnap.docs) {
      if (doc.data()['permanent'] != true) {
        batch.set(
          doc.reference,
          {
            'permanent': true,
            'permanentlyDeletedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        hasOps = true;
      }
    }
    for (final doc in personalSnap.docs) {
      if (doc.data()['deletedAt'] != null) {
        batch.delete(doc.reference);
        hasOps = true;
      }
    }
    if (hasOps) {
      await batch.commit();
    }
  }

  Future<void> restoreAllSystemQuotes() async {
    final snap = await _dismissedSystemQuotesCol.get();
    if (snap.docs.isEmpty) return;
    final batch = _db.batch();
    bool hasOps = false;
    for (final doc in snap.docs) {
      if (doc.data()['permanent'] != true) {
        batch.delete(doc.reference);
        hasOps = true;
      }
    }
    if (hasOps) {
      await batch.commit();
    }
  }

  // ===========================================================================
  // PHẦN 2: VIỆC CẦN LÀM HÔM NAY (DAILY TODOS)
  // ===========================================================================

  Stream<List<DailyTodoModel>> watchAllTodos() {
    return _todosCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DailyTodoModel.fromDoc).toList());
  }

  Future<void> addTodo({
    required String title,
    required String targetDate,
  }) async {
    await _todosCol.add({
      'title': title.trim(),
      'isCompleted': false,
      'targetDate': targetDate,
      'completedAt': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleTodo(DailyTodoModel todo) async {
    final nextDone = !todo.isCompleted;
    await _todosCol.doc(todo.id).update({
      'isCompleted': nextDone,
      'completedAt': nextDone ? FieldValue.serverTimestamp() : null,
    });
  }

  Future<void> deleteTodo(String todoId, {DailyTodoModel? todo}) async {
    await _todosCol.doc(todoId).delete();
    final ruleId = (todo?.recurrenceRuleId ?? '').trim();
    final dateIso = (todo?.targetDate ?? '').trim();
    if (ruleId.isNotEmpty && dateIso.isNotEmpty) {
      try {
        await _recurringTodosCol.doc(ruleId).update({
          'skippedDates': FieldValue.arrayUnion([dateIso]),
        });
      } catch (_) {}
    }
  }

  /// Chuyển nhanh các việc chưa xong từ hôm qua sang ngày hôm nay (cập nhật targetDate theo lô).
  Future<int> carryOverTodosToDate({
    required List<DailyTodoModel> todos,
    required String targetDate,
  }) async {
    final pending = todos.where((t) => !t.isCompleted).toList();
    if (pending.isEmpty) return 0;
    final batch = _db.batch();
    for (final t in pending) {
      batch.update(_todosCol.doc(t.id), {'targetDate': targetDate});
    }
    await batch.commit();
    return pending.length;
  }

  // ===========================================================================
  // PHẦN 2B: THÓI QUEN LẶP TỰ ĐỘNG (RECURRING TODOS)
  // ===========================================================================

  Stream<List<RecurringTodoRuleModel>> watchRecurringTodoRules() {
    return _recurringTodosCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(RecurringTodoRuleModel.fromDoc).toList());
  }

  Future<String> createRecurringTodoRule({
    required String title,
    required TodoRecurrenceKind kind,
    required String startDate,
    int? weekday,
    int? dayOfMonth,
  }) async {
    final cleanTitle = title.trim();
    final docRef = _recurringTodosCol.doc();
    final rule = RecurringTodoRuleModel(
      id: docRef.id,
      title: cleanTitle,
      kind: kind,
      startDate: startDate,
      weekday: weekday,
      dayOfMonth: dayOfMonth,
      isActive: true,
    );
    final batch = _db.batch();
    batch.set(docRef, {
      'title': cleanTitle,
      'kind': kind.value,
      'startDate': startDate,
      'weekday': ?weekday,
      'dayOfMonth': ?dayOfMonth,
      'isActive': true,
      'skippedDates': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
    // Nếu ngày bắt đầu khớp chu kỳ -> tạo ngay bản việc cho ngày đó
    if (rule.matchesDate(startDate)) {
      final todoId = rule.generatedTodoIdForDate(startDate);
      batch.set(_todosCol.doc(todoId), {
        'title': cleanTitle,
        'isCompleted': false,
        'targetDate': startDate,
        'completedAt': null,
        'recurrenceRuleId': rule.id,
        'recurrenceLabel': rule.scheduleLabel,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
    return docRef.id;
  }

  Future<void> toggleRecurringTodoRuleActive(String ruleId, bool active) async {
    await _recurringTodosCol.doc(ruleId).update({'isActive': active});
  }

  Future<void> deleteRecurringTodoRule(String ruleId) async {
    await _recurringTodosCol.doc(ruleId).delete();
  }

  /// Tự động sinh các việc lặp khớp ngày `targetDate` (dùng ID cố định `rec_{ruleId}_{date}` chống trùng 100%).
  Future<int> syncRecurringTodosForDate({
    required String targetDate,
    required List<RecurringTodoRuleModel> rules,
    required List<DailyTodoModel> existingTodos,
  }) async {
    if (rules.isEmpty || targetDate.length < 10) return 0;
    final existingIds = existingTodos.map((t) => t.id).toSet();
    final existingDayRuleIds = existingTodos
        .where((t) => t.targetDate == targetDate && t.recurrenceRuleId != null)
        .map((t) => t.recurrenceRuleId!)
        .toSet();

    final toCreate = <RecurringTodoRuleModel>[];
    for (final rule in rules) {
      if (!rule.matchesDate(targetDate)) continue;
      final generatedId = rule.generatedTodoIdForDate(targetDate);
      if (existingIds.contains(generatedId) ||
          existingDayRuleIds.contains(rule.id)) {
        continue;
      }
      toCreate.add(rule);
    }
    if (toCreate.isEmpty) return 0;

    final batch = _db.batch();
    for (final rule in toCreate) {
      final generatedId = rule.generatedTodoIdForDate(targetDate);
      batch.set(_todosCol.doc(generatedId), {
        'title': rule.title,
        'isCompleted': false,
        'targetDate': targetDate,
        'completedAt': null,
        'recurrenceRuleId': rule.id,
        'recurrenceLabel': rule.scheduleLabel,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
    return toCreate.length;
  }

  // ===========================================================================
  // PHẦN 3: HOẠT ĐỘNG (+1) & LỊCH SỬ TƯƠNG TÁC
  // ===========================================================================

  Stream<List<ActivityModel>> watchAllActivities() {
    return _activitiesCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ActivityModel.fromDoc).toList());
  }

  Stream<List<ActivityLogModel>> watchAllActivityLogs() {
    return _activityLogsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ActivityLogModel.fromDoc).toList());
  }

  Future<void> createActivity({
    required String name,
    required String colorHex,
    String? iconKey,
    required bool showWeek,
    required bool showMonth,
    required bool showYear,
    required bool showTotal,
  }) async {
    final safeTotal =
        (!showWeek && !showMonth && !showYear && !showTotal) ? true : showTotal;
    await _activitiesCol.add({
      'name': name.trim(),
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'showWeek': showWeek,
      'showMonth': showMonth,
      'showYear': showYear,
      'showTotal': safeTotal,
      'isArchived': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateActivity({
    required String activityId,
    required String name,
    required String colorHex,
    String? iconKey,
    required bool showWeek,
    required bool showMonth,
    required bool showYear,
    required bool showTotal,
  }) async {
    final safeTotal =
        (!showWeek && !showMonth && !showYear && !showTotal) ? true : showTotal;
    await _activitiesCol.doc(activityId).update({
      'name': name.trim(),
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'showWeek': showWeek,
      'showMonth': showMonth,
      'showYear': showYear,
      'showTotal': safeTotal,
    });
  }

  Future<void> setActivityArchived(String activityId, bool archived) async {
    await _activitiesCol.doc(activityId).update({'isArchived': archived});
  }

  /// Xóa theo lô tối đa 400 document/batch để không vượt giới hạn 500 ops của Firestore.
  Future<void> _deleteRefsInBatches(
    List<DocumentReference<Map<String, dynamic>>> refs,
  ) async {
    for (int start = 0; start < refs.length; start += 400) {
      final end = (start + 400 > refs.length) ? refs.length : start + 400;
      final batch = _db.batch();
      for (int i = start; i < end; i++) {
        batch.delete(refs[i]);
      }
      await batch.commit();
    }
  }

  Future<void> deleteActivityPermanent(String activityId) async {
    final logsSnap = await _activityLogsCol
        .where('activityId', isEqualTo: activityId)
        .get();
    final refs = <DocumentReference<Map<String, dynamic>>>[
      for (final doc in logsSnap.docs) doc.reference,
      _activitiesCol.doc(activityId),
    ];
    await _deleteRefsInBatches(refs);
  }

  Future<void> logActivity({
    required String activityId,
    required String loggedDate,
    String? loggedTime,
    String? note,
    int count = 1,
  }) async {
    final cleanNote = (note ?? '').trim();
    final cleanTime = (loggedTime ?? '').trim();
    await _activityLogsCol.add({
      'activityId': activityId,
      'loggedDate': loggedDate,
      'loggedTime': cleanTime.isEmpty ? null : cleanTime,
      'count': count,
      'note': cleanNote.isEmpty ? null : cleanNote,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteActivityLog(String logId) async {
    await _activityLogsCol.doc(logId).delete();
  }

  // ===========================================================================
  // PHẦN 4: MA TRẬN EISENHOWER 4 MÀU
  // ===========================================================================

  Stream<List<EisenhowerGoalModel>> watchAllGoals() {
    return _goalsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(EisenhowerGoalModel.fromDoc).toList());
  }

  Future<void> createGoal({
    required String title,
    String? note,
    required EisenhowerQuadrant quadrant,
    DateTime? dueDate,
    int? remindBeforeMinutes,
  }) async {
    final cleanNote = (note ?? '').trim();
    await _goalsCol.add({
      'title': title.trim(),
      'note': cleanNote.isEmpty ? null : cleanNote,
      'quadrant': quadrant.firestoreValue,
      'isCompleted': false,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
      'remindBeforeMinutes': dueDate != null ? (remindBeforeMinutes ?? 0) : null,
      'completedAt': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateGoal({
    required String goalId,
    required String title,
    String? note,
    required EisenhowerQuadrant quadrant,
    DateTime? dueDate,
    int? remindBeforeMinutes,
  }) async {
    final cleanNote = (note ?? '').trim();
    await _goalsCol.doc(goalId).update({
      'title': title.trim(),
      'note': cleanNote.isEmpty ? null : cleanNote,
      'quadrant': quadrant.firestoreValue,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
      'remindBeforeMinutes': dueDate != null ? (remindBeforeMinutes ?? 0) : null,
    });
  }

  /// Gia hạn thời hạn mới cho 1 công việc trong Ma Trận Eisenhower và tăng bộ đếm số lần gia hạn.
  Future<void> extendGoalDueDate({
    required EisenhowerGoalModel goal,
    required DateTime newDueDate,
  }) async {
    await _goalsCol.doc(goal.id).update({
      'dueDate': Timestamp.fromDate(newDueDate),
      'remindBeforeMinutes': goal.remindBeforeMinutes ?? 0,
      'extensionCount': goal.extensionCount + 1,
    });
  }

  Future<void> toggleGoalCompleted(EisenhowerGoalModel goal) async {
    final nextDone = !goal.isCompleted;
    await _goalsCol.doc(goal.id).update({
      'isCompleted': nextDone,
      'completedAt': nextDone ? FieldValue.serverTimestamp() : null,
    });
  }

  Future<void> deleteGoal(String goalId) async {
    await _goalsCol.doc(goalId).delete();
  }

  // ===========================================================================
  // PHẦN 5: ĐẾM NGƯỢC & ĐẾM NGÀY TRÔI QUA
  // ===========================================================================

  Stream<List<DayCounterModel>> watchAllCounters() {
    return _countersCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DayCounterModel.fromDoc).toList());
  }

  Future<void> createCounter({
    required String title,
    required String referenceDate,
    required CounterMode mode,
    required String colorHex,
    String? iconKey,
  }) async {
    await _countersCol.add({
      'title': title.trim(),
      'referenceDate': referenceDate,
      'mode': mode.firestoreValue,
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'isArchived': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setCounterArchived(String counterId, bool archived) async {
    await _countersCol.doc(counterId).update({'isArchived': archived});
  }

  Future<void> deleteCounterPermanent(String counterId) async {
    await _countersCol.doc(counterId).delete();
  }

  // ===========================================================================
  // PHẦN 6: HỒ SƠ CHỈ SỐ & LỊCH SỬ THAY ĐỔI (NHỊP 3)
  // ===========================================================================

  Stream<List<MetricModel>> watchAllMetrics() {
    return _metricsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(MetricModel.fromDoc).toList());
  }

  Stream<List<MetricLogModel>> watchAllMetricLogs() {
    return _metricLogsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(MetricLogModel.fromDoc).toList());
  }

  Future<void> createMetric({
    required String name,
    required String unit,
    required String colorHex,
    double? initialValue,
    required String recordedDate,
    String? initialNote,
  }) async {
    final now = FieldValue.serverTimestamp();
    final batch = _db.batch();
    final metricRef = _metricsCol.doc();
    batch.set(metricRef, {
      'name': name.trim(),
      'unit': unit.trim(),
      'color': colorHex,
      'isArchived': false,
      'createdAt': now,
    });

    if (initialValue != null) {
      final cleanNote = (initialNote ?? '').trim();
      batch.set(_metricLogsCol.doc(), {
        'metricId': metricRef.id,
        'value': initialValue,
        'recordedDate': recordedDate,
        'note': cleanNote.isEmpty ? null : cleanNote,
        'createdAt': now,
      });
    }
    await batch.commit();
  }

  Future<void> addMetricLog({
    required String metricId,
    required double value,
    required String recordedDate,
    String? note,
  }) async {
    final cleanNote = (note ?? '').trim();
    await _metricLogsCol.add({
      'metricId': metricId,
      'value': value,
      'recordedDate': recordedDate,
      'note': cleanNote.isEmpty ? null : cleanNote,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMetricLog(String logId) async {
    await _metricLogsCol.doc(logId).delete();
  }

  Future<void> setMetricArchived(String metricId, bool archived) async {
    await _metricsCol.doc(metricId).update({'isArchived': archived});
  }

  Future<void> deleteMetricPermanent(String metricId) async {
    final logsSnap =
        await _metricLogsCol.where('metricId', isEqualTo: metricId).get();
    final refs = <DocumentReference<Map<String, dynamic>>>[
      for (final doc in logsSnap.docs) doc.reference,
      _metricsCol.doc(metricId),
    ];
    await _deleteRefsInBatches(refs);
  }

  // ===========================================================================
  // PHẦN 7: LỊCH LIFELOG & NGÀY ĐÁNH DẤU SAO ⭐ (NHỊP 4)
  // ===========================================================================

  Stream<List<CalendarEventModel>> watchAllCalendarEvents() {
    return _calendarEventsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(CalendarEventModel.fromDoc).toList());
  }

  Future<void> createCalendarEvent({
    required String title,
    required String eventDate,
    required bool isRecurringYearly,
    String? note,
  }) async {
    final cleanNote = (note ?? '').trim();
    await _calendarEventsCol.add({
      'title': title.trim(),
      'eventDate': eventDate,
      'isRecurringYearly': isRecurringYearly,
      'note': cleanNote.isEmpty ? null : cleanNote,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCalendarEvent({
    required String eventId,
    required String title,
    required bool isRecurringYearly,
    String? note,
  }) async {
    final cleanNote = (note ?? '').trim();
    await _calendarEventsCol.doc(eventId).update({
      'title': title.trim(),
      'isRecurringYearly': isRecurringYearly,
      'note': cleanNote.isEmpty ? null : cleanNote,
    });
  }

  Future<void> deleteCalendarEvent(String eventId) async {
    await _calendarEventsCol.doc(eventId).delete();
  }

  Stream<List<StarredDayModel>> watchAllStarredDays() {
    return _starredDaysCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(StarredDayModel.fromDoc).toList());
  }

  Future<bool> toggleStarredDay(String dateIso) async {
    final docRef = _starredDaysCol.doc(dateIso);
    final snap = await docRef.get();
    if (snap.exists) {
      await docRef.delete();
      return false;
    } else {
      await docRef.set({
        'date': dateIso,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    }
  }

  // ===========================================================================
  // ADMIN: PHÂN QUYỀN 3 CẤP (SUPER_ADMIN / ADMIN / USER) & NGÀY LỄ HỆ THỐNG
  // ===========================================================================

  /// Khởi tạo & đồng bộ bản ghi vai trò cá nhân trong `user_roles/{uid}`.
  /// - Duy nhất `17vovanloi@gmail.com` tự động mang `super_admin`.
  /// - Các tài khoản khác giữ nguyên `role` hiện tại (hoặc `user` nếu mới tạo).
  Future<void> syncOwnRoleRecord({
    required String? email,
    required String displayName,
    String? username,
  }) async {
    final cleanEmail = (email ?? '').trim().toLowerCase();
    final cleanName =
        displayName.trim().isNotEmpty ? displayName.trim() : 'LifeLog User';
    final cleanUser = (username ?? '').trim().toLowerCase();
    final isSuper = isSuperAdminEmail(cleanEmail);
    final ref = _userRolesCol.doc(uid);

    try {
      final snap = await ref.get();
      if (!snap.exists) {
        await ref.set({
          'uid': uid,
          'email': cleanEmail,
          'displayName': cleanName,
          if (cleanUser.isNotEmpty) 'username': cleanUser,
          'role': isSuper
              ? UserRole.superAdmin.firestoreValue
              : UserRole.user.firestoreValue,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        final existingRole = snap.data()?['role'] as String?;
        final safeRole = isSuper
            ? UserRole.superAdmin.firestoreValue
            : (existingRole ?? UserRole.user.firestoreValue);
        await ref.update({
          'email': cleanEmail,
          'displayName': cleanName,
          if (cleanUser.isNotEmpty) 'username': cleanUser,
          'role': safeRole,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {}
  }

  /// Theo dõi vai trò thực tế của người dùng hiện tại (`super_admin` | `admin` | `user`).
  Stream<UserRole> watchUserRole(String? currentEmail) {
    if (isSuperAdminEmail(currentEmail)) {
      return Stream<UserRole>.value(UserRole.superAdmin);
    }
    return _userRolesCol.doc(uid).snapshots().map((snap) {
      final data = snap.data();
      return UserRole.fromFirestore(
        data?['role'] as String?,
        email: currentEmail ?? (data?['email'] as String?),
      );
    });
  }

  /// Dành riêng cho Admin / Super Admin: theo dõi danh sách toàn bộ tài khoản để phân quyền.
  Stream<List<ManagedAccountModel>> watchAllManagedAccounts() {
    return _userRolesCol.snapshots().map((snap) {
      final list = snap.docs.map(ManagedAccountModel.fromDoc).toList();
      list.sort((a, b) {
        final rankDiff =
            a.effectiveRole.index.compareTo(b.effectiveRole.index);
        if (rankDiff != 0) return rankDiff;
        return a.displayName
            .toLowerCase()
            .compareTo(b.displayName.toLowerCase());
      });
      return list;
    });
  }

  /// Cấp hoặc gỡ quyền Admin cho tài khoản mục tiêu theo đúng quy tắc 3 cấp:
  /// - `super_admin` (`17vovanloi@gmail.com`): nâng `user -> admin` và gỡ `admin -> user`.
  /// - `admin` thường: CHỈ được nâng `user -> admin`, TUYỆT ĐỐI không thể gỡ lẫn nhau.
  Future<void> updateAccountRole({
    required ManagedAccountModel target,
    required UserRole actorRole,
    required UserRole newRole,
    required String actorUid,
  }) async {
    if (isSuperAdminEmail(target.email) || newRole == UserRole.superAdmin) {
      throw const FormatException(
        'Quyền Admin của Admin chỉ dành duy nhất cho tài khoản 17vovanloi@gmail.com.',
      );
    }
    if (newRole == UserRole.admin) {
      if (!UserRole.canGrantAdmin(
        actorRole: actorRole,
        targetRole: target.effectiveRole,
      )) {
        throw const FormatException(
          'Bạn không có quyền cấp Admin cho tài khoản này.',
        );
      }
    } else if (newRole == UserRole.user) {
      if (!UserRole.canRevokeAdmin(
        actorRole: actorRole,
        targetRole: target.effectiveRole,
        targetEmail: target.email,
      )) {
        throw const FormatException(
          'Chỉ duy nhất Admin của Admin (17vovanloi@gmail.com) mới có thể gỡ quyền Admin khác!',
        );
      }
    }
    await _userRolesCol.doc(target.uid).update({
      'role': newRole.firestoreValue,
      'updatedBy': actorUid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<bool> watchIsAdmin([String? currentEmail]) {
    return watchUserRole(currentEmail).map((role) => role.isAdmin);
  }

  Stream<List<SystemHolidayOverrideModel>> watchSystemHolidayOverrides() {
    return _systemHolidayOverridesCol.snapshots().map(
          (snap) => snap.docs.map(SystemHolidayOverrideModel.fromDoc).toList(),
        );
  }

  Future<void> upsertSystemHolidayOverride({
    required String holidayKey,
    required String title,
    required String note,
    required int month,
    required int day,
    required bool isLunar,
    bool isDeleted = false,
    bool isCustomSystem = false,
  }) async {
    await _systemHolidayOverridesCol.doc(holidayKey).set({
      'title': title.trim(),
      'note': note.trim(),
      'month': month,
      'day': day,
      'isLunar': isLunar,
      'isDeleted': isDeleted,
      'isCustomSystem': isCustomSystem,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createAdminSystemHoliday({
    required String title,
    required String note,
    required int month,
    required int day,
    required bool isLunar,
  }) async {
    final ref = _systemHolidayOverridesCol.doc();
    await ref.set({
      'title': title.trim(),
      'note': note.trim(),
      'month': month,
      'day': day,
      'isLunar': isLunar,
      'isDeleted': false,
      'isCustomSystem': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCustomAdminSystemHoliday(String holidayKey) async {
    await _systemHolidayOverridesCol.doc(holidayKey).delete();
  }

  Future<void> resetAllSystemHolidayOverrides() async {
    final snap = await _systemHolidayOverridesCol.get();
    if (snap.docs.isEmpty) return;
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ===========================================================================
  // PHẦN 8: NHẬT KÝ HẰNG NGÀY, THƯ GỬI TƯƠNG LAI & MỤC TIÊU CUỘC ĐỜI
  // ===========================================================================

  Stream<List<JournalEntryModel>> watchAllJournalEntries() {
    return _journalEntriesCol
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(JournalEntryModel.fromDoc).toList());
  }

  Future<void> addJournalEntry({
    required String content,
    required String entryDate,
    JournalMood? mood,
  }) async {
    await _journalEntriesCol.add({
      'content': content.trim(),
      'entryDate': entryDate,
      'writtenTime': AppDateUtils.nowTimeHm(),
      if (mood != null) 'mood': mood.value,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Chỉnh sửa nội dung & cảm xúc của một dòng nhật ký đã lưu.
  Future<void> updateJournalEntry({
    required String entryId,
    required String content,
    JournalMood? mood,
    bool clearMood = false,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;
    await _journalEntriesCol.doc(entryId).update({
      'content': trimmed,
      if (clearMood)
        'mood': FieldValue.delete()
      else if (mood != null)
        'mood': mood.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteJournalEntry(String entryId) async {
    await _journalEntriesCol.doc(entryId).delete();
  }

  Stream<List<FutureLetterModel>> watchAllFutureLetters() {
    return _futureLettersCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(FutureLetterModel.fromDoc).toList());
  }

  /// Lưu ảnh/video gốc 100% HD của Thư gửi Tương lai lên Firestore riêng tư (dạng binary `Blob` tối ưu)
  /// đồng thời cache cục bộ trên thiết bị để mở tức thì khi offline.
  Future<void> uploadFutureLetterMediaBytes({
    required String mediaId,
    required Uint8List bytes,
    String? type,
    String? fileName,
  }) async {
    if (mediaId.isEmpty || bytes.isEmpty) return;
    try {
      await LocalMediaStore.instance
          .writeBytes(_futureLetterMediaNamespace, mediaId, bytes);
      if (bytes.length <= 6 * 1024 * 1024) {
        MomentPhotoCache.instance.put('fl_$mediaId', bytes);
      }
    } catch (_) {}

    final docRef = _futureLetterMediaCol.doc(mediaId);
    final cleanType =
        (type ?? '').trim().isNotEmpty ? type!.trim() : 'image';
    final cleanName = (fileName ?? '').trim();
    final chunks = splitBinaryChunks(bytes);
    if (bytes.length <= cloudMediaChunkRawBytes) {
      await docRef.set({
        'type': cleanType,
        if (cleanName.isNotEmpty) 'fileName': cleanName,
        'sizeBytes': bytes.length,
        'chunkCount': 0,
        'isHdOriginal': true,
        'encoding': 'binary_blob',
        'inlineBlob': Blob(bytes),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    await docRef.set({
      'type': cleanType,
      if (cleanName.isNotEmpty) 'fileName': cleanName,
      'sizeBytes': bytes.length,
      'chunkCount': chunks.length,
      'isHdOriginal': true,
      'encoding': 'binary_blob',
      'createdAt': FieldValue.serverTimestamp(),
    });
    for (int start = 0; start < chunks.length; start += 6) {
      final end = (start + 6 > chunks.length) ? chunks.length : start + 6;
      await Future.wait([
        for (int i = start; i < end; i++)
          _futureLetterMediaChunksCol
              .doc('${mediaId}_${i.toString().padLeft(4, '0')}')
              .set({
            'mediaId': mediaId,
            'index': i,
            'dataBlob': Blob(chunks[i]),
          }),
      ]);
    }
  }

  /// Xóa hẳn ảnh/video Thư gửi Tương lai khỏi cả bộ nhớ cache trên máy lẫn Cloud Firestore.
  Future<void> deleteFutureLetterMedia(String mediaId) async {
    if (mediaId.isEmpty) return;
    try {
      await LocalMediaStore.instance
          .deleteBytes(_futureLetterMediaNamespace, mediaId);
    } catch (_) {}
    MomentPhotoCache.instance.evict(['fl_$mediaId']);

    final docRef = _futureLetterMediaCol.doc(mediaId);
    final refsToDelete = <String, DocumentReference<Map<String, dynamic>>>{};
    try {
      final snap = await docRef.get();
      if (snap.exists) {
        final chunkCount = (snap.data()?['chunkCount'] as num?)?.toInt() ?? 0;
        for (int i = 0; i < chunkCount; i++) {
          final cRef = _futureLetterMediaChunksCol
              .doc('${mediaId}_${i.toString().padLeft(4, '0')}');
          refsToDelete[cRef.path] = cRef;
        }
        refsToDelete[docRef.path] = docRef;
      }
    } catch (_) {}
    try {
      final chunkQuery = await _futureLetterMediaChunksCol
          .where('mediaId', isEqualTo: mediaId)
          .get();
      for (final cDoc in chunkQuery.docs) {
        refsToDelete[cDoc.reference.path] = cDoc.reference;
      }
    } catch (_) {}
    if (refsToDelete.isNotEmpty) {
      try {
        await _deleteDocRefsInBatches(refsToDelete.values);
      } catch (_) {}
    }
  }

  Future<Uint8List?> loadFutureLetterMediaBytes(String mediaId) async {
    if (mediaId.isEmpty) return null;
    final cacheKey = 'fl_$mediaId';
    final cached = MomentPhotoCache.instance.getCached(cacheKey);
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final bytes = await LocalMediaStore.instance
          .readBytes(_futureLetterMediaNamespace, mediaId);
      if (bytes != null && bytes.isNotEmpty) {
        if (bytes.length <= 6 * 1024 * 1024) {
          MomentPhotoCache.instance.put(cacheKey, bytes);
        }
        return bytes;
      }
    } catch (_) {}

    try {
      final doc = await _futureLetterMediaCol.doc(mediaId).get();
      final data = doc.data();
      if (data == null) return null;
      Uint8List? decoded = decodeFirestoreBytes(
        blobField: data['inlineBlob'],
        base64Field: data['inlineBase64'],
      );
      if (decoded == null) {
        final chunkCount = (data['chunkCount'] as num?)?.toInt() ?? 0;
        if (chunkCount > 0) {
          final builder = BytesBuilder(copy: false);
          for (int start = 0; start < chunkCount; start += 8) {
            final end = (start + 8 > chunkCount) ? chunkCount : start + 8;
            final snaps = await Future.wait([
              for (int i = start; i < end; i++)
                _futureLetterMediaChunksCol
                    .doc('${mediaId}_${i.toString().padLeft(4, '0')}')
                    .get(),
            ]);
            for (final cDoc in snaps) {
              final cData = cDoc.data();
              final part = decodeFirestoreBytes(
                blobField: cData?['dataBlob'],
                base64Field: cData?['data'],
              );
              if (part == null) return null;
              builder.add(part);
            }
          }
          decoded = builder.takeBytes();
        }
      }
      if (decoded != null && decoded.isNotEmpty) {
        try {
          await LocalMediaStore.instance
              .writeBytes(_futureLetterMediaNamespace, mediaId, decoded);
        } catch (_) {}
        if (decoded.length <= 6 * 1024 * 1024) {
          MomentPhotoCache.instance.put(cacheKey, decoded);
        }
      }
      return decoded;
    } catch (_) {
      return null;
    }
  }

  Future<void> createFutureLetter({
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment> mediaItems = const <NoteMediaAttachment>[],
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
  }) async {
    final metaById = <String, NoteMediaAttachment>{
      for (final item in mediaItems) item.id: item,
    };
    for (final entry in mediaBytesToSave.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      final meta = metaById[entry.key];
      await uploadFutureLetterMediaBytes(
        mediaId: entry.key,
        bytes: entry.value,
        type: meta?.type,
        fileName: meta?.fileName,
      );
    }
    final now = FieldValue.serverTimestamp();
    await _futureLettersCol.add({
      'title': title.trim(),
      'content': content.trim(),
      'writtenDate': AppDateUtils.todayIso(),
      'writtenTime': AppDateUtils.nowTimeHm(),
      'deliverDate': deliverDate,
      'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
      'isRead': false,
      'isArchived': false,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> updateFutureLetter({
    required FutureLetterModel existing,
    required String title,
    required String content,
    required String deliverDate,
    List<NoteMediaAttachment>? mediaItems,
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
    List<String> removedMediaIds = const <String>[],
  }) async {
    // Bảo vệ quy tắc niêm phong ngay cả ở tầng repository:
    // 1) Chỉ cho sửa khi còn hạn sửa
    // 2) KHÔNG cho rút ngắn ngày nhận thư sớm hơn ngày nhận ban đầu!
    if (!existing.canEdit()) return;
    final metaById = <String, NoteMediaAttachment>{
      for (final item in mediaItems ?? const <NoteMediaAttachment>[])
        item.id: item,
    };
    for (final entry in mediaBytesToSave.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      final meta = metaById[entry.key];
      await uploadFutureLetterMediaBytes(
        mediaId: entry.key,
        bytes: entry.value,
        type: meta?.type,
        fileName: meta?.fileName,
      );
    }
    for (final removedId in removedMediaIds) {
      await deleteFutureLetterMedia(removedId);
    }
    final safeDeliverDate = deliverDate.compareTo(existing.deliverDate) < 0
        ? existing.deliverDate
        : deliverDate;
    await _futureLettersCol.doc(existing.id).update({
      'title': title.trim(),
      'content': content.trim(),
      'deliverDate': safeDeliverDate,
      if (mediaItems != null)
        'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markFutureLetterRead(String letterId) async {
    await _futureLettersCol.doc(letterId).update({'isRead': true});
  }

  Future<void> setFutureLetterArchived(
    FutureLetterModel letter,
    bool archived,
  ) async {
    if (!letter.canArchive()) return;
    await _futureLettersCol.doc(letter.id).update({
      'isArchived': archived,
      if (archived && !letter.isRead) 'isRead': true,
    });
  }

  Future<void> deleteFutureLetter(FutureLetterModel letter) async {
    if (!letter.canDelete()) return;
    for (final media in letter.mediaItems) {
      await deleteFutureLetterMedia(media.id);
    }
    await _futureLettersCol.doc(letter.id).delete();
  }

  Stream<List<LifeGoalSectionModel>> watchAllLifeGoalSections() {
    return _lifeGoalSectionsCol
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => LifeGoalSectionModel.sortSections(
            snap.docs.map(LifeGoalSectionModel.fromDoc).toList(),
          ),
        );
  }

  Future<String> createLifeGoalSection({
    required String title,
    required String colorHex,
    String? iconKey,
    int? sortOrder,
  }) async {
    final now = FieldValue.serverTimestamp();
    final ref = _lifeGoalSectionsCol.doc();
    final effectiveOrder =
        sortOrder ?? -DateTime.now().millisecondsSinceEpoch;
    await ref.set({
      'title': title.trim(),
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'sortOrder': effectiveOrder,
      'createdAt': now,
      'updatedAt': now,
    });
    return ref.id;
  }

  /// Lưu thứ tự kéo-thả mới của các Phần Mục tiêu Cuộc đời (`sortOrder = 0..n-1`).
  Future<void> reorderLifeGoalSections(List<String> orderedIds) async {
    if (orderedIds.isEmpty) return;
    final batch = _db.batch();
    final now = FieldValue.serverTimestamp();
    for (int i = 0; i < orderedIds.length; i++) {
      final id = orderedIds[i].trim();
      if (id.isEmpty) continue;
      batch.set(
        _lifeGoalSectionsCol.doc(id),
        {'sortOrder': i, 'updatedAt': now},
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<void> updateLifeGoalSection({
    required String sectionId,
    required String title,
    required String colorHex,
    String? iconKey,
  }) async {
    await _lifeGoalSectionsCol.doc(sectionId).update({
      'title': title.trim(),
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Xóa Phần mục tiêu cuộc đời VÀ xóa toàn bộ mục tiêu thuộc riêng phần đó
  /// (mục tiêu thuộc phần nào thì chỉ thuộc về phần đó, không tự đổ sang Cả đời).
  Future<void> deleteLifeGoalSection(String sectionId) async {
    final goalsSnap = await _lifeGoalsCol
        .where('sectionId', isEqualTo: sectionId)
        .get();
    final refsToDelete = <DocumentReference<Map<String, dynamic>>>[
      for (final d in goalsSnap.docs) d.reference,
      _lifeGoalSectionsCol.doc(sectionId),
    ];
    await _deleteRefsInBatches(refsToDelete);
  }

  Stream<List<LifeGoalModel>> watchAllLifeGoals() {
    return _lifeGoalsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(LifeGoalModel.fromDoc).toList());
  }

  Future<void> createLifeGoal({
    required String title,
    String? note,
    String? targetMilestone,
    LifeGoalCategory category = LifeGoalCategory.lifetime,
    String? sectionId,
    List<LifeGoalStep> steps = const <LifeGoalStep>[],
  }) async {
    final cleanSection = (sectionId ?? '').trim();
    final validSteps =
        steps.where((s) => s.title.trim().isNotEmpty).toList();
    final allStepsDone =
        validSteps.isNotEmpty && validSteps.every((s) => s.isDone);
    await _lifeGoalsCol.add({
      'title': title.trim(),
      'note': (note ?? '').trim().isEmpty ? null : note!.trim(),
      'targetMilestone': (targetMilestone ?? '').trim().isEmpty
          ? null
          : targetMilestone!.trim(),
      'category': category.firestoreValue,
      'sectionId': cleanSection.isEmpty ? null : cleanSection,
      'steps': validSteps.map((s) => s.toMap()).toList(),
      'isCompleted': allStepsDone,
      'isArchived': false,
      'completedAt': allStepsDone ? FieldValue.serverTimestamp() : null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateLifeGoal({
    required String goalId,
    required String title,
    String? note,
    String? targetMilestone,
    LifeGoalCategory category = LifeGoalCategory.lifetime,
    String? sectionId,
    List<LifeGoalStep>? steps,
  }) async {
    final cleanSection = (sectionId ?? '').trim();
    final validSteps = steps
        ?.where((s) => s.title.trim().isNotEmpty)
        .toList();
    final hasSteps = validSteps != null && validSteps.isNotEmpty;
    final allStepsDone = hasSteps && validSteps.every((s) => s.isDone);
    await _lifeGoalsCol.doc(goalId).update({
      'title': title.trim(),
      'note': (note ?? '').trim().isEmpty ? null : note!.trim(),
      'targetMilestone': (targetMilestone ?? '').trim().isEmpty
          ? null
          : targetMilestone!.trim(),
      'category': category.firestoreValue,
      'sectionId': cleanSection.isEmpty ? null : cleanSection,
      if (validSteps != null)
        'steps': validSteps.map((s) => s.toMap()).toList(),
      if (hasSteps) 'isCompleted': allStepsDone,
      if (hasSteps)
        'completedAt': allStepsDone ? FieldValue.serverTimestamp() : null,
    });
  }

  /// Cập nhật checklist lộ trình & đồng bộ 2 chiều trạng thái hoàn thành mục tiêu:
  /// - Tick hết tất cả bước -> tự động đánh dấu hoàn thành mục tiêu.
  /// - Bỏ tick bất kỳ bước nào -> tự động bỏ hoàn thành (và bỏ lưu trữ nếu đang lưu).
  Future<void> updateLifeGoalSteps(
    String goalId,
    List<LifeGoalStep> steps,
  ) async {
    final validSteps =
        steps.where((s) => s.title.trim().isNotEmpty).toList();
    final hasSteps = validSteps.isNotEmpty;
    final allStepsDone = hasSteps && validSteps.every((s) => s.isDone);
    await _lifeGoalsCol.doc(goalId).update({
      'steps': validSteps.map((s) => s.toMap()).toList(),
      if (hasSteps) 'isCompleted': allStepsDone,
      if (hasSteps)
        'completedAt': allStepsDone ? FieldValue.serverTimestamp() : null,
      if (hasSteps && !allStepsDone) 'isArchived': false,
    });
  }

  /// Bật / tắt trạng thái hoàn thành mục tiêu & đồng bộ ngược toàn bộ bước lộ trình:
  /// - Tick hoàn thành -> tick hết mọi bước lộ trình (`isDone = true`).
  /// - Bỏ hoàn thành -> bỏ tick mọi bước (`isDone = false`) & bỏ lưu trữ.
  Future<void> toggleLifeGoalCompleted(LifeGoalModel goal) async {
    final nextDone = !goal.isCompleted;
    await _lifeGoalsCol.doc(goal.id).update({
      'isCompleted': nextDone,
      'completedAt': nextDone ? FieldValue.serverTimestamp() : null,
      if (!nextDone) 'isArchived': false,
      if (goal.steps.isNotEmpty)
        'steps': goal.steps
            .map((s) => s.copyWith(isDone: nextDone).toMap())
            .toList(),
    });
  }

  Future<void> setLifeGoalArchived(String goalId, bool archived) async {
    await _lifeGoalsCol.doc(goalId).update({'isArchived': archived});
  }

  Future<void> toggleLifeGoalStarred({
    required String goalId,
    required bool starred,
  }) async {
    await _lifeGoalsCol.doc(goalId).update({'isStarred': starred});
  }

  Future<void> deleteLifeGoal(String goalId) async {
    await _lifeGoalsCol.doc(goalId).delete();
  }

  // ===========================================================================
  // PHẦN 8B: GHI CHÚ VĨNH VIỄN (CHIA PHẦN / THƯ MỤC + ĐÍNH KÈM ẢNH & VIDEO)
  // ===========================================================================

  Stream<List<PermanentNoteSectionModel>> watchAllPermanentNoteSections() {
    return _permanentNoteSectionsCol
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => PermanentNoteSectionModel.sortSections(
            snap.docs.map(PermanentNoteSectionModel.fromDoc).toList(),
          ),
        );
  }

  Future<String> createPermanentNoteSection({
    required String title,
    required String colorHex,
    String? iconKey,
    int? sortOrder,
  }) async {
    final now = FieldValue.serverTimestamp();
    final ref = _permanentNoteSectionsCol.doc();
    final effectiveOrder =
        sortOrder ?? -DateTime.now().millisecondsSinceEpoch;
    await ref.set({
      'title': title.trim(),
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'sortOrder': effectiveOrder,
      'createdAt': now,
      'updatedAt': now,
    });
    return ref.id;
  }

  /// Lưu thứ tự kéo-thả mới của các Phần Ghi chú Vĩnh viễn (`sortOrder = 0..n-1`).
  Future<void> reorderPermanentNoteSections(List<String> orderedIds) async {
    if (orderedIds.isEmpty) return;
    final batch = _db.batch();
    final now = FieldValue.serverTimestamp();
    for (int i = 0; i < orderedIds.length; i++) {
      final id = orderedIds[i].trim();
      if (id.isEmpty) continue;
      batch.set(
        _permanentNoteSectionsCol.doc(id),
        {'sortOrder': i, 'updatedAt': now},
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<void> updatePermanentNoteSection({
    required String sectionId,
    required String title,
    required String colorHex,
    String? iconKey,
  }) async {
    await _permanentNoteSectionsCol.doc(sectionId).update({
      'title': title.trim(),
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Xóa Phần ghi chú và chuyển an toàn mọi ghi chú bên trong về "Ghi chú chung" (`sectionId: null`).
  Future<void> deletePermanentNoteSection(String sectionId) async {
    final notesSnap = await _permanentNotesCol
        .where('sectionId', isEqualTo: sectionId)
        .get();
    final noteDocs = notesSnap.docs;
    for (int start = 0; start < noteDocs.length; start += 400) {
      final end =
          (start + 400 > noteDocs.length) ? noteDocs.length : start + 400;
      final batch = _db.batch();
      for (int i = start; i < end; i++) {
        batch.update(noteDocs[i].reference, {
          'sectionId': null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
    await _permanentNoteSectionsCol.doc(sectionId).delete();
  }

  Stream<List<PermanentNoteModel>> watchAllPermanentNotes() {
    return _permanentNotesCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(PermanentNoteModel.fromDoc).toList());
  }

  Future<Uint8List?> loadNoteMediaBytes(String mediaId) async {
    if (mediaId.isEmpty) return null;
    final cacheKey = 'note_$mediaId';
    final cached = MomentPhotoCache.instance.getCached(cacheKey);
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final bytes = await LocalMediaStore.instance
          .readBytes(_noteMediaNamespace, mediaId);
      if (bytes != null && bytes.isNotEmpty) {
        if (bytes.length <= 6 * 1024 * 1024) {
          MomentPhotoCache.instance.put(cacheKey, bytes);
        }
        return bytes;
      }
    } catch (_) {}
    return null;
  }

  Future<void> createPermanentNote({
    String? title,
    required String content,
    String? extraContent,
    required String colorHex,
    String? iconKey,
    String? sectionId,
    bool hasDoneCheckbox = false,
    bool isDone = false,
    List<NoteMediaAttachment> mediaItems = const <NoteMediaAttachment>[],
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
  }) async {
    for (final entry in mediaBytesToSave.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      await LocalMediaStore.instance
          .writeBytes(_noteMediaNamespace, entry.key, entry.value);
      if (entry.value.length <= 6 * 1024 * 1024) {
        MomentPhotoCache.instance.put('note_${entry.key}', entry.value);
      }
    }

    final cleanSection = (sectionId ?? '').trim();
    final cleanExtra = (extraContent ?? '').trim();
    final now = FieldValue.serverTimestamp();
    await _permanentNotesCol.add({
      'title': (title ?? '').trim(),
      'content': content.trim(),
      if (cleanExtra.isNotEmpty) 'extraContent': cleanExtra,
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'sectionId': cleanSection.isEmpty ? null : cleanSection,
      'hasDoneCheckbox': hasDoneCheckbox,
      'isDone': hasDoneCheckbox ? isDone : false,
      'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> updatePermanentNote({
    required String noteId,
    String? title,
    required String content,
    String? extraContent,
    required String colorHex,
    String? iconKey,
    String? sectionId,
    bool? hasDoneCheckbox,
    bool? isDone,
    List<NoteMediaAttachment>? mediaItems,
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
    List<String> removedMediaIds = const <String>[],
  }) async {
    for (final entry in mediaBytesToSave.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      await LocalMediaStore.instance
          .writeBytes(_noteMediaNamespace, entry.key, entry.value);
      if (entry.value.length <= 6 * 1024 * 1024) {
        MomentPhotoCache.instance.put('note_${entry.key}', entry.value);
      }
    }
    for (final removedId in removedMediaIds) {
      if (removedId.isEmpty) continue;
      try {
        await LocalMediaStore.instance
            .deleteBytes(_noteMediaNamespace, removedId);
      } catch (_) {}
      MomentPhotoCache.instance.evict(['note_$removedId']);
    }

    final cleanSection = (sectionId ?? '').trim();
    final cleanExtra = extraContent?.trim();
    await _permanentNotesCol.doc(noteId).update({
      'title': (title ?? '').trim(),
      'content': content.trim(),
      if (cleanExtra != null)
        'extraContent':
            cleanExtra.isEmpty ? FieldValue.delete() : cleanExtra,
      'color': colorHex,
      if (iconKey != null && iconKey.trim().isNotEmpty) 'icon': iconKey.trim(),
      'sectionId': cleanSection.isEmpty ? null : cleanSection,
      'hasDoneCheckbox': ?hasDoneCheckbox,
      'isDone': ?isDone,
      if (mediaItems != null)
        'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Đánh dấu hoặc bỏ dấu tick hoàn thành (Done) cho 1 Ghi chú Vĩnh viễn.
  Future<void> togglePermanentNoteDone({
    required String noteId,
    required bool isDone,
  }) async {
    await _permanentNotesCol.doc(noteId).update({
      'isDone': isDone,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Đánh dấu hoặc bỏ dấu sao cho 1 Ghi chú Vĩnh viễn.
  Future<void> togglePermanentNoteStarred({
    required String noteId,
    required bool starred,
  }) async {
    await _permanentNotesCol.doc(noteId).update({
      'isStarred': starred,
    });
  }

  Future<void> deletePermanentNote(
    String noteId, {
    List<String> mediaIds = const <String>[],
  }) async {
    for (final mediaId in mediaIds) {
      if (mediaId.isEmpty) continue;
      try {
        await LocalMediaStore.instance
            .deleteBytes(_noteMediaNamespace, mediaId);
      } catch (_) {}
      MomentPhotoCache.instance.evict(['note_$mediaId']);
    }
    await _permanentNotesCol.doc(noteId).delete();
  }

  // ===========================================================================
  // PHẦN 9: KHOẢNH KHẮC (LƯU 100% ẢNH GỐC HD TRỰC TIẾP TRÊN LOCAL THIẾT BỊ)
  // - Ảnh mới lưu nguyên bản 100% HD trên bộ nhớ máy (0 tốn dung lượng Cloud, tốc độ tức thì).
  // - Vẫn tương thích ngược đọc lại ảnh cũ từng lưu trên Firestore nếu local chưa có.
  // ===========================================================================

  Future<LocalMediaStats> getLocalMomentsMediaStats() {
    return LocalMediaStore.instance.getStats(_momentsNamespace);
  }

  Stream<List<MomentModel>> watchAllMoments() {
    return _momentsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(MomentModel.fromDoc).toList());
  }

  Future<Uint8List?> loadMomentPhotoBytes(String photoId) async {
    if (photoId.isEmpty) return null;

    // 1. Đọc trực tiếp bản HD gốc 100% trên local thiết bị (0ms)
    try {
      final localBytes = await LocalMediaStore.instance
          .readBytes(_momentsNamespace, photoId);
      if (localBytes != null && localBytes.isNotEmpty) {
        return localBytes;
      }
    } catch (_) {}

    // 2. Dự phòng tương thích ngược: nếu là ảnh cũ từng tải lên Firestore -> đọc về & cache local
    try {
      final doc = await _momentPhotosCol.doc(photoId).get();
      final data = doc.data();
      if (data == null) return null;

      Uint8List? decoded;
      final chunkCount = (data['chunkCount'] as num?)?.toInt() ?? 1;
      if (chunkCount <= 1) {
        final b64 = data['data'] as String?;
        if (b64 != null && b64.isNotEmpty) {
          decoded = base64Decode(b64);
        }
      } else {
        final chunkDocs = await Future.wait(
          List.generate(
            chunkCount,
            (c) => _momentPhotoChunksCol.doc('${photoId}_$c').get(),
          ),
        );
        final buffer = StringBuffer();
        for (final chunkDoc in chunkDocs) {
          final part = chunkDoc.data()?['data'] as String?;
          if (part == null) return null;
          buffer.write(part);
        }
        decoded = base64Decode(buffer.toString());
      }

      if (decoded != null && decoded.isNotEmpty) {
        await LocalMediaStore.instance
            .writeBytes(_momentsNamespace, photoId, decoded);
      }
      return decoded;
    } catch (_) {
      return null;
    }
  }

  /// Lưu Khoảnh khắc mới: hỗ trợ tự do ảnh, video hoặc kết hợp ảnh + video gốc HD 100% lưu cục bộ máy.
  Future<void> createMoment({
    List<Uint8List> photoBytesList = const <Uint8List>[],
    List<({Uint8List bytes, String type, String? fileName})> mediaDrafts =
        const [],
    required String caption,
    required String momentDate,
    required String momentTime,
  }) async {
    final effectiveDrafts = mediaDrafts.isNotEmpty
        ? mediaDrafts
        : photoBytesList
            .map(
              (b) => (
                bytes: b,
                type: 'image',
                fileName: null as String?,
              ),
            )
            .toList();
    if (effectiveDrafts.isEmpty) return;

    final now = FieldValue.serverTimestamp();
    final momentRef = _momentsCol.doc();
    final photoIds = <String>[];
    final mediaItems = <NoteMediaAttachment>[];

    for (int i = 0; i < effectiveDrafts.length; i++) {
      final draft = effectiveDrafts[i];
      if (draft.bytes.isEmpty) continue;

      final mediaId = '${momentRef.id}_$i';
      photoIds.add(mediaId);
      mediaItems.add(
        NoteMediaAttachment(
          id: mediaId,
          type: draft.type == 'video' ? 'video' : 'image',
          fileName: draft.fileName,
        ),
      );

      // Lưu 100% ảnh/video gốc HD vào LocalMediaStore (không nén, không tốn Cloud Spark!)
      // Chỉ đưa vào RAM cache nếu <= 6MB để video nặng không chiếm RAM.
      if (draft.type != 'video' && draft.bytes.length <= 6 * 1024 * 1024) {
        MomentPhotoCache.instance.put(mediaId, draft.bytes);
      }
      await LocalMediaStore.instance
          .writeBytes(_momentsNamespace, mediaId, draft.bytes);
    }

    if (mediaItems.isEmpty) return;

    await momentRef.set({
      'caption': caption.trim(),
      'momentDate': momentDate,
      'momentTime': momentTime,
      'photoIds': photoIds,
      'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
      'photoCount': mediaItems.where((m) => m.isImage).length,
      'videoCount': mediaItems.where((m) => m.isVideo).length,
      'isHdOriginal': true,
      'storageMode': 'local',
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> updateMoment({
    required String momentId,
    required String caption,
    required String momentDate,
    required String momentTime,
  }) async {
    await _momentsCol.doc(momentId).update({
      'caption': caption.trim(),
      'momentDate': momentDate,
      'momentTime': momentTime,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMoment(MomentModel moment) async {
    final refsToDelete = <DocumentReference<Map<String, dynamic>>>[
      _momentsCol.doc(moment.id),
    ];
    final allIds = <String>{...moment.photoIds, ...moment.allMediaIds}.toList();

    for (final pid in allIds) {
      // Xóa bản local trên máy
      try {
        await LocalMediaStore.instance.deleteBytes(_momentsNamespace, pid);
      } catch (_) {}

      // Dọn thêm dữ liệu Cloud cũ nếu khoảnh khắc này từng lưu trên Firestore
      try {
        final photoDoc = await _momentPhotosCol.doc(pid).get();
        if (photoDoc.exists) {
          refsToDelete.add(_momentPhotosCol.doc(pid));
          final chunkCount =
              (photoDoc.data()?['chunkCount'] as num?)?.toInt() ?? 1;
          if (chunkCount > 1) {
            for (int c = 0; c < chunkCount; c++) {
              refsToDelete.add(_momentPhotoChunksCol.doc('${pid}_$c'));
            }
          }
        }
      } catch (_) {}
    }

    await _deleteRefsInBatches(refsToDelete);
    MomentPhotoCache.instance.evict(allIds);
  }

  // ===========================================================================
  // PHẦN 9B: HỌC TẬP & ALBUM TỪ VỰNG (TIẾNG ĐỨC + ĐA CHỦ ĐỀ, SRS NHẸ)
  // ===========================================================================

  Stream<List<StudyDeckModel>> watchAllStudyDecks() {
    return _studyDecksCol
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => StudyDeckModel.sortDecks(
            snap.docs.map(StudyDeckModel.fromDoc).toList(),
          ),
        );
  }

  Future<String> createStudyDeck({
    required String title,
    String? description,
    StudyDeckType deckType = StudyDeckType.german,
    String? groupName,
    String colorHex = '#18181B',
    String? iconKey,
    String? ttsLanguageTag,
    int? sortOrder,
  }) async {
    final now = FieldValue.serverTimestamp();
    final ref = _studyDecksCol.doc();
    final effectiveOrder = sortOrder ?? -DateTime.now().millisecondsSinceEpoch;
    final cleanDesc = (description ?? '').trim();
    final cleanGroup = (groupName ?? '').trim();
    final cleanIcon = (iconKey ?? '').trim();
    final cleanTts = (ttsLanguageTag ?? '').trim();
    await ref.set({
      'title': title.trim(),
      if (cleanDesc.isNotEmpty) 'description': cleanDesc,
      'deckType': deckType.firestoreValue,
      if (cleanGroup.isNotEmpty) 'groupName': cleanGroup,
      'color': colorHex,
      if (cleanIcon.isNotEmpty) 'icon': cleanIcon,
      'ttsLanguageTag': cleanTts.isEmpty ? deckType.defaultTtsLocale : cleanTts,
      'sortOrder': effectiveOrder,
      'createdAt': now,
      'updatedAt': now,
    });
    return ref.id;
  }

  Future<void> updateStudyDeck({
    required String deckId,
    required String title,
    String? description,
    required StudyDeckType deckType,
    String? groupName,
    required String colorHex,
    String? iconKey,
    String? ttsLanguageTag,
  }) async {
    final cleanDesc = (description ?? '').trim();
    final cleanGroup = (groupName ?? '').trim();
    final cleanIcon = (iconKey ?? '').trim();
    final cleanTts = (ttsLanguageTag ?? '').trim();
    await _studyDecksCol.doc(deckId).update({
      'title': title.trim(),
      'description': cleanDesc.isEmpty ? FieldValue.delete() : cleanDesc,
      'deckType': deckType.firestoreValue,
      'groupName': cleanGroup.isEmpty ? FieldValue.delete() : cleanGroup,
      'color': colorHex,
      if (cleanIcon.isNotEmpty) 'icon': cleanIcon,
      'ttsLanguageTag': cleanTts.isEmpty ? deckType.defaultTtsLocale : cleanTts,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Lưu thứ tự kéo-thả mới của các cuốn Album học tập (`sortOrder = 0..n-1`).
  Future<void> reorderStudyDecks(List<String> orderedIds) async {
    if (orderedIds.isEmpty) return;
    final batch = _db.batch();
    final now = FieldValue.serverTimestamp();
    for (int i = 0; i < orderedIds.length; i++) {
      final id = orderedIds[i].trim();
      if (id.isEmpty) continue;
      batch.set(
        _studyDecksCol.doc(id),
        {'sortOrder': i, 'updatedAt': now},
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  /// Xóa trọn vẹn 1 cuốn Album và toàn bộ thẻ từ vựng bên trong trên Firestore (chia lô 400 doc an toàn).
  /// Hợp nhất cả truy vấn trực tiếp trên Firestore lẫn `knownCardIds` hiện có để đảm bảo không sót thẻ mồ côi.
  Future<void> deleteStudyDeck(
    String deckId, {
    Iterable<String> knownCardIds = const <String>[],
  }) async {
    final cardsSnap =
        await _studyCardsCol.where('deckId', isEqualTo: deckId).get();
    final uniqueCardIds = <String>{
      for (final doc in cardsSnap.docs) doc.id,
      for (final id in knownCardIds)
        if (id.trim().isNotEmpty) id.trim(),
    };
    final refs = <DocumentReference<Map<String, dynamic>>>[
      for (final id in uniqueCardIds) _studyCardsCol.doc(id),
      _studyDecksCol.doc(deckId),
    ];
    await _deleteRefsInBatches(refs);
  }

  Stream<List<StudyCardModel>> watchAllStudyCards() {
    return _studyCardsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(StudyCardModel.fromDoc).toList());
  }

  /// Xây dựng payload thẻ tối ưu dung lượng Firestore:
  /// - Khi tạo mới (`forUpdate: false`): bỏ hoàn toàn các trường tùy chọn rỗng để tiết kiệm ~50% dung lượng doc.
  /// - Khi cập nhật (`forUpdate: true`): dùng `FieldValue.delete()` khi người dùng xóa trắng trường tùy chọn.
  Map<String, dynamic> _buildStudyCardFields({
    required String deckId,
    required String front,
    required String meaningVi,
    required bool forUpdate,
    String? meaningEn,
    String? article,
    String? partOfSpeech,
    String? extraForms,
    String? example,
    String? exampleVi,
    String? note,
    List<String>? customDistractors,
  }) {
    final map = <String, dynamic>{
      'deckId': deckId.trim(),
      'front': front.trim(),
      'meaningVi': meaningVi.trim(),
    };

    void putOpt(String key, String? raw) {
      final cleaned = (raw ?? '').trim();
      if (cleaned.isNotEmpty) {
        map[key] = cleaned;
      } else if (forUpdate) {
        map[key] = FieldValue.delete();
      }
    }

    putOpt('meaningEn', meaningEn);
    putOpt('article', article);
    putOpt('partOfSpeech', partOfSpeech);
    putOpt('extraForms', extraForms);
    putOpt('example', example);
    putOpt('exampleVi', exampleVi);
    putOpt('note', note);

    if (customDistractors != null) {
      final cleanDistractors = customDistractors
          .map((d) => d.trim())
          .where((d) => d.isNotEmpty)
          .toSet()
          .take(3)
          .toList();
      if (cleanDistractors.isNotEmpty) {
        map['customDistractors'] = cleanDistractors;
      } else if (forUpdate) {
        map['customDistractors'] = FieldValue.delete();
      }
    }

    return map;
  }

  Future<String> createStudyCard({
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
    List<String> customDistractors = const <String>[],
  }) async {
    final now = FieldValue.serverTimestamp();
    final ref = _studyCardsCol.doc();
    await ref.set({
      ..._buildStudyCardFields(
        deckId: deckId,
        front: front,
        meaningVi: meaningVi,
        forUpdate: false,
        meaningEn: meaningEn,
        article: article,
        partOfSpeech: partOfSpeech,
        extraForms: extraForms,
        example: example,
        exampleVi: exampleVi,
        note: note,
        customDistractors: customDistractors,
      ),
      'createdAt': now,
      'updatedAt': now,
    });
    return ref.id;
  }

  /// Thêm nhanh hàng loạt thẻ từ dán văn bản (chia lô 400 doc, chỉ ghi trường có dữ liệu).
  Future<int> createStudyCardsBatch({
    required String deckId,
    required List<StudyBulkCardDraft> drafts,
  }) async {
    if (drafts.isEmpty) return 0;
    int added = 0;
    for (int start = 0; start < drafts.length; start += 400) {
      final end = (start + 400 > drafts.length) ? drafts.length : start + 400;
      final batch = _db.batch();
      final now = FieldValue.serverTimestamp();
      for (int i = start; i < end; i++) {
        final d = drafts[i];
        final ref = _studyCardsCol.doc();
        batch.set(ref, {
          ..._buildStudyCardFields(
            deckId: deckId,
            front: d.front,
            meaningVi: d.meaningVi,
            forUpdate: false,
            meaningEn: d.meaningEn,
            article: d.article,
            partOfSpeech: d.partOfSpeech,
            extraForms: d.extraForms,
            example: d.example,
            exampleVi: d.exampleVi,
          ),
          'createdAt': now,
          'updatedAt': now,
        });
        added++;
      }
      await batch.commit();
    }
    return added;
  }

  /// Cập nhật gộp các thẻ trùng khi dán hàng loạt (giữ lại thông tin cũ ở những cột bản dán để trống).
  Future<int> updateStudyCardsMergeBatch({
    required List<({StudyCardModel existing, StudyBulkCardDraft draft})> pairs,
  }) async {
    if (pairs.isEmpty) return 0;
    int updated = 0;
    for (int start = 0; start < pairs.length; start += 400) {
      final end = (start + 400 > pairs.length) ? pairs.length : start + 400;
      final batch = _db.batch();
      final now = FieldValue.serverTimestamp();
      for (int i = start; i < end; i++) {
        final existing = pairs[i].existing;
        final draft = pairs[i].draft;
        String? pick(String? next, String? prev) {
          final t = (next ?? '').trim();
          if (t.isNotEmpty) return t;
          final p = (prev ?? '').trim();
          return p.isEmpty ? null : p;
        }

        batch.update(_studyCardsCol.doc(existing.id), {
          ..._buildStudyCardFields(
            deckId: existing.deckId,
            front: draft.front,
            meaningVi: draft.meaningVi,
            forUpdate: true,
            meaningEn: pick(draft.meaningEn, existing.meaningEn),
            article: pick(draft.article, existing.article),
            partOfSpeech: pick(draft.partOfSpeech, existing.partOfSpeech),
            extraForms: pick(draft.extraForms, existing.extraForms),
            example: pick(draft.example, existing.example),
            exampleVi: pick(draft.exampleVi, existing.exampleVi),
            note: existing.note,
            customDistractors: existing.customDistractors,
          ),
          'updatedAt': now,
        });
        updated++;
      }
      await batch.commit();
    }
    return updated;
  }

  Future<void> updateStudyCard({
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
    List<String>? customDistractors,
  }) async {
    await _studyCardsCol.doc(cardId).update({
      ..._buildStudyCardFields(
        deckId: deckId,
        front: front,
        meaningVi: meaningVi,
        forUpdate: true,
        meaningEn: meaningEn,
        article: article,
        partOfSpeech: partOfSpeech,
        extraForms: extraForms,
        example: example,
        exampleVi: exampleVi,
        note: note,
        customDistractors: customDistractors,
      ),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleStudyCardStarred({
    required String cardId,
    required bool starred,
  }) async {
    await _studyCardsCol.doc(cardId).update({
      'isStarred': starred ? true : FieldValue.delete(),
    });
  }

  Future<void> recordStudyCardReview({
    required StudyCardModel card,
    required StudyReviewRating rating,
  }) async {
    final updated = card.applyReviewOutcome(rating);
    await _studyCardsCol.doc(card.id).update({
      'masteryLevel': updated.masteryLevel,
      'correctStreak': updated.correctStreak,
      'wrongCount': updated.wrongCount,
      'reviewCount': updated.reviewCount,
      'lastRating': updated.lastRating != null
          ? updated.lastRating!.firestoreValue
          : FieldValue.delete(),
      'nextReviewAt': updated.nextReviewAt != null
          ? Timestamp.fromDate(updated.nextReviewAt!)
          : FieldValue.delete(),
      'lastReviewedAt': updated.lastReviewedAt != null
          ? Timestamp.fromDate(updated.lastReviewedAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Đặt lại toàn bộ tiến độ ghi nhớ của 1 Album về trạng thái "Mới" (dọn gọn các trường SRS khỏi Firestore).
  Future<void> resetStudyDeckProgress(String deckId) async {
    final cardsSnap =
        await _studyCardsCol.where('deckId', isEqualTo: deckId).get();
    final docs = cardsSnap.docs;
    for (int start = 0; start < docs.length; start += 400) {
      final end = (start + 400 > docs.length) ? docs.length : start + 400;
      final batch = _db.batch();
      final now = FieldValue.serverTimestamp();
      for (int i = start; i < end; i++) {
        batch.update(docs[i].reference, {
          'masteryLevel': FieldValue.delete(),
          'correctStreak': FieldValue.delete(),
          'wrongCount': FieldValue.delete(),
          'reviewCount': FieldValue.delete(),
          'lastRating': FieldValue.delete(),
          'nextReviewAt': FieldValue.delete(),
          'lastReviewedAt': FieldValue.delete(),
          'updatedAt': now,
        });
      }
      await batch.commit();
    }
  }

  /// Nhập gói sao lưu riêng phần Học tập (`.json`), tự khớp Album trùng tên & bỏ qua từ trùng.
  Future<({int addedDecks, int addedCards, int skippedDuplicates})>
      importStudyBackupPayload({
    required StudyJsonBackupPayload payload,
    required List<StudyDeckModel> existingDecks,
    required List<StudyCardModel> existingCards,
  }) async {
    final deckIdMap = <String, String>{};
    final deckTypeByTargetId = <String, StudyDeckType>{
      for (final d in existingDecks) d.id: d.deckType,
    };
    int addedDecks = 0;

    String normTitle(String s) =>
        s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

    for (final incoming in payload.decks) {
      StudyDeckModel? match;
      for (final ex in existingDecks) {
        if (ex.id == incoming.id ||
            (normTitle(ex.title) == normTitle(incoming.title) &&
                ex.deckType == incoming.deckType)) {
          match = ex;
          break;
        }
      }
      if (match != null) {
        deckIdMap[incoming.id] = match.id;
      } else {
        final newId = await createStudyDeck(
          title: incoming.title,
          description: incoming.description,
          deckType: incoming.deckType,
          groupName: incoming.groupName,
          colorHex: incoming.colorHex,
          iconKey: incoming.iconKey,
          ttsLanguageTag: incoming.ttsLanguageTag,
          sortOrder: incoming.sortOrder,
        );
        deckIdMap[incoming.id] = newId;
        deckTypeByTargetId[newId] = incoming.deckType;
        addedDecks++;
      }
    }

    // Gom danh sách thẻ hiện có theo từng Album đích để lọc trùng chính xác
    final cardsByDeck = <String, List<StudyCardModel>>{};
    for (final c in existingCards) {
      cardsByDeck.putIfAbsent(c.deckId, () => <StudyCardModel>[]).add(c);
    }

    final toInsert = <({String targetDeckId, StudyCardModel card})>[];
    int skippedDups = 0;

    for (final card in payload.cards) {
      final targetDeckId = deckIdMap[card.deckId];
      if (targetDeckId == null) continue;
      final dType = deckTypeByTargetId[targetDeckId] ?? StudyDeckType.german;
      final pool = cardsByDeck.putIfAbsent(targetDeckId, () => <StudyCardModel>[]);
      final dup = StudyDuplicateFinder.findDuplicateInDeck(
        front: card.front,
        article: card.article,
        deckType: dType,
        deckCards: pool,
      );
      if (dup != null) {
        skippedDups++;
        continue;
      }
      pool.add(card.copyWith(deckId: targetDeckId));
      toInsert.add((targetDeckId: targetDeckId, card: card));
    }

    for (int start = 0; start < toInsert.length; start += 400) {
      final end =
          (start + 400 > toInsert.length) ? toInsert.length : start + 400;
      final batch = _db.batch();
      final now = FieldValue.serverTimestamp();
      for (int i = start; i < end; i++) {
        final entry = toInsert[i];
        final c = entry.card;
        final ref = _studyCardsCol.doc();
        final data = <String, dynamic>{
          ..._buildStudyCardFields(
            deckId: entry.targetDeckId,
            front: c.front,
            meaningVi: c.meaningVi,
            forUpdate: false,
            meaningEn: c.meaningEn,
            article: c.article,
            partOfSpeech: c.partOfSpeech,
            extraForms: c.extraForms,
            example: c.example,
            exampleVi: c.exampleVi,
            note: c.note,
            customDistractors: c.customDistractors,
          ),
          if (c.masteryLevel > 0) 'masteryLevel': c.masteryLevel,
          if (c.correctStreak > 0) 'correctStreak': c.correctStreak,
          if (c.wrongCount > 0) 'wrongCount': c.wrongCount,
          if (c.reviewCount > 0) 'reviewCount': c.reviewCount,
          if (c.lastRating != null) 'lastRating': c.lastRating!.firestoreValue,
          if (c.isStarred) 'isStarred': true,
          'createdAt': now,
          'updatedAt': now,
        };
        batch.set(ref, data);
      }
      await batch.commit();
    }

    return (
      addedDecks: addedDecks,
      addedCards: toInsert.length,
      skippedDuplicates: skippedDups,
    );
  }

  Future<void> deleteStudyCard(String cardId) async {
    await _studyCardsCol.doc(cardId).delete();
  }

  /// Di chuyển hàng loạt thẻ sang một Album khác trên Firestore (chia lô 400 doc).
  Future<int> moveStudyCardsBatch({
    required List<String> cardIds,
    required String targetDeckId,
  }) async {
    final cleanDeckId = targetDeckId.trim();
    final uniqueIds = cardIds
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    if (cleanDeckId.isEmpty || uniqueIds.isEmpty) return 0;

    for (int start = 0; start < uniqueIds.length; start += 400) {
      final end =
          (start + 400 > uniqueIds.length) ? uniqueIds.length : start + 400;
      final batch = _db.batch();
      final now = FieldValue.serverTimestamp();
      for (int i = start; i < end; i++) {
        batch.update(_studyCardsCol.doc(uniqueIds[i]), {
          'deckId': cleanDeckId,
          'updatedAt': now,
        });
      }
      await batch.commit();
    }
    return uniqueIds.length;
  }

  /// Đổi trạng thái ghi nhớ (`Đã thuộc` / `Hơi quên` / `Chưa nhớ`) hàng loạt trên Firestore (chia lô 400 doc).
  Future<int> recordStudyCardsReviewBatch({
    required List<StudyCardModel> cards,
    required StudyReviewRating rating,
  }) async {
    if (cards.isEmpty) return 0;
    final refNow = DateTime.now();
    for (int start = 0; start < cards.length; start += 400) {
      final end = (start + 400 > cards.length) ? cards.length : start + 400;
      final batch = _db.batch();
      final serverNow = FieldValue.serverTimestamp();
      for (int i = start; i < end; i++) {
        final updated = cards[i].applyReviewOutcome(rating, now: refNow);
        batch.update(_studyCardsCol.doc(cards[i].id), {
          'masteryLevel': updated.masteryLevel,
          'correctStreak': updated.correctStreak,
          'wrongCount': updated.wrongCount,
          'reviewCount': updated.reviewCount,
          'lastRating': updated.lastRating != null
              ? updated.lastRating!.firestoreValue
              : FieldValue.delete(),
          'nextReviewAt': updated.nextReviewAt != null
              ? Timestamp.fromDate(updated.nextReviewAt!)
              : FieldValue.delete(),
          'lastReviewedAt': updated.lastReviewedAt != null
              ? Timestamp.fromDate(updated.lastReviewedAt!)
              : serverNow,
          'updatedAt': serverNow,
        });
      }
      await batch.commit();
    }
    return cards.length;
  }

  /// Xóa hàng loạt thẻ từ vựng trên Firestore (chia lô 400 doc an toàn).
  Future<int> deleteStudyCardsBatch(List<String> cardIds) async {
    final uniqueIds = cardIds
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    if (uniqueIds.isEmpty) return 0;
    final refs = <DocumentReference<Map<String, dynamic>>>[
      for (final id in uniqueIds) _studyCardsCol.doc(id),
    ];
    await _deleteRefsInBatches(refs);
    return uniqueIds.length;
  }

  // ===========================================================================
  // PHẦN 10: XUẤT / NHẬP SAO LƯU TOÀN BỘ DỮ LIỆU & ẢNH LOCAL
  // ===========================================================================

  static const List<String> backupCollectionNames = [
    'quotes',
    'dismissed_system_quotes',
    'system_quote_explanations',
    'starred_system_quotes',
    'daily_todos',
    'recurring_todos',
    'activities',
    'activity_logs',
    'goals',
    'day_counters',
    'metrics',
    'metric_logs',
    'calendar_events',
    'starred_days',
    'system_holiday_overrides',
    'journal_entries',
    'future_letters',
    'permanent_note_sections',
    'permanent_notes',
    'life_goal_sections',
    'life_goals',
    'moments',
    'study_decks',
    'study_cards',
  ];

  /// Chuyển đổi Firestore value (`Timestamp`, `Map`, `List`) thành JSON an toàn.
  static dynamic _toJsonSafe(dynamic value) {
    if (value is Timestamp) {
      return {'__ts__': value.millisecondsSinceEpoch};
    }
    if (value is DateTime) {
      return {'__ts__': value.millisecondsSinceEpoch};
    }
    if (value is Map) {
      return value.map(
        (k, v) => MapEntry(k.toString(), _toJsonSafe(v)),
      );
    }
    if (value is List) {
      return value.map(_toJsonSafe).toList();
    }
    return value;
  }

  /// Phục hồi giá trị từ JSON sao lưu về định dạng Firestore (`Timestamp`).
  static dynamic _fromJsonSafe(dynamic value) {
    if (value is Map) {
      if (value.length == 1 && value.containsKey('__ts__')) {
        final ms = (value['__ts__'] as num?)?.toInt();
        if (ms != null) {
          return Timestamp.fromMillisecondsSinceEpoch(ms);
        }
      }
      return value.map(
        (k, v) => MapEntry(k.toString(), _fromJsonSafe(v)),
      );
    }
    if (value is List) {
      return value.map(_fromJsonSafe).toList();
    }
    return value;
  }

  /// Đọc toàn bộ 16 collection cá nhân ra Map phục vụ Xuất sao lưu JSON.
  Future<Map<String, List<Map<String, dynamic>>>> exportAllCollectionsRaw() async {
    final result = <String, List<Map<String, dynamic>>>{};
    for (final colName in backupCollectionNames) {
      final snap = await _userDoc.collection(colName).get();
      result[colName] = snap.docs
          .map(
            (doc) => <String, dynamic>{
              'id': doc.id,
              'data': _toJsonSafe(doc.data()),
            },
          )
          .toList();
    }
    return result;
  }

  /// Đọc toàn bộ ảnh Khoảnh khắc đang lưu cục bộ thành base64 để đóng gói sao lưu.
  Future<Map<String, String>> exportMomentPhotosBase64() async {
    const int maxPhotoBytes = 12 * 1024 * 1024;
    final momentsSnap = await _momentsCol.get();
    final photosMap = <String, String>{};
    for (final doc in momentsSnap.docs) {
      final data = doc.data();
      final candidateIds = <String>{};
      final rawIds = data['photoIds'];
      if (rawIds is List) {
        for (final id in rawIds.map((e) => e.toString())) {
          if (id.isNotEmpty) candidateIds.add(id);
        }
      }
      final rawMedia = data['mediaItems'];
      if (rawMedia is List) {
        for (final item in rawMedia.whereType<Map>()) {
          final kind = (item['type'] ?? item['kind'] ?? 'image').toString();
          final id = (item['id'] ?? '').toString();
          if (kind != 'video' && id.isNotEmpty) {
            candidateIds.add(id);
          }
        }
      }
      for (final id in candidateIds) {
        if (photosMap.containsKey(id)) continue;
        final bytes = await loadMomentPhotoBytes(id);
        if (bytes != null &&
            bytes.isNotEmpty &&
            !isLikelyVideoBytes(bytes) &&
            bytes.length <= maxPhotoBytes) {
          photosMap[id] = base64Encode(bytes);
        }
      }
    }
    return photosMap;
  }

  /// Đọc toàn bộ ảnh đính kèm trong Ghi chú Vĩnh viễn thành base64 để đóng gói sao lưu.
  Future<Map<String, String>> exportNoteMediaPhotosBase64() async {
    const int maxPhotoBytes = 12 * 1024 * 1024;
    final notesSnap = await _permanentNotesCol.get();
    final map = <String, String>{};
    for (final doc in notesSnap.docs) {
      final rawMedia = doc.data()['mediaItems'];
      if (rawMedia is! List) continue;
      for (final item in rawMedia.whereType<Map>()) {
        final kind = (item['type'] ?? item['kind'] ?? 'image').toString();
        final id = (item['id'] ?? '').toString();
        if (kind == 'video' || id.isEmpty || map.containsKey(id)) continue;
        final bytes = await loadNoteMediaBytes(id);
        if (bytes != null &&
            bytes.isNotEmpty &&
            !isLikelyVideoBytes(bytes) &&
            bytes.length <= maxPhotoBytes) {
          map[id] = base64Encode(bytes);
        }
      }
    }
    return map;
  }

  /// Đọc toàn bộ ảnh đính kèm trong Thư gửi Tương lai thành base64 để đóng gói sao lưu.
  Future<Map<String, String>> exportFutureLetterMediaPhotosBase64() async {
    const int maxPhotoBytes = 12 * 1024 * 1024;
    final lettersSnap = await _futureLettersCol.get();
    final map = <String, String>{};
    for (final doc in lettersSnap.docs) {
      final rawMedia = doc.data()['mediaItems'];
      if (rawMedia is! List) continue;
      for (final item in rawMedia.whereType<Map>()) {
        final kind = (item['type'] ?? item['kind'] ?? 'image').toString();
        final id = (item['id'] ?? '').toString();
        if (kind == 'video' || id.isEmpty || map.containsKey(id)) continue;
        final bytes = await loadFutureLetterMediaBytes(id);
        if (bytes != null &&
            bytes.isNotEmpty &&
            !isLikelyVideoBytes(bytes) &&
            bytes.length <= maxPhotoBytes) {
          map[id] = base64Encode(bytes);
        }
      }
    }
    return map;
  }

  /// Khôi phục lại dữ liệu từ Map sao lưu vào Firestore (gộp an toàn `merge: true`, chia lô 400 doc).
  Future<int> importCollectionsRaw(
    Map<String, List<Map<String, dynamic>>> collections,
  ) async {
    final writes = <({DocumentReference<Map<String, dynamic>> ref, Map<String, dynamic> data})>[];

    for (final entry in collections.entries) {
      if (!backupCollectionNames.contains(entry.key)) continue;
      final colRef = _userDoc.collection(entry.key);
      for (final item in entry.value) {
        final id = (item['id'] as String? ?? '').trim();
        final rawData = item['data'];
        if (id.isEmpty || rawData is! Map) continue;
        final converted = _fromJsonSafe(rawData) as Map<String, dynamic>;
        writes.add((ref: colRef.doc(id), data: converted));
      }
    }

    for (int start = 0; start < writes.length; start += 400) {
      final end = (start + 400 > writes.length) ? writes.length : start + 400;
      final batch = _db.batch();
      for (int i = start; i < end; i++) {
        batch.set(writes[i].ref, writes[i].data, SetOptions(merge: true));
      }
      await batch.commit();
    }
    return writes.length;
  }

  /// Khôi phục lại ảnh Khoảnh khắc từ bản sao lưu vào LocalMediaStore trên thiết bị.
  Future<int> importMomentPhotosBase64(Map<String, String> photosMap) async {
    int count = 0;
    for (final entry in photosMap.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      try {
        final bytes = base64Decode(entry.value);
        if (bytes.isNotEmpty) {
          await LocalMediaStore.instance
              .writeBytes(_momentsNamespace, entry.key, bytes);
          MomentPhotoCache.instance.put(entry.key, bytes);
          count += 1;
        }
      } catch (_) {}
    }
    return count;
  }

  /// Khôi phục lại ảnh đính kèm Ghi chú Vĩnh viễn từ bản sao lưu vào LocalMediaStore.
  Future<int> importNoteMediaPhotosBase64(Map<String, String> mediaMap) async {
    int count = 0;
    for (final entry in mediaMap.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      try {
        final bytes = base64Decode(entry.value);
        if (bytes.isNotEmpty) {
          await LocalMediaStore.instance
              .writeBytes(_noteMediaNamespace, entry.key, bytes);
          if (bytes.length <= 6 * 1024 * 1024) {
            MomentPhotoCache.instance.put('note_${entry.key}', bytes);
          }
          count += 1;
        }
      } catch (_) {}
    }
    return count;
  }

  /// Khôi phục lại ảnh đính kèm Thư gửi Tương lai từ bản sao lưu vào cache máy & Cloud Firestore.
  Future<int> importFutureLetterMediaPhotosBase64(
    Map<String, String> mediaMap,
  ) async {
    int count = 0;
    for (final entry in mediaMap.entries) {
      if (entry.key.isEmpty || entry.value.isEmpty) continue;
      try {
        final bytes = base64Decode(entry.value);
        if (bytes.isNotEmpty) {
          await uploadFutureLetterMediaBytes(
            mediaId: entry.key,
            bytes: bytes,
            type: isLikelyVideoBytes(bytes) ? 'video' : 'image',
          );
          count += 1;
        }
      } catch (_) {}
    }
    return count;
  }

  /// Xóa sạch toàn bộ dữ liệu cá nhân (Việc làm, Hoạt động, Ma trận, Đếm ngày, Chỉ số, Lịch,
  /// Nhật ký, Ghi chú, Mục tiêu, Khoảnh khắc, Thư tương lai + ảnh/video local & cloud riêng tư) để bắt đầu lại từ đầu
  /// ở Cấp 1 · 0 XP · 0 Streak — GIỮ NGUYÊN tài khoản đăng nhập, @username, Avatar, Lý lịch, Quyền Admin & Bạn bè.
  Future<int> resetAllPersonalData() async {
    final colNames = <String>[
      ...backupCollectionNames,
      'future_letter_media',
      'future_letter_media_chunks',
      'moment_photos',
      'moment_photo_chunks',
      'read_announcements',
      'dismissed_announcements',
    ];
    final refsToDelete = <DocumentReference<Map<String, dynamic>>>[];
    for (final col in colNames) {
      try {
        final snap = await _userDoc.collection(col).get();
        for (final doc in snap.docs) {
          refsToDelete.add(doc.reference);
        }
      } catch (_) {}
    }

    for (int start = 0; start < refsToDelete.length; start += 400) {
      final end = (start + 400 > refsToDelete.length)
          ? refsToDelete.length
          : start + 400;
      final batch = _db.batch();
      for (int i = start; i < end; i++) {
        batch.delete(refsToDelete[i]);
      }
      await batch.commit();
    }

    // Dọn sạch toàn bộ ảnh/video cục bộ của Khoảnh khắc, Ghi chú & Thư tương lai
    for (final ns in [
      _momentsNamespace,
      _noteMediaNamespace,
      _futureLetterMediaNamespace,
    ]) {
      try {
        final files = await LocalMediaStore.instance.listFiles(ns);
        for (final f in files) {
          await LocalMediaStore.instance.deleteBytes(ns, f.key);
        }
      } catch (_) {}
    }
    MomentPhotoCache.instance.clear();

    // Đặt lại XP đã bảo lưu khi xóa & thứ tự phần về mặc định để khởi đầu sạch ở Cấp 1 · 0 XP
    try {
      await _userDoc.set(
        {
          'bankedXp': 0,
          'permanentNoteTabOrder': <String>[],
          'lifeGoalTabOrder': <String>[],
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {}

    // Cập nhật ngay hồ sơ công khai về Cấp 1 · 0 Streak
    try {
      await _publicProfilesCol.doc(uid).set(
        {
          'level': 1,
          'rankTitle': 'Tân binh Khởi hành',
          'currentStreak': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {}

    return refsToDelete.length;
  }

  /// Theo dõi thứ tự toàn bộ các Phần Ghi chú Vĩnh viễn (gồm cả "Ghi chú chung" mặc định).
  Stream<List<String>> watchPermanentNoteTabOrder() {
    return _userDoc.snapshots().map((snap) {
      final raw = snap.data()?['permanentNoteTabOrder'];
      if (raw is List) {
        return raw
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return const <String>[];
    });
  }

  Future<void> savePermanentNoteTabOrder(List<String> tabOrder) async {
    await _userDoc.set(
      {
        'permanentNoteTabOrder': tabOrder,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Theo dõi thứ tự toàn bộ các Phần Mục tiêu Cuộc đời (gồm cả 4 phần mặc định).
  Stream<List<String>> watchLifeGoalTabOrder() {
    return _userDoc.snapshots().map((snap) {
      final raw = snap.data()?['lifeGoalTabOrder'];
      if (raw is List) {
        return raw
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return const <String>[];
    });
  }

  Future<void> saveLifeGoalTabOrder(List<String> tabOrder) async {
    await _userDoc.set(
      {
        'lifeGoalTabOrder': tabOrder,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Danh sách ID các Phần Ghi chú Vĩnh viễn đang ẩn khỏi chế độ xem "Mọi phần"
  /// (chỉ hiển thị khi người dùng chạm trực tiếp vào phần đó).
  Stream<Set<String>> watchHiddenPermanentNoteSectionIds() {
    return _userDoc.snapshots().map((snap) {
      final raw = snap.data()?['hiddenPermanentNoteSectionIds'];
      if (raw is List) {
        return raw
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toSet();
      }
      return const <String>{};
    });
  }

  Future<void> saveHiddenPermanentNoteSectionIds(Set<String> hiddenIds) async {
    await _userDoc.set(
      {
        'hiddenPermanentNoteSectionIds': hiddenIds.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<({Set<String> hiddenNoteSections})>
      getSectionPreferencesForBackup() async {
    try {
      final snap = await _userDoc.get();
      final data = snap.data() ?? const <String, dynamic>{};
      final rawNotes = data['hiddenPermanentNoteSectionIds'];
      return (
        hiddenNoteSections: rawNotes is List
            ? rawNotes
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toSet()
            : const <String>{},
      );
    } catch (_) {
      return (hiddenNoteSections: const <String>{});
    }
  }

  Future<void> restoreSectionPreferencesFromBackup({
    required Set<String> hiddenNoteSections,
  }) async {
    if (hiddenNoteSections.isEmpty) return;
    await _userDoc.set(
      {
        'hiddenPermanentNoteSectionIds': hiddenNoteSections.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Theo dõi Quy tắc Hệ thống toàn app (XP 7 nguồn, Khiên băng, Nhắc sao lưu, Liên hệ Admin).
  /// So sánh `updatedAt` giữa bản toàn hệ thống và bản dự phòng của tài khoản để luôn ưu tiên bản mới nhất.
  Stream<AppSystemRulesConfig> watchAppSystemRules() {
    return _userAppRulesDoc.snapshots().asyncMap((userSnap) async {
      final userData = userSnap.data();
      Map<String, dynamic>? sysData;
      try {
        final sysSnap = await _systemAppRulesDoc.get();
        if (sysSnap.exists) sysData = sysSnap.data();
      } catch (_) {}

      if (sysData != null && userData != null) {
        final sysTs = (sysData['updatedAt'] as Timestamp?)?.toDate();
        final userTs = (userData['updatedAt'] as Timestamp?)?.toDate();
        if (userTs != null && (sysTs == null || userTs.isAfter(sysTs))) {
          return AppSystemRulesConfig.fromMap(userData);
        }
        return AppSystemRulesConfig.fromMap(sysData);
      }
      if (sysData != null) return AppSystemRulesConfig.fromMap(sysData);
      if (userData != null) return AppSystemRulesConfig.fromMap(userData);
      return AppSystemRulesConfig.defaults;
    });
  }

  Stream<AppSystemRulesConfig?> watchSystemAppSystemRules() {
    return _systemAppRulesDoc.snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return AppSystemRulesConfig.fromMap(snap.data());
    });
  }

  Future<void> saveAppSystemRules(AppSystemRulesConfig rules) async {
    final payload = rules.toMap();
    await _userAppRulesDoc.set(payload);
    try {
      await _systemAppRulesDoc.set(payload);
    } catch (_) {}
  }

  /// Theo dõi quỹ XP đã bảo lưu khi xóa các mục đã hoàn thành (`users/{uid}.bankedXp`),
  /// bảo đảm xóa Việc cần làm / Mục tiêu đã đánh dấu hoàn thành không làm mất XP đã đạt.
  Stream<int> watchBankedXp() {
    return _userDoc.snapshots().map((snap) {
      final raw = (snap.data()?['bankedXp'] as num?)?.toInt() ?? 0;
      return raw > 0 ? raw : 0;
    });
  }

  Future<int> getBankedXp() async {
    try {
      final snap = await _userDoc.get();
      final raw = (snap.data()?['bankedXp'] as num?)?.toInt() ?? 0;
      return raw > 0 ? raw : 0;
    } catch (_) {
      return 0;
    }
  }

  /// Cộng dồn phần XP đã kiếm được trước khi xóa dữ liệu để không bao giờ bị mất XP.
  Future<void> addBankedXp(int delta) async {
    if (delta <= 0) return;
    await _userDoc.set(
      {
        'bankedXp': FieldValue.increment(delta),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Khi nhập sao lưu JSON: giữ mức `bankedXp` cao hơn giữa máy hiện tại và gói sao lưu.
  Future<void> restoreBankedXpAtLeast(int xp) async {
    if (xp <= 0) return;
    final current = await getBankedXp();
    if (xp > current) {
      await _userDoc.set(
        {
          'bankedXp': xp,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
  }

  // ===========================================================================
  // TÍNH TOÁN XP & STREAK RPG TỔNG HỢP REAL-TIME (TỐI ĐA CẤP 100)
  // Todo (+10), Hoạt động (+8, có chống spam), Ma trận (+15), Chỉ số (+5),
  // Nhật ký (+12), Khoảnh khắc (+20), Mục tiêu cuộc đời (+50) + bankedXp vĩnh viễn
  // ===========================================================================

  GamificationSummary computeGamification({
    required List<DailyTodoModel> allTodos,
    required List<QuoteModel> personalQuotes,
    List<ActivityLogModel> allActivityLogs = const <ActivityLogModel>[],
    List<EisenhowerGoalModel> allGoals = const <EisenhowerGoalModel>[],
    List<MetricLogModel> allMetricLogs = const <MetricLogModel>[],
    List<JournalEntryModel> allJournalEntries = const <JournalEntryModel>[],
    List<MomentModel> allMoments = const <MomentModel>[],
    List<LifeGoalModel> allLifeGoals = const <LifeGoalModel>[],
    int bankedXp = 0,
    AppSystemRulesConfig rules = AppSystemRulesConfig.defaults,
  }) {
    final completedTodos = allTodos.where((t) => t.isCompleted).toList();
    final completedGoals = allGoals.where((g) => g.isCompleted).toList();
    final completedLifeGoals =
        allLifeGoals.where((g) => g.isCompleted).toList();

    final liveXp = GamificationSummary.computeLiveXp(
      completedTodosCount: completedTodos.length,
      allActivityLogs: allActivityLogs,
      completedGoalsCount: completedGoals.length,
      metricLogsCount: allMetricLogs.length,
      journalEntriesCount: allJournalEntries.length,
      momentsCount: allMoments.length,
      completedLifeGoalsCount: completedLifeGoals.length,
      rules: rules,
    );
    final int totalXp = liveXp + (bankedXp > 0 ? bankedXp : 0);

    final activeDates = <String>{};
    for (final todo in completedTodos) {
      if (todo.targetDate.isNotEmpty) {
        activeDates.add(todo.targetDate);
      }
    }
    for (final log in allActivityLogs) {
      if (log.loggedDate.isNotEmpty) {
        activeDates.add(log.loggedDate);
      }
    }
    for (final goal in completedGoals) {
      if (goal.completedAt != null) {
        activeDates.add(AppDateUtils.toIsoDate(goal.completedAt!));
      }
    }
    for (final mLog in allMetricLogs) {
      if (mLog.recordedDate.isNotEmpty) {
        activeDates.add(mLog.recordedDate);
      }
    }
    for (final j in allJournalEntries) {
      if (j.entryDate.isNotEmpty) {
        activeDates.add(j.entryDate);
      }
    }
    for (final m in allMoments) {
      if (m.momentDate.isNotEmpty) {
        activeDates.add(m.momentDate);
      }
    }
    for (final lg in completedLifeGoals) {
      if (lg.completedAt != null) {
        activeDates.add(AppDateUtils.toIsoDate(lg.completedAt!));
      }
    }

    return GamificationSummary.compute(
      totalXp: totalXp,
      activeDateSet: activeDates,
      rules: rules,
    );
  }

  // ===========================================================================
  // PHẦN 11: BẠN BÈ, THƯ BẠN BÈ, NHẮC NHỞ HOẠT ĐỘNG & ADMIN THÔNG BÁO HỆ THỐNG
  // ===========================================================================

  /// Đồng bộ hồ sơ công khai tối giản (không lộ email/ngày sinh) để bạn bè tìm thấy theo @username
  /// và luôn thấy đúng ảnh đại diện (ưu tiên ảnh tải lên bản HD sắc nét, sau đó tới ảnh Google MXH).
  Future<void> syncPublicProfile({
    required String displayName,
    String? username,
    Uint8List? avatarBytes,
    String? photoUrl,
    required int level,
    required String rankTitle,
    required int currentStreak,
  }) async {
    final cleanUser = (username ?? '').trim().toLowerCase();
    final upgradedPhoto = AuthService.upgradeGooglePhotoUrl(photoUrl);
    Uint8List? avatarBlobBytes;
    if (avatarBytes != null && avatarBytes.isNotEmpty) {
      avatarBlobBytes = await _preparePublicAvatarBlobBytes(avatarBytes);
    }
    try {
      await _publicProfilesCol.doc(uid).set(
        {
          'uid': uid,
          'displayName':
              displayName.trim().isNotEmpty ? displayName.trim() : 'LifeLog User',
          if (cleanUser.isNotEmpty) 'username': cleanUser,
          'avatarBlob': avatarBlobBytes != null ? Blob(avatarBlobBytes) : null,
          'avatarBase64': FieldValue.delete(),
          'photoUrl': ?upgradedPhoto,
          'level': level,
          'rankTitle': rankTitle,
          'currentStreak': currentStreak,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  /// Lắng nghe danh sách hồ sơ công khai để cập nhật live Avatar, Level, Streak của bạn bè & đề xuất kết bạn.
  Stream<List<PublicProfileModel>> watchPublicProfiles({int limit = 120}) {
    return _publicProfilesCol.limit(limit).snapshots().map((snap) {
      final list = snap.docs.map(PublicProfileModel.fromDoc).toList();
      list.sort((a, b) {
        final lvCmp = b.level.compareTo(a.level);
        if (lvCmp != 0) return lvCmp;
        return b.currentStreak.compareTo(a.currentStreak);
      });
      return list;
    });
  }

  /// Tìm người dùng khác bằng `@username` để gửi lời mời kết bạn.
  Future<PublicProfileModel?> findUserByUsername(String rawUsername) async {
    final normalized = AuthService.normalizeUsername(rawUsername);
    if (normalized.isEmpty) return null;

    final uDoc = await _db.collection('usernames').doc(normalized).get();
    if (!uDoc.exists) return null;
    final uData = uDoc.data() ?? const <String, dynamic>{};
    final targetUid = (uData['uid'] as String? ?? '').trim();
    if (targetUid.isEmpty) return null;

    try {
      final pDoc = await _publicProfilesCol.doc(targetUid).get();
      if (pDoc.exists) {
        final profile = PublicProfileModel.fromDoc(pDoc);
        if ((profile.username ?? '').isEmpty) {
          return PublicProfileModel(
            uid: profile.uid,
            displayName: profile.displayName,
            username: normalized,
            avatarBytes: profile.avatarBytes,
            avatarBase64: profile.avatarBase64,
            photoUrl: profile.photoUrl,
            level: profile.level,
            rankTitle: profile.rankTitle,
            currentStreak: profile.currentStreak,
            updatedAt: profile.updatedAt,
          );
        }
        return profile;
      }
    } catch (_) {}

    return PublicProfileModel(
      uid: targetUid,
      displayName: '@$normalized',
      username: normalized,
    );
  }

  Stream<List<FriendshipModel>> watchFriendships() {
    return _friendshipsCol
        .where('users', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(FriendshipModel.fromDoc).toList();
      list.sort((a, b) {
        final ta = a.updatedAt ?? a.createdAt ?? DateTime(2000);
        final tb = b.updatedAt ?? b.createdAt ?? DateTime(2000);
        return tb.compareTo(ta);
      });
      return list;
    });
  }

  Future<void> sendFriendRequest({
    required PublicProfileModel target,
    required String myDisplayName,
    String? myUsername,
  }) async {
    if (target.uid == uid) {
      throw const FormatException('Bạn không thể tự kết bạn với chính mình.');
    }
    final pairId = FriendshipModel.pairId(uid, target.uid);
    final ref = _friendshipsCol.doc(pairId);
    final existing = await ref.get();
    if (existing.exists) {
      final status = (existing.data()?['status'] as String? ?? '').trim();
      if (status == 'accepted') {
        throw const FormatException('Hai bạn đã là bạn bè trên LifeLog rồi!');
      }
      throw const FormatException('Đã có lời mời kết bạn đang chờ xác nhận.');
    }
    final now = FieldValue.serverTimestamp();
    await ref.set({
      'users': [uid, target.uid],
      'requesterUid': uid,
      'requesterName':
          myDisplayName.trim().isNotEmpty ? myDisplayName.trim() : 'LifeLog User',
      'requesterUsername':
          (myUsername ?? '').trim().isEmpty ? null : myUsername!.trim(),
      'recipientUid': target.uid,
      'recipientName': target.displayName,
      'recipientUsername': target.username,
      'status': 'pending',
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> acceptFriendRequest(String friendshipId) async {
    await _friendshipsCol.doc(friendshipId).update({
      'status': 'accepted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFriendship(String friendshipId) async {
    await _friendshipsCol.doc(friendshipId).delete();
  }

  Stream<List<FriendMessageModel>> watchFriendMessages() {
    return _friendMessagesCol
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map(FriendMessageModel.fromDoc)
          .where((m) => !m.isDeletedFor(uid))
          .toList();
      list.sort((a, b) {
        final ta = a.createdAt ?? DateTime(2000);
        final tb = b.createdAt ?? DateTime(2000);
        return tb.compareTo(ta);
      });
      return list;
    });
  }

  // ===========================================================================
  // KHO ẢNH / VIDEO CHIA SẺ LIÊN-TÀI-KHOẢN (`shared_media` + CACHE CỤC BỘ)
  // Dùng cho: Thư gửi Bạn bè, Minh chứng Nhóm Kỷ luật, Thư gửi toàn bộ Admin.
  // ===========================================================================

  /// Tải ảnh/video chia sẻ liên-tài-khoản lên Firestore dạng binary `Blob` nguyên bản 100% HD
  /// (mảnh tối đa 750 KB, tiết kiệm ~25% dung lượng & ~40% số mảnh so với base64).
  Future<void> uploadSharedMediaBytes({
    required String mediaId,
    required Uint8List bytes,
    required String type,
    String? fileName,
    List<String> participantUids = const <String>[],
  }) async {
    if (mediaId.isEmpty || bytes.isEmpty) return;

    // 1. Lưu cache cục bộ ngay lập tức để người gửi xem/phát tức thì
    try {
      await LocalMediaStore.instance
          .writeBytes(_sharedMediaNamespace, mediaId, bytes);
      if (bytes.length <= 6 * 1024 * 1024) {
        MomentPhotoCache.instance.put('sm_$mediaId', bytes);
      }
    } catch (_) {}

    final cleanParticipants = <String>{
      uid,
      for (final p in participantUids)
        if (p.trim().isNotEmpty) p.trim(),
    }.toList();

    // 2. Đồng bộ lên Firestore `shared_media/{mediaId}` dạng binary Blob gốc HD
    //    (inline nếu <= 750 KB, chia mảnh 750 KB nếu lớn hơn).
    final docRef = _sharedMediaCol.doc(mediaId);
    final chunks = splitBinaryChunks(bytes);
    if (bytes.length <= cloudMediaChunkRawBytes) {
      await docRef.set({
        'ownerUid': uid,
        'participantUids': cleanParticipants,
        'type': type,
        if (fileName != null && fileName.trim().isNotEmpty)
          'fileName': fileName.trim(),
        'sizeBytes': bytes.length,
        'chunkCount': 0,
        'isHdOriginal': true,
        'encoding': 'binary_blob',
        'inlineBlob': Blob(bytes),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    await docRef.set({
      'ownerUid': uid,
      'participantUids': cleanParticipants,
      'type': type,
      if (fileName != null && fileName.trim().isNotEmpty)
        'fileName': fileName.trim(),
      'sizeBytes': bytes.length,
      'chunkCount': chunks.length,
      'isHdOriginal': true,
      'encoding': 'binary_blob',
      'createdAt': FieldValue.serverTimestamp(),
    });

    final chunksCol = docRef.collection('chunks');
    for (int start = 0; start < chunks.length; start += 6) {
      final end = (start + 6 > chunks.length) ? chunks.length : start + 6;
      await Future.wait([
        for (int i = start; i < end; i++)
          chunksCol.doc(i.toString().padLeft(4, '0')).set({
            'index': i,
            'dataBlob': Blob(chunks[i]),
          }),
      ]);
    }
  }

  /// Chỉ xóa cache ảnh/video chia sẻ trên thiết bị hiện tại (khi mới 1 bên xóa thư).
  Future<void> evictLocalSharedMedia(String mediaId) async {
    if (mediaId.isEmpty) return;
    try {
      await LocalMediaStore.instance
          .deleteBytes(_sharedMediaNamespace, mediaId);
    } catch (_) {}
    MomentPhotoCache.instance.evict(['sm_$mediaId']);
  }

  /// Xóa hẳn ảnh/video chia sẻ (mọi chunk + document cha trên `shared_media` + cache trên máy)
  /// để thu hồi dung lượng Cloud Firestore.
  Future<void> deleteSharedMedia(String mediaId) async {
    if (mediaId.isEmpty) return;
    await evictLocalSharedMedia(mediaId);

    final docRef = _sharedMediaCol.doc(mediaId);
    final chunksCol = docRef.collection('chunks');
    final chunkRefs = <String, DocumentReference<Map<String, dynamic>>>{};
    try {
      final snap = await docRef.get();
      if (snap.exists) {
        final chunkCount = (snap.data()?['chunkCount'] as num?)?.toInt() ?? 0;
        for (int i = 0; i < chunkCount; i++) {
          final cRef = chunksCol.doc(i.toString().padLeft(4, '0'));
          chunkRefs[cRef.path] = cRef;
        }
      }
    } catch (_) {}
    try {
      final chunkSnap = await chunksCol.get();
      for (final cDoc in chunkSnap.docs) {
        chunkRefs[cDoc.reference.path] = cDoc.reference;
      }
    } catch (_) {}
    if (chunkRefs.isNotEmpty) {
      try {
        await _deleteDocRefsInBatches(chunkRefs.values);
      } catch (_) {}
    }
    try {
      await docRef.delete();
    } catch (_) {}
  }

  Future<Uint8List?> loadSharedMediaBytes(String mediaId) async {
    if (mediaId.isEmpty) return null;
    final cacheKey = 'sm_$mediaId';
    final cached = MomentPhotoCache.instance.getCached(cacheKey);
    if (cached != null && cached.isNotEmpty) return cached;

    try {
      final local = await LocalMediaStore.instance
          .readBytes(_sharedMediaNamespace, mediaId);
      if (local != null && local.isNotEmpty) {
        if (local.length <= 6 * 1024 * 1024) {
          MomentPhotoCache.instance.put(cacheKey, local);
        }
        return local;
      }
    } catch (_) {}

    try {
      final doc = await _sharedMediaCol.doc(mediaId).get();
      final data = doc.data();
      if (data == null) return null;

      Uint8List? decoded = decodeFirestoreBytes(
        blobField: data['inlineBlob'],
        base64Field: data['inlineBase64'],
      );
      if (decoded == null) {
        final chunkCount = (data['chunkCount'] as num?)?.toInt() ?? 0;
        if (chunkCount > 0) {
          final chunksCol = _sharedMediaCol.doc(mediaId).collection('chunks');
          final builder = BytesBuilder(copy: false);
          for (int start = 0; start < chunkCount; start += 8) {
            final end = (start + 8 > chunkCount) ? chunkCount : start + 8;
            final chunkSnaps = await Future.wait([
              for (int i = start; i < end; i++)
                chunksCol.doc(i.toString().padLeft(4, '0')).get(),
            ]);
            for (final cDoc in chunkSnaps) {
              final cData = cDoc.data();
              final part = decodeFirestoreBytes(
                blobField: cData?['dataBlob'],
                base64Field: cData?['data'],
              );
              if (part == null) return null;
              builder.add(part);
            }
          }
          decoded = builder.takeBytes();
        }
      }

      if (decoded != null && decoded.isNotEmpty) {
        try {
          await LocalMediaStore.instance
              .writeBytes(_sharedMediaNamespace, mediaId, decoded);
        } catch (_) {}
        if (decoded.length <= 6 * 1024 * 1024) {
          MomentPhotoCache.instance.put(cacheKey, decoded);
        }
      }
      return decoded;
    } catch (_) {
      return null;
    }
  }

  Future<void> sendFriendMessage({
    required String toUid,
    required String toName,
    String? toUsername,
    required String myDisplayName,
    String? myUsername,
    required FriendMessageType type,
    required String title,
    required String content,
    String? deliverDate,
    String? suggestedActivityName,
    String? suggestedActivityColor,
    String? suggestedActivityIcon,
    List<NoteMediaAttachment> mediaItems = const <NoteMediaAttachment>[],
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
  }) async {
    for (final item in mediaItems) {
      final bytes = mediaBytesToSave[item.id];
      if (bytes != null && bytes.isNotEmpty) {
        await uploadSharedMediaBytes(
          mediaId: item.id,
          bytes: bytes,
          type: item.type,
          fileName: item.fileName,
          participantUids: [uid, toUid],
        );
      }
    }
    final cleanAct = (suggestedActivityName ?? '').trim();
    final cleanDeliver = (deliverDate ?? '').trim();
    await _friendMessagesCol.add({
      'fromUid': uid,
      'fromName':
          myDisplayName.trim().isNotEmpty ? myDisplayName.trim() : 'LifeLog User',
      'fromUsername':
          (myUsername ?? '').trim().isEmpty ? null : myUsername!.trim(),
      'toUid': toUid,
      'toName': toName.trim().isNotEmpty ? toName.trim() : 'Bạn bè',
      'toUsername':
          (toUsername ?? '').trim().isEmpty ? null : toUsername!.trim(),
      'participants': [uid, toUid],
      'type': type.firestoreValue,
      'title': title.trim(),
      'content': content.trim(),
      if (cleanDeliver.isNotEmpty) 'deliverDate': cleanDeliver,
      if (cleanAct.isNotEmpty) 'suggestedActivityName': cleanAct,
      if ((suggestedActivityColor ?? '').trim().isNotEmpty)
        'suggestedActivityColor': suggestedActivityColor!.trim(),
      if ((suggestedActivityIcon ?? '').trim().isNotEmpty)
        'suggestedActivityIcon': suggestedActivityIcon!.trim(),
      if (mediaItems.isNotEmpty)
        'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
      'archivedByUids': <String>[],
      'deletedByUids': <String>[],
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markFriendMessageRead(String messageId) async {
    await _friendMessagesCol.doc(messageId).update({'isRead': true});
  }

  /// Lưu trữ / Khôi phục thư & gợi ý bạn bè theo từng tài khoản riêng biệt (`archivedByUids`).
  Future<void> setFriendMessageArchived(
    String messageId,
    bool archived,
  ) async {
    await _friendMessagesCol.doc(messageId).update({
      'archivedByUids': archived
          ? FieldValue.arrayUnion([uid])
          : FieldValue.arrayRemove([uid]),
      if (archived) 'isRead': true,
    });
  }

  /// Xóa thư / gợi ý CHỈ ở phía tài khoản hiện tại (`deletedByUids`).
  /// Phía người còn lại vẫn giữ nguyên bản sao; chỉ xóa hẳn trên Firestore khi CẢ 2 bên đều đã xóa!
  Future<void> deleteFriendMessage(String messageId) async {
    final ref = _friendMessagesCol.doc(messageId);
    final snap = await ref.get();
    if (!snap.exists) return;
    final data = snap.data() ?? const <String, dynamic>{};
    final participants = (data['participants'] is List)
        ? (data['participants'] as List)
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toSet()
        : <String>{};
    final deletedSet = (data['deletedByUids'] is List)
        ? (data['deletedByUids'] as List)
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toSet()
        : <String>{};
    deletedSet.add(uid);

    final mediaIds = extractMediaIds(data['mediaItems']);
    if (participants.isEmpty ||
        participants.every((p) => deletedSet.contains(p))) {
      for (final mediaId in mediaIds) {
        await deleteSharedMedia(mediaId);
      }
      await ref.delete();
      return;
    }

    for (final mediaId in mediaIds) {
      await evictLocalSharedMedia(mediaId);
    }
    final isRecipient = (data['toUid'] as String? ?? '').trim() == uid;
    await ref.update({
      'deletedByUids': FieldValue.arrayUnion([uid]),
      if (isRecipient) 'isRead': true,
    });
  }

  // ===========================================================================
  // NHÓM THỬ THÁCH KỶ LUẬT (ACCOUNTABILITY SQUADS — `discipline_groups`)
  // ===========================================================================

  Stream<List<DisciplineGroupModel>> watchDisciplineGroups() {
    return _disciplineGroupsCol
        .where('memberUids', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(DisciplineGroupModel.fromDoc).toList();
      list.sort((a, b) {
        final ta = a.updatedAt ?? a.createdAt ?? DateTime(2000);
        final tb = b.updatedAt ?? b.createdAt ?? DateTime(2000);
        return tb.compareTo(ta);
      });
      return list;
    });
  }

  /// Danh sách lời mời tham gia Nhóm Thử thách Kỷ luật đang chờ người dùng hiện tại chấp nhận.
  Stream<List<DisciplineGroupModel>> watchInvitedDisciplineGroups() {
    return _disciplineGroupsCol
        .where('invitedUids', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map(DisciplineGroupModel.fromDoc)
          .where((g) => !g.memberUids.contains(uid))
          .toList();
      list.sort((a, b) {
        final ta = a.updatedAt ?? a.createdAt ?? DateTime(2000);
        final tb = b.updatedAt ?? b.createdAt ?? DateTime(2000);
        return tb.compareTo(ta);
      });
      return list;
    });
  }

  Future<void> createDisciplineGroup({
    required String title,
    required String activityName,
    String? description,
    required String colorHex,
    String? iconKey,
    required int targetDays,
    required String creatorName,
    Map<String, String> invitedMembers = const <String, String>{},
  }) async {
    final safeName =
        creatorName.trim().isNotEmpty ? creatorName.trim() : 'Trưởng nhóm';
    // Chỉ trưởng nhóm ở sẵn trong memberUids; bạn bè được chọn sẽ nhận lời mời chờ chấp nhận!
    final pendingInvites = <String, String>{
      for (final entry in invitedMembers.entries)
        if (entry.key.trim().isNotEmpty && entry.key != uid)
          entry.key: entry.value.trim().isNotEmpty ? entry.value.trim() : 'Bạn bè',
    };
    final now = FieldValue.serverTimestamp();
    await _disciplineGroupsCol.add({
      'title': title.trim(),
      'activityName': activityName.trim(),
      if ((description ?? '').trim().isNotEmpty)
        'description': description!.trim(),
      'color': colorHex,
      if ((iconKey ?? '').trim().isNotEmpty) 'icon': iconKey!.trim(),
      'targetDays': targetDays.clamp(3, 365),
      'creatorUid': uid,
      'creatorName': safeName,
      'memberUids': <String>[uid],
      'memberNames': <String, String>{uid: safeName},
      'memberCheckIns': <String, List<String>>{uid: <String>[]},
      'invitedUids': pendingInvites.keys.toList(),
      'invitedNames': pendingInvites,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  /// Bật / tắt Check-in hôm nay của chính mình trong Nhóm Thử thách Kỷ luật.
  /// Tự động lưu kèm thời gian hoàn thành (`completedAt`) trong `memberProofs`.
  Future<bool> toggleDisciplineGroupCheckIn({
    required DisciplineGroupModel group,
    String? dateIso,
  }) async {
    final day = dateIso ?? AppDateUtils.todayIso();
    final already = group.hasCheckedInOn(uid, day);
    if (already) {
      await _disciplineGroupsCol.doc(group.id).update({
        'memberCheckIns.$uid': FieldValue.arrayRemove([day]),
        'memberProofs.$uid.$day': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return false;
    }
    await _disciplineGroupsCol.doc(group.id).update({
      'memberCheckIns.$uid': FieldValue.arrayUnion([day]),
      'memberProofs.$uid.$day': {
        'dateIso': day,
        'completedAt': FieldValue.serverTimestamp(),
        'mediaItems': <Map<String, dynamic>>[],
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  /// Tải minh chứng Ảnh/Video (tùy chọn) cho ngày đã Check-in trong Nhóm Thử thách Kỷ luật.
  Future<void> saveDisciplineCheckInProof({
    required DisciplineGroupModel group,
    String? dateIso,
    required List<NoteMediaAttachment> mediaItems,
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
    String? note,
  }) async {
    final day = dateIso ?? AppDateUtils.todayIso();
    final existingProof = group.proofOf(uid, day);
    for (final item in mediaItems) {
      final bytes = mediaBytesToSave[item.id];
      if (bytes != null && bytes.isNotEmpty) {
        await uploadSharedMediaBytes(
          mediaId: item.id,
          bytes: bytes,
          type: item.type,
          fileName: item.fileName,
          participantUids: [
            ...group.memberUids,
            ...group.invitedUids,
          ],
        );
      }
    }
    final keptIds = mediaItems.map((m) => m.id).toSet();
    final removedProofIds = (existingProof?.mediaItems ?? const [])
        .map((m) => m.id)
        .where((id) => id.isNotEmpty && !keptIds.contains(id))
        .toList();
    final cleanNote = (note ?? '').trim();
    await _disciplineGroupsCol.doc(group.id).update({
      'memberCheckIns.$uid': FieldValue.arrayUnion([day]),
      'memberProofs.$uid.$day': {
        'dateIso': day,
        'completedAt': existingProof?.completedAt != null
            ? Timestamp.fromDate(existingProof!.completedAt!)
            : FieldValue.serverTimestamp(),
        'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
        if (cleanNote.isNotEmpty) 'note': cleanNote,
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
    for (final removedId in removedProofIds) {
      await deleteSharedMedia(removedId);
    }
  }

  /// Gửi lời mời tham gia Nhóm Thử thách Kỷ luật (chờ đối phương chấp nhận mới vào nhóm).
  Future<void> addMemberToDisciplineGroup({
    required String groupId,
    required String friendUid,
    required String friendName,
  }) async {
    await _disciplineGroupsCol.doc(groupId).update({
      'invitedUids': FieldValue.arrayUnion([friendUid]),
      'invitedNames.$friendUid':
          friendName.trim().isNotEmpty ? friendName.trim() : 'Bạn bè',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Hủy lời mời tham gia Nhóm Thử thách Kỷ luật đang ở trạng thái chờ.
  Future<void> cancelDisciplineGroupInvite({
    required String groupId,
    required String friendUid,
  }) async {
    await _disciplineGroupsCol.doc(groupId).update({
      'invitedUids': FieldValue.arrayRemove([friendUid]),
      'invitedNames.$friendUid': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Chấp nhận lời mời tham gia Nhóm Thử thách Kỷ luật.
  Future<void> acceptDisciplineGroupInvite({
    required DisciplineGroupModel group,
    required String myDisplayName,
  }) async {
    final safeName =
        myDisplayName.trim().isNotEmpty ? myDisplayName.trim() : 'Thành viên';
    await _disciplineGroupsCol.doc(group.id).update({
      'invitedUids': FieldValue.arrayRemove([uid]),
      'invitedNames.$uid': FieldValue.delete(),
      'memberUids': FieldValue.arrayUnion([uid]),
      'memberNames.$uid': safeName,
      if (!group.memberCheckIns.containsKey(uid))
        'memberCheckIns.$uid': <String>[],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Từ chối lời mời tham gia Nhóm Thử thách Kỷ luật.
  Future<void> declineDisciplineGroupInvite(String groupId) async {
    await _disciplineGroupsCol.doc(groupId).update({
      'invitedUids': FieldValue.arrayRemove([uid]),
      'invitedNames.$uid': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Rời nhóm (nếu là người cuối cùng thì tự xóa nhóm kèm toàn bộ minh chứng `shared_media`).
  Future<void> leaveDisciplineGroup(DisciplineGroupModel group) async {
    final remaining = group.memberUids.where((m) => m != uid).toList();
    if (remaining.isEmpty) {
      await deleteDisciplineGroup(group.id);
      return;
    }
    await _disciplineGroupsCol.doc(group.id).update({
      'memberUids': FieldValue.arrayRemove([uid]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteDisciplineGroup(String groupId) async {
    final ref = _disciplineGroupsCol.doc(groupId);
    try {
      final snap = await ref.get();
      final mediaIds =
          extractDisciplineProofMediaIds(snap.data()?['memberProofs']);
      for (final mediaId in mediaIds) {
        await deleteSharedMedia(mediaId);
      }
    } catch (_) {}
    await ref.delete();
  }

  Stream<List<SystemAnnouncementModel>> watchSystemAnnouncements() {
    return _systemAnnouncementsCol
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) => snap.docs.map(SystemAnnouncementModel.fromDoc).toList(),
        );
  }

  Stream<Set<String>> watchReadAnnouncementIds() {
    return _readAnnouncementsCol
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toSet());
  }

  Stream<Set<String>> watchDismissedAnnouncementIds() {
    return _dismissedAnnouncementsCol
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toSet());
  }

  Future<void> markSystemAnnouncementRead(String announcementId) async {
    await _readAnnouncementsCol.doc(announcementId).set({
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  /// Xóa / Ẩn một Thông báo Hệ thống khỏi Hộp thư cá nhân của người dùng hiện tại
  /// (không ảnh hưởng tới các người dùng khác).
  Future<void> dismissSystemAnnouncementForMe(String announcementId) async {
    final batch = _db.batch();
    batch.set(_dismissedAnnouncementsCol.doc(announcementId), {
      'dismissedAt': FieldValue.serverTimestamp(),
    });
    batch.set(_readAnnouncementsCol.doc(announcementId), {
      'readAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  /// Đánh dấu ĐÃ XEM toàn bộ thư tương lai đã đến, tin nhắn bạn bè đã đến và thông báo hệ thống.
  Future<void> markAllMailboxRead({
    required List<FutureLetterModel> deliveredFutureLetters,
    required List<FriendMessageModel> deliveredIncomingMessages,
    required List<SystemAnnouncementModel> visibleAnnouncements,
    required Set<String> alreadyReadAnnouncementIds,
  }) async {
    final batch = _db.batch();
    int ops = 0;
    for (final l in deliveredFutureLetters) {
      if (!l.isRead && ops < 400) {
        batch.update(_futureLettersCol.doc(l.id), {'isRead': true});
        ops += 1;
      }
    }
    for (final m in deliveredIncomingMessages) {
      if (!m.isRead && ops < 400) {
        batch.update(_friendMessagesCol.doc(m.id), {'isRead': true});
        ops += 1;
      }
    }
    for (final a in visibleAnnouncements) {
      if (!alreadyReadAnnouncementIds.contains(a.id) && ops < 400) {
        batch.set(_readAnnouncementsCol.doc(a.id), {
          'readAt': FieldValue.serverTimestamp(),
        });
        ops += 1;
      }
    }
    if (ops > 0) {
      await batch.commit();
    }
  }

  /// Admin phát Thông báo Hệ thống (màu đỏ) tới toàn bộ người dùng LifeLog.
  Future<void> publishSystemAnnouncement({
    required String title,
    required String content,
    required String senderName,
  }) async {
    await _systemAnnouncementsCol.add({
      'title': title.trim(),
      'content': content.trim(),
      'senderUid': uid,
      'senderName':
          senderName.trim().isNotEmpty ? senderName.trim() : 'Admin LifeLog',
      'severity': 'red',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteSystemAnnouncement(String announcementId) async {
    await _systemAnnouncementsCol.doc(announcementId).delete();
  }

  // ===========================================================================
  // HỘP THƯ NGƯỜI DÙNG GỬI TỚI TOÀN BỘ ADMIN (`admin_support_messages`)
  // ===========================================================================

  /// Admin theo dõi toàn bộ thư người dùng gửi lên hệ thống (mới nhất trên đầu).
  Stream<List<AdminSupportMessageModel>> watchAllAdminSupportMessages() {
    return _adminSupportMessagesCol
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snap) => snap.docs.map(AdminSupportMessageModel.fromDoc).toList(),
        );
  }

  /// Người dùng theo dõi các thư mình đã gửi tới Admin (xem trạng thái Đã đọc / Đã Done).
  Stream<List<AdminSupportMessageModel>> watchMyAdminSupportMessages() {
    return _adminSupportMessagesCol
        .where('senderUid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(AdminSupportMessageModel.fromDoc).toList();
      list.sort((a, b) {
        final ta = a.createdAt ?? DateTime(2000);
        final tb = b.createdAt ?? DateTime(2000);
        return tb.compareTo(ta);
      });
      return list;
    });
  }

  /// Người dùng gửi thư / góp ý / báo lỗi tới toàn bộ Admin (tùy chọn kèm ảnh/video).
  Future<void> sendMessageToAdmins({
    required String senderName,
    String? senderUsername,
    String? senderEmail,
    required String title,
    required String content,
    List<NoteMediaAttachment> mediaItems = const <NoteMediaAttachment>[],
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
  }) async {
    for (final item in mediaItems) {
      final bytes = mediaBytesToSave[item.id];
      if (bytes != null && bytes.isNotEmpty) {
        await uploadSharedMediaBytes(
          mediaId: item.id,
          bytes: bytes,
          type: item.type,
          fileName: item.fileName,
        );
      }
    }
    await _adminSupportMessagesCol.add({
      'senderUid': uid,
      'senderName':
          senderName.trim().isNotEmpty ? senderName.trim() : 'Thành viên',
      if ((senderUsername ?? '').trim().isNotEmpty)
        'senderUsername': senderUsername!.trim(),
      if ((senderEmail ?? '').trim().isNotEmpty)
        'senderEmail': senderEmail!.trim().toLowerCase(),
      'title': title.trim(),
      'content': content.trim(),
      if (mediaItems.isNotEmpty)
        'mediaItems': mediaItems.map((m) => m.toMap()).toList(),
      'readBy': <String, dynamic>{},
      'isDone': false,
      'doneByUid': null,
      'doneByName': null,
      'doneByEmail': null,
      'doneAt': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Ghi nhận Admin hiện tại đã đọc thư từ người dùng (mọi Admin khác đều thấy).
  Future<void> markAdminSupportMessageRead({
    required String messageId,
    required String adminName,
    String? adminEmail,
  }) async {
    await _adminSupportMessagesCol.doc(messageId).update({
      'readBy.$uid': {
        'name': adminName.trim().isNotEmpty ? adminName.trim() : 'Admin',
        if ((adminEmail ?? '').trim().isNotEmpty)
          'email': adminEmail!.trim().toLowerCase(),
        'at': FieldValue.serverTimestamp(),
      },
    });
  }

  /// Admin tick Done (hoặc Mở lại) thư từ người dùng — hiển thị rõ Admin nào đã đọc và đã Done.
  Future<void> toggleAdminSupportMessageDone({
    required AdminSupportMessageModel message,
    required String adminName,
    String? adminEmail,
  }) async {
    final nextDone = !message.isDone;
    final cleanName = adminName.trim().isNotEmpty ? adminName.trim() : 'Admin';
    final cleanEmail = (adminEmail ?? '').trim().toLowerCase();
    await _adminSupportMessagesCol.doc(message.id).update({
      'isDone': nextDone,
      'doneByUid': nextDone ? uid : null,
      'doneByName': nextDone ? cleanName : null,
      'doneByEmail': nextDone && cleanEmail.isNotEmpty ? cleanEmail : null,
      'doneAt': nextDone ? FieldValue.serverTimestamp() : null,
      if (!message.hasReadBy(uid))
        'readBy.$uid': {
          'name': cleanName,
          if (cleanEmail.isNotEmpty) 'email': cleanEmail,
          'at': FieldValue.serverTimestamp(),
        },
    });
  }

  Future<void> deleteAdminSupportMessage(String messageId) async {
    final ref = _adminSupportMessagesCol.doc(messageId);
    try {
      final snap = await ref.get();
      final mediaIds = extractMediaIds(snap.data()?['mediaItems']);
      for (final mediaId in mediaIds) {
        await deleteSharedMedia(mediaId);
      }
    } catch (_) {}
    await ref.delete();
  }

  // ===========================================================================
  // KHO MEDIA CỤC BỘ (ĐƯỜNG DẪN LƯU TRỮ & DUYỆT ẢNH / VIDEO TRONG CÀI ĐẶT)
  // ===========================================================================

  /// Đường dẫn thư mục gốc nơi lưu ảnh & video cục bộ trên thiết bị hiện tại.
  Future<String> getLocalMediaRootLocation() =>
      LocalMediaStore.instance.getRootStorageLocation();

  /// Tổng hợp dung lượng & số lượng tệp trên tất cả các kho media cục bộ của tài khoản.
  Future<LocalMediaStats> getAllLocalMediaStats() async {
    final buckets = await listAllStoredMediaBuckets();
    int totalCount = 0;
    int totalBytes = 0;
    for (final b in buckets) {
      totalCount += b.files.length;
      for (final f in b.files) {
        totalBytes += f.sizeBytes;
      }
    }
    return LocalMediaStats(fileCount: totalCount, totalBytes: totalBytes);
  }

  /// Liệt kê toàn bộ ảnh & video đang lưu cục bộ theo từng phân khu tính năng.
  Future<List<StoredMediaBucket>> listAllStoredMediaBuckets() async {
    final specs = <({
      String id,
      String title,
      String namespace,
      String locationNote,
    })>[
      (
        id: 'moments',
        title: 'Khoảnh khắc',
        namespace: _momentsNamespace,
        locationNote: 'Lưu 100% HD gốc trên bộ nhớ máy (thư mục moments)',
      ),
      (
        id: 'notes',
        title: 'Ghi chú Vĩnh viễn',
        namespace: _noteMediaNamespace,
        locationNote: 'Lưu 100% HD gốc trên bộ nhớ máy (thư mục note_media)',
      ),
      (
        id: 'future_letters',
        title: 'Thư gửi Tương lai',
        namespace: _futureLetterMediaNamespace,
        locationNote:
            'Lưu 100% HD gốc trên Cloud Firestore (dạng Blob tối ưu) & cache cục bộ trên máy',
      ),
      (
        id: 'shared',
        title: 'Chia sẻ Bạn bè / Nhóm / Admin',
        namespace: _sharedMediaNamespace,
        locationNote:
            'Đồng bộ 100% HD gốc trên Cloud Firestore (Blob) kèm cache máy; tự xóa hẳn khi 2 bên xóa thư / xóa nhóm',
      ),
      (
        id: 'avatar',
        title: 'Ảnh đại diện',
        namespace: _avatarNamespace,
        locationNote:
            'Bản gốc 100% HD lưu trên bộ nhớ máy (chỉ đồng bộ 1 bản Blob công khai cho bạn bè)',
      ),
    ];

    final results = <StoredMediaBucket>[];
    for (final spec in specs) {
      final files = await LocalMediaStore.instance.listFiles(spec.namespace);
      results.add(
        StoredMediaBucket(
          id: spec.id,
          title: spec.title,
          namespace: spec.namespace,
          locationNote: spec.locationNote,
          files: files,
        ),
      );
    }
    return results;
  }

  /// Thống kê dung lượng media ước tính trên Cloud Firestore (`future_letter_media` + `shared_media`)
  /// bằng truy vấn tổng hợp phía máy chủ `aggregate(count(), sum('sizeBytes'))`
  /// — chỉ tốn ~1 lượt đọc / 1.000 mục và hầu như không tải băng thông (không tải nội dung `Blob`).
  Future<CloudMediaUsageStats> getCloudMediaUsageStats() async {
    int futureCount = 0;
    int futureBytes = 0;
    int sharedCount = 0;
    int sharedBytes = 0;
    try {
      final snap = await _futureLetterMediaCol
          .aggregate(count(), sum('sizeBytes'))
          .get();
      futureCount = snap.count ?? 0;
      futureBytes = (snap.getSum('sizeBytes') ?? 0).round();
    } catch (_) {}
    try {
      final snap =
          await _sharedMediaCol.aggregate(count(), sum('sizeBytes')).get();
      sharedCount = snap.count ?? 0;
      sharedBytes = (snap.getSum('sizeBytes') ?? 0).round();
    } catch (_) {}
    return CloudMediaUsageStats(
      futureLetterFileCount: futureCount < 0 ? 0 : futureCount,
      futureLetterBytes: futureBytes < 0 ? 0 : futureBytes,
      sharedFileCount: sharedCount < 0 ? 0 : sharedCount,
      sharedBytes: sharedBytes < 0 ? 0 : sharedBytes,
    );
  }

  Future<Uint8List?> readLocalMediaFile(String namespace, String key) =>
      LocalMediaStore.instance.readBytes(namespace, key);
}

/// Ước tính tổng dung lượng ảnh/video `sizeBytes` đang lưu trên Cloud Firestore
/// (so sánh với hạn mức miễn phí 1 GiB = 1.024 MB của gói Spark).
class CloudMediaUsageStats {
  const CloudMediaUsageStats({
    required this.futureLetterFileCount,
    required this.futureLetterBytes,
    required this.sharedFileCount,
    required this.sharedBytes,
    this.quotaBytes = sparkQuotaBytes,
  });

  static const int sparkQuotaBytes = 1024 * 1024 * 1024; // 1.024 MB (1 GiB)

  final int futureLetterFileCount;
  final int futureLetterBytes;
  final int sharedFileCount;
  final int sharedBytes;
  final int quotaBytes;

  int get totalFileCount => futureLetterFileCount + sharedFileCount;
  int get totalBytes => futureLetterBytes + sharedBytes;
  double get totalMb => totalBytes / (1024 * 1024);
  double get futureLetterMb => futureLetterBytes / (1024 * 1024);
  double get sharedMb => sharedBytes / (1024 * 1024);
  double get quotaMb => quotaBytes / (1024 * 1024);
  double get usageRatio =>
      quotaBytes <= 0 ? 0.0 : (totalBytes / quotaBytes).clamp(0.0, 1.0);
  double get usagePercent =>
      quotaBytes <= 0 ? 0.0 : (totalBytes / quotaBytes) * 100.0;

  static String formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb == 0) return '0 MB';
    if (mb < 0.1) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${mb.toStringAsFixed(mb >= 100 ? 0 : 1)} MB';
  }
}

/// Nhóm các tệp ảnh/video cục bộ theo từng phân khu chức năng của LifeLog.
class StoredMediaBucket {
  const StoredMediaBucket({
    required this.id,
    required this.title,
    required this.namespace,
    required this.locationNote,
    required this.files,
  });

  final String id;
  final String title;
  final String namespace;
  final String locationNote;
  final List<LocalMediaFileInfo> files;

  int get totalBytes =>
      files.fold<int>(0, (acc, item) => acc + item.sizeBytes);

  String get formattedSize => formatMediaByteSize(totalBytes);
}
