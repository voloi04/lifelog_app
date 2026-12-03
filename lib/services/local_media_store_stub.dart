import 'dart:typed_data';

import 'local_media_store.dart';

final Map<String, Uint8List> _mem = <String, Uint8List>{};

Future<void> writeBytesImpl(
  String namespace,
  String key,
  Uint8List bytes,
) async {
  _mem['$namespace/$key'] = bytes;
}

Future<Uint8List?> readBytesImpl(String namespace, String key) async {
  return _mem['$namespace/$key'];
}

Future<void> deleteBytesImpl(String namespace, String key) async {
  _mem.remove('$namespace/$key');
}

Future<LocalMediaStats> getStatsImpl(String namespace) async {
  final prefix = '$namespace/';
  int count = 0;
  int total = 0;
  for (final e in _mem.entries) {
    if (e.key.startsWith(prefix)) {
      count += 1;
      total += e.value.length;
    }
  }
  return LocalMediaStats(fileCount: count, totalBytes: total);
}

Future<String?> writeTempFileImpl(String fileName, Uint8List bytes) async =>
    null;

Future<String?> getFilePathImpl(String namespace, String key) async => null;

Future<List<LocalMediaFileInfo>> listFilesImpl(String namespace) async {
  final prefix = '$namespace/';
  final list = <LocalMediaFileInfo>[];
  for (final e in _mem.entries) {
    if (e.key.startsWith(prefix)) {
      final key = e.key.substring(prefix.length);
      list.add(
        LocalMediaFileInfo(
          namespace: namespace,
          key: key,
          sizeBytes: e.value.length,
        ),
      );
    }
  }
  return list;
}

Future<String> getRootStorageLocationImpl() async =>
    'Bộ nhớ tạm trong ứng dụng (In-memory)';
