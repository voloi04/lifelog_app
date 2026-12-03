import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'local_media_store.dart';

String _safeSegment(String raw) =>
    raw.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

Future<Directory?> _dirForNamespace(String namespace) async {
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
  if (dir == null) return;
  final file = File('${dir.path}/${_safeSegment(key)}.bin');
  await file.writeAsBytes(bytes, flush: true);
}

Future<Uint8List?> readBytesImpl(String namespace, String key) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) return null;
  final file = File('${dir.path}/${_safeSegment(key)}.bin');
  if (!await file.exists()) return null;
  final data = await file.readAsBytes();
  return data.isEmpty ? null : data;
}

Future<void> deleteBytesImpl(String namespace, String key) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null) return;
  final file = File('${dir.path}/${_safeSegment(key)}.bin');
  if (await file.exists()) {
    await file.delete();
  }
}

Future<LocalMediaStats> getStatsImpl(String namespace) async {
  final dir = await _dirForNamespace(namespace);
  if (dir == null || !await dir.exists()) {
    return const LocalMediaStats(fileCount: 0, totalBytes: 0);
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
