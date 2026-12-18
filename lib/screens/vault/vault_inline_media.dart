import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_theme.dart';
import '../../models/vault_model.dart';
import '../../services/vault_local_service.dart';
import '../../widgets/note_video_controller_stub.dart'
    if (dart.library.io) '../../widgets/note_video_controller_io.dart'
    if (dart.library.js_interop) '../../widgets/note_video_controller_web.dart'
    as media_ctrl;

String _fmtMediaDuration(Duration d) {
  final totalSec = d.inSeconds.clamp(0, 999999);
  final hrs = totalSec ~/ 3600;
  final mins = (totalSec % 3600) ~/ 60;
  final secs = totalSec % 60;
  if (hrs > 0) {
    return '$hrs:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

/// Hiển thị **Ảnh / GIF gốc HD** trực tiếp full-width trong dòng Feed kiểu Khoảnh khắc
/// (giữ nguyên toàn khung hình không cắt chữ meme, chạm để mở toàn màn hình phóng to 5x).
class VaultInlineImagePreview extends StatefulWidget {
  const VaultInlineImagePreview({
    super.key,
    required this.item,
    required this.service,
    required this.onOpenFullscreen,
  });

  final VaultItemModel item;
  final VaultLocalService service;
  final VoidCallback onOpenFullscreen;

  @override
  State<VaultInlineImagePreview> createState() =>
      _VaultInlineImagePreviewState();
}

class _VaultInlineImagePreviewState extends State<VaultInlineImagePreview> {
  late Future<Uint8List?> _bytesFuture;

  @override
  void initState() {
    super.initState();
    _bytesFuture = widget.service.readItemBytes(widget.item);
  }

  @override
  void didUpdateWidget(covariant VaultInlineImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id ||
        oldWidget.item.storedFileName != widget.item.storedFileName) {
      _bytesFuture = widget.service.readItemBytes(widget.item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: widget.onOpenFullscreen,
      child: FutureBuilder<Uint8List?>(
        future: _bytesFuture,
        builder: (context, snap) {
          final bytes = snap.data;
          if (snap.connectionState == ConnectionState.waiting) {
            return Container(
              height: 240,
              color: isDark
                  ? const Color(0xFF0F172A)
                  : const Color(0xFFF1F5F9),
              alignment: Alignment.center,
              child: const CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppTheme.aquaSplashDeep,
              ),
            );
          }
          if (bytes == null || bytes.isEmpty) {
            return Container(
              height: 200,
              color: isDark
                  ? const Color(0xFF131D30)
                  : const Color(0xFFF1F5F9),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    size: 38,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Chưa đọc được ảnh gốc trên máy',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            );
          }
          return Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 190, maxHeight: 480),
            color: isDark ? const Color(0xFF090E1A) : const Color(0xFFF8FAFC),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.memory(
                  bytes,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: _MediaOverlayPill(
                    icon: Icons.photo_rounded,
                    label: '${widget.item.upperExt} · Gốc HD',
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: _MediaOverlayPill(
                    icon: Icons.zoom_in_rounded,
                    label: 'Phóng to',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Hiển thị **Video gốc HD phát trực tiếp ngay trong dòng Feed** (kiểu Khoảnh khắc):
/// - Lúc lướt: chỉ hiển thị ảnh bìa khung hình HD + nút Play (0 tốn bộ giải mã video).
/// - Khi chạm Play: khởi tạo `VideoPlayerController` đọc trực tiếp từ bộ nhớ máy và phát ngay trong thẻ,
///   kèm thanh tua, tắt tiếng, lặp lại và nút Toàn màn hình.
class VaultInlineVideoPlayer extends StatefulWidget {
  const VaultInlineVideoPlayer({
    super.key,
    required this.item,
    required this.service,
    required this.onOpenFullscreen,
  });

  final VaultItemModel item;
  final VaultLocalService service;
  final VoidCallback onOpenFullscreen;

  @override
  State<VaultInlineVideoPlayer> createState() => _VaultInlineVideoPlayerState();
}

class _VaultInlineVideoPlayerState extends State<VaultInlineVideoPlayer> {
  late Future<Uint8List?> _thumbFuture;
  VideoPlayerController? _controller;
  bool _initializing = false;
  String? _error;
  bool _muted = false;
  bool _looping = true;

  @override
  void initState() {
    super.initState();
    _thumbFuture = widget.service.readThumbnailBytes(widget.item);
  }

  @override
  void didUpdateWidget(covariant VaultInlineVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id ||
        oldWidget.item.storedFileName != widget.item.storedFileName) {
      _disposeController();
      _error = null;
      _initializing = false;
      _thumbFuture = widget.service.readThumbnailBytes(widget.item);
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  void _disposeController() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    _controller = null;
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  Future<void> _startInlinePlayback() async {
    if (_initializing) return;
    if (_controller != null) {
      if (_controller!.value.isPlaying) {
        await _controller!.pause();
      } else {
        await _controller!.play();
      }
      if (mounted) setState(() {});
      return;
    }

    setState(() {
      _initializing = true;
      _error = null;
    });
    try {
      final path = await widget.service.getItemFilePath(widget.item);
      Uint8List? fallbackBytes;
      if (path == null || path.isEmpty) {
        fallbackBytes = await widget.service.readItemBytes(widget.item);
      }
      final ctrl = await media_ctrl.createDirectMediaControllerImpl(
        filePath: path,
        bytes: fallbackBytes,
        fileName: widget.item.storedFileName.isNotEmpty
            ? widget.item.storedFileName
            : widget.item.originalFileName,
        mimeType: widget.item.mimeType,
      );
      if (ctrl == null) {
        if (mounted) {
          setState(() {
            _initializing = false;
            _error = 'Chạm nút Toàn màn hình / Chia sẻ để mở video này.';
          });
        }
        return;
      }
      await ctrl.initialize();
      await ctrl.setLooping(_looping);
      await ctrl.setVolume(_muted ? 0.0 : 1.0);
      await ctrl.play();
      ctrl.addListener(_onTick);
      if (mounted) {
        setState(() {
          _controller = ctrl;
          _initializing = false;
        });
      } else {
        ctrl.dispose();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _initializing = false;
          _error =
              'Không giải mã trực tiếp được .${widget.item.extension} — bấm Toàn màn hình / Mở ngoài.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final isReady = ctrl != null && ctrl.value.isInitialized;
    final isPlaying = isReady && ctrl.value.isPlaying;
    final pos = isReady ? ctrl.value.position : Duration.zero;
    final dur = isReady ? ctrl.value.duration : Duration.zero;
    final rawAspect = isReady && ctrl.value.aspectRatio > 0
        ? ctrl.value.aspectRatio
        : 16 / 9;
    final clampedAspect = rawAspect.clamp(0.68, 2.15);

    return Container(
      color: const Color(0xFF070C17),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 205, maxHeight: 460),
            child: AspectRatio(
              aspectRatio: clampedAspect,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isReady)
                    GestureDetector(
                      onTap: _startInlinePlayback,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: ctrl.value.size.width > 0
                              ? ctrl.value.size.width
                              : 640,
                          height: ctrl.value.size.height > 0
                              ? ctrl.value.size.height
                              : 360,
                          child: VideoPlayer(ctrl),
                        ),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: _startInlinePlayback,
                      child: FutureBuilder<Uint8List?>(
                        future: _thumbFuture,
                        builder: (_, snap) {
                          final thumb = snap.data;
                          if (thumb != null && thumb.isNotEmpty) {
                            return Image.memory(
                              thumb,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                            );
                          }
                          return Container(
                            color: const Color(0xFF10192D),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.movie_filter_rounded,
                                  size: 46,
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    widget.item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.7),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                  // Nút Play nổi ở giữa khi đang dừng / chưa phát
                  if (!isPlaying)
                    Center(
                      child: GestureDetector(
                        onTap: _startInlinePlayback,
                        child: Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.90),
                              width: 1.8,
                            ),
                          ),
                          child: _initializing
                              ? const Padding(
                                  padding: EdgeInsets.all(17),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 38,
                                ),
                        ),
                      ),
                    ),

                  // Nhãn định dạng Video góc trên trái
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _MediaOverlayPill(
                      icon: Icons.videocam_rounded,
                      label:
                          '${widget.item.upperExt}${widget.item.formattedDuration.isNotEmpty ? ' · ${widget.item.formattedDuration}' : ''}',
                    ),
                  ),

                  // Nút phóng toàn màn hình góc trên phải
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.56),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'Xem toàn màn hình',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          _controller?.pause();
                          widget.onOpenFullscreen();
                        },
                        icon: const Icon(
                          Icons.fullscreen_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lỗi định dạng (nếu có)
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Text(
                _error!,
                style: const TextStyle(
                  color: Color(0xFFFCA5A5),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

          // Thanh điều khiển video trực tiếp khi đã khởi chạy
          if (isReady)
            Container(
              color: const Color(0xFF0E1626),
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 4),
              child: Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: _startInlinePlayback,
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  Text(
                    _fmtMediaDuration(pos),
                    style: AppTheme.monoStyle(
                      fontSize: 10.5,
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: const Color(0xFFE11D48),
                        inactiveTrackColor: Colors.white24,
                        thumbColor: Colors.white,
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 5.5,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 11,
                        ),
                      ),
                      child: Slider(
                        value: pos.inMilliseconds
                            .clamp(
                              0,
                              dur.inMilliseconds > 0 ? dur.inMilliseconds : 1,
                            )
                            .toDouble(),
                        min: 0,
                        max: (dur.inMilliseconds > 0 ? dur.inMilliseconds : 1)
                            .toDouble(),
                        onChanged: (v) =>
                            ctrl.seekTo(Duration(milliseconds: v.round())),
                      ),
                    ),
                  ),
                  Text(
                    _fmtMediaDuration(dur),
                    style: AppTheme.monoStyle(
                      fontSize: 10.5,
                      color: Colors.white54,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    tooltip: _looping ? 'Đang lặp' : 'Tắt lặp',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      _looping = !_looping;
                      ctrl.setLooping(_looping);
                      setState(() {});
                    },
                    icon: Icon(
                      Icons.repeat_rounded,
                      color: _looping
                          ? const Color(0xFFF43F5E)
                          : Colors.white38,
                      size: 18,
                    ),
                  ),
                  IconButton(
                    tooltip: _muted ? 'Bật tiếng' : 'Tắt tiếng',
                    visualDensity: VisualDensity.compact,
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
                      size: 19,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Hiển thị **Trình phát Ghi âm / Âm thanh trực tiếp** ngay trong thẻ Feed
/// (chạm Play nghe liền, có sóng âm tiến độ, thanh tua, tua nhanh -10s/+10s & tốc độ phát).
class VaultInlineAudioPlayer extends StatefulWidget {
  const VaultInlineAudioPlayer({
    super.key,
    required this.item,
    required this.service,
    required this.onOpenFullscreen,
  });

  final VaultItemModel item;
  final VaultLocalService service;
  final VoidCallback onOpenFullscreen;

  @override
  State<VaultInlineAudioPlayer> createState() => _VaultInlineAudioPlayerState();
}

class _VaultInlineAudioPlayerState extends State<VaultInlineAudioPlayer> {
  static const List<double> _wavePattern = [
    0.34, 0.58, 0.42, 0.86, 0.65, 0.48, 0.94, 0.72, 0.38, 0.78, 0.90, 0.54,
    0.44, 0.82, 0.68, 0.96, 0.52, 0.60, 0.84, 0.46, 0.74, 0.56, 0.40, 0.64,
  ];
  static const List<double> _speeds = [1.0, 1.25, 1.5, 2.0];

  VideoPlayerController? _controller;
  bool _loading = false;
  double _speed = 1.0;
  String? _error;

  void _onTick() {
    if (mounted) setState(() {});
  }

  void _disposeController() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    _controller = null;
  }

  @override
  void didUpdateWidget(covariant VaultInlineAudioPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _disposeController();
      _loading = false;
      _error = null;
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_loading) return;
    if (_controller != null && _controller!.value.isInitialized) {
      if (_controller!.value.isPlaying) {
        await _controller!.pause();
      } else {
        if (_controller!.value.position >= _controller!.value.duration &&
            _controller!.value.duration > Duration.zero) {
          await _controller!.seekTo(Duration.zero);
        }
        await _controller!.play();
      }
      if (mounted) setState(() {});
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final path = await widget.service.getItemFilePath(widget.item);
      Uint8List? fallbackBytes;
      if (path == null || path.isEmpty) {
        fallbackBytes = await widget.service.readItemBytes(widget.item);
      }
      final ctrl = await media_ctrl.createDirectMediaControllerImpl(
        filePath: path,
        bytes: fallbackBytes,
        fileName: widget.item.storedFileName.isNotEmpty
            ? widget.item.storedFileName
            : widget.item.originalFileName,
        mimeType: widget.item.mimeType,
      );
      if (ctrl == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Hãy bấm Mở / Chia sẻ để phát tệp âm thanh này.';
          });
        }
        return;
      }
      await ctrl.initialize();
      await ctrl.setPlaybackSpeed(_speed);
      await ctrl.play();
      ctrl.addListener(_onTick);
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
          _error = 'Trình phát không hỗ trợ .${widget.item.extension} — bấm Chia sẻ để mở ngoài.';
        });
      }
    }
  }

  Future<void> _seekDelta(int seconds) async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    final dur = ctrl.value.duration;
    final next = ctrl.value.position + Duration(seconds: seconds);
    final clamped = next < Duration.zero
        ? Duration.zero
        : (next > dur ? dur : next);
    await ctrl.seekTo(clamped);
  }

  Future<void> _cycleSpeed() async {
    final idx = _speeds.indexOf(_speed);
    final next = _speeds[(idx + 1) % _speeds.length];
    _speed = next;
    try {
      await _controller?.setPlaybackSpeed(next);
    } catch (_) {}
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const accent = Color(0xFF8B5CF6);
    final ctrl = _controller;
    final ready = ctrl != null && ctrl.value.isInitialized;
    final playing = ready && ctrl.value.isPlaying;
    final pos = ready ? ctrl.value.position : Duration.zero;
    final dur = ready
        ? ctrl.value.duration
        : Duration(milliseconds: widget.item.durationMs ?? 0);
    final maxMs = dur.inMilliseconds > 0 ? dur.inMilliseconds : 1;
    final ratio = (pos.inMilliseconds / maxMs).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E1738), const Color(0xFF111827)]
              : [const Color(0xFFF5F3FF), const Color(0xFFEDE9FE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Nút Play / Pause tròn nổi bật
              InkWell(
                onTap: _togglePlay,
                borderRadius: BorderRadius.circular(999),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: accent,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              // Thanh sóng âm trực quan theo tiến độ phát
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 36,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(_wavePattern.length, (i) {
                          final barRatio = i / _wavePattern.length;
                          final active = ready && barRatio <= ratio;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1.4),
                              child: FractionallySizedBox(
                                heightFactor: _wavePattern[i],
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: active
                                        ? accent
                                        : accent.withValues(
                                            alpha: isDark ? 0.34 : 0.28,
                                          ),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ready
                                ? '${_fmtMediaDuration(pos)} / ${_fmtMediaDuration(dur)}'
                                : (widget.item.formattedDuration.isNotEmpty
                                    ? 'Thời lượng ${widget.item.formattedDuration} · ${widget.item.upperExt}'
                                    : 'Bấm phát để nghe ngay · ${widget.item.upperExt}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.monoStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF5B21B6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: _cycleSpeed,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(
                                alpha: isDark ? 0.28 : 0.16,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_speed}x',
                              style: AppTheme.monoStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF5B21B6),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (ready) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                IconButton(
                  tooltip: 'Lùi 10 giây',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _seekDelta(-10),
                  icon: Icon(
                    Icons.replay_10_rounded,
                    size: 20,
                    color: isDark ? Colors.white70 : const Color(0xFF5B21B6),
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: accent,
                      inactiveTrackColor: accent.withValues(alpha: 0.24),
                      thumbColor: accent,
                      trackHeight: 3.2,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                    ),
                    child: Slider(
                      value: pos.inMilliseconds.clamp(0, maxMs).toDouble(),
                      min: 0,
                      max: maxMs.toDouble(),
                      onChanged: (v) =>
                          ctrl.seekTo(Duration(milliseconds: v.round())),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tới 10 giây',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _seekDelta(10),
                  icon: Icon(
                    Icons.forward_10_rounded,
                    size: 20,
                    color: isDark ? Colors.white70 : const Color(0xFF5B21B6),
                  ),
                ),
                IconButton(
                  tooltip: 'Mở trình phát lớn',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    ctrl.pause();
                    widget.onOpenFullscreen();
                  },
                  icon: Icon(
                    Icons.open_in_full_rounded,
                    size: 17,
                    color: isDark ? Colors.white70 : const Color(0xFF5B21B6),
                  ),
                ),
              ],
            ),
          ],

          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              _error!,
              style: const TextStyle(
                color: AppTheme.accentCoral,
                fontSize: 11.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Hiển thị **Nội dung Tài liệu / Tệp văn bản trực tiếp** trong dòng Feed
/// (tệp TXT/MD/JSON/CSV đọc nội dung ngay tại chỗ; PDF/Office/ZIP hiển thị khung trực quan mở 1 chạm).
class VaultInlineDocumentPreview extends StatefulWidget {
  const VaultInlineDocumentPreview({
    super.key,
    required this.item,
    required this.service,
    required this.onOpenViewer,
    required this.onShareOrOpen,
    required this.onNotify,
  });

  final VaultItemModel item;
  final VaultLocalService service;
  final VoidCallback onOpenViewer;
  final VoidCallback onShareOrOpen;
  final void Function(String message, {Color color}) onNotify;

  @override
  State<VaultInlineDocumentPreview> createState() =>
      _VaultInlineDocumentPreviewState();
}

class _VaultInlineDocumentPreviewState
    extends State<VaultInlineDocumentPreview> {
  Future<String?>? _textFuture;

  @override
  void initState() {
    super.initState();
    _initTextPreview();
  }

  @override
  void didUpdateWidget(covariant VaultInlineDocumentPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _initTextPreview();
    }
  }

  void _initTextPreview() {
    if (VaultFileTypeHelper.isTextPreviewable(widget.item.extension)) {
      _textFuture = widget.service.readItemTextPreview(widget.item);
    } else {
      _textFuture = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.item.kind.color;

    if (_textFuture != null) {
      return FutureBuilder<String?>(
        future: _textFuture,
        builder: (context, snap) {
          final text = snap.data;
          if (text != null && text.trim().isNotEmpty) {
            return InkWell(
              onTap: widget.onOpenViewer,
              child: Container(
                padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0F182A)
                      : const Color(0xFFF8FAFC),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? AppTheme.darkBorder
                          : AppTheme.lightBorder,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(widget.item.kind.icon, size: 16, color: accent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Xem trực tiếp (${widget.item.upperExt})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: text));
                            widget.onNotify(
                              'Đã sao chép nội dung tệp!',
                              color: AppTheme.accentEmerald,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.copy_rounded, size: 13.5, color: accent),
                                const SizedBox(width: 4),
                                Text(
                                  'Chép',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      text.trim(),
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.monoStyle(
                        fontSize: 12.2,
                        height: 1.5,
                        color: isDark
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return _buildBinaryBanner(isDark: isDark, accent: accent);
        },
      );
    }

    return _buildBinaryBanner(isDark: isDark, accent: accent);
  }

  Widget _buildBinaryBanner({required bool isDark, required Color accent}) {
    return InkWell(
      onTap: widget.onOpenViewer,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [
                    Color.lerp(const Color(0xFF131D30), accent, 0.24)!,
                    const Color(0xFF101827),
                  ]
                : [
                    Color.lerp(Colors.white, accent, 0.14)!,
                    const Color(0xFFF8FAFC),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: accent.withValues(alpha: isDark ? 0.24 : 0.16),
              child: Icon(widget.item.kind.icon, color: accent, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.originalFileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.item.kind.label} · ${widget.item.upperExt} · ${widget.item.formattedSize} gốc trên máy',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.2,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white60 : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              onPressed: widget.onShareOrOpen,
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 15),
              label: const Text(
                'Mở',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaOverlayPill extends StatelessWidget {
  const _MediaOverlayPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.monoStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
