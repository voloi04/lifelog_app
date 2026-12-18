import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/vault_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/sound_feedback_service.dart';
import '../../services/vault_local_service.dart';
import '../../widgets/note_video_controller_stub.dart'
    if (dart.library.io) '../../widgets/note_video_controller_io.dart'
    if (dart.library.js_interop) '../../widgets/note_video_controller_web.dart'
    as media_ctrl;

/// Mở trình xem / phát đa định dạng cho 1 tệp trong Kho Lưu Trữ Cá Nhân:
/// - **Video**: Phát trực tiếp từ bộ nhớ máy (không nén, không tải RAM), hỗ trợ tua, lặp, tắt tiếng, tốc độ `0.5x–2x`.
/// - **Ghi âm / Âm thanh**: Trình phát âm thanh tích hợp tua `-10s/+10s`, thanh tiến độ, lặp & tốc độ `0.75x–2x`.
/// - **Ảnh**: Xem toàn màn hình 100% gốc HD (`FilterQuality.high`), phóng to/thu nhỏ 5x, vuốt giữa các ảnh cùng mục.
/// - **Tài liệu / Mọi định dạng**: Đọc trực tiếp tệp văn bản (TXT/MD/JSON/CSV/Code) hoặc chia sẻ/mở bằng app ngoài & lưu ra Downloads.
Future<void> showVaultItemViewerDialog({
  required BuildContext context,
  required VaultLocalService service,
  required VaultItemModel item,
  required String folderPathLabel,
  List<VaultItemModel> siblingImages = const <VaultItemModel>[],
  required Future<void> Function(VaultItemModel current) onEdit,
  required Future<void> Function(VaultItemModel current) onMove,
  required Future<void> Function(VaultItemModel current) onToggleStar,
  required Future<void> Function(VaultItemModel current) onDelete,
  required void Function(String message, {Color color}) onNotify,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.92),
    builder: (ctx) => _VaultItemViewerDialog(
      service: service,
      initialItem: item,
      folderPathLabel: folderPathLabel,
      siblingImages: siblingImages,
      onEdit: onEdit,
      onMove: onMove,
      onToggleStar: onToggleStar,
      onDelete: onDelete,
      onNotify: onNotify,
    ),
  );
}

class _VaultItemViewerDialog extends StatefulWidget {
  const _VaultItemViewerDialog({
    required this.service,
    required this.initialItem,
    required this.folderPathLabel,
    required this.siblingImages,
    required this.onEdit,
    required this.onMove,
    required this.onToggleStar,
    required this.onDelete,
    required this.onNotify,
  });

  final VaultLocalService service;
  final VaultItemModel initialItem;
  final String folderPathLabel;
  final List<VaultItemModel> siblingImages;
  final Future<void> Function(VaultItemModel current) onEdit;
  final Future<void> Function(VaultItemModel current) onMove;
  final Future<void> Function(VaultItemModel current) onToggleStar;
  final Future<void> Function(VaultItemModel current) onDelete;
  final void Function(String message, {Color color}) onNotify;

  @override
  State<_VaultItemViewerDialog> createState() => _VaultItemViewerDialogState();
}

class _VaultItemViewerDialogState extends State<_VaultItemViewerDialog> {
  late VaultItemModel _item;
  VideoPlayerController? _controller;
  PageController? _imagePageCtrl;
  int _imagePageIndex = 0;
  final Map<String, Future<Uint8List?>> _imageBytesCache = {};
  String? _textPreview;
  bool _loading = true;
  String? _error;
  bool _muted = false;
  bool _looping = true;
  double _speed = 1.0;
  bool _busyExport = false;

  static const List<double> _speedOptions = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    if (_item.kind == VaultMediaKind.image && widget.siblingImages.isNotEmpty) {
      final idx = widget.siblingImages.indexWhere((e) => e.id == _item.id);
      _imagePageIndex = idx >= 0 ? idx : 0;
      _imagePageCtrl = PageController(initialPage: _imagePageIndex);
    }
    _initViewer();
  }

  Future<void> _initViewer() async {
    try {
      if (_item.kind == VaultMediaKind.video ||
          _item.kind == VaultMediaKind.audio) {
        final path = await widget.service.getItemFilePath(_item);
        Uint8List? fallbackBytes;
        if (path == null || path.isEmpty) {
          fallbackBytes = await widget.service.readItemBytes(_item);
        }
        final ctrl = await media_ctrl.createDirectMediaControllerImpl(
          filePath: path,
          bytes: fallbackBytes,
          fileName: _item.storedFileName.isNotEmpty
              ? _item.storedFileName
              : _item.originalFileName,
          mimeType: _item.mimeType,
        );
        if (ctrl == null) {
          if (mounted) {
            setState(() {
              _loading = false;
              _error = _item.kind == VaultMediaKind.audio
                  ? 'Không thể phát trực tiếp tệp âm thanh này — hãy bấm "Chia sẻ / Mở ngoài".'
                  : 'Thiết bị không hỗ trợ phát trực tiếp định dạng video này — hãy bấm "Chia sẻ / Mở ngoài".';
            });
          }
          return;
        }
        await ctrl.initialize();
        await ctrl.setLooping(_looping);
        await ctrl.play();
        ctrl.addListener(_onPlayerTick);
        if (mounted) {
          setState(() {
            _controller = ctrl;
            _loading = false;
          });
        } else {
          ctrl.dispose();
        }
        return;
      }

      if (_item.kind == VaultMediaKind.document &&
          VaultFileTypeHelper.isTextPreviewable(_item.extension)) {
        final txt = await widget.service.readItemTextPreview(_item);
        if (mounted) {
          setState(() {
            _textPreview = txt;
            _loading = false;
          });
        }
        return;
      }

      if (mounted) {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error =
              'Trình phát tích hợp không giải mã được định dạng .${_item.extension}. Bạn có thể bấm "Mở / Chia sẻ" để phát bằng ứng dụng khác trên máy.';
        });
      }
    }
  }

  void _onPlayerTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onPlayerTick);
    _controller?.dispose();
    _imagePageCtrl?.dispose();
    super.dispose();
  }

  Future<Uint8List?> _loadImageBytes(VaultItemModel img) {
    return _imageBytesCache.putIfAbsent(
      img.id,
      () => widget.service.readItemBytes(img),
    );
  }

  String _formatDuration(Duration d) {
    final totalSec = d.inSeconds.clamp(0, 999999);
    final hrs = totalSec ~/ 3600;
    final mins = (totalSec % 3600) ~/ 60;
    final secs = totalSec % 60;
    if (hrs > 0) {
      return '$hrs:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _cycleSpeed() async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final idx = _speedOptions.indexOf(_speed);
    final next = _speedOptions[(idx + 1) % _speedOptions.length];
    try {
      await ctrl.setPlaybackSpeed(next);
      if (mounted) setState(() => _speed = next);
    } catch (_) {}
  }

  Future<void> _seekBy(Duration delta) async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final dur = ctrl.value.duration;
    final target = ctrl.value.position + delta;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > dur ? dur : target);
    await ctrl.seekTo(clamped);
  }

  Future<void> _exportToDevice() async {
    if (_busyExport) return;
    setState(() => _busyExport = true);
    try {
      final path = await widget.service.getItemFilePath(_item);
      String? saved;
      if (_item.kind == VaultMediaKind.image ||
          _item.kind == VaultMediaKind.video) {
        if (path != null && path.isNotEmpty) {
          saved = await DeviceBridgeService.instance.saveMediaFromPathToDevice(
            sourcePath: path,
            fileName: _item.originalFileName,
            mimeType: _item.mimeType,
            isVideo: _item.kind == VaultMediaKind.video,
          );
        } else {
          final bytes = await widget.service.readItemBytes(_item);
          if (bytes != null && bytes.isNotEmpty) {
            saved = await DeviceBridgeService.instance.saveMediaToDevice(
              bytes: bytes,
              baseName: _item.originalFileName,
              isVideoHint: _item.kind == VaultMediaKind.video,
            );
          }
        }
      } else {
        if (path != null && path.isNotEmpty) {
          saved = await DeviceBridgeService.instance
              .saveFileFromPathToDownloads(
            sourcePath: path,
            fileName: _item.originalFileName,
            mimeType: _item.mimeType,
          );
        } else {
          final bytes = await widget.service.readItemBytes(_item);
          if (bytes != null && bytes.isNotEmpty) {
            saved = await DeviceBridgeService.instance.saveFileToDownloads(
              bytes: bytes,
              fileName: _item.originalFileName,
              mimeType: _item.mimeType,
            );
          }
        }
      }
      if (saved != null && saved.isNotEmpty) {
        SoundFeedbackService.instance.playTing();
        widget.onNotify(
          'Đã lưu tệp gốc vào $saved',
          color: AppTheme.accentEmerald,
        );
      } else {
        await _shareFile();
      }
    } finally {
      if (mounted) setState(() => _busyExport = false);
    }
  }

  Future<void> _shareFile() async {
    final path = await widget.service.getItemFilePath(_item);
    Uint8List? bytes;
    if (path == null || path.isEmpty) {
      bytes = await widget.service.readItemBytes(_item);
    }
    final ok = await DeviceBridgeService.instance.shareOrOpenLocalFile(
      filePath: path,
      bytes: bytes,
      fileName: _item.originalFileName,
      mimeType: _item.mimeType,
    );
    if (!ok) {
      widget.onNotify(
        'Không thể mở trình chia sẻ trên thiết bị này.',
        color: AppTheme.accentWarm,
      );
    }
  }

  void _syncItemFromCatalog() {
    for (final latest in widget.service.snapshot.items) {
      if (latest.id == _item.id) {
        if (mounted) setState(() => _item = latest);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _item.kind.color;
    final ctrl = _controller;
    final isPlaying = ctrl?.value.isPlaying ?? false;
    final position = ctrl?.value.position ?? Duration.zero;
    final duration = ctrl?.value.duration ?? Duration.zero;
    final createdLabel =
        '${AppDateUtils.formatVn(AppDateUtils.toIsoDate(_item.createdAt))} · ${_item.createdAt.hour.toString().padLeft(2, '0')}:${_item.createdAt.minute.toString().padLeft(2, '0')}';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 680,
          maxHeight: MediaQuery.of(context).size.height * 0.90,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0B1220),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(_item.kind.icon, color: accent, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${widget.folderPathLabel} · ${_item.upperExt} · ${_item.formattedSize}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _item.isStarred ? 'Bỏ đánh sao' : 'Đánh dấu sao',
                    onPressed: () async {
                      await widget.onToggleStar(_item);
                      _syncItemFromCatalog();
                    },
                    icon: Icon(
                      _item.isStarred
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: _item.isStarred
                          ? const Color(0xFFFACC15)
                          : Colors.white70,
                      size: 22,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Main content area
            Flexible(
              child: _buildMainViewerContent(
                accent: accent,
                ctrl: ctrl,
                isPlaying: isPlaying,
                position: position,
                duration: duration,
              ),
            ),

            // Note + metadata + action bar
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(26),
                ),
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_item.note != null && _item.note!.trim().isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SelectableText(
                        _item.note!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Icon(
                        Icons.sd_storage_rounded,
                        size: 13.5,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${_item.originalFileName} · $createdLabel · Gốc HD trên máy',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.55),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      _viewerActionPill(
                        icon: Icons.download_rounded,
                        label: _busyExport
                            ? 'Đang lưu...'
                            : (_item.kind == VaultMediaKind.image ||
                                    _item.kind == VaultMediaKind.video)
                                ? 'Lưu Thư viện'
                                : 'Lưu Downloads',
                        color: AppTheme.accentEmerald,
                        onTap: _busyExport ? null : _exportToDevice,
                      ),
                      _viewerActionPill(
                        icon: Icons.share_rounded,
                        label: 'Mở / Chia sẻ',
                        color: AppTheme.aquaSplashDeep,
                        onTap: _shareFile,
                      ),
                      _viewerActionPill(
                        icon: Icons.edit_rounded,
                        label: 'Sửa',
                        color: const Color(0xFFF59E0B),
                        onTap: () async {
                          await widget.onEdit(_item);
                          _syncItemFromCatalog();
                        },
                      ),
                      _viewerActionPill(
                        icon: Icons.drive_file_move_rounded,
                        label: 'Chuyển mục',
                        color: const Color(0xFF6366F1),
                        onTap: () async {
                          await widget.onMove(_item);
                          _syncItemFromCatalog();
                        },
                      ),
                      _viewerActionPill(
                        icon: Icons.delete_outline_rounded,
                        label: 'Xóa',
                        color: AppTheme.accentCoral,
                        onTap: () async {
                          _controller?.pause();
                          final nav = Navigator.of(context);
                          await widget.onDelete(_item);
                          final stillExists = widget.service.snapshot.items
                              .any((e) => e.id == _item.id);
                          if (!stillExists && mounted) {
                            nav.pop();
                          }
                        },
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

  Widget _buildMainViewerContent({
    required Color accent,
    required VideoPlayerController? ctrl,
    required bool isPlaying,
    required Duration position,
    required Duration duration,
  }) {
    // 1. IMAGE VIEWER (fullscreen lossless HD pinch-to-zoom + swipe sibling images)
    if (_item.kind == VaultMediaKind.image) {
      final images = widget.siblingImages.isNotEmpty
          ? widget.siblingImages
          : <VaultItemModel>[_item];
      return Container(
        color: Colors.black,
        constraints: const BoxConstraints(minHeight: 240),
        child: Stack(
          alignment: Alignment.center,
          children: [
            PageView.builder(
              controller: _imagePageCtrl,
              itemCount: images.length,
              onPageChanged: (idx) {
                setState(() {
                  _imagePageIndex = idx;
                  _item = images[idx];
                });
              },
              itemBuilder: (ctx, idx) {
                final img = images[idx];
                return FutureBuilder<Uint8List?>(
                  future: _loadImageBytes(img),
                  builder: (_, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.aquaSplash,
                        ),
                      );
                    }
                    final bytes = snap.data;
                    if (bytes == null || bytes.isEmpty) {
                      return const Center(
                        child: Text(
                          'Không đọc được tệp ảnh gốc trên thiết bị.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      );
                    }
                    return InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 5.0,
                      child: Center(
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            if (images.length > 1)
              Positioned(
                top: 10,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.60),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${_imagePageIndex + 1} / ${images.length}',
                    style: AppTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    // 2. VIDEO PLAYER (lossless direct local file playback)
    if (_item.kind == VaultMediaKind.video) {
      final aspect = (ctrl != null && ctrl.value.aspectRatio > 0)
          ? ctrl.value.aspectRatio
          : 16 / 9;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Container(
              color: Colors.black,
              alignment: Alignment.center,
              constraints: const BoxConstraints(minHeight: 200),
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(48),
                      child: CircularProgressIndicator(
                        color: AppTheme.aquaSplash,
                      ),
                    )
                  : _error != null
                      ? _buildErrorBox(_error!)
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
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.56),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 36,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
            ),
          ),
          if (ctrl != null && _error == null)
            _buildMediaControlsBar(
              ctrl: ctrl,
              isPlaying: isPlaying,
              position: position,
              duration: duration,
              accent: accent,
            ),
        ],
      );
    }

    // 3. AUDIO / VOICE MEMO PLAYER
    if (_item.kind == VaultMediaKind.audio) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF162033),
                border: Border.all(
                  color: isPlaying
                      ? AppTheme.aquaSplash
                      : Colors.white.withValues(alpha: 0.22),
                  width: isPlaying ? 2.4 : 1.4,
                ),
              ),
              child: Icon(
                isPlaying
                    ? Icons.graphic_eq_rounded
                    : Icons.headphones_rounded,
                color: isPlaying ? AppTheme.aquaSplash : Colors.white,
                size: 46,
              ),
            ),
            const SizedBox(height: 14),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: AppTheme.aquaSplash),
              )
            else if (_error != null)
              _buildErrorBox(_error!)
            else if (ctrl != null)
              _buildMediaControlsBar(
                ctrl: ctrl,
                isPlaying: isPlaying,
                position: position,
                duration: duration,
                accent: accent,
                showSkip10s: true,
              ),
          ],
        ),
      );
    }

    // 4. TEXT PREVIEWABLE DOCUMENT (TXT, MD, JSON, CSV, Code)
    if (_textPreview != null) {
      return Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF111B2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Xem nhanh nội dung (${_item.upperExt})',
                  style: TextStyle(
                    color: accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _textPreview!));
                    widget.onNotify(
                      'Đã sao chép nội dung tệp!',
                      color: AppTheme.accentEmerald,
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 15),
                  label: const Text(
                    'Chép',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white12, height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  _textPreview!,
                  style: AppTheme.monoStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.90),
                    height: 1.48,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 5. ANY OTHER BINARY FORMAT (PDF, DOCX, XLSX, ZIP, APK, etc.)
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_item.kind.icon, color: accent, size: 32),
                const SizedBox(height: 3),
                Text(
                  _item.upperExt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.monoStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _item.originalFileName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Đang lưu nguyên bản trên bộ nhớ máy (${_item.formattedSize}). Bấm "Mở / Chia sẻ" để mở bằng ứng dụng đọc tệp trên điện thoại hoặc "Lưu Downloads" để xuất ra thư mục Tải xuống.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBox(String message) {
    return Padding(
      padding: const EdgeInsets.all(24),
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
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaControlsBar({
    required VideoPlayerController ctrl,
    required bool isPlaying,
    required Duration position,
    required Duration duration,
    required Color accent,
    bool showSkip10s = false,
  }) {
    final maxMs = duration.inMilliseconds > 0 ? duration.inMilliseconds : 1;
    final posMs = position.inMilliseconds.clamp(0, maxMs);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.white,
              trackHeight: 3.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.5),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 13),
            ),
            child: Slider(
              value: posMs.toDouble(),
              min: 0,
              max: maxMs.toDouble(),
              onChanged: (v) {
                ctrl.seekTo(Duration(milliseconds: v.round()));
              },
            ),
          ),
          Row(
            children: [
              if (showSkip10s)
                IconButton(
                  tooltip: 'Tua lùi 10 giây',
                  onPressed: () => _seekBy(const Duration(seconds: -10)),
                  icon: const Icon(
                    Icons.replay_10_rounded,
                    color: Colors.white70,
                    size: 24,
                  ),
                ),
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
                  size: 34,
                ),
              ),
              if (showSkip10s)
                IconButton(
                  tooltip: 'Tua tới 10 giây',
                  onPressed: () => _seekBy(const Duration(seconds: 10)),
                  icon: const Icon(
                    Icons.forward_10_rounded,
                    color: Colors.white70,
                    size: 24,
                  ),
                ),
              Text(
                '${_formatDuration(position)} / ${_formatDuration(duration)}',
                style: AppTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _cycleSpeed,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_speed}x',
                    style: AppTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: _looping ? 'Đang lặp lại' : 'Tắt lặp lại',
                onPressed: () {
                  _looping = !_looping;
                  ctrl.setLooping(_looping);
                  setState(() {});
                },
                icon: Icon(
                  Icons.repeat_rounded,
                  color: _looping ? accent : Colors.white38,
                  size: 20,
                ),
              ),
              IconButton(
                tooltip: _muted ? 'Bật tiếng' : 'Tắt tiếng',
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
                  size: 21,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _viewerActionPill({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.42)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hộp thoại **Ghi âm trực tiếp** (AAC 192kbps `.m4a` lưu thẳng vào bộ nhớ máy trong mục đang chọn).
Future<VaultItemModel?> showVaultVoiceRecorderSheet({
  required BuildContext context,
  required VaultLocalService service,
  required String? targetFolderId,
  required String targetFolderLabel,
}) {
  return showModalBottomSheet<VaultItemModel?>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _VaultVoiceRecorderSheet(
      service: service,
      targetFolderId: targetFolderId,
      targetFolderLabel: targetFolderLabel,
    ),
  );
}

class _VaultVoiceRecorderSheet extends StatefulWidget {
  const _VaultVoiceRecorderSheet({
    required this.service,
    required this.targetFolderId,
    required this.targetFolderLabel,
  });

  final VaultLocalService service;
  final String? targetFolderId;
  final String targetFolderLabel;

  @override
  State<_VaultVoiceRecorderSheet> createState() =>
      _VaultVoiceRecorderSheetState();
}

class _VaultVoiceRecorderSheetState extends State<_VaultVoiceRecorderSheet> {
  final _titleCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _recording = false;
  bool _saving = false;
  String? _error;
  String? _pendingItemId;
  String? _pendingStoredFileName;
  int _elapsedSec = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _titleCtrl.text =
        'Ghi âm ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_recording) {
      DeviceBridgeService.instance.cancelAudioRecording();
    }
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    setState(() => _error = null);
    final target = await widget.service.prepareVoiceRecordingTarget();
    if (target.filePath == null || target.filePath!.isEmpty) {
      setState(() {
        _error =
            'Ghi âm trực tiếp hỗ trợ trên điện thoại Android. Trên Web bạn có thể chọn "Chọn tệp ghi âm / âm thanh" để tải tệp có sẵn.';
      });
      return;
    }
    final res =
        await DeviceBridgeService.instance.startAudioRecording(target.filePath!);
    if (!mounted) return;
    if (!res.started) {
      setState(() {
        _error = res.error ?? 'Không thể bắt đầu ghi âm (vui lòng cấp quyền Micro).';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    _pendingItemId = target.itemId;
    _pendingStoredFileName = target.storedFileName;
    _elapsedSec = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSec += 1);
    });
    setState(() => _recording = true);
  }

  Future<void> _stopAndSave() async {
    if (!_recording || _saving) return;
    setState(() => _saving = true);
    _timer?.cancel();
    final stopRes = await DeviceBridgeService.instance.stopAudioRecording();
    _recording = false;
    if (!mounted) return;
    if (stopRes.sizeBytes <= 0 ||
        _pendingItemId == null ||
        _pendingStoredFileName == null) {
      setState(() {
        _saving = false;
        _error = 'Bản ghi quá ngắn hoặc trống, vui lòng thử ghi âm lại.';
      });
      return;
    }
    final item = await widget.service.registerRecordedAudio(
      itemId: _pendingItemId!,
      storedFileName: _pendingStoredFileName!,
      sizeBytes: stopRes.sizeBytes,
      durationMs: stopRes.durationMs > 0
          ? stopRes.durationMs
          : _elapsedSec * 1000,
      folderId: widget.targetFolderId,
      title: _titleCtrl.text,
      note: _noteCtrl.text,
    );
    SoundFeedbackService.instance.playTing();
    if (!mounted) return;
    Navigator.pop(context, item);
  }

  Future<void> _cancelRecording() async {
    _timer?.cancel();
    if (_recording) {
      await DeviceBridgeService.instance.cancelAudioRecording();
      _recording = false;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final mins = (_elapsedSec ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSec % 60).toString().padLeft(2, '0');

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor:
                        const Color(0xFF8B5CF6).withValues(alpha: 0.16),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: Color(0xFF8B5CF6),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ghi âm trực tiếp (AAC 192kbps)',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Lưu vào: ${widget.targetFolderLabel} · 100% trên máy',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _cancelRecording,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Bộ đếm thời gian & nút Micro
              Container(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: (_recording
                          ? AppTheme.accentCoral
                          : const Color(0xFF8B5CF6))
                      .withValues(alpha: isDark ? 0.14 : 0.08),
                  border: Border.all(
                    color: (_recording
                            ? AppTheme.accentCoral
                            : const Color(0xFF8B5CF6))
                        .withValues(alpha: 0.34),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _recording
                              ? Icons.fiber_manual_record_rounded
                              : Icons.graphic_eq_rounded,
                          color: _recording
                              ? AppTheme.accentCoral
                              : const Color(0xFF8B5CF6),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _recording
                              ? 'Đang thu âm sắc nét...'
                              : 'Sẵn sàng ghi âm',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: _recording
                                ? AppTheme.accentCoral
                                : const Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$mins:$secs',
                      style: AppTheme.monoStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: _recording
                            ? AppTheme.accentCoral
                            : (isDark ? Colors.white : const Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!_recording)
                      FilledButton.icon(
                        onPressed: _saving ? null : _startRecording,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF8B5CF6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.mic_rounded, size: 20),
                        label: const Text(
                          'Bắt đầu ghi âm',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _saving ? null : _cancelRecording,
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                            label: const Text('Hủy'),
                          ),
                          const SizedBox(width: 10),
                          FilledButton.icon(
                            onPressed: _saving ? null : _stopAndSave,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accentCoral,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.stop_circle_rounded, size: 19),
                            label: Text(
                              _saving ? 'Đang lưu...' : 'Dừng & Lưu vào Kho',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCoral.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.accentCoral,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Tên bản ghi âm',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteCtrl,
                maxLength: 500,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú (tùy chọn)',
                  hintText: 'VD: Ý tưởng mới, đoạn thoại hài, mẹo vặt...',
                  counterText: '',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
