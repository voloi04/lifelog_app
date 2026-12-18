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

final Map<String, String> _textDocs = <String, String>{};

Future<({String? path, int sizeBytes})> copyRawFileFromPathImpl(
  String namespace,
  String fileName,
  String sourcePath,
) async =>
    (path: null, sizeBytes: 0);

Future<({String? path, int sizeBytes})> writeRawFileImpl(
  String namespace,
  String fileName,
  Uint8List bytes,
) async {
  await writeBytesImpl(namespace, fileName, bytes);
  return (path: null, sizeBytes: bytes.length);
}

Future<({String? path, int sizeBytes})> writeRawFileFromStreamImpl(
  String namespace,
  String fileName,
  Stream<Uint8List> byteStream,
) async {
  final builder = BytesBuilder(copy: false);
  await for (final chunk in byteStream) {
    if (chunk.isNotEmpty) builder.add(chunk);
  }
  final all = builder.takeBytes();
  if (all.isEmpty) return (path: null, sizeBytes: 0);
  await writeBytesImpl(namespace, fileName, all);
  return (path: null, sizeBytes: all.length);
}

Future<Uint8List?> readRawFileBytesImpl(
  String namespace,
  String fileName,
) =>
    readBytesImpl(namespace, fileName);

Future<Uint8List?> readRawFileHeadImpl(
  String namespace,
  String fileName,
  int maxBytes,
) async {
  final bytes = await readBytesImpl(namespace, fileName);
  if (bytes == null || bytes.isEmpty) return null;
  if (bytes.length <= maxBytes) return bytes;
  return Uint8List.sublistView(bytes, 0, maxBytes);
}

Future<void> deleteRawFileImpl(String namespace, String fileName) =>
    deleteBytesImpl(namespace, fileName);

Future<String?> getRawFilePathImpl(String namespace, String fileName) async =>
    null;

Future<String?> prepareRawFilePathImpl(
  String namespace,
  String fileName,
) async =>
    null;

Future<void> writeTextDocumentImpl(
  String namespace,
  String fileName,
  String content,
) async {
  _textDocs['$namespace/$fileName'] = content;
}

Future<String?> readTextDocumentImpl(String namespace, String fileName) async =>
    _textDocs['$namespace/$fileName'];
