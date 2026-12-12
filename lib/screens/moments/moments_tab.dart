import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/moment_model.dart';
import '../../models/permanent_note_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/moment_photo_cache.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/note_video_player_dialog.dart';
import '../../widgets/premium_ui.dart';

enum _MomentViewMode { feed, grid }

/// Tab 5 (ngay trước trang Lịch): **Khoảnh khắc** — Nhật ký ảnh & video cá nhân kiểu Instagram
/// (không có avatar, nút thích hay chia sẻ).
/// - Hỗ trợ đăng tự do nhiều ảnh, chỉ video hoặc kết hợp cả ảnh + video (tối đa 10 tệp/khoảnh khắc).
/// - Hiển thị mục bìa đầu tiên và kéo ngang để xem toàn bộ ảnh/video tiếp theo.
/// - Bộ lọc sắp xếp: Mới nhất (mặc định lên đầu) / Cũ nhất.
/// - Bộ lọc hiển thị: Bình thường (lướt dọc từng khoảnh khắc) / Lưới ô ngang (3 / 4 / 5 ô).
class MomentsTab extends StatefulWidget {
  const MomentsTab({
    super.key,
    required this.moments,
    required this.loadPhotoBytes,
    required this.onCreateMoment,
    required this.onUpdateMoment,
    required this.onDeleteMoment,
  });

  final List<MomentModel> moments;
  final Future<Uint8List?> Function(String photoId) loadPhotoBytes;
  final Future<void> Function({
    List<Uint8List> photoBytesList,
    List<({Uint8List bytes, String type, String? fileName})> mediaDrafts,
    required String caption,
    required String momentDate,
    required String momentTime,
  }) onCreateMoment;
  final Future<void> Function({
    required String momentId,
    required String caption,
    required String momentDate,
    required String momentTime,
  }) onUpdateMoment;
  final Future<void> Function(MomentModel moment) onDeleteMoment;

  @override
  State<MomentsTab> createState() => _MomentsTabState();
}

class _MomentsTabState extends State<MomentsTab> {
  static const int _maxMediaPerMoment = 10;

  bool _newestFirst = true; // Mặc định khoảnh khắc mới trên đầu
  _MomentViewMode _viewMode = _MomentViewMode.feed;
  int? _preferredGridColumns; // null => tự chọn 5 cột (4 cột nếu màn quá hẹp <360dp)
  int? _selectedYear; // null => hiển thị tất cả các năm
  bool _showSearch = false;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  int _resolveGridColumns(double screenWidth) {
    if (_preferredGridColumns != null) return _preferredGridColumns!;
    return screenWidth < 360 ? 4 : 5;
  }

  Future<void> _playMomentVideo(NoteMediaAttachment item) async {
    final bytes = await widget.loadPhotoBytes(item.id);
    if (!mounted) return;
    if (bytes == null || bytes.isEmpty) {
      XpCelebrationOverlay.show(
        context,
        message: 'Không tìm thấy tệp video này trên thiết bị.',
        accent: AppTheme.accentCoral,
      );
      return;
    }
    await showNoteVideoPlayerDialog(
      context,
      mediaId: item.id,
      bytes: bytes,
      fileName: item.fileName ?? 'Video khoảnh khắc',
    );
  }

  Future<void> _confirmDeleteMoment(MomentModel moment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Xóa khoảnh khắc này?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Toàn bộ ${moment.mediaSummaryLabel} và nội dung của khoảnh khắc ngày ${AppDateUtils.formatVn(moment.momentDate)} sẽ bị xóa vĩnh viễn.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCoral),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.onDeleteMoment(moment);
    }
  }

  /// Trình đăng Khoảnh khắc mới: tự do chọn nhiều ảnh, chụp ảnh, chọn video hoặc quay video
  void _openCreateMomentSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final picker = ImagePicker();
    final captionCtrl = TextEditingController();
    final pickedMedia = <({Uint8List bytes, String type, String? fileName})>[];
    String momentDate = AppDateUtils.todayIso();
    String momentTime = AppDateUtils.nowTimeHm();
    String? errorMsg;
    bool picking = false;
    bool saving = false;

    String buildPickedSummary() {
      final imgs = pickedMedia.where((m) => m.type != 'video').length;
      final vids = pickedMedia.where((m) => m.type == 'video').length;
      if (imgs > 0 && vids > 0) return '$imgs ảnh · $vids video';
      if (vids > 0) return '$vids video';
      return '$imgs ảnh';
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;

          Future<void> pickPhotosFromGallery() async {
            if (picking || saving) return;
            final remaining = _maxMediaPerMoment - pickedMedia.length;
            if (remaining <= 0) {
              setModalState(
                () => errorMsg =
                    'Mỗi khoảnh khắc lưu tối đa $_maxMediaPerMoment tệp ảnh/video.',
              );
              return;
            }
            setModalState(() {
              picking = true;
              errorMsg = null;
            });
            try {
              final files = await picker.pickMultiImage(limit: remaining);
              if (files.isNotEmpty) {
                for (final f in files.take(remaining)) {
                  final bytes = await f.readAsBytes();
                  if (bytes.isNotEmpty) {
                    pickedMedia.add((
                      bytes: bytes,
                      type: 'image',
                      fileName: f.name,
                    ));
                  }
                }
              }
            } catch (_) {
              errorMsg = 'Không thể mở thư viện ảnh. Vui lòng thử lại.';
            } finally {
              if (ctx.mounted) {
                setModalState(() => picking = false);
              }
            }
          }

          Future<void> takePhoto() async {
            if (picking || saving) return;
            if (pickedMedia.length >= _maxMediaPerMoment) {
              setModalState(
                () => errorMsg =
                    'Mỗi khoảnh khắc lưu tối đa $_maxMediaPerMoment tệp ảnh/video.',
              );
              return;
            }
            setModalState(() {
              picking = true;
              errorMsg = null;
            });
            try {
              final file = await picker.pickImage(source: ImageSource.camera);
              if (file != null) {
                final bytes = await file.readAsBytes();
                if (bytes.isNotEmpty) {
                  pickedMedia.add((
                    bytes: bytes,
                    type: 'image',
                    fileName: file.name,
                  ));
                }
              }
            } catch (_) {
              errorMsg = 'Không thể mở máy ảnh trên thiết bị này.';
            } finally {
              if (ctx.mounted) {
                setModalState(() => picking = false);
              }
            }
          }

          Future<void> pickVideo({required ImageSource source}) async {
            if (picking || saving) return;
            if (pickedMedia.length >= _maxMediaPerMoment) {
              setModalState(
                () => errorMsg =
                    'Mỗi khoảnh khắc lưu tối đa $_maxMediaPerMoment tệp ảnh/video.',
              );
              return;
            }
            setModalState(() {
              picking = true;
              errorMsg = null;
            });
            try {
              final file = await picker.pickVideo(
                source: source,
                maxDuration: const Duration(minutes: 5),
              );
              if (file != null) {
                final bytes = await file.readAsBytes();
                if (bytes.isNotEmpty) {
                  pickedMedia.add((
                    bytes: bytes,
                    type: 'video',
                    fileName: file.name,
                  ));
                }
              }
            } catch (_) {
              errorMsg = source == ImageSource.camera
                  ? 'Không thể mở máy quay trên thiết bị này.'
                  : 'Không thể mở thư viện video. Vui lòng thử lại.';
            } finally {
              if (ctx.mounted) {
                setModalState(() => picking = false);
              }
            }
          }

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.92,
              ),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: AppTheme.pinkGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.perm_media_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Lưu khoảnh khắc mới',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Tự do ảnh & video (tối đa $_maxMediaPerMoment tệp) · mục đầu làm bìa',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    // unslop-anything-ignore unvirtualized-list (form đăng khoảnh khắc tối đa 10 tệp)
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Các nút chọn tự do Ảnh & Video (thư viện / máy ảnh / máy quay)
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: picking || saving
                                    ? null
                                    : pickPhotosFromGallery,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.accentPink,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.photo_library_rounded,
                                  size: 17,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  picking ? 'Đang mở...' : 'Chọn ảnh',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: picking || saving
                                    ? null
                                    : () =>
                                        pickVideo(source: ImageSource.gallery),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.accentLavender,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.video_library_rounded,
                                  size: 17,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Chọn video',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              if (!kIsWeb) ...[
                                OutlinedButton.icon(
                                  onPressed:
                                      picking || saving ? null : takePhoto,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 17,
                                  ),
                                  label: const Text(
                                    'Chụp ảnh',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: picking || saving
                                      ? null
                                      : () =>
                                          pickVideo(source: ImageSource.camera),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.videocam_outlined,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Quay video',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Dải xem trước ảnh & video đã chọn (chạm vào mục bất kỳ để đặt làm bìa)
                          if (pickedMedia.isEmpty)
                            Container(
                              height: 112,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.darkSubtleSurface
                                    : AppTheme.lightSubtleSurface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isDark
                                      ? AppTheme.darkBorder
                                      : AppTheme.lightBorder,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.perm_media_outlined,
                                    size: 28,
                                    color: AppTheme.accentPink
                                        .withValues(alpha: 0.65),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Chưa có ảnh hoặc video nào. Bạn có thể chọn chỉ ảnh, chỉ video hoặc kết hợp cả hai!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Đã chọn ${pickedMedia.length}/$_maxMediaPerMoment (${buildPickedSummary()})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? Colors.grey.shade300
                                        : Colors.grey.shade700,
                                  ),
                                ),
                                if (pickedMedia.length > 1)
                                  Text(
                                    'Chạm để đặt bìa',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 98,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: pickedMedia.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (ctx, i) {
                                  final item = pickedMedia[i];
                                  final isVid = item.type == 'video';
                                  return GestureDetector(
                                    onTap: i == 0
                                        ? null
                                        : () {
                                            setModalState(() {
                                              final chosen =
                                                  pickedMedia.removeAt(i);
                                              pickedMedia.insert(0, chosen);
                                            });
                                          },
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          child: isVid
                                              ? Container(
                                                  width: 98,
                                                  height: 98,
                                                  decoration:
                                                      const BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topLeft,
                                                      end:
                                                          Alignment.bottomRight,
                                                      colors: [
                                                        Color(0xFF1E293B),
                                                        Color(0xFF0F172A),
                                                      ],
                                                    ),
                                                  ),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      const Icon(
                                                        Icons
                                                            .play_circle_fill_rounded,
                                                        size: 32,
                                                        color: Colors.white,
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 6,
                                                        ),
                                                        child: Text(
                                                          item.fileName ??
                                                              'Video',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 9.5,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color:
                                                                Colors.white70,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : Image.memory(
                                                  item.bytes,
                                                  width: 98,
                                                  height: 98,
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                        if (i == 0)
                                          Positioned(
                                            left: 5,
                                            bottom: 5,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.accentPink
                                                    .withValues(alpha: 0.92),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                'Bìa',
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (isVid && i > 0)
                                          Positioned(
                                            left: 5,
                                            bottom: 5,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 5,
                                                vertical: 1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.accentLavender
                                                    .withValues(alpha: 0.9),
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: const Text(
                                                'VIDEO',
                                                style: TextStyle(
                                                  fontSize: 8.5,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        Positioned(
                                          right: 4,
                                          top: 4,
                                          child: GestureDetector(
                                            onTap: () => setModalState(
                                              () => pickedMedia.removeAt(i),
                                            ),
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withValues(alpha: 0.65),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.close_rounded,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),

                          // Ngày & Giờ của khoảnh khắc (có thể chọn cả ngày xưa để lưu kỷ niệm cũ)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final picked = await showCuteDatePicker(
                                      context: ctx,
                                      initialDate:
                                          AppDateUtils.parseIsoDate(momentDate),
                                      firstDate: DateTime(1950),
                                      lastDate: DateTime(2100),
                                      helpText: 'Ngày chụp / lưu khoảnh khắc',
                                    );
                                    if (picked != null) {
                                      setModalState(
                                        () => momentDate =
                                            AppDateUtils.toIsoDate(picked),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 15,
                                  ),
                                  label: Text(
                                    AppDateUtils.formatVn(momentDate),
                                    style: AppTheme.monoStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final parts = momentTime.split(':');
                                    final initTime = TimeOfDay(
                                      hour: int.tryParse(
                                              parts.firstOrNull ?? '') ??
                                          DateTime.now().hour,
                                      minute: int.tryParse(
                                              parts.length > 1
                                                  ? parts[1]
                                                  : '') ??
                                          DateTime.now().minute,
                                    );
                                    final picked = await showCuteTimePicker(
                                      context: ctx,
                                      initialTime: initTime,
                                      helpText: 'Giờ chụp / lưu khoảnh khắc',
                                    );
                                    if (picked != null) {
                                      final hh = picked.hour
                                          .toString()
                                          .padLeft(2, '0');
                                      final mm = picked.minute
                                          .toString()
                                          .padLeft(2, '0');
                                      setModalState(
                                        () => momentTime = '$hh:$mm',
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.access_time_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    momentTime,
                                    style: AppTheme.monoStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Nội dung câu chuyện kèm ảnh
                          TextField(
                            controller: captionCtrl,
                            maxLength: 2000,
                            minLines: 2,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              labelText: 'Câu chuyện của khoảnh khắc (tùy chọn)',
                              hintText:
                                  'Ghi lại cảm xúc, địa điểm hoặc điều bạn muốn nhớ khi xem lại sau này...',
                              alignLabelWithHint: true,
                            ),
                          ),

                          if (errorMsg != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              errorMsg!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accentCoral,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),

                          FilledButton.icon(
                            onPressed: saving || pickedMedia.isEmpty
                                ? null
                                : () async {
                                    setModalState(() {
                                      saving = true;
                                      errorMsg = null;
                                    });
                                    HapticFeedback.mediumImpact();
                                    try {
                                      final drafts = List<
                                          ({
                                            Uint8List bytes,
                                            String type,
                                            String? fileName,
                                          })>.from(pickedMedia);
                                      await widget.onCreateMoment(
                                        photoBytesList: drafts
                                            .where((d) => d.type != 'video')
                                            .map((d) => d.bytes)
                                            .toList(),
                                        mediaDrafts: drafts,
                                        caption: captionCtrl.text.trim(),
                                        momentDate: momentDate,
                                        momentTime: momentTime,
                                      );
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    } catch (e) {
                                      if (ctx.mounted) {
                                        setModalState(() {
                                          errorMsg = e
                                              .toString()
                                              .replaceFirst('Exception: ', '');
                                        });
                                      }
                                    } finally {
                                      if (ctx.mounted) {
                                        setModalState(() => saving = false);
                                      }
                                    }
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accentPink,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: saving
                                ? const SizedBox(
                                    width: 17,
                                    height: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                  ),
                            label: Text(
                              saving
                                  ? 'Đang lưu khoảnh khắc...'
                                  : 'Lưu khoảnh khắc (${buildPickedSummary()})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Chỉnh sửa nội dung, ngày & giờ của 1 khoảnh khắc đã lưu
  void _openEditMomentSheet(MomentModel moment) {
    FocusManager.instance.primaryFocus?.unfocus();
    final captionCtrl = TextEditingController(text: moment.caption);
    String momentDate = moment.momentDate;
    String momentTime = moment.momentTime;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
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
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: AppTheme.pinkGradient,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Chỉnh sửa khoảnh khắc',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showCuteDatePicker(
                              context: ctx,
                              initialDate:
                                  AppDateUtils.parseIsoDate(momentDate),
                              firstDate: DateTime(1950),
                              lastDate: DateTime(2100),
                              helpText: 'Ngày chụp / lưu khoảnh khắc',
                            );
                            if (picked != null) {
                              setModalState(
                                () => momentDate =
                                    AppDateUtils.toIsoDate(picked),
                              );
                            }
                          },
                          icon: const Icon(Icons.calendar_today_rounded,
                              size: 15),
                          label: Text(
                            AppDateUtils.formatVn(momentDate),
                            style: AppTheme.monoStyle(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final parts = momentTime.split(':');
                            final initTime = TimeOfDay(
                              hour: int.tryParse(parts.firstOrNull ?? '') ??
                                  DateTime.now().hour,
                              minute: int.tryParse(
                                      parts.length > 1 ? parts[1] : '') ??
                                  DateTime.now().minute,
                            );
                            final picked = await showCuteTimePicker(
                              context: ctx,
                              initialTime: initTime,
                              helpText: 'Giờ chụp / lưu khoảnh khắc',
                            );
                            if (picked != null) {
                              final hh =
                                  picked.hour.toString().padLeft(2, '0');
                              final mm =
                                  picked.minute.toString().padLeft(2, '0');
                              setModalState(() => momentTime = '$hh:$mm');
                            }
                          },
                          icon: const Icon(Icons.access_time_rounded, size: 16),
                          label: Text(
                            momentTime,
                            style: AppTheme.monoStyle(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: captionCtrl,
                    maxLength: 2000,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Câu chuyện của khoảnh khắc',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: saving
                        ? null
                        : () async {
                            setModalState(() => saving = true);
                            try {
                              await widget.onUpdateMoment(
                                momentId: moment.id,
                                caption: captionCtrl.text.trim(),
                                momentDate: momentDate,
                                momentTime: momentTime,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } finally {
                              if (ctx.mounted) {
                                setModalState(() => saving = false);
                              }
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.accentPink,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.save_rounded, color: Colors.white),
                    label: Text(
                      saving ? 'Đang lưu...' : 'Lưu thay đổi',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _downloadMomentMediaItem(
    MomentModel moment,
    NoteMediaAttachment item,
    int index,
  ) async {
    final bytes = await widget.loadPhotoBytes(item.id);
    if (!mounted) return;
    if (bytes == null || bytes.isEmpty) {
      XpCelebrationOverlay.show(
        context,
        message: 'Không tìm thấy dữ liệu tệp trên thiết bị.',
        accent: AppTheme.accentCoral,
      );
      return;
    }
    final baseName = 'LifeLog_${moment.momentDate}_${index + 1}';
    final saved = await DeviceBridgeService.instance.saveMediaToDevice(
      bytes: bytes,
      baseName: baseName,
      isVideoHint: item.isVideo,
    );
    if (!mounted) return;
    if (saved != null) {
      HapticFeedback.mediumImpact();
      XpCelebrationOverlay.show(
        context,
        message: item.isVideo
            ? 'Đã tải video về máy ($saved)'
            : 'Đã tải ảnh về Thư viện ($saved)',
        accent: AppTheme.accentEmerald,
      );
    } else {
      XpCelebrationOverlay.show(
        context,
        message: 'Không thể tải tệp về máy. Vui lòng thử lại.',
        accent: AppTheme.accentCoral,
      );
    }
  }

  Future<void> _downloadAllMomentMedia(MomentModel moment) async {
    final items = moment.effectiveMediaItems;
    if (items.isEmpty) return;
    if (items.length == 1) {
      await _downloadMomentMediaItem(moment, items.first, 0);
      return;
    }
    int savedCount = 0;
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final bytes = await widget.loadPhotoBytes(item.id);
      if (bytes == null || bytes.isEmpty) continue;
      final saved = await DeviceBridgeService.instance.saveMediaToDevice(
        bytes: bytes,
        baseName: 'LifeLog_${moment.momentDate}_${i + 1}',
        isVideoHint: item.isVideo,
      );
      if (saved != null) savedCount += 1;
    }
    if (!mounted) return;
    if (savedCount > 0) {
      HapticFeedback.mediumImpact();
      XpCelebrationOverlay.show(
        context,
        message: 'Đã tải $savedCount/${items.length} tệp vào Thư viện (LifeLog)!',
        accent: AppTheme.accentEmerald,
      );
    } else {
      XpCelebrationOverlay.show(
        context,
        message: 'Không tìm thấy dữ liệu ảnh/video để tải về.',
        accent: AppTheme.accentCoral,
      );
    }
  }

  /// Mở trình xem ảnh & video toàn màn hình (phóng to ảnh + phát video + kéo ngang giữa các mục + tải về máy)
  void _openFullscreenGallery(MomentModel moment, {int initialIndex = 0}) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: true,
        pageBuilder: (ctx, _, _) => _FullScreenMomentGallery(
          moment: moment,
          initialIndex: initialIndex,
          loadPhotoBytes: widget.loadPhotoBytes,
          onPlayVideo: _playMomentVideo,
          onDownloadMedia: (item, idx) =>
              _downloadMomentMediaItem(moment, item, idx),
        ),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  /// Popup xem chi tiết 1 khoảnh khắc (mở khi bấm vào ô lưới hoặc chạm vào phần nội dung trên feed).
  /// Hiển thị trọn bộ ảnh kéo ngang + ngày giờ đầy đủ + nội dung + nút Chỉnh sửa / Xóa / Đóng.
  void _openMomentDetailModal(MomentModel moment) {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.90,
          ),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: AppTheme.pinkGradient,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.photo_library_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            moment.fullDateTimeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${moment.mediaSummaryLabel} kỷ niệm',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: _MomentPhotoCarousel(
                          mediaItems: moment.effectiveMediaItems,
                          loadPhotoBytes: widget.loadPhotoBytes,
                          aspectRatio: 1.05,
                          onTapMedia: (idx) {
                            final media = moment.effectiveMediaItems[idx];
                            if (media.isVideo) {
                              _playMomentVideo(media);
                            } else {
                              _openFullscreenGallery(moment, initialIndex: idx);
                            }
                          },
                        ),
                      ),
                      if (moment.caption.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.darkSubtleSurface
                                : AppTheme.lightSubtleSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder,
                            ),
                          ),
                          child: SelectableText(
                            moment.caption,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (moment.effectiveMediaItems.isNotEmpty)
                            FilledButton.icon(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await _downloadAllMomentMedia(moment);
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryDeep,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(
                                Icons.download_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                              label: Text(
                                moment.effectiveMediaItems.length > 1
                                    ? 'Tải về (${moment.effectiveMediaItems.length})'
                                    : 'Tải về máy',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _openEditMomentSheet(moment);
                            },
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text(
                              'Chỉnh sửa',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _confirmDeleteMoment(moment);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.accentCoral,
                              side: BorderSide(
                                color:
                                    AppTheme.accentCoral.withValues(alpha: 0.4),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 17,
                            ),
                            label: const Text(
                              'Xóa',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: FilledButton.styleFrom(
                              backgroundColor: isDark
                                  ? const Color(0xFF1F3040)
                                  : const Color(0xFFE2EFF7),
                              foregroundColor: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Đóng',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final gridCols = _resolveGridColumns(screenWidth);

    final availableYears = widget.moments
        .map((m) => m.momentDate.length >= 4
            ? int.tryParse(m.momentDate.substring(0, 4))
            : null)
        .whereType<int>()
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
    final activeYear =
        (_selectedYear != null && availableYears.contains(_selectedYear))
            ? _selectedYear
            : null;
    final foldedQuery = foldVietnameseSearch(_searchQuery);

    final allSorted = MomentModel.sortMoments(
      widget.moments,
      newestFirst: _newestFirst,
    );
    final sorted = allSorted.where((m) {
      if (activeYear != null && !m.momentDate.startsWith('$activeYear-')) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final matched = matchesExactSearchPhrase(
          [m.caption, m.momentDate, AppDateUtils.formatVn(m.momentDate)],
          _searchQuery,
        );
        if (!matched) return false;
      }
      return true;
    }).toList();
    final hasActiveFilter = activeYear != null || foldedQuery.isNotEmpty;

    final totalPhotos = sorted.fold<int>(
      0,
      (sum, m) => sum + m.photoCount,
    );
    final totalVideos = sorted.fold<int>(
      0,
      (sum, m) => sum + m.videoCount,
    );
    final headerMediaSummary = totalVideos > 0
        ? '${sorted.length} kỷ niệm · ${totalPhotos > 0 ? '$totalPhotos ảnh · ' : ''}$totalVideos video'
        : '${sorted.length} kỷ niệm · $totalPhotos hình';

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        // 1. Header + Bộ lọc sắp xếp (Mới nhất / Cũ nhất) & Chế độ xem (Bình thường / Ô lưới)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          sliver: SliverToBoxAdapter(
            child: StaggeredFadeSlide(
              index: 0,
              child: DepthCard(
                accentGlow: AppTheme.accentPink,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            gradient: AppTheme.pinkGradient,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppTheme.accentPink.withValues(alpha: 0.28),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.photo_library_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Khoảnh khắc',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Text(
                                headerMediaSummary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        BouncyTap(
                          onTap: _openCreateMomentSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              gradient: AppTheme.pinkGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.accentPink
                                      .withValues(alpha: 0.28),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.perm_media_rounded,
                                  size: 15,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Đăng mới',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Hàng bộ lọc: Mới nhất / Cũ nhất  +  Bình thường / Ô lưới
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _MomentFilterPill(
                                  icon: Icons.south_rounded,
                                  label: 'Mới nhất',
                                  active: _newestFirst,
                                  accent: AppTheme.accentPink,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _newestFirst = true);
                                  },
                                ),
                                const SizedBox(width: 6),
                                _MomentFilterPill(
                                  icon: Icons.north_rounded,
                                  label: 'Cũ nhất',
                                  active: !_newestFirst,
                                  accent: AppTheme.primaryDeep,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _newestFirst = false);
                                  },
                                ),
                                const SizedBox(width: 6),
                                _MomentFilterPill(
                                  icon: _showSearch || foldedQuery.isNotEmpty
                                      ? Icons.search_off_rounded
                                      : Icons.search_rounded,
                                  label: foldedQuery.isNotEmpty ? 'Đang tìm' : 'Tìm',
                                  active: _showSearch || foldedQuery.isNotEmpty,
                                  accent: AppTheme.aquaSplashDeep,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      if (_showSearch) {
                                        _showSearch = false;
                                        _searchQuery = '';
                                        _searchCtrl.clear();
                                      } else {
                                        _showSearch = true;
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Chuyển đổi chế độ hiển thị: Bình thường vs Lưới ô
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.darkSubtleSurface
                                : const Color(0xFFEAF6FF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ViewModeIconButton(
                                icon: Icons.view_agenda_outlined,
                                tooltip: 'Hiển thị bình thường',
                                active: _viewMode == _MomentViewMode.feed,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _viewMode = _MomentViewMode.feed,
                                  );
                                },
                              ),
                              _ViewModeIconButton(
                                icon: Icons.grid_view_rounded,
                                tooltip: 'Hiển thị dạng ô lưới',
                                active: _viewMode == _MomentViewMode.grid,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _viewMode = _MomentViewMode.grid,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Ô tìm kiếm nhanh theo chú thích hoặc ngày tháng trong Khoảnh khắc
                    if (_showSearch) ...[
                      const SizedBox(height: 9),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Tìm theo chú thích, ngày (VD: Đà Lạt, 2026)...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 18,
                            color: AppTheme.aquaSplashDeep,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Xóa từ khóa',
                                  icon: const Icon(Icons.close_rounded, size: 17),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ],

                    // Hàng chọn lọc theo Năm (Tất cả / 2026 / 2025...)
                    if (availableYears.isNotEmpty) ...[
                      const SizedBox(height: 9),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _MomentFilterPill(
                              icon: Icons.auto_awesome_motion_rounded,
                              label: 'Tất cả (${widget.moments.length})',
                              active: activeYear == null,
                              accent: AppTheme.aquaSplashDeep,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedYear = null);
                              },
                            ),
                            for (final y in availableYears) ...[
                              const SizedBox(width: 6),
                              _MomentFilterPill(
                                icon: Icons.calendar_today_rounded,
                                label: '$y',
                                active: activeYear == y,
                                accent: AppTheme.accentPink,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _selectedYear =
                                        activeYear == y ? null : y,
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    // Khi đang ở chế độ Lưới ô: cho chọn nhanh 3 / 4 / 5 ô ngang cho vừa mắt màn hình
                    if (_viewMode == _MomentViewMode.grid) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'Số ô ngang:',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          for (final cols in const [3, 4, 5]) ...[
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _preferredGridColumns = cols);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: gridCols == cols
                                      ? AppTheme.accentPink
                                      : (isDark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: gridCols == cols
                                        ? AppTheme.accentPink
                                        : (isDark
                                            ? AppTheme.darkBorder
                                            : AppTheme.lightBorder),
                                  ),
                                ),
                                child: Text(
                                  '$cols ô',
                                  style: AppTheme.monoStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: gridCols == cols
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.grey.shade300
                                            : Colors.grey.shade700),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        // 2. Nội dung Khoảnh khắc (Trống / Không khớp bộ lọc / Bình thường / Ô lưới)
        if (sorted.isEmpty && hasActiveFilter)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverToBoxAdapter(
              child: DepthCard(
                padding:
                    const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                child: Column(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.aquaSplash.withValues(alpha: 0.22),
                      ),
                      child: const Icon(
                        Icons.search_off_rounded,
                        size: 26,
                        color: AppTheme.aquaSplashDeep,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Không có khoảnh khắc khớp bộ lọc',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Thử đổi năm hoặc xóa từ khóa để xem lại toàn bộ kỷ niệm của bạn.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _searchCtrl.clear();
                        setState(() {
                          _selectedYear = null;
                          _searchQuery = '';
                          _showSearch = false;
                        });
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.aquaSplashDeep,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(
                        Icons.filter_alt_off_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Xóa bộ lọc',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (sorted.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverToBoxAdapter(
              child: DepthCard(
                padding:
                    const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: AppTheme.pinkGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentPink.withValues(alpha: 0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.photo_camera_back_rounded,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Cuốn nhật ký ảnh của riêng bạn',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Lưu lại những khoảnh khắc đáng nhớ kèm ngày giờ & câu chuyện để nhiều năm sau mở ra xem lại.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _openCreateMomentSheet,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.accentPink,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(
                        Icons.add_a_photo_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Đăng khoảnh khắc đầu tiên',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (_viewMode == _MomentViewMode.feed)
          // CHẾ ĐỘ BÌNH THƯỜNG: Lướt dọc kiểu Instagram Photo Diary (không avatar, không like/share)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverList.separated(
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, idx) {
                final moment = sorted[idx];
                return _MomentFeedCard(
                  key: ValueKey('feed_${moment.id}'),
                  moment: moment,
                  loadPhotoBytes: widget.loadPhotoBytes,
                  onTapMedia: (mediaIdx) {
                    final media = moment.effectiveMediaItems[mediaIdx];
                    if (media.isVideo) {
                      _playMomentVideo(media);
                    } else {
                      _openFullscreenGallery(moment, initialIndex: mediaIdx);
                    }
                  },
                  onTapDetails: () => _openMomentDetailModal(moment),
                );
              },
            ),
          )
        else
          // CHẾ ĐỘ Ô LƯỚI: 5 ô nằm ngang (hoặc 3/4/5 ô), mỗi ô chứa toàn bộ ảnh của 1 khoảnh khắc
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 28),
            sliver: SliverGrid.builder(
              itemCount: sorted.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridCols,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, idx) {
                final moment = sorted[idx];
                return _MomentGridTile(
                  key: ValueKey('grid_${moment.id}'),
                  moment: moment,
                  compact: gridCols >= 4,
                  loadPhotoBytes: widget.loadPhotoBytes,
                  onTap: () => _openMomentDetailModal(moment),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Thẻ Khoảnh khắc dạng bình thường (kiểu Instagram Photo Diary không avatar, không thích/share).
/// Ảnh đầu tiên hiện ngay, kéo ngang để xem các ảnh kế tiếp, bên dưới là ngày giờ đầy đủ & câu chuyện.
class _MomentFeedCard extends StatelessWidget {
  const _MomentFeedCard({
    super.key,
    required this.moment,
    required this.loadPhotoBytes,
    required this.onTapMedia,
    required this.onTapDetails,
  });

  final MomentModel moment;
  final Future<Uint8List?> Function(String photoId) loadPhotoBytes;
  final ValueChanged<int> onTapMedia;
  final VoidCallback onTapDetails;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
        boxShadow: AppTheme.cardShadows(
          isDark: isDark,
          tint: AppTheme.accentPink,
          intensity: 0.75,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Khung ảnh & video lớn kéo ngang
            _MomentPhotoCarousel(
              mediaItems: moment.effectiveMediaItems,
              loadPhotoBytes: loadPhotoBytes,
              aspectRatio: 1.05,
              onTapMedia: onTapMedia,
            ),

            // Phần thời gian + nội dung kiểu nhật ký ảnh (chạm để mở chi tiết / chỉnh sửa / xóa)
            InkWell(
              onTap: onTapDetails,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moment.fullDateTimeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.monoStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.grey.shade300
                            : const Color(0xFF475569),
                      ),
                    ),
                    if (moment.caption.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        moment.caption,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ô vuông trong chế độ Lưới (1 ô đại diện trọn 1 khoảnh khắc chứa ảnh, video hoặc kết hợp).
class _MomentGridTile extends StatelessWidget {
  const _MomentGridTile({
    super.key,
    required this.moment,
    required this.compact,
    required this.loadPhotoBytes,
    required this.onTap,
  });

  final MomentModel moment;
  final bool compact;
  final Future<Uint8List?> Function(String photoId) loadPhotoBytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cover = moment.coverMedia;
    final coverIsVideo = cover != null && cover.isVideo;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (coverIsVideo)
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E3A5F),
                      Color(0xFF0A111A),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_circle_fill_rounded,
                      size: compact ? 26 : 34,
                      color: Colors.white.withValues(alpha: 0.94),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 3),
                      const Text(
                        'VIDEO',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else
              _CachedMomentPhoto(
                photoId: moment.coverPhotoId,
                loadPhotoBytes: loadPhotoBytes,
              ),
            // Huy hiệu nhiều tệp hoặc có video ở góc phải trên
            if (moment.hasMultipleMedia)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 4.5 : 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        moment.hasVideos
                            ? Icons.video_collection_rounded
                            : Icons.filter_none_rounded,
                        size: compact ? 9.5 : 11,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 2.5),
                      Text(
                        '${moment.mediaCount}',
                        style: AppTheme.monoStyle(
                          fontSize: compact ? 9 : 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (moment.hasVideos)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 4 : 5.5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.videocam_rounded,
                    size: compact ? 10.5 : 12,
                    color: Colors.white,
                  ),
                ),
              ),
            if (!compact)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                  child: Text(
                    moment.shortDateLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.monoStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Khung kéo ngang nhiều ảnh & video (`PageView.builder`) kèm bộ đếm góc phải `1/4` và chấm chỉ báo.
class _MomentPhotoCarousel extends StatefulWidget {
  const _MomentPhotoCarousel({
    required this.mediaItems,
    required this.loadPhotoBytes,
    required this.aspectRatio,
    required this.onTapMedia,
  });

  final List<NoteMediaAttachment> mediaItems;
  final Future<Uint8List?> Function(String photoId) loadPhotoBytes;
  final double aspectRatio;
  final ValueChanged<int> onTapMedia;

  @override
  State<_MomentPhotoCarousel> createState() => _MomentPhotoCarouselState();
}

class _MomentPhotoCarouselState extends State<_MomentPhotoCarousel> {
  late final PageController _pageCtrl;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.mediaItems.length;
    if (total == 0) {
      return AspectRatio(
        aspectRatio: widget.aspectRatio,
        child: Container(
          color: AppTheme.babyBlueSoft.withValues(alpha: 0.4),
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            size: 36,
            color: Colors.grey,
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageCtrl,
            physics: const BouncingScrollPhysics(),
            itemCount: total,
            onPageChanged: (idx) => setState(() => _currentIndex = idx),
            itemBuilder: (context, idx) {
              final item = widget.mediaItems[idx];
              if (item.isVideo) {
                return _MomentVideoSlideCard(
                  item: item,
                  onTapPlay: () => widget.onTapMedia(idx),
                );
              }
              return GestureDetector(
                onTap: () => widget.onTapMedia(idx),
                child: _CachedMomentPhoto(
                  photoId: item.id,
                  loadPhotoBytes: widget.loadPhotoBytes,
                ),
              );
            },
          ),
          // Bộ đếm góc phải trên kiểu Instagram (chỉ hiện khi có từ 2 ảnh trở lên)
          if (total > 1)
            Positioned(
              top: 12,
              right: 12,
              child: IgnorePointer(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.56),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${_currentIndex + 1}/$total',
                    style: AppTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          // Dãy chấm trượt phía dưới (gợi ý người dùng kéo ngang xem ảnh tiếp)
          if (total > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(total, (i) {
                    final active = i == _currentIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: active
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.45),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Hiển thị ảnh từ `MomentPhotoCache` (không giật khung, tự tải nền từ Firestore / cache offline).
class _CachedMomentPhoto extends StatefulWidget {
  const _CachedMomentPhoto({
    required this.photoId,
    required this.loadPhotoBytes,
    this.fit = BoxFit.cover,
  });

  final String photoId;
  final Future<Uint8List?> Function(String photoId) loadPhotoBytes;
  final BoxFit fit;

  @override
  State<_CachedMomentPhoto> createState() => _CachedMomentPhotoState();
}

class _CachedMomentPhotoState extends State<_CachedMomentPhoto> {
  Uint8List? _bytes;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant _CachedMomentPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoId != widget.photoId) {
      _resolve();
    }
  }

  void _resolve() {
    final cached = MomentPhotoCache.instance.getCached(widget.photoId);
    if (cached != null) {
      _bytes = cached;
      _loading = false;
      return;
    }
    _bytes = null;
    if (widget.photoId.isEmpty) {
      _loading = false;
      return;
    }
    _loading = true;
    final targetId = widget.photoId;
    MomentPhotoCache.instance
        .load(targetId, widget.loadPhotoBytes)
        .then((loaded) {
      if (!mounted || widget.photoId != targetId) return;
      setState(() {
        _bytes = loaded;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_bytes != null && _bytes!.isNotEmpty) {
      return Image.memory(
        _bytes!,
        fit: widget.fit,
        gaplessPlayback: true,
        filterQuality: FilterQuality.high,
      );
    }

    return Container(
      color: isDark ? const Color(0xFF15202C) : const Color(0xFFE8F4FC),
      alignment: Alignment.center,
      child: _loading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.accentPink.withValues(alpha: 0.6),
              ),
            )
          : Icon(
              Icons.image_not_supported_outlined,
              size: 24,
              color: Colors.grey.shade400,
            ),
    );
  }
}

/// Thẻ trình chiếu cho slide Video trong Khoảnh khắc — chạm để phát video HD toàn màn hình.
class _MomentVideoSlideCard extends StatelessWidget {
  const _MomentVideoSlideCard({
    required this.item,
    required this.onTapPlay,
  });

  final NoteMediaAttachment item;
  final VoidCallback onTapPlay;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapPlay,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E3A5F),
              Color(0xFF0A111A),
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.accentPink.withValues(alpha: 0.88),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.72),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentPink.withValues(alpha: 0.45),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.videocam_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        (item.fileName ?? '').trim().isNotEmpty
                            ? item.fileName!.trim()
                            : 'Chạm để phát video',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: AppTheme.accentLavender.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.videocam_rounded, size: 13, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'VIDEO',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Trình xem ảnh & video toàn màn hình nền tối có phóng to (pinch-to-zoom), phát video & kéo ngang.
class _FullScreenMomentGallery extends StatefulWidget {
  const _FullScreenMomentGallery({
    required this.moment,
    required this.initialIndex,
    required this.loadPhotoBytes,
    required this.onPlayVideo,
    required this.onDownloadMedia,
  });

  final MomentModel moment;
  final int initialIndex;
  final Future<Uint8List?> Function(String photoId) loadPhotoBytes;
  final Future<void> Function(NoteMediaAttachment item) onPlayVideo;
  final Future<void> Function(NoteMediaAttachment item, int index)
      onDownloadMedia;

  @override
  State<_FullScreenMomentGallery> createState() =>
      _FullScreenMomentGalleryState();
}

class _FullScreenMomentGalleryState extends State<_FullScreenMomentGallery> {
  late final PageController _ctrl;
  late int _index;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    final items = widget.moment.effectiveMediaItems;
    _index = widget.initialIndex.clamp(
      0,
      items.isEmpty ? 0 : items.length - 1,
    );
    _ctrl = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.moment.effectiveMediaItems;
    final total = items.length;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _ctrl,
              physics: const BouncingScrollPhysics(),
              itemCount: total,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (ctx, i) {
                final item = items[i];
                if (item.isVideo) {
                  return Center(
                    child: _MomentVideoSlideCard(
                      item: item,
                      onTapPlay: () => widget.onPlayVideo(item),
                    ),
                  );
                }
                return InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Center(
                    child: _CachedMomentPhoto(
                      photoId: item.id,
                      loadPhotoBytes: widget.loadPhotoBytes,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 8,
              left: 8,
              right: 14,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const Spacer(),
                  if (total > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${_index + 1} / $total',
                        style: AppTheme.monoStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  if (items.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: _downloading
                          ? null
                          : () async {
                              setState(() => _downloading = true);
                              try {
                                await widget.onDownloadMedia(
                                  items[_index],
                                  _index,
                                );
                              } finally {
                                if (mounted) {
                                  setState(() => _downloading = false);
                                }
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_downloading)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            else
                              const Icon(
                                Icons.download_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
                            const SizedBox(width: 5),
                            const Text(
                              'Tải về',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.82),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.moment.fullDateTimeLabel,
                      style: AppTheme.monoStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                    if (widget.moment.caption.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        widget.moment.caption,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MomentFilterPill extends StatelessWidget {
  const _MomentFilterPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? accent
              : (isDark
                  ? AppTheme.darkSubtleSurface
                  : AppTheme.lightSubtleSurface),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: active
                ? accent
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: active ? Colors.white : accent),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: active
                    ? Colors.white
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewModeIconButton extends StatelessWidget {
  const _ViewModeIconButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: active ? AppTheme.accentPink : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 17,
            color: active ? Colors.white : Colors.grey.shade500,
          ),
        ),
      ),
    );
  }
}
