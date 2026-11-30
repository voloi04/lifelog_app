import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../core/utils/date_utils.dart';
import 'lifelog_repository.dart';
import 'local_media_store.dart';

/// Kết quả Xuất sao lưu dữ liệu LifeLog.
class BackupExportSummary {
  const BackupExportSummary({
    required this.fileName,
    required this.docCount,
    required this.photoCount,
    required this.byteLength,
  });

  final String fileName;
  final int docCount;
  final int photoCount;
  final int byteLength;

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
    required this.exportedAtIso,
  });

  final int importedDocs;
  final int importedPhotos;
  final String exportedAtIso;
}

/// Nội dung gói sao lưu đã giải mã (dùng chung cho thực tế & kiểm thử unit test).
class DecodedBackupPayload {
  const DecodedBackupPayload({
    required this.exportedAtIso,
    required this.collections,
    required this.photosBase64,
  });

  final String exportedAtIso;
  final Map<String, List<Map<String, dynamic>>> collections;
  final Map<String, String> photosBase64;
}

/// Dịch vụ Xuất & Nhập sao lưu toàn bộ dữ liệu LifeLog (+ tùy chọn kèm ảnh gốc HD Local).
/// - Trên Android: mở bảng Chia sẻ hệ thống để lưu thẳng lên **Google Drive**, **Tệp (Downloads)** hoặc gửi máy khác.
/// - Trên Web: tải thẳng file `.json` về máy tính.
class BackupService {
  BackupService._();
  static const String kBackupFormat = 'lifelog_backup_v1';

  /// Mã hóa dữ liệu thành chuỗi JSON sao lưu chuẩn LifeLog.
  static String encodePayload({
    required String exportedAtIso,
    required Map<String, List<Map<String, dynamic>>> collections,
    Map<String, String> photosBase64 = const <String, String>{},
  }) {
    final payload = <String, dynamic>{
      'format': kBackupFormat,
      'exportedAt': exportedAtIso,
      'collections': collections,
      if (photosBase64.isNotEmpty) 'localPhotos': photosBase64,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Giải mã & xác thực chuỗi JSON sao lưu.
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

    final photosMap = <String, String>{};
    final photosRaw = raw['localPhotos'];
    if (photosRaw is Map) {
      for (final entry in photosRaw.entries) {
        final k = entry.key.toString();
        final v = entry.value?.toString() ?? '';
        if (k.isNotEmpty && v.isNotEmpty) {
          photosMap[k] = v;
        }
      }
    }

    return DecodedBackupPayload(
      exportedAtIso: raw['exportedAt']?.toString() ?? '',
      collections: collections,
      photosBase64: photosMap,
    );
  }

  /// Xuất toàn bộ dữ liệu + tùy chọn kèm ảnh gốc HD Local ra file `.json` (Lưu vào Drive / Tải xuống).
  static Future<BackupExportSummary> exportAndShare({
    required LifeLogRepository repo,
    required bool includePhotos,
  }) async {
    final collections = await repo.exportAllCollectionsRaw();
    final photos = includePhotos
        ? await repo.exportMomentPhotosBase64()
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
    );
    final bytes = Uint8List.fromList(utf8.encode(jsonText));

    int totalDocs = 0;
    for (final list in collections.values) {
      totalDocs += list.length;
    }

    // Trên Android/Desktop ghi ra file tạm để Share Sheet nhận diện chuẩn (lưu thẳng lên Google Drive / Tệp!)
    // Trên Web dùng XFile.fromData + downloadFallbackEnabled: true để tải thẳng xuống trình duyệt.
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

    return BackupExportSummary(
      fileName: fileName,
      docCount: totalDocs,
      photoCount: photos.length,
      byteLength: bytes.length,
    );
  }

  /// Chọn file `.json` sao lưu từ máy / Google Drive rồi khôi phục dữ liệu + ảnh HD Local.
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
    final importedPhotos = decoded.photosBase64.isNotEmpty
        ? await repo.importMomentPhotosBase64(decoded.photosBase64)
        : 0;

    return BackupImportSummary(
      importedDocs: importedDocs,
      importedPhotos: importedPhotos,
      exportedAtIso: decoded.exportedAtIso,
    );
  }
}
