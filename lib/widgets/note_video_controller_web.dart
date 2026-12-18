import 'dart:typed_data';

import 'package:video_player/video_player.dart';

String _resolveMime(String? fileName) {
  final lower = (fileName ?? '').trim().toLowerCase();
  if (lower.endsWith('.webm')) return 'video/webm';
  if (lower.endsWith('.mov')) return 'video/quicktime';
  return 'video/mp4';
}

Future<VideoPlayerController?> createNoteVideoControllerImpl({
  required String mediaId,
  required Uint8List bytes,
  String? fileName,
}) async {
  final uri = Uri.dataFromBytes(bytes, mimeType: _resolveMime(fileName));
  return VideoPlayerController.networkUrl(uri);
}

Future<VideoPlayerController?> createDirectMediaControllerImpl({
  String? filePath,
  Uint8List? bytes,
  required String fileName,
  required String mimeType,
}) async {
  if (bytes == null || bytes.isEmpty) return null;
  final uri = Uri.dataFromBytes(bytes, mimeType: mimeType);
  return VideoPlayerController.networkUrl(uri);
}
