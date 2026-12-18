import 'dart:typed_data';

import 'local_media_store_stub.dart'
    if (dart.library.io) 'local_media_store_io.dart'
    if (dart.library.js_interop) 'local_media_store_web.dart' as impl;

/// Thống kê dung lượng media lưu cục bộ trên thiết bị.
class LocalMediaStats {
  const LocalMediaStats({
    required this.fileCount,
    required this.totalBytes,
  });

  final int fileCount;
  final int totalBytes;

  String get formattedSize => formatMediaByteSize(totalBytes);
}

/// Thông tin chi tiết một tệp Ảnh/Video đang lưu cục bộ trên thiết bị.
class LocalMediaFileInfo {
  const LocalMediaFileInfo({
    required this.namespace,
    required this.key,
    required this.sizeBytes,
    this.modifiedAt,
    this.filePath,
  });

  final String namespace;
  final String key;
  final int sizeBytes;
  final DateTime? modifiedAt;
  final String? filePath;

  String get formattedSize => formatMediaByteSize(sizeBytes);
}

String formatMediaByteSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

/// Nhận diện nhanh dữ liệu byte là Video hay Ảnh (dựa theo magic header chuẩn).
bool isLikelyVideoBytes(Uint8List bytes) {
  if (bytes.length < 12) return false;
  // JPEG
  if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return false;
  // PNG
  if (bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return false;
  }
  // GIF
  if (bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38) {
    return false;
  }
  // WEBP (RIFF....WEBP)
  if (bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return false;
  }
  // MP4 / MOV / 3GP / M4V (....ftyp)
  if (bytes[4] == 0x66 &&
      bytes[5] == 0x74 &&
      bytes[6] == 0x79 &&
      bytes[7] == 0x70) {
    // HEIC/HEIF/AVIF cũng dùng box ftyp — loại trừ các brand ảnh tĩnh
    if (bytes.length >= 12) {
      final brand = String.fromCharCodes(bytes.sublist(8, 12));
      if (brand == 'heic' ||
          brand == 'heix' ||
          brand == 'mif1' ||
          brand == 'avif') {
        return false;
      }
    }
    return true;
  }
  // WebM / MKV (EBML)
  if (bytes[0] == 0x1A &&
      bytes[1] == 0x45 &&
      bytes[2] == 0xDF &&
      bytes[3] == 0xA3) {
    return true;
  }
  // AVI (RIFF....AVI )
  if (bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x41 &&
      bytes[9] == 0x56 &&
      bytes[10] == 0x49) {
    return true;
  }
  return false;
}

/// Bộ lưu trữ tệp ảnh cục bộ đa nền tảng (Android/Desktop dùng file gốc trên bộ nhớ máy;
/// Web dùng bộ đệm an toàn không gọi `dart:io`).
class LocalMediaStore {
  LocalMediaStore._();
  static final LocalMediaStore instance = LocalMediaStore._();

  Future<void> writeBytes(
    String namespace,
    String key,
    Uint8List bytes,
  ) =>
      impl.writeBytesImpl(namespace, key, bytes);

  Future<Uint8List?> readBytes(String namespace, String key) =>
      impl.readBytesImpl(namespace, key);

  Future<void> deleteBytes(String namespace, String key) =>
      impl.deleteBytesImpl(namespace, key);

  Future<LocalMediaStats> getStats(String namespace) =>
      impl.getStatsImpl(namespace);

  Future<List<LocalMediaFileInfo>> listFiles(String namespace) =>
      impl.listFilesImpl(namespace);

  Future<String> getRootStorageLocation() => impl.getRootStorageLocationImpl();

  Future<String?> writeTempFile(String fileName, Uint8List bytes) =>
      impl.writeTempFileImpl(fileName, bytes);

  Future<String?> getFilePath(String namespace, String key) =>
      impl.getFilePathImpl(namespace, key);

  /// Sao chép trực tiếp tệp gốc từ đường dẫn nguồn sang bộ nhớ cục bộ LifeLog (streaming 0 nén, 0 tràn RAM).
  Future<({String? path, int sizeBytes})> copyRawFileFromPath(
    String namespace,
    String fileName,
    String sourcePath,
  ) =>
      impl.copyRawFileFromPathImpl(namespace, fileName, sourcePath);

  /// Ghi tệp gốc giữ nguyên phần mở rộng (`fileName`, VD: `item_123.mp4`) không nén.
  Future<({String? path, int sizeBytes})> writeRawFile(
    String namespace,
    String fileName,
    Uint8List bytes,
  ) =>
      impl.writeRawFileImpl(namespace, fileName, bytes);

  /// Ghi tệp gốc theo luồng byte (`Stream<Uint8List>`) trực tiếp xuống bộ nhớ máy — 0 nén, 0 tràn RAM cho video lớn từ `content://`.
  Future<({String? path, int sizeBytes})> writeRawFileFromStream(
    String namespace,
    String fileName,
    Stream<Uint8List> byteStream,
  ) =>
      impl.writeRawFileFromStreamImpl(namespace, fileName, byteStream);

  Future<Uint8List?> readRawFileBytes(String namespace, String fileName) =>
      impl.readRawFileBytesImpl(namespace, fileName);

  /// Đọc tối đa `maxBytes` byte đầu của tệp cục bộ (phục vụ xem nhanh tệp văn bản / JSON).
  Future<Uint8List?> readRawFileHead(
    String namespace,
    String fileName,
    int maxBytes,
  ) =>
      impl.readRawFileHeadImpl(namespace, fileName, maxBytes);

  Future<void> deleteRawFile(String namespace, String fileName) =>
      impl.deleteRawFileImpl(namespace, fileName);

  Future<String?> getRawFilePath(String namespace, String fileName) =>
      impl.getRawFilePathImpl(namespace, fileName);

  /// Tạo trước đường dẫn tệp đích trên máy (dùng khi ghi âm trực tiếp lưu thẳng vào Kho).
  Future<String?> prepareRawFilePath(String namespace, String fileName) =>
      impl.prepareRawFilePathImpl(namespace, fileName);

  Future<void> writeTextDocument(
    String namespace,
    String fileName,
    String content,
  ) =>
      impl.writeTextDocumentImpl(namespace, fileName, content);

  Future<String?> readTextDocument(String namespace, String fileName) =>
      impl.readTextDocumentImpl(namespace, fileName);
}
