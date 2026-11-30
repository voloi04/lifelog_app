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

  String get formattedSize {
    if (totalBytes < 1024) return '$totalBytes B';
    if (totalBytes < 1024 * 1024) {
      return '${(totalBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(totalBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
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

  Future<String?> writeTempFile(String fileName, Uint8List bytes) =>
      impl.writeTempFileImpl(fileName, bytes);

  Future<String?> getFilePath(String namespace, String key) =>
      impl.getFilePathImpl(namespace, key);
}
