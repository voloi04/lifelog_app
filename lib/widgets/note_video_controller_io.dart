import 'dart:io';
import 'dart:typed_data';

import 'package:video_player/video_player.dart';

import '../services/local_media_store.dart';

String _resolveVideoExtension(String? fileName) {
  if (fileName == null || fileName.trim().isEmpty) return '.mp4';
  final lower = fileName.trim().toLowerCase();
  for (final ext in const ['.mp4', '.mov', '.m4v', '.webm', '.mkv', '.3gp']) {
    if (lower.endsWith(ext)) return ext;
  }
  return '.mp4';
}

Future<VideoPlayerController?> createNoteVideoControllerImpl({
  required String mediaId,
  required Uint8List bytes,
  String? fileName,
}) async {
  final ext = _resolveVideoExtension(fileName);
  final path = await LocalMediaStore.instance.writeTempFile(
    'play_$mediaId$ext',
    bytes,
  );
  if (path == null || path.isEmpty) return null;
  return VideoPlayerController.file(File(path));
}

Future<VideoPlayerController?> createDirectMediaControllerImpl({
  String? filePath,
  Uint8List? bytes,
  required String fileName,
  required String mimeType,
}) async {
  if (filePath != null && filePath.trim().isNotEmpty) {
    final f = File(filePath);
    if (await f.exists()) {
      return VideoPlayerController.file(f);
    }
  }
  if (bytes != null && bytes.isNotEmpty) {
    final path = await LocalMediaStore.instance.writeTempFile(
      'vault_play_$fileName',
      bytes,
    );
    if (path != null && path.isNotEmpty) {
      return VideoPlayerController.file(File(path));
    }
  }
  return null;
}
