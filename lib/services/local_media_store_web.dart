import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import 'local_media_store.dart';

/// Lưu trữ cục bộ an toàn trên Flutter Web:
/// - Giữ toàn bộ ảnh trong RAM phiên chạy (không giới hạn kích thước)
/// - Với dữ liệu nhỏ (<= 1.5 MB như avatar / ảnh nền / ảnh nhẹ), lưu bền vững qua localStorage.
final Map<String, Uint8List> _webMemory = <String, Uint8List>{};
const String _webPrefPrefix = 'lifelog_web_media_v1_';
const int _maxLocalStorageBytes = 1500000;

Future<void> writeBytesImpl(
  String namespace,
  String key,
  Uint8List bytes,
) async {
  final composite = '$namespace/$key';
  _webMemory[composite] = bytes;
  if (bytes.length <= _maxLocalStorageBytes) {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_webPrefPrefix$composite', base64Encode(bytes));
    } catch (_) {
      // Nếu đầy hạn mức localStorage của trình duyệt -> vẫn giữ mượt trong RAM
    }
  }
}

Future<Uint8List?> readBytesImpl(String namespace, String key) async {
  final composite = '$namespace/$key';
  final inMem = _webMemory[composite];
  if (inMem != null) return inMem;
  try {
    final prefs = await SharedPreferences.getInstance();
    final b64 = prefs.getString('$_webPrefPrefix$composite');
    if (b64 != null && b64.isNotEmpty) {
      final decoded = base64Decode(b64);
      _webMemory[composite] = decoded;
      return decoded;
    }
  } catch (_) {}
  return null;
}

Future<void> deleteBytesImpl(String namespace, String key) async {
  final composite = '$namespace/$key';
  _webMemory.remove(composite);
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_webPrefPrefix$composite');
  } catch (_) {}
}

Future<LocalMediaStats> getStatsImpl(String namespace) async {
  final prefix = '$namespace/';
  final seen = <String, int>{};
  for (final e in _webMemory.entries) {
    if (e.key.startsWith(prefix)) {
      seen[e.key] = e.value.length;
    }
  }
  try {
    final prefs = await SharedPreferences.getInstance();
    final prefTarget = '$_webPrefPrefix$prefix';
    for (final k in prefs.getKeys()) {
      if (k.startsWith(prefTarget)) {
        final composite = k.substring(_webPrefPrefix.length);
        if (!seen.containsKey(composite)) {
          final b64 = prefs.getString(k) ?? '';
          seen[composite] = (b64.length * 3) ~/ 4;
        }
      }
    }
  } catch (_) {}

  int total = 0;
  for (final len in seen.values) {
    total += len;
  }
  return LocalMediaStats(fileCount: seen.length, totalBytes: total);
}

Future<String?> writeTempFileImpl(String fileName, Uint8List bytes) async =>
    null;

Future<String?> getFilePathImpl(String namespace, String key) async => null;

Future<List<LocalMediaFileInfo>> listFilesImpl(String namespace) async {
  final prefix = '$namespace/';
  final map = <String, LocalMediaFileInfo>{};
  for (final e in _webMemory.entries) {
    if (e.key.startsWith(prefix)) {
      final key = e.key.substring(prefix.length);
      map[key] = LocalMediaFileInfo(
        namespace: namespace,
        key: key,
        sizeBytes: e.value.length,
        filePath: 'Browser RAM / LocalStorage ($namespace/$key)',
      );
    }
  }
  try {
    final prefs = await SharedPreferences.getInstance();
    final prefTarget = '$_webPrefPrefix$prefix';
    for (final k in prefs.getKeys()) {
      if (k.startsWith(prefTarget)) {
        final key = k.substring(prefTarget.length);
        if (!map.containsKey(key)) {
          final b64 = prefs.getString(k) ?? '';
          map[key] = LocalMediaFileInfo(
            namespace: namespace,
            key: key,
            sizeBytes: (b64.length * 3) ~/ 4,
            filePath: 'Browser LocalStorage ($namespace/$key)',
          );
        }
      }
    }
  } catch (_) {}
  return map.values.toList();
}

Future<String> getRootStorageLocationImpl() async =>
    'Bộ nhớ cục bộ trình duyệt (Web LocalStorage & RAM)';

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
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_webPrefPrefix}txt_$namespace/$fileName', content);
  } catch (_) {}
}

Future<String?> readTextDocumentImpl(String namespace, String fileName) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('${_webPrefPrefix}txt_$namespace/$fileName');
  } catch (_) {
    return null;
  }
}
