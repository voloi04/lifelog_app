import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/date_utils.dart';
import '../models/study_model.dart';
import 'device_bridge_service.dart';
import 'lifelog_repository.dart';
import 'local_media_store.dart';

/// Kết quả Xuất sao lưu riêng phần Học tập (`.json` siêu nhẹ).
class StudyBackupExportSummary {
  const StudyBackupExportSummary({
    required this.fileName,
    required this.deckCount,
    required this.cardCount,
    required this.byteLength,
    this.savedLocation,
  });

  final String fileName;
  final int deckCount;
  final int cardCount;
  final int byteLength;
  final String? savedLocation;

  String get formattedSize {
    if (byteLength < 1024) return '$byteLength B';
    if (byteLength < 1024 * 1024) {
      return '${(byteLength / 1024).toStringAsFixed(1)} KB';
    }
    return '${(byteLength / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

/// Kết quả Nhập khôi phục riêng phần Học tập từ file `.json`.
class StudyBackupImportSummary {
  const StudyBackupImportSummary({
    required this.addedDecks,
    required this.addedCards,
    required this.skippedDuplicates,
    required this.exportedAtIso,
  });

  final int addedDecks;
  final int addedCards;
  final int skippedDuplicates;
  final String exportedAtIso;
}

/// Kết quả Xuất sao lưu dữ liệu LifeLog.
class BackupExportSummary {
  const BackupExportSummary({
    required this.fileName,
    required this.docCount,
    required this.photoCount,
    this.momentPhotoCount = 0,
    this.notePhotoCount = 0,
    this.futureLetterPhotoCount = 0,
    required this.byteLength,
    this.savedLocation,
  });

  final String fileName;
  final int docCount;
  final int photoCount;
  final int momentPhotoCount;
  final int notePhotoCount;
  final int futureLetterPhotoCount;
  final int byteLength;
  final String? savedLocation;

  String get formattedSize {
    if (byteLength < 1024) return '$byteLength B';
    if (byteLength < 1024 * 1024) {
      return '${(byteLength / 1024).toStringAsFixed(1)} KB';
    }
    return '${(byteLength / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

/// Kết quả Nhập khôi phục dữ liệu LifeLog.
class BackupImportSummary {
  const BackupImportSummary({
    required this.importedDocs,
    required this.importedPhotos,
    this.importedMomentPhotos = 0,
    this.importedNotePhotos = 0,
    this.importedFutureLetterPhotos = 0,
    required this.exportedAtIso,
  });

  final int importedDocs;
  final int importedPhotos;
  final int importedMomentPhotos;
  final int importedNotePhotos;
  final int importedFutureLetterPhotos;
  final String exportedAtIso;
}

/// Trạng thái nhắc nhẹ sao lưu JSON định kỳ mỗi 30 ngày.
class BackupReminderStatus {
  const BackupReminderStatus({
    required this.lastBackupAt,
    required this.referenceDate,
    required this.daysSinceBackup,
    required this.isOverdue,
    required this.shouldShowBanner,
    this.snoozeUntil,
  });

  final DateTime? lastBackupAt;
  final DateTime referenceDate;
  final int daysSinceBackup;
  final bool isOverdue;
  final bool shouldShowBanner;
  final DateTime? snoozeUntil;

  bool get hasNeverBackedUp => lastBackupAt == null;
}

/// Nội dung gói sao lưu đã giải mã (dùng chung cho thực tế & kiểm thử unit test).
class DecodedBackupPayload {
  const DecodedBackupPayload({
    required this.exportedAtIso,
    required this.collections,
    required this.photosBase64,
    this.notePhotosBase64 = const <String, String>{},
    this.futureLetterPhotosBase64 = const <String, String>{},
    this.bankedXp = 0,
    this.hiddenPermanentNoteSectionIds = const <String>{},
  });

  final String exportedAtIso;
  final Map<String, List<Map<String, dynamic>>> collections;
  final Map<String, String> photosBase64;
  final Map<String, String> notePhotosBase64;
  final Map<String, String> futureLetterPhotosBase64;
  final int bankedXp;
  final Set<String> hiddenPermanentNoteSectionIds;
}

/// Dịch vụ Xuất & Nhập sao lưu toàn bộ dữ liệu LifeLog
/// (+ tùy chọn kèm ảnh gốc HD Khoảnh khắc, Ghi chú Vĩnh viễn & Thư gửi Tương lai).
/// - Trên Android: mở bảng Chia sẻ hệ thống để lưu thẳng lên **Google Drive**, **Tệp (Downloads)** hoặc gửi máy khác.
/// - Trên Web: tải thẳng file `.json` về máy tính.
class BackupService {
  BackupService._();
  static const String kBackupFormat = 'lifelog_backup_v1';
  static const int kReminderIntervalDays = 30;
  static const int kSnoozeDays = 7;

  static String lastBackupPrefKey(String uid) => 'lifelog_last_backup_at_$uid';
  static String firstSeenPrefKey(String uid) =>
      'lifelog_backup_first_seen_at_$uid';
  static String snoozeUntilPrefKey(String uid) =>
      'lifelog_backup_snooze_until_$uid';

  static DateTime? _parseIso(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }

  /// Tính trạng thái nhắc sao lưu JSON (hàm thuần tiện kiểm thử & tái sử dụng).
  static BackupReminderStatus evaluateReminderStatus({
    required DateTime? lastBackupAt,
    required DateTime firstSeenAt,
    DateTime? snoozeUntil,
    DateTime? now,
    int reminderIntervalDays = kReminderIntervalDays,
  }) {
    final current = now ?? DateTime.now();
    final ref = lastBackupAt ?? firstSeenAt;
    final rawDays = current.difference(ref).inDays;
    final days = rawDays < 0 ? 0 : rawDays;
    final safeInterval = reminderIntervalDays.clamp(7, 180);
    final isOverdue = days >= safeInterval;
    final isSnoozed = snoozeUntil != null && current.isBefore(snoozeUntil);
    return BackupReminderStatus(
      lastBackupAt: lastBackupAt,
      referenceDate: ref,
      daysSinceBackup: days,
      isOverdue: isOverdue,
      shouldShowBanner: isOverdue && !isSnoozed,
      snoozeUntil: snoozeUntil,
    );
  }

  /// Đọc mốc sao lưu gần nhất của tài khoản; lần đầu dùng app tự ghi `firstSeenAt`
  /// để bắt đầu đếm chu kỳ 30 ngày (không hiện nhắc ngay ngày đầu tiên).
  static Future<BackupReminderStatus> loadReminderStatus(
    String uid, {
    DateTime? now,
    int reminderIntervalDays = kReminderIntervalDays,
  }) async {
    final current = now ?? DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    final lastBackup = _parseIso(prefs.getString(lastBackupPrefKey(uid)));
    var firstSeen = _parseIso(prefs.getString(firstSeenPrefKey(uid)));
    if (firstSeen == null) {
      firstSeen = lastBackup ?? current;
      await prefs.setString(
        firstSeenPrefKey(uid),
        firstSeen.toIso8601String(),
      );
    }
    final snoozeUntil = _parseIso(prefs.getString(snoozeUntilPrefKey(uid)));
    return evaluateReminderStatus(
      lastBackupAt: lastBackup,
      firstSeenAt: firstSeen,
      snoozeUntil: snoozeUntil,
      now: current,
      reminderIntervalDays: reminderIntervalDays,
    );
  }

  /// Ghi nhận người dùng vừa xuất sao lưu JSON thành công & xóa trạng thái tạm ẩn.
  static Future<void> recordBackupCompleted(String uid, {DateTime? at}) async {
    final stamp = (at ?? DateTime.now()).toIso8601String();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastBackupPrefKey(uid), stamp);
    await prefs.remove(snoozeUntilPrefKey(uid));
  }

  /// Tạm ẩn thẻ nhắc sao lưu trên Trang tổng quan trong [days] ngày (mặc định 7 ngày).
  static Future<void> snoozeReminder(
    String uid, {
    int days = kSnoozeDays,
    DateTime? now,
  }) async {
    final until = (now ?? DateTime.now()).add(Duration(days: days));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(snoozeUntilPrefKey(uid), until.toIso8601String());
  }

  static Map<String, String> _decodeStringMap(dynamic raw) {
    final map = <String, String>{};
    if (raw is Map) {
      for (final entry in raw.entries) {
        final k = entry.key.toString();
        final v = entry.value?.toString() ?? '';
        if (k.isNotEmpty && v.isNotEmpty) {
          map[k] = v;
        }
      }
    }
    return map;
  }

  /// Mã hóa dữ liệu thành chuỗi JSON sao lưu chuẩn LifeLog (đóng gói ảnh Khoảnh khắc, Ghi chú Vĩnh viễn & Thư Tương lai).
  static String encodePayload({
    required String exportedAtIso,
    required Map<String, List<Map<String, dynamic>>> collections,
    Map<String, String> photosBase64 = const <String, String>{},
    Map<String, String> notePhotosBase64 = const <String, String>{},
    Map<String, String> futureLetterPhotosBase64 = const <String, String>{},
    int bankedXp = 0,
    Set<String> hiddenPermanentNoteSectionIds = const <String>{},
  }) {
    final payload = <String, dynamic>{
      'format': kBackupFormat,
      'exportedAt': exportedAtIso,
      'collections': collections,
      if (bankedXp > 0) 'bankedXp': bankedXp,
      if (hiddenPermanentNoteSectionIds.isNotEmpty)
        'hiddenPermanentNoteSectionIds': hiddenPermanentNoteSectionIds.toList(),
      if (photosBase64.isNotEmpty) 'localPhotos': photosBase64,
      if (notePhotosBase64.isNotEmpty) 'notePhotos': notePhotosBase64,
      if (futureLetterPhotosBase64.isNotEmpty)
        'futureLetterPhotos': futureLetterPhotosBase64,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Giải mã & xác thực chuỗi JSON sao lưu (tương thích ngược 100% với bản cũ chỉ có `localPhotos`).
  static DecodedBackupPayload decodePayload(String jsonText) {
    final raw = jsonDecode(jsonText);
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('File sao lưu không đúng định dạng JSON.');
    }
    if (raw['format'] != kBackupFormat) {
      throw const FormatException(
        'File này không phải gói sao lưu hợp lệ của LifeLog.',
      );
    }

    final collectionsRaw = raw['collections'];
    final collections = <String, List<Map<String, dynamic>>>{};
    if (collectionsRaw is Map) {
      for (final entry in collectionsRaw.entries) {
        final colName = entry.key.toString();
        final list = entry.value;
        if (list is List) {
          collections[colName] = list
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        }
      }
    }

    final rawBankedXp = (raw['bankedXp'] as num?)?.toInt() ?? 0;
    Set<String> decodeStrSet(dynamic v) {
      if (v is! List) return const <String>{};
      return v
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toSet();
    }

    return DecodedBackupPayload(
      exportedAtIso: raw['exportedAt']?.toString() ?? '',
      collections: collections,
      photosBase64: _decodeStringMap(raw['localPhotos']),
      notePhotosBase64: _decodeStringMap(raw['notePhotos']),
      futureLetterPhotosBase64: _decodeStringMap(raw['futureLetterPhotos']),
      bankedXp: rawBankedXp < 0 ? 0 : rawBankedXp,
      hiddenPermanentNoteSectionIds:
          decodeStrSet(raw['hiddenPermanentNoteSectionIds']),
    );
  }

  /// Xuất toàn bộ dữ liệu + tùy chọn kèm ảnh gốc HD (Khoảnh khắc + Ghi chú Vĩnh viễn + Thư Tương lai) ra 1 file `.json`.
  static Future<BackupExportSummary> exportAndShare({
    required LifeLogRepository repo,
    required bool includePhotos,
  }) async {
    final collections = await repo.exportAllCollectionsRaw();
    final bankedXp = await repo.getBankedXp();
    final secPrefs = await repo.getSectionPreferencesForBackup();
    final photos = includePhotos
        ? await repo.exportMomentPhotosBase64()
        : const <String, String>{};
    final notePhotos = includePhotos
        ? await repo.exportNoteMediaPhotosBase64()
        : const <String, String>{};
    final letterPhotos = includePhotos
        ? await repo.exportFutureLetterMediaPhotosBase64()
        : const <String, String>{};

    final now = DateTime.now();
    final stamp =
        '${AppDateUtils.toIsoDate(now)}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final fileName = includePhotos
        ? 'lifelog_backup_full_$stamp.json'
        : 'lifelog_backup_data_$stamp.json';

    final jsonText = encodePayload(
      exportedAtIso: now.toIso8601String(),
      collections: collections,
      photosBase64: photos,
      notePhotosBase64: notePhotos,
      futureLetterPhotosBase64: letterPhotos,
      bankedXp: bankedXp,
      hiddenPermanentNoteSectionIds: secPrefs.hiddenNoteSections,
    );
    final bytes = Uint8List.fromList(utf8.encode(jsonText));

    int totalDocs = 0;
    for (final list in collections.values) {
      totalDocs += list.length;
    }

    // 1. Trên Android: lưu trực tiếp 1 bản vĩnh viễn vào thư mục công khai `Downloads/LifeLog/`
    //    để người dùng luôn tìm thấy ngay trong trình quản lý Tệp (Downloads), ngay cả khi đóng bảng chia sẻ!
    final savedDownloadsPath = await DeviceBridgeService.instance
        .saveFileToDownloads(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'application/json',
    );

    // 2. Đồng thời mở Share Sheet (để tiện đẩy thêm 1 bản lên Google Drive / gửi máy khác)
    //    hoặc tải trực tiếp vào Downloads trên trình duyệt Web.
    XFile shareFile;
    if (!kIsWeb) {
      final tempPath =
          await LocalMediaStore.instance.writeTempFile(fileName, bytes);
      if (tempPath != null) {
        shareFile = XFile(
          tempPath,
          mimeType: 'application/json',
          name: fileName,
        );
      } else {
        shareFile = XFile.fromData(
          bytes,
          mimeType: 'application/json',
          name: fileName,
        );
      }
    } else {
      shareFile = XFile.fromData(
        bytes,
        mimeType: 'application/json',
        name: fileName,
      );
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [shareFile],
        fileNameOverrides: [fileName],
        subject: 'Gói sao lưu dữ liệu LifeLog ($stamp)',
        downloadFallbackEnabled: true,
      ),
    );

    await recordBackupCompleted(repo.uid, at: now);

    final totalPhotos = photos.length + notePhotos.length + letterPhotos.length;
    return BackupExportSummary(
      fileName: fileName,
      docCount: totalDocs,
      photoCount: totalPhotos,
      momentPhotoCount: photos.length,
      notePhotoCount: notePhotos.length,
      futureLetterPhotoCount: letterPhotos.length,
      byteLength: bytes.length,
      savedLocation: savedDownloadsPath ??
          (kIsWeb ? 'Thư mục Tải xuống (Downloads)/$fileName' : null),
    );
  }

  /// Chọn file `.json` sao lưu từ máy / Google Drive rồi khôi phục dữ liệu + toàn bộ ảnh HD Local.
  static Future<BackupImportSummary?> pickAndImport({
    required LifeLogRepository repo,
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw const FormatException('Không thể đọc nội dung tệp sao lưu đã chọn.');
    }

    final jsonText = utf8.decode(bytes);
    final decoded = decodePayload(jsonText);
    final importedDocs = await repo.importCollectionsRaw(decoded.collections);
    if (decoded.bankedXp > 0) {
      await repo.restoreBankedXpAtLeast(decoded.bankedXp);
    }
    await repo.restoreSectionPreferencesFromBackup(
      hiddenNoteSections: decoded.hiddenPermanentNoteSectionIds,
    );
    final importedMoments = decoded.photosBase64.isNotEmpty
        ? await repo.importMomentPhotosBase64(decoded.photosBase64)
        : 0;
    final importedNotes = decoded.notePhotosBase64.isNotEmpty
        ? await repo.importNoteMediaPhotosBase64(decoded.notePhotosBase64)
        : 0;
    final importedLetters = decoded.futureLetterPhotosBase64.isNotEmpty
        ? await repo.importFutureLetterMediaPhotosBase64(
            decoded.futureLetterPhotosBase64,
          )
        : 0;

    return BackupImportSummary(
      importedDocs: importedDocs,
      importedPhotos: importedMoments + importedNotes + importedLetters,
      importedMomentPhotos: importedMoments,
      importedNotePhotos: importedNotes,
      importedFutureLetterPhotos: importedLetters,
      exportedAtIso: decoded.exportedAtIso,
    );
  }

  /// Xuất riêng các cuốn Album & thẻ từ vựng Học tập ra tệp `.json` siêu nhẹ
  /// (lưu thẳng vào `Downloads/LifeLog/` trên Android + mở Share Sheet / tải trực tiếp trên Web).
  static Future<StudyBackupExportSummary> exportStudyJsonAndShare({
    required List<StudyDeckModel> decks,
    required List<StudyCardModel> cards,
    String? customLabel,
  }) async {
    final now = DateTime.now();
    final stamp =
        '${AppDateUtils.toIsoDate(now)}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final fileName = 'lifelog_study_$stamp.json';
    final jsonText = StudyJsonCodec.encode(
      decks: decks,
      cards: cards,
      exportedAt: now,
    );
    final bytes = Uint8List.fromList(utf8.encode(jsonText));

    final savedDownloadsPath =
        await DeviceBridgeService.instance.saveFileToDownloads(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'application/json',
    );

    XFile shareFile;
    if (!kIsWeb) {
      final tempPath =
          await LocalMediaStore.instance.writeTempFile(fileName, bytes);
      if (tempPath != null) {
        shareFile = XFile(
          tempPath,
          mimeType: 'application/json',
          name: fileName,
        );
      } else {
        shareFile = XFile.fromData(
          bytes,
          mimeType: 'application/json',
          name: fileName,
        );
      }
    } else {
      shareFile = XFile.fromData(
        bytes,
        mimeType: 'application/json',
        name: fileName,
      );
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [shareFile],
        fileNameOverrides: [fileName],
        subject: customLabel != null && customLabel.trim().isNotEmpty
            ? 'Sao lưu Học tập LifeLog · $customLabel ($stamp)'
            : 'Sao lưu Học tập LifeLog ($stamp)',
        downloadFallbackEnabled: true,
      ),
    );

    return StudyBackupExportSummary(
      fileName: fileName,
      deckCount: decks.length,
      cardCount: cards.length,
      byteLength: bytes.length,
      savedLocation: savedDownloadsPath ??
          (kIsWeb ? 'Thư mục Tải xuống (Downloads)/$fileName' : null),
    );
  }

  /// Chọn file `.json` sao lưu Học tập (hoặc gói sao lưu tổng LifeLog) để khôi phục Album & thẻ mới (tự bỏ qua từ trùng).
  static Future<StudyBackupImportSummary?> pickAndImportStudyJson({
    required LifeLogRepository repo,
    required List<StudyDeckModel> existingDecks,
    required List<StudyCardModel> existingCards,
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw const FormatException('Không thể đọc nội dung tệp sao lưu đã chọn.');
    }

    final jsonText = utf8.decode(bytes);
    final decoded = StudyJsonCodec.decode(jsonText);
    final result = await repo.importStudyBackupPayload(
      payload: decoded,
      existingDecks: existingDecks,
      existingCards: existingCards,
    );

    return StudyBackupImportSummary(
      addedDecks: result.addedDecks,
      addedCards: result.addedCards,
      skippedDuplicates: result.skippedDuplicates,
      exportedAtIso: decoded.exportedAtIso,
    );
  }
}
