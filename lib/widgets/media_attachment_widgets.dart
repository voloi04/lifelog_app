import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/permanent_note_model.dart';
import '../services/device_bridge_service.dart';
import 'note_video_player_dialog.dart';
import 'premium_ui.dart';

/// Giới hạn dung lượng tối đa mỗi tệp khi đồng bộ liên-tài-khoản qua Cloud Firestore (12 MB).
const int kMaxSharedMediaBytes = 12 * 1024 * 1024;

/// Xem ảnh toàn màn hình hỗ trợ zoom 2 ngón (`InteractiveViewer`) + nút Tải ảnh về máy.
void openFullScreenMediaImage(
  BuildContext context,
  Uint8List bytes, {
  String? title,
}) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.94),
    builder: (ctx) => Stack(
      children: [
        Center(
          child: InteractiveViewer(
            minScale: 0.8,
            maxScale: 5.0,
            child: Image.memory(bytes, fit: BoxFit.contain),
          ),
        ),
        Positioned(
          top: MediaQuery.of(ctx).padding.top + 10,
          left: 14,
          right: 14,
          child: Row(
            children: [
              if ((title ?? '').trim().isNotEmpty)
                Expanded(
                  child: Text(
                    title!.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                    ),
                  ),
                )
              else
                const Spacer(),
              Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Tải ảnh về máy',
                  onPressed: () async {
                    final saved =
                        await DeviceBridgeService.instance.saveMediaToDevice(
                      bytes: bytes,
                      baseName: title ?? 'LifeLog_image',
                      isVideoHint: false,
                    );
                    if (!ctx.mounted) return;
                    XpCelebrationOverlay.show(
                      ctx,
                      message: saved != null
                          ? 'Đã tải ảnh về Thư viện ($saved)'
                          : 'Không thể tải ảnh về máy.',
                      accent: saved != null
                          ? AppTheme.accentEmerald
                          : AppTheme.accentCoral,
                    );
                  },
                  icon: const Icon(Icons.download_rounded, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Bộ công cụ chọn Ảnh / Chụp ảnh / Video (tùy chọn) dùng chung cho:
/// - Thư gửi Tương lai
/// - Thư gửi Bạn bè
/// - Minh chứng Check-in Nhóm Thử thách Kỷ luật
/// - Thư gửi toàn bộ Admin
class MediaAttachmentPickerBar extends StatefulWidget {
  const MediaAttachmentPickerBar({
    super.key,
    required this.items,
    required this.stagedBytes,
    required this.onChanged,
    this.existingLoader,
    this.onRemoveExistingId,
    this.label = 'Đính kèm Ảnh / Video (tùy chọn)',
    this.maxItems = 5,
    this.maxBytesPerFile,
    this.idPrefix = 'att',
    this.accent = AppTheme.primaryDeep,
  });

  final List<NoteMediaAttachment> items;
  final Map<String, Uint8List> stagedBytes;
  final VoidCallback onChanged;
  final Future<Uint8List?> Function(String mediaId)? existingLoader;
  final ValueChanged<String>? onRemoveExistingId;
  final String label;
  final int maxItems;
  final int? maxBytesPerFile;
  final String idPrefix;
  final Color accent;

  @override
  State<MediaAttachmentPickerBar> createState() =>
      _MediaAttachmentPickerBarState();
}

class _MediaAttachmentPickerBarState extends State<MediaAttachmentPickerBar> {
  final ImagePicker _picker = ImagePicker();
  bool _picking = false;
  int _seq = 0;

  String _nextId(String kind) {
    _seq += 1;
    return '${widget.idPrefix}_${kind}_${DateTime.now().microsecondsSinceEpoch}_$_seq';
  }

  void _showLimitMessage(String msg) {
    if (!mounted) return;
    XpCelebrationOverlay.show(
      context,
      message: msg,
      accent: AppTheme.accentWarm,
    );
  }

  Future<void> _pickImages() async {
    if (_picking) return;
    if (widget.items.length >= widget.maxItems) {
      _showLimitMessage('Tối đa ${widget.maxItems} tệp đính kèm.');
      return;
    }
    setState(() => _picking = true);
    try {
      final files = await _picker.pickMultiImage();
      if (files.isEmpty) return;
      final remaining = widget.maxItems - widget.items.length;
      bool hadOversize = false;
      for (final file in files.take(remaining)) {
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty) continue;
        if (widget.maxBytesPerFile != null &&
            bytes.length > widget.maxBytesPerFile!) {
          hadOversize = true;
          continue;
        }
        final id = _nextId('img');
        widget.items.add(
          NoteMediaAttachment(id: id, type: 'image', fileName: file.name),
        );
        widget.stagedBytes[id] = bytes;
      }
      widget.onChanged();
      if (hadOversize && widget.maxBytesPerFile != null) {
        final mb = (widget.maxBytesPerFile! / (1024 * 1024)).round();
        _showLimitMessage('Một số tệp vượt quá ${mb}MB nên đã được bỏ qua.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _captureCamera() async {
    if (_picking) return;
    if (widget.items.length >= widget.maxItems) {
      _showLimitMessage('Tối đa ${widget.maxItems} tệp đính kèm.');
      return;
    }
    setState(() => _picking = true);
    try {
      final file = await _picker.pickImage(source: ImageSource.camera);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return;
      if (widget.maxBytesPerFile != null &&
          bytes.length > widget.maxBytesPerFile!) {
        final mb = (widget.maxBytesPerFile! / (1024 * 1024)).round();
        _showLimitMessage('Ảnh chụp vượt quá giới hạn ${mb}MB.');
        return;
      }
      final id = _nextId('cam');
      widget.items.add(
        NoteMediaAttachment(id: id, type: 'image', fileName: file.name),
      );
      widget.stagedBytes[id] = bytes;
      widget.onChanged();
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _pickVideo() async {
    if (_picking) return;
    if (widget.items.length >= widget.maxItems) {
      _showLimitMessage('Tối đa ${widget.maxItems} tệp đính kèm.');
      return;
    }
    setState(() => _picking = true);
    try {
      final file = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 2),
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return;
      if (widget.maxBytesPerFile != null &&
          bytes.length > widget.maxBytesPerFile!) {
        final mb = (widget.maxBytesPerFile! / (1024 * 1024)).round();
        _showLimitMessage(
          'Video vượt quá ${mb}MB. Hãy chọn video ngắn hơn nhé!',
        );
        return;
      }
      final id = _nextId('vid');
      widget.items.add(
        NoteMediaAttachment(id: id, type: 'video', fileName: file.name),
      );
      widget.stagedBytes[id] = bytes;
      widget.onChanged();
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSubtleSurface : AppTheme.lightSubtleSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.perm_media_outlined, size: 16, color: widget.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${widget.label} (${widget.items.length}/${widget.maxItems})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (_picking)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _PickerActionPill(
                icon: Icons.photo_library_outlined,
                label: 'Chọn ảnh',
                color: AppTheme.primaryDeep,
                onTap: _picking ? null : _pickImages,
              ),
              if (!kIsWeb)
                _PickerActionPill(
                  icon: Icons.camera_alt_outlined,
                  label: 'Chụp ảnh',
                  color: AppTheme.accentEmerald,
                  onTap: _picking ? null : _captureCamera,
                ),
              _PickerActionPill(
                icon: Icons.videocam_outlined,
                label: 'Video',
                color: AppTheme.accentPink,
                onTap: _picking ? null : _pickVideo,
              ),
            ],
          ),
          if (widget.items.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  final item = widget.items[i];
                  final staged = widget.stagedBytes[item.id];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 76,
                          height: 76,
                          child: item.isVideo
                              ? Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF1E293B),
                                        Color(0xFF0F172A),
                                      ],
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.play_circle_fill_rounded,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                      const SizedBox(height: 2),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: Text(
                                          item.fileName ?? 'Video',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : (staged != null
                                  ? Image.memory(staged, fit: BoxFit.cover)
                                  : _AsyncMediaThumb(
                                      mediaId: item.id,
                                      loader: widget.existingLoader,
                                    )),
                        ),
                      ),
                      Positioned(
                        top: 3,
                        right: 3,
                        child: GestureDetector(
                          onTap: () {
                            final removed = widget.items.removeAt(i);
                            if (widget.stagedBytes.containsKey(removed.id)) {
                              widget.stagedBytes.remove(removed.id);
                            } else {
                              widget.onRemoveExistingId?.call(removed.id);
                            }
                            widget.onChanged();
                          },
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Colors.black87,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Khối hiển thị Ảnh (bấm phóng to HD) & Video (bấm phát trực tiếp) đính kèm trong popup chi tiết.
class MediaAttachmentViewerSection extends StatelessWidget {
  const MediaAttachmentViewerSection({
    super.key,
    required this.mediaItems,
    required this.loader,
    this.titlePrefix = 'ĐÍNH KÈM',
    this.fallbackTitle,
  });

  final List<NoteMediaAttachment> mediaItems;
  final Future<Uint8List?> Function(String mediaId)? loader;
  final String titlePrefix;
  final String? fallbackTitle;

  Future<void> _playVideo(
    BuildContext context,
    NoteMediaAttachment video,
  ) async {
    final bytes = await loader?.call(video.id);
    if (!context.mounted) return;
    if (bytes == null || bytes.isEmpty) {
      XpCelebrationOverlay.show(
        context,
        message: 'Không tải được tệp video trên thiết bị này.',
        accent: AppTheme.accentCoral,
      );
      return;
    }
    await showNoteVideoPlayerDialog(
      context,
      mediaId: video.id,
      bytes: bytes,
      fileName: video.fileName,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (mediaItems.isEmpty) return const SizedBox.shrink();
    final images = mediaItems.where((m) => m.isImage).toList();
    final videos = mediaItems.where((m) => m.isVideo).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (images.isNotEmpty) ...[
          Text(
            'HÌNH ẢNH $titlePrefix (${images.length})',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: images.map((img) {
              final side = images.length == 1 ? 210.0 : 102.0;
              return _ClickableMediaPhotoTile(
                media: img,
                size: side,
                loader: loader,
                onOpenFull: (bytes) => openFullScreenMediaImage(
                  context,
                  bytes,
                  title: img.fileName ?? fallbackTitle,
                ),
              );
            }).toList(),
          ),
        ],
        if (videos.isNotEmpty) ...[
          if (images.isNotEmpty) const SizedBox(height: 12),
          Text(
            'VIDEO $titlePrefix (${videos.length})',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          for (final vid in videos) ...[
            InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () => _playVideo(context, vid),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppTheme.accentPink.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (vid.fileName ?? '').isNotEmpty
                                ? vid.fileName!
                                : 'Video đính kèm',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text(
                            'Chạm để mở trình phát video',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white70,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _PickerActionPill extends StatelessWidget {
  const _PickerActionPill({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color.withValues(alpha: 0.30)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AsyncMediaThumb extends StatefulWidget {
  const _AsyncMediaThumb({
    required this.mediaId,
    required this.loader,
  });

  final String mediaId;
  final Future<Uint8List?> Function(String mediaId)? loader;

  @override
  State<_AsyncMediaThumb> createState() => _AsyncMediaThumbState();
}

class _AsyncMediaThumbState extends State<_AsyncMediaThumb> {
  Future<Uint8List?>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader?.call(widget.mediaId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        final bytes = snap.data;
        if (bytes != null && bytes.isNotEmpty) {
          return Image.memory(bytes, fit: BoxFit.cover);
        }
        return Container(
          color: Colors.grey.withValues(alpha: 0.14),
          alignment: Alignment.center,
          child: snap.connectionState == ConnectionState.waiting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.broken_image_outlined, color: Colors.grey),
        );
      },
    );
  }
}

class _ClickableMediaPhotoTile extends StatefulWidget {
  const _ClickableMediaPhotoTile({
    required this.media,
    required this.size,
    required this.loader,
    required this.onOpenFull,
  });

  final NoteMediaAttachment media;
  final double size;
  final Future<Uint8List?> Function(String mediaId)? loader;
  final ValueChanged<Uint8List> onOpenFull;

  @override
  State<_ClickableMediaPhotoTile> createState() =>
      _ClickableMediaPhotoTileState();
}

class _ClickableMediaPhotoTileState extends State<_ClickableMediaPhotoTile> {
  Future<Uint8List?>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader?.call(widget.media.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        final bytes = snap.data;
        return GestureDetector(
          onTap: bytes != null && bytes.isNotEmpty
              ? () => widget.onOpenFull(bytes)
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: bytes != null && bytes.isNotEmpty
                  ? Image.memory(bytes, fit: BoxFit.cover)
                  : Container(
                      color: Colors.grey.withValues(alpha: 0.14),
                      alignment: Alignment.center,
                      child: snap.connectionState == ConnectionState.waiting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey,
                            ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
