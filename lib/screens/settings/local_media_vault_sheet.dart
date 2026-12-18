import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../services/lifelog_repository.dart';
import '../../services/local_media_store.dart';
import '../../widgets/media_attachment_widgets.dart';
import '../../widgets/note_video_player_dialog.dart';
import '../../widgets/premium_ui.dart';

/// Thanh hiển thị dung lượng media ước tính trên Cloud Firestore (`MB / 1.024 MB`)
/// dùng chung giữa Trang Cài đặt và Kho Media.
class CloudStorageUsageBar extends StatelessWidget {
  const CloudStorageUsageBar({
    super.key,
    required this.stats,
    this.loading = false,
    this.onRefresh,
  });

  final CloudMediaUsageStats? stats;
  final bool loading;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = stats;
    final ratio = data?.usageRatio ?? 0.0;
    final Color barColor;
    if (ratio >= 0.85) {
      barColor = AppTheme.accentCoral;
    } else if (ratio >= 0.60) {
      barColor = AppTheme.accentWarm;
    } else {
      barColor = isDark ? AppTheme.aquaSplash : AppTheme.aquaSplashDeep;
    }

    final totalMbLabel = data == null
        ? '--'
        : (data.totalMb >= 100
            ? data.totalMb.toStringAsFixed(0)
            : data.totalMb.toStringAsFixed(1));
    final percentLabel = data == null
        ? ''
        : ' · ${data.usagePercent.toStringAsFixed(data.usagePercent >= 10 ? 0 : 1)}%';

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: barColor.withValues(alpha: isDark ? 0.13 : 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: barColor.withValues(alpha: 0.30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cloud_outlined, size: 16, color: barColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Dung lượng Cloud ước tính',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: barColor,
                  ),
                ),
              ),
              Text(
                data != null
                    ? '$totalMbLabel / 1.024 MB'
                    : (loading ? 'Đang tải...' : '-- / 1.024 MB'),
                style: AppTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              if (onRefresh != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Cập nhật dung lượng Cloud',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                  onPressed: loading ? null : onRefresh,
                  icon: Icon(
                    Icons.refresh_rounded,
                    size: 15,
                    color: barColor,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: loading && data == null ? null : ratio,
              minHeight: 7,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.10)
                  : Colors.black.withValues(alpha: 0.07),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data != null
                ? 'Thư tương lai: ${data.futureLetterFileCount} tệp (${CloudMediaUsageStats.formatMb(data.futureLetterBytes)}) · Chia sẻ: ${data.sharedFileCount} tệp (${CloudMediaUsageStats.formatMb(data.sharedBytes)})$percentLabel'
                : 'Đang cộng tổng sizeBytes của Thư tương lai & Chia sẻ trên Firestore...',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Chỉ tính ảnh/video Cloud (Khoảnh khắc, Ghi chú & Kho Lưu Trữ lưu trên máy, không tính vào đây).',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet duyệt toàn bộ Ảnh & Video đã tải lên đang lưu trên thiết bị
/// kèm đường dẫn thư mục thực tế, phân loại theo từng tính năng và xem/phát trực tiếp.
Future<void> showLocalMediaVaultSheet(
  BuildContext context, {
  required LifeLogRepository repo,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _LocalMediaVaultSheet(repo: repo),
  );
}

class _LocalMediaVaultSheet extends StatefulWidget {
  const _LocalMediaVaultSheet({required this.repo});

  final LifeLogRepository repo;

  @override
  State<_LocalMediaVaultSheet> createState() => _LocalMediaVaultSheetState();
}

class _LocalMediaVaultSheetState extends State<_LocalMediaVaultSheet> {
  bool _loading = true;
  bool _loadingCloud = true;
  String _rootLocation = '';
  List<StoredMediaBucket> _buckets = const [];
  CloudMediaUsageStats? _cloudStats;
  String _selectedBucketId = 'all';
  final Map<String, Future<Uint8List?>> _byteFutures = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadingCloud = true;
    });
    final root = await widget.repo.getLocalMediaRootLocation();
    final buckets = await widget.repo.listAllStoredMediaBuckets();
    if (!mounted) return;
    setState(() {
      _rootLocation = root;
      _buckets = buckets;
      _loading = false;
    });
    final cloud = await widget.repo.getCloudMediaUsageStats();
    if (!mounted) return;
    setState(() {
      _cloudStats = cloud;
      _loadingCloud = false;
    });
  }

  Future<void> _refreshCloudOnly() async {
    setState(() => _loadingCloud = true);
    final cloud = await widget.repo.getCloudMediaUsageStats();
    if (!mounted) return;
    setState(() {
      _cloudStats = cloud;
      _loadingCloud = false;
    });
  }

  Future<Uint8List?> _loadBytes(LocalMediaFileInfo file) {
    final cacheKey = '${file.namespace}/${file.key}';
    return _byteFutures.putIfAbsent(
      cacheKey,
      () => widget.repo.readLocalMediaFile(file.namespace, file.key),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allEntries = <({StoredMediaBucket bucket, LocalMediaFileInfo file})>[];
    for (final b in _buckets) {
      if (_selectedBucketId != 'all' && b.id != _selectedBucketId) continue;
      for (final f in b.files) {
        allEntries.add((bucket: b, file: f));
      }
    }
    allEntries.sort(
      (a, b) => (b.file.modifiedAt ?? DateTime(2000))
          .compareTo(a.file.modifiedAt ?? DateTime(2000)),
    );

    final totalCount =
        _buckets.fold<int>(0, (sum, b) => sum + b.files.length);
    final totalBytes =
        _buckets.fold<int>(0, (sum, b) => sum + b.totalBytes);

    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.65,
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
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
                    gradient: AppTheme.tealGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.perm_media_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kho Ảnh & Video đã lưu',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _loading
                            ? 'Đang quét bộ nhớ...'
                            : '$totalCount tệp · ${formatMediaByteSize(totalBytes)} trên thiết bị này',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Làm mới',
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      // Hộp thông tin vị trí lưu trữ thực tế
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.accentTeal
                              .withValues(alpha: isDark ? 0.14 : 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.accentTeal.withValues(alpha: 0.32),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.folder_special_rounded,
                                  size: 16,
                                  color: AppTheme.accentTeal,
                                ),
                                const SizedBox(width: 6),
                                const Expanded(
                                  child: Text(
                                    'Vị trí lưu trữ trên thiết bị',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.accentTeal,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: _rootLocation),
                                    );
                                    XpCelebrationOverlay.show(
                                      context,
                                      message: 'Đã sao chép đường dẫn lưu trữ',
                                      accent: AppTheme.accentTeal,
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.copy_rounded,
                                          size: 13,
                                          color: AppTheme.accentTeal,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Chép',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.accentTeal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            SelectableText(
                              _rootLocation,
                              style: AppTheme.monoStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.grey.shade200
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              kIsWeb
                                  ? '• Khoảnh khắc, Ghi chú & Avatar gốc: lưu trên trình duyệt Web (RAM phiên chạy / LocalStorage).\n• Thư gửi Tương lai: lưu 100% HD gốc riêng tư trên Cloud Firestore (binary Blob).\n• Thư Bạn bè, Minh chứng Nhóm & Thư Admin: đồng bộ 100% HD gốc trên Cloud Firestore (shared_media · Blob) và tự xóa hẳn khi 2 bên xóa thư / xóa nhóm.'
                                  : '• Khoảnh khắc, Ghi chú & Avatar gốc: lưu nguyên bản 100% HD trên bộ nhớ riêng của máy (0 tốn Cloud; nên sao lưu JSON định kỳ trước khi gỡ app).\n• Thư gửi Tương lai: ảnh & video 100% HD gốc lưu riêng tư trên Cloud Firestore (binary Blob tối ưu) kèm cache trên máy.\n• Thư Bạn bè, Minh chứng Nhóm & Thư Admin: đồng bộ 100% HD gốc trên Cloud Firestore (shared_media · Blob) kèm cache máy; tự xóa hẳn khi cả 2 bên xóa thư / xóa nhóm.',
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.4,
                                color: isDark
                                    ? Colors.grey.shade300
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      CloudStorageUsageBar(
                        stats: _cloudStats,
                        loading: _loadingCloud,
                        onRefresh: _refreshCloudOnly,
                      ),
                      const SizedBox(height: 12),

                      // Thanh lọc phân khu
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text(
                                'Tất cả ($totalCount)',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: _selectedBucketId == 'all'
                                      ? Colors.white
                                      : null,
                                ),
                              ),
                              selected: _selectedBucketId == 'all',
                              selectedColor: AppTheme.accentTeal,
                              onSelected: (_) =>
                                  setState(() => _selectedBucketId = 'all'),
                            ),
                            for (final b in _buckets) ...[
                              const SizedBox(width: 6),
                              ChoiceChip(
                                label: Text(
                                  '${b.title} (${b.files.length})',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedBucketId == b.id
                                        ? Colors.white
                                        : null,
                                  ),
                                ),
                                selected: _selectedBucketId == b.id,
                                selectedColor: AppTheme.primaryDeep,
                                onSelected: (_) =>
                                    setState(() => _selectedBucketId = b.id),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (allEntries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 38),
                          child: Column(
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                size: 42,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Chưa có ảnh hoặc video nào trong mục này',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: allEntries.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.92,
                          ),
                          itemBuilder: (ctx, i) {
                            final entry = allEntries[i];
                            return _VaultMediaTile(
                              bucket: entry.bucket,
                              file: entry.file,
                              bytesFuture: _loadBytes(entry.file),
                            );
                          },
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _VaultMediaTile extends StatelessWidget {
  const _VaultMediaTile({
    required this.bucket,
    required this.file,
    required this.bytesFuture,
  });

  final StoredMediaBucket bucket;
  final LocalMediaFileInfo file;
  final Future<Uint8List?> bytesFuture;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FutureBuilder<Uint8List?>(
      future: bytesFuture,
      builder: (ctx, snap) {
        final bytes = snap.data;
        final isVideo = bytes != null && isLikelyVideoBytes(bytes);

        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: bytes == null || bytes.isEmpty
              ? null
              : () {
                  if (isVideo) {
                    showNoteVideoPlayerDialog(
                      context,
                      mediaId: file.key,
                      bytes: bytes,
                      fileName: '${bucket.title} · ${file.key}',
                    );
                  } else {
                    openFullScreenMediaImage(
                      context,
                      bytes,
                      title: '${bucket.title} (${file.formattedSize})',
                    );
                  }
                },
          onLongPress: () {
            showDetailInfoSheet(
              context,
              headerTitle: 'Chi tiết tệp Media',
              headerIcon:
                  isVideo ? Icons.videocam_rounded : Icons.image_rounded,
              accent: AppTheme.accentTeal,
              badgeText: bucket.title,
              mainTitle: file.key,
              metaRows: [
                (
                  icon: Icons.data_usage_rounded,
                  label: 'Dung lượng',
                  value: file.formattedSize,
                  valueColor: AppTheme.accentTeal,
                ),
                (
                  icon: Icons.category_outlined,
                  label: 'Định dạng',
                  value: isVideo ? 'Video' : 'Hình ảnh',
                  valueColor: null,
                ),
                if (file.modifiedAt != null)
                  (
                    icon: Icons.schedule_rounded,
                    label: 'Lưu lúc',
                    value: AppDateUtils.formatDateTimeVn(file.modifiedAt!),
                    valueColor: null,
                  ),
              ],
              bodySectionTitle: 'ĐƯỜNG DẪN LƯU TRỮ',
              bodyText:
                  '${file.filePath ?? bucket.locationNote}\n\n${bucket.locationNote}',
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkSubtleSurface
                  : AppTheme.lightSubtleSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (snap.connectionState == ConnectionState.waiting)
                        const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else if (bytes == null || bytes.isEmpty)
                        Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.grey.shade400,
                            size: 32,
                          ),
                        )
                      else if (isVideo)
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Colors.white,
                                  size: 42,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Chạm để phát Video',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Image.memory(
                          bytes,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Center(
                            child: Icon(
                              Icons.insert_drive_file_outlined,
                              color: Colors.grey.shade400,
                              size: 30,
                            ),
                          ),
                        ),
                      Positioned(
                        left: 7,
                        top: 7,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            isVideo ? 'VIDEO' : 'ẢNH',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 7,
                        top: 7,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            file.formattedSize,
                            style: AppTheme.monoStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bucket.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        file.modifiedAt != null
                            ? AppDateUtils.formatDateTimeVn(file.modifiedAt!)
                            : file.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
