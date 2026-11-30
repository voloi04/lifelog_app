import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../core/theme/app_theme.dart';
import 'note_video_controller_stub.dart'
    if (dart.library.io) 'note_video_controller_io.dart'
    if (dart.library.js_interop) 'note_video_controller_web.dart' as video_impl;

/// Mở trình phát Video toàn màn hình cho tệp video đính kèm trong Ghi chú Vĩnh viễn.
Future<void> showNoteVideoPlayerDialog(
  BuildContext context, {
  required String mediaId,
  required Uint8List bytes,
  String? fileName,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.92),
    builder: (ctx) => _NoteVideoPlayerDialog(
      mediaId: mediaId,
      bytes: bytes,
      fileName: fileName,
    ),
  );
}

class _NoteVideoPlayerDialog extends StatefulWidget {
  const _NoteVideoPlayerDialog({
    required this.mediaId,
    required this.bytes,
    this.fileName,
  });

  final String mediaId;
  final Uint8List bytes;
  final String? fileName;

  @override
  State<_NoteVideoPlayerDialog> createState() => _NoteVideoPlayerDialogState();
}

class _NoteVideoPlayerDialogState extends State<_NoteVideoPlayerDialog> {
  VideoPlayerController? _controller;
  bool _loading = true;
  String? _error;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      final ctrl = await video_impl.createNoteVideoControllerImpl(
        mediaId: widget.mediaId,
        bytes: widget.bytes,
        fileName: widget.fileName,
      );
      if (ctrl == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Thiết bị không hỗ trợ phát trực tiếp video này.';
          });
        }
        return;
      }
      await ctrl.initialize();
      await ctrl.setLooping(true);
      await ctrl.play();
      ctrl.addListener(_onControllerTick);
      if (mounted) {
        setState(() {
          _controller = ctrl;
          _loading = false;
        });
      } else {
        ctrl.dispose();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Không thể phát video này trên trình phát hiện tại.';
        });
      }
    }
  }

  void _onControllerTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerTick);
    _controller?.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final totalSec = d.inSeconds;
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final isPlaying = ctrl?.value.isPlaying ?? false;
    final position = ctrl?.value.position ?? Duration.zero;
    final duration = ctrl?.value.duration ?? Duration.zero;
    final aspect = (ctrl != null && ctrl.value.aspectRatio > 0)
        ? ctrl.value.aspectRatio
        : 16 / 9;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(14),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 680,
          maxHeight: MediaQuery.of(context).size.height * 0.84,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0A111A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.videocam_rounded,
                    color: AppTheme.babyBlueMid,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      (widget.fileName ?? '').trim().isNotEmpty
                          ? widget.fileName!.trim()
                          : 'Video đính kèm ghi chú',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Flexible(
              child: Container(
                color: Colors.black,
                alignment: Alignment.center,
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.all(48),
                        child: CircularProgressIndicator(
                          color: AppTheme.babyBlueMid,
                        ),
                      )
                    : _error != null
                        ? Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: AppTheme.accentCoral,
                                  size: 36,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          )
                    : ctrl == null
                        ? const SizedBox.shrink()
                        : GestureDetector(
                            onTap: () {
                              if (isPlaying) {
                                ctrl.pause();
                              } else {
                                ctrl.play();
                              }
                            },
                            child: AspectRatio(
                              aspectRatio: aspect,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  VideoPlayer(ctrl),
                                  if (!isPlaying)
                                    Container(
                                      width: 58,
                                      height: 58,
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.55),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.8),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 34,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
              ),
            ),
            if (ctrl != null && _error == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  children: [
                    VideoProgressIndicator(
                      ctrl,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: AppTheme.babyBlueMid,
                        bufferedColor: Colors.white24,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (isPlaying) {
                              ctrl.pause();
                            } else {
                              ctrl.play();
                            }
                          },
                          icon: Icon(
                            isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_filled_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        Text(
                          '${_formatDuration(position)} / ${_formatDuration(duration)}',
                          style: AppTheme.monoStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white70,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            _muted = !_muted;
                            ctrl.setVolume(_muted ? 0.0 : 1.0);
                            setState(() {});
                          },
                          icon: Icon(
                            _muted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            color: Colors.white70,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
