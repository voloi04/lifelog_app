import 'dart:typed_data';

import 'package:video_player/video_player.dart';

Future<VideoPlayerController?> createNoteVideoControllerImpl({
  required String mediaId,
  required Uint8List bytes,
  String? fileName,
}) async =>
    null;

Future<VideoPlayerController?> createDirectMediaControllerImpl({
  String? filePath,
  Uint8List? bytes,
  required String fileName,
  required String mimeType,
}) async =>
    null;
