import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'local_media_store.dart';

/// Fallback bộ nhớ tạm CHỈ dùng trong môi trường kiểm thử (khi plugin
/// `path_provider` chưa được đăng ký trên nền tảng test). Trên thiết bị thật
/// (Android / Desktop), `_dirForNamespace` luôn trả về thư mục ổ cứng thật
/// và không bao giờ chạm tới map này.
final Map<String, Map<String, Uint8List>> _memoryBinFallback =
    <String, Map<String, Uint8List>>{};
final Map<String, Map<String, Uint8List>> _memoryRawFallback =
    <String, Map<String, Uint8List>>{};
final Map<String, Map<String, String>> _memoryTextFallback =
    <String, Map<String, String>>{};

String _safeSegment(String raw) =>
    raw.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

bool get _isFlutterTest => Platform.environment['FLUTTER_TEST'] == 'true';

Future<Directory?> _dirForNamespace(String namespace) async {
  if (_isFlutterTest) return null;
  try {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/lifelog_media/${_safeSegment(namespace)}');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  } catch (_) {
    return null;
  }
}

Future<void> writeBytesImpl(
  String namespace,
  String key,
  Uint8List bytes,
) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final ns = _safeSegment(namespace);
    (_memoryBinFallback[ns] ??= <String, Uint8List>{})[_safeSegment(key)] =
        Uint8List.fromList(bytes);
    return;
  }
  final file = File('${dir.path}/${_safeSegment(key)}.bin');
  await file.writeAsBytes(bytes, flush: true);
}

Future<Uint8List?> readBytesImpl(String namespace, String key) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final data = _memoryBinFallback[_safeSegment(namespace)]?[_safeSegment(key)];
    return (data == null || data.isEmpty) ? null : data;
  }
  final file = File('${dir.path}/${_safeSegment(key)}.bin');
  if (!await file.exists()) return null;
  final data = await file.readAsBytes();
  return data.isEmpty ? null : data;
}

Future<void> deleteBytesImpl(String namespace, String key) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    _memoryBinFallback[_safeSegment(namespace)]?.remove(_safeSegment(key));
    return;
  }
  final file = File('${dir.path}/${_safeSegment(key)}.bin');
  if (await file.exists()) {
    await file.delete();
  }
}

Future<LocalMediaStats> getStatsImpl(String namespace) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null || !await dir.exists()) {
    final ns = _safeSegment(namespace);
    final bins = _memoryBinFallback[ns];
    final raws = _memoryRawFallback[ns];
    int count = 0;
    int total = 0;
    if (bins != null) {
      count += bins.length;
      for (final b in bins.values) {
        total += b.length;
      }
    }
    if (raws != null) {
      count += raws.length;
      for (final b in raws.values) {
        total += b.length;
      }
    }
    return LocalMediaStats(fileCount: count, totalBytes: total);
  }
  int count = 0;
  int total = 0;
  await for (final entity in dir.list(followLinks: false)) {
    if (entity is File) {
      count += 1;
      total += await entity.length();
    }
  }
  return LocalMediaStats(fileCount: count, totalBytes: total);
}

Future<String?> writeTempFileImpl(String fileName, Uint8List bytes) async {
  try {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${_safeSegment(fileName)}');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  } catch (_) {
    return null;
  }
}

Future<String?> getFilePathImpl(String namespace, String key) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) return null;
  final file = File('${dir.path}/${_safeSegment(key)}.bin');
  if (!await file.exists()) return null;
  return file.path;
}

Future<List<LocalMediaFileInfo>> listFilesImpl(String namespace) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null || !await dir.exists()) return const <LocalMediaFileInfo>[];
  final items = <LocalMediaFileInfo>[];
  await for (final entity in dir.list(followLinks: false)) {
    if (entity is File) {
      final stat = await entity.stat();
      final name = entity.uri.pathSegments.isNotEmpty
          ? entity.uri.pathSegments.last
          : entity.path.split(Platform.pathSeparator).last;
      final key = name.endsWith('.bin')
          ? name.substring(0, name.length - 4)
          : name;
      items.add(
        LocalMediaFileInfo(
          namespace: namespace,
          key: key,
          sizeBytes: stat.size,
          modifiedAt: stat.modified,
          filePath: entity.path,
        ),
      );
    }
  }
  items.sort(
    (a, b) => (b.modifiedAt ?? DateTime(2000))
        .compareTo(a.modifiedAt ?? DateTime(2000)),
  );
  return items;
}

Future<String> getRootStorageLocationImpl() async {
  try {
    final base = await getApplicationDocumentsDirectory();
    return '${base.path}/lifelog_media';
  } catch (_) {
    return 'Bộ nhớ nội bộ ứng dụng /lifelog_media';
  }
}

Future<({String? path, int sizeBytes})> copyRawFileFromPathImpl(
  String namespace,
  String fileName,
  String sourcePath,
) async {
  final src = File(sourcePath);
  if (!await src.exists()) return (path: null, sizeBytes: 0);
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final bytes = await src.readAsBytes();
    if (bytes.isEmpty) return (path: null, sizeBytes: 0);
    final ns = _safeSegment(namespace);
    final safe = _safeSegment(fileName);
    (_memoryRawFallback[ns] ??= <String, Uint8List>{})[safe] = bytes;
    return (path: 'memory://$ns/$safe', sizeBytes: bytes.length);
  }
  final dest = File('${dir.path}/${_safeSegment(fileName)}');
  if (src.absolute.path != dest.absolute.path) {
    await src.copy(dest.path);
  }
  final len = await dest.length();
  return (path: dest.path, sizeBytes: len);
}

Future<({String? path, int sizeBytes})> writeRawFileImpl(
  String namespace,
  String fileName,
  Uint8List bytes,
) async {
  if (bytes.isEmpty) return (path: null, sizeBytes: 0);
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final ns = _safeSegment(namespace);
    final safe = _safeSegment(fileName);
    (_memoryRawFallback[ns] ??= <String, Uint8List>{})[safe] =
        Uint8List.fromList(bytes);
    return (path: 'memory://$ns/$safe', sizeBytes: bytes.length);
  }
  final dest = File('${dir.path}/${_safeSegment(fileName)}');
  await dest.writeAsBytes(bytes, flush: true);
  return (path: dest.path, sizeBytes: bytes.length);
}

Future<({String? path, int sizeBytes})> writeRawFileFromStreamImpl(
  String namespace,
  String fileName,
  Stream<Uint8List> byteStream,
) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in byteStream) {
      if (chunk.isNotEmpty) builder.add(chunk);
    }
    final bytes = builder.takeBytes();
    if (bytes.isEmpty) return (path: null, sizeBytes: 0);
    final ns = _safeSegment(namespace);
    final safe = _safeSegment(fileName);
    (_memoryRawFallback[ns] ??= <String, Uint8List>{})[safe] = bytes;
    return (path: 'memory://$ns/$safe', sizeBytes: bytes.length);
  }
  final dest = File('${dir.path}/${_safeSegment(fileName)}');
  final sink = dest.openWrite();
  int total = 0;
  try {
    await for (final chunk in byteStream) {
      if (chunk.isNotEmpty) {
        sink.add(chunk);
        total += chunk.length;
      }
    }
    await sink.flush();
  } finally {
    await sink.close();
  }
  if (total <= 0 && await dest.exists()) {
    await dest.delete();
    return (path: null, sizeBytes: 0);
  }
  return (path: dest.path, sizeBytes: total);
}

Future<Uint8List?> readRawFileBytesImpl(
  String namespace,
  String fileName,
) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final data =
        _memoryRawFallback[_safeSegment(namespace)]?[_safeSegment(fileName)];
    return (data == null || data.isEmpty) ? null : data;
  }
  final file = File('${dir.path}/${_safeSegment(fileName)}');
  if (!await file.exists()) return null;
  final data = await file.readAsBytes();
  return data.isEmpty ? null : data;
}

Future<Uint8List?> readRawFileHeadImpl(
  String namespace,
  String fileName,
  int maxBytes,
) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final data =
        _memoryRawFallback[_safeSegment(namespace)]?[_safeSegment(fileName)];
    if (data == null || data.isEmpty || maxBytes <= 0) return null;
    final take = data.length < maxBytes ? data.length : maxBytes;
    return Uint8List.sublistView(data, 0, take);
  }
  final file = File('${dir.path}/${_safeSegment(fileName)}');
  if (!await file.exists()) return null;
  final raf = await file.open();
  try {
    final len = await raf.length();
    final take = len < maxBytes ? len : maxBytes;
    if (take <= 0) return null;
    return await raf.read(take);
  } finally {
    await raf.close();
  }
}

Future<void> deleteRawFileImpl(String namespace, String fileName) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    _memoryRawFallback[_safeSegment(namespace)]?.remove(_safeSegment(fileName));
    return;
  }
  final file = File('${dir.path}/${_safeSegment(fileName)}');
  if (await file.exists()) {
    await file.delete();
  }
}

Future<String?> getRawFilePathImpl(String namespace, String fileName) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) return null;
  final file = File('${dir.path}/${_safeSegment(fileName)}');
  if (!await file.exists()) return null;
  return file.path;
}

Future<String?> prepareRawFilePathImpl(
  String namespace,
  String fileName,
) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) return null;
  return '${dir.path}/${_safeSegment(fileName)}';
}

Future<void> writeTextDocumentImpl(
  String namespace,
  String fileName,
  String content,
) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    final ns = _safeSegment(namespace);
    (_memoryTextFallback[ns] ??= <String, String>{})[_safeSegment(fileName)] =
        content;
    return;
  }
  final file = File('${dir.path}/${_safeSegment(fileName)}');
  await file.writeAsString(content, flush: true);
}

Future<String?> readTextDocumentImpl(String namespace, String fileName) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) {
    return _memoryTextFallback[_safeSegment(namespace)]?[_safeSegment(fileName)];
  }
  final file = File('${dir.path}/${_safeSegment(fileName)}');
  if (!await file.exists()) return null;
  return file.readAsString();
}
