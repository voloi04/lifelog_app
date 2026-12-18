import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/visual_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/vault_model.dart';
import '../../services/device_bridge_service.dart';
import '../../services/local_media_store.dart' show formatMediaByteSize;
import '../../services/sound_feedback_service.dart';
import '../../services/vault_local_service.dart';
import '../../widgets/color_picker_row.dart';
import '../../widgets/global_search_sheet.dart' show matchesExactSearchPhrase;
import '../../widgets/premium_ui.dart';
import 'vault_inline_media.dart';
import 'vault_media_viewer.dart';

const Color kVaultGold = Color(0xFFD97706);
const Color kVaultGoldDeep = Color(0xFFB45309);

enum _VaultViewMode { feed, grid }

enum _VaultSortMode {
  newest('Mới nhất'),
  oldest('Cũ nhất'),
  nameAsc('Tên A → Z'),
  largest('Dung lượng lớn nhất'),
  starredFirst('Sao ưu tiên');

  const _VaultSortMode(this.label);
  final String label;
}

/// Vật lý cuộn đầm tay khi giữ kéo sắp xếp thanh Phần / Mục nhỏ (giống Ghi chú & Mục tiêu).
class _VaultProgressiveDragScrollPhysics extends ClampingScrollPhysics {
  const _VaultProgressiveDragScrollPhysics({super.parent});

  @override
  _VaultProgressiveDragScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _VaultProgressiveDragScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  double get dragStartDistanceMotionThreshold => 5.0;

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final absOffset = offset.abs();
    double scale;
    if (absOffset <= 8.0) {
      scale = 0.78;
    } else if (absOffset >= 20.0) {
      scale = 1.0;
    } else {
      final t = (absOffset - 8.0) / 12.0;
      scale = 0.78 + 0.22 * t;
    }
    return super.applyPhysicsToUserOffset(position, offset * scale);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final speed = velocity.abs();
    if (speed == 0) {
      return super.createBallisticSimulation(position, velocity);
    }
    double factor;
    if (speed < 900.0) {
      factor = 0.42;
    } else if (speed >= 2600.0) {
      factor = 0.85;
    } else {
      final t = (speed - 900.0) / 1700.0;
      factor = 0.42 + 0.43 * t;
    }
    return super.createBallisticSimulation(position, velocity * factor);
  }
}

/// Trang **Kho Lưu Trữ Cá Nhân** (100% lưu bộ nhớ điện thoại · Gốc HD không nén · 0 tốn Cloud):
/// - **Thanh Phần & Mục nhỏ dạng Header / Taskbar ngang**: chạm để chuyển nhanh từng phần (VD: `Meme`, `Mẹo vặt`)
///   hoặc mục nhỏ bên trong (`Meme › Meme Mèo`), nhấn giữ & kéo ngang để tự do sắp xếp vị trí.
/// - **Hiển thị trực tiếp dạng Feed kiểu Khoảnh khắc (mặc định)** + chuyển nhanh sang dạng Ô lưới:
///   Ảnh/GIF hiện full HD trực tiếp, Video phát ngay trên thẻ, Ghi âm có trình phát sóng âm,
///   tệp văn bản đọc nhanh tại chỗ — không bị giấu sau biểu tượng tệp nhàm chán.
class VaultTab extends StatefulWidget {
  const VaultTab({
    super.key,
    required this.service,
    required this.onNotify,
    this.focusFolderId,
    this.focusRequestVersion = 0,
  });

  final VaultLocalService service;
  final void Function(String message, {Color color}) onNotify;
  final String? focusFolderId;
  final int focusRequestVersion;

  @override
  State<VaultTab> createState() => _VaultTabState();
}

class _VaultTabState extends State<VaultTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Map<String, Future<Uint8List?>> _thumbFutures = {};
  final ImagePicker _imagePicker = ImagePicker();

  String? _currentFolderId; // null = Tất cả toàn Kho
  bool _includeSubfolderItems = true;
  VaultMediaKind? _kindFilter;
  bool _starredOnly = false;
  bool _showSearch = false;
  bool _searchWholeVault = false;
  _VaultViewMode _viewMode = _VaultViewMode.feed;
  int _gridColumns = 2;
  _VaultSortMode _sortMode = _VaultSortMode.newest;
  bool _importing = false;
  String _importStatus = '';

  static const List<({String name, String color, String icon, String desc})>
      _kStarterTemplates = [
    (
      name: 'Meme hài',
      color: '#F59E0B',
      icon: 'smile',
      desc: 'Video hài, ảnh chế, reaction xem lại giải trí',
    ),
    (
      name: 'Mẹo vặt hay',
      color: '#10B981',
      icon: 'idea',
      desc: 'Video hướng dẫn, ảnh chụp mẹo đời sống & công việc',
    ),
    (
      name: 'Ghi âm & Âm thanh',
      color: '#8B5CF6',
      icon: 'music',
      desc: 'Ghi âm giọng nói, đoạn nhạc, hiệu ứng âm thanh',
    ),
    (
      name: 'Tài liệu cá nhân',
      color: '#0EA5E9',
      icon: 'book',
      desc: 'PDF, Word, ảnh giấy tờ, tệp đa định dạng lưu offline',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentFolderId = widget.focusFolderId;
  }

  @override
  void didUpdateWidget(covariant VaultTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusRequestVersion != oldWidget.focusRequestVersion) {
      setState(() {
        _currentFolderId = widget.focusFolderId;
        _includeSubfolderItems = true;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<Uint8List?> _thumbFutureFor(VaultItemModel item) {
    final cacheKey = '${item.id}_${item.thumbFileName ?? item.storedFileName}';
    return _thumbFutures.putIfAbsent(
      cacheKey,
      () => widget.service.readThumbnailBytes(item),
    );
  }

  void _selectFolder(String? folderId) {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    setState(() {
      _currentFolderId = folderId;
      _includeSubfolderItems = true;
      _searchWholeVault = false;
    });
  }

  Widget _buildSectionDragProxy(
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(animation.value);
        return Transform.scale(
          scale: 1.0 + 0.05 * t,
          child: Material(
            color: Colors.transparent,
            elevation: 6.0 * t,
            borderRadius: BorderRadius.circular(14),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Future<void> _handleReorderFolders({
    required String? parentId,
    required List<VaultFolderModel> currentSiblings,
    required int oldIdx,
    required int newIdx,
  }) async {
    if (oldIdx == newIdx ||
        oldIdx < 0 ||
        oldIdx >= currentSiblings.length ||
        newIdx < 0 ||
        newIdx >= currentSiblings.length) {
      return;
    }
    final reorderedIds = currentSiblings.map((f) => f.id).toList();
    final moved = reorderedIds.removeAt(oldIdx);
    reorderedIds.insert(newIdx, moved);
    HapticFeedback.mediumImpact();
    await widget.service.reorderSiblingFolders(
      parentId: parentId,
      orderedFolderIds: reorderedIds,
    );
  }

  // ===========================================================================
  // TẠO / SỬA / QUẢN LÝ / DI CHUYỂN / XÓA PHẦN & MỤC NHỎ
  // ===========================================================================

  Future<void> _openFolderEditor({
    VaultFolderModel? editing,
    String? parentIdOverride,
    bool autoSelectCreatedRoot = true,
  }) async {
    final parentId = editing != null
        ? editing.parentId
        : (parentIdOverride ?? _currentFolderId);
    final parentFolder = widget.service.snapshot.folderById(parentId);
    final created = await showModalBottomSheet<VaultFolderModel?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VaultFolderEditorSheet(
        service: widget.service,
        editing: editing,
        parentId: parentId,
        parentFolder: parentFolder,
        onNotify: widget.onNotify,
      ),
    );
    if (created != null &&
        editing == null &&
        created.isRoot &&
        autoSelectCreatedRoot &&
        mounted) {
      setState(() {
        _currentFolderId = created.id;
        _includeSubfolderItems = true;
      });
    }
  }

  Future<void> _openFolderManageSheet(VaultFolderModel folder) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = colorFromHex(folder.colorHex);
    final stats = widget.service.snapshot.statsForFolder(folder.id);
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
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
                VisualIconBadge(
                  preset: VisualIcons.resolve(
                    iconKey: folder.iconKey,
                    fallbackText: folder.name,
                  ),
                  overrideColor: accent,
                  size: 40,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        folder.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${stats.directSubfolders} mục nhỏ · ${stats.totalItems} tệp · ${stats.formattedSize}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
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
            if (folder.description != null &&
                folder.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                folder.description!,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Icon(Icons.create_new_folder_rounded, color: accent),
              title: const Text(
                'Tạo Mục nhỏ bên trong',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'Chia nhỏ chủ đề (VD: Meme Mèo, Meme Game...)',
                style: TextStyle(fontSize: 11.5),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _openFolderEditor(parentIdOverride: folder.id);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const Icon(Icons.edit_rounded, color: kVaultGold),
              title: const Text(
                'Sửa tên, màu & biểu tượng',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _openFolderEditor(editing: folder);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: Icon(
                folder.isStarred
                    ? Icons.star_border_rounded
                    : Icons.star_rounded,
                color: const Color(0xFFEAB308),
              ),
              title: Text(
                folder.isStarred ? 'Bỏ đánh dấu sao' : 'Đánh dấu sao phần này',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await widget.service.toggleFolderStar(folder.id);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const Icon(
                Icons.drive_file_move_rounded,
                color: Color(0xFF6366F1),
              ),
              title: const Text(
                'Di chuyển vào Phần / Mục khác',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _openMovePicker(folderToMove: folder);
              },
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppTheme.accentCoral,
              ),
              title: const Text(
                'Xóa phần & toàn bộ tệp bên trong',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.accentCoral,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDeleteFolder(folder);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteFolder(VaultFolderModel folder) async {
    final stats = widget.service.snapshot.statsForFolder(folder.id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa "${folder.name}"?'),
        content: Text(
          stats.totalItems > 0 || stats.totalSubfolders > 0
              ? 'Thao tác này sẽ xóa vĩnh viễn ${stats.totalSubfolders} mục nhỏ và ${stats.totalItems} tệp (${stats.formattedSize}) bên trong khỏi bộ nhớ điện thoại để giải phóng dung lượng.'
              : 'Bạn có chắc muốn xóa mục "${folder.name}" khỏi Kho Lưu Trữ không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentCoral,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa hẳn'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final parentId = folder.parentId;
    final deletedSubtree = <String>{
      folder.id,
      ...widget.service.snapshot.descendantFolderIds(folder.id),
    };
    final res = await widget.service.deleteFolderRecursive(folder.id);
    if (_currentFolderId != null && deletedSubtree.contains(_currentFolderId)) {
      if (mounted) setState(() => _currentFolderId = parentId);
    }
    widget.onNotify(
      'Đã xóa "${folder.name}" (${res.deletedItems} tệp · giải phóng ${formatMediaByteSize(res.freedBytes)})',
      color: AppTheme.accentWarm,
    );
  }

  Future<void> _openMovePicker({
    VaultFolderModel? folderToMove,
    VaultItemModel? itemToMove,
  }) async {
    final snap = widget.service.snapshot;
    final orderedNodes = <({VaultFolderModel folder, int depth})>[];
    void walk(String? parentId, int depth) {
      for (final f in snap.childFoldersOf(parentId)) {
        orderedNodes.add((folder: f, depth: depth));
        walk(f.id, depth + 1);
      }
    }

    walk(null, 0);

    final currentParent =
        folderToMove != null ? folderToMove.parentId : itemToMove?.folderId;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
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
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.drive_file_move_rounded,
                    color: Color(0xFF6366F1),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      folderToMove != null
                          ? 'Di chuyển "${folderToMove.name}" vào...'
                          : 'Chuyển "${itemToMove?.title ?? ''}" sang...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: orderedNodes.length + 1,
                  itemBuilder: (_, idx) {
                    if (idx == 0) {
                      final selected = currentParent == null;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        tileColor: selected
                            ? kVaultGold.withValues(alpha: isDark ? 0.18 : 0.10)
                            : null,
                        leading: CircleAvatar(
                          radius: 17,
                          backgroundColor: kVaultGold.withValues(alpha: 0.16),
                          child: const Icon(
                            Icons.home_rounded,
                            color: kVaultGold,
                            size: 18,
                          ),
                        ),
                        title: const Text(
                          'Kho gốc (làm Phần chính trên thanh đầu)',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_rounded, color: kVaultGold)
                            : null,
                        onTap: () async {
                          if (folderToMove != null) {
                            await widget.service.moveFolder(
                              folderId: folderToMove.id,
                              targetParentId: null,
                            );
                          } else if (itemToMove != null) {
                            await widget.service.moveItem(
                              itemId: itemToMove.id,
                              targetFolderId: null,
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                          widget.onNotify(
                            'Đã chuyển về Kho gốc',
                            color: AppTheme.accentEmerald,
                          );
                        },
                      );
                    }
                    final node = orderedNodes[idx - 1];
                    final disabled = folderToMove != null &&
                        !snap.canMoveFolder(
                          folderId: folderToMove.id,
                          targetParentId: node.folder.id,
                        );
                    final isCurrent = currentParent == node.folder.id;
                    final c = colorFromHex(node.folder.colorHex);
                    return Padding(
                      padding: EdgeInsets.only(
                        left: (node.depth * 18.0).clamp(0.0, 72.0),
                        top: 4,
                      ),
                      child: ListTile(
                        enabled: !disabled,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        tileColor: isCurrent
                            ? c.withValues(alpha: isDark ? 0.18 : 0.10)
                            : null,
                        leading: VisualIconBadge(
                          preset: VisualIcons.resolve(
                            iconKey: node.folder.iconKey,
                            fallbackText: node.folder.name,
                          ),
                          overrideColor: c,
                          size: 32,
                        ),
                        title: Text(
                          node.folder.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: disabled ? Colors.grey : null,
                          ),
                        ),
                        subtitle: disabled
                            ? const Text(
                                'Không thể chuyển vào chính nó / mục con',
                                style: TextStyle(fontSize: 10.5),
                              )
                            : null,
                        trailing: isCurrent
                            ? Icon(Icons.check_rounded, color: c)
                            : null,
                        onTap: disabled
                            ? null
                            : () async {
                                if (folderToMove != null) {
                                  await widget.service.moveFolder(
                                    folderId: folderToMove.id,
                                    targetParentId: node.folder.id,
                                  );
                                } else if (itemToMove != null) {
                                  await widget.service.moveItem(
                                    itemId: itemToMove.id,
                                    targetFolderId: node.folder.id,
                                  );
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                                widget.onNotify(
                                  'Đã chuyển vào "${node.folder.name}"',
                                  color: AppTheme.accentEmerald,
                                );
                              },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // TẢI LÊN ĐA ĐỊNH DẠNG (VIDEO, ẢNH, GHI ÂM, MỌI TỆP — 100% GỐC KHÔNG NÉN)
  // ===========================================================================

  Future<void> _openUploadPickerSheet() async {
    final targetLabel =
        widget.service.snapshot.folderPathLabel(_currentFolderId);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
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
                      backgroundColor: kVaultGold.withValues(alpha: 0.16),
                      child: const Icon(
                        Icons.cloud_off_rounded,
                        color: kVaultGold,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tải lên vào "$targetLabel"',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Lưu 100% gốc trên máy · Không giảm dung lượng · Chọn nhiều tệp',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w600,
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
                const SizedBox(height: 14),
                _uploadOptionTile(
                  icon: Icons.videocam_rounded,
                  color: const Color(0xFFE11D48),
                  title: 'Tải Video gốc HD (MP4, MOV, MKV, WebM...)',
                  subtitle:
                      'Hiện trực tiếp trên dòng Kho & phát ngay — giữ 100% chất lượng gốc',
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickFilesWithType(FileType.video);
                  },
                ),
                const SizedBox(height: 8),
                _uploadOptionTile(
                  icon: Icons.photo_library_rounded,
                  color: const Color(0xFF0EA5E9),
                  title: 'Tải Ảnh / GIF gốc HD (JPG, PNG, GIF, WebP...)',
                  subtitle:
                      'Hiện sắc nét kiểu Khoảnh khắc — không nén, không cắt chữ meme',
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickFilesWithType(FileType.image);
                  },
                ),
                const SizedBox(height: 8),
                _uploadOptionTile(
                  icon: Icons.audio_file_rounded,
                  color: const Color(0xFF8B5CF6),
                  title: 'Tải tệp Ghi âm / Âm thanh (M4A, MP3, WAV, FLAC...)',
                  subtitle:
                      'Hiện trình phát sóng âm trực tiếp — bấm nghe ngay khi lướt',
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickFilesWithType(FileType.audio);
                  },
                ),
                const SizedBox(height: 8),
                _uploadOptionTile(
                  icon: Icons.mic_rounded,
                  color: const Color(0xFF7C3AED),
                  title: 'Ghi âm trực tiếp ngay trên điện thoại',
                  subtitle:
                      'Thu âm AAC 192kbps sắc nét lưu thẳng vào mục hiện tại',
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(ctx);
                    _openVoiceRecorder();
                  },
                ),
                const SizedBox(height: 8),
                _uploadOptionTile(
                  icon: Icons.attach_file_rounded,
                  color: const Color(0xFF10B981),
                  title: 'Tải Mọi định dạng tệp (PDF, Word, Excel, ZIP, TXT...)',
                  subtitle:
                      'Tệp văn bản đọc trực tiếp tại chỗ · Mọi tệp khác lưu 100% byte gốc',
                  isDark: isDark,
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickFilesWithType(FileType.any);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _captureFromCamera(isVideo: false);
                        },
                        icon: const Icon(Icons.photo_camera_rounded, size: 18),
                        label: const Text(
                          'Chụp ảnh gốc',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _captureFromCamera(isVideo: true);
                        },
                        icon: const Icon(
                          Icons.video_camera_back_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'Quay video gốc',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _uploadOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.withValues(alpha: isDark ? 0.14 : 0.08),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: color.withValues(alpha: isDark ? 0.24 : 0.16),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFilesWithType(FileType fileType) async {
    if (_importing) return;
    try {
      final files = await FilePicker.pickFiles(type: fileType);
      if (files.isEmpty) return;
      if (!mounted) return;

      setState(() {
        _importing = true;
        _importStatus = 'Đang lưu 0/${files.length} tệp gốc vào máy...';
      });

      int importedCount = 0;
      for (int i = 0; i < files.length; i++) {
        final pf = files[i];
        if (mounted) {
          setState(() {
            _importStatus = 'Đang lưu ${i + 1}/${files.length}: ${pf.name}';
          });
        }
        final localPath = kIsWeb ? null : pf.path;
        final saved = await widget.service.importLocalFile(
          sourcePath: localPath,
          byteStream: localPath == null ? pf.readAsByteStream() : null,
          originalFileName: pf.name,
          folderId: _currentFolderId,
        );
        if (saved != null) importedCount += 1;
      }

      if (importedCount > 0) {
        SoundFeedbackService.instance.playTing();
        widget.onNotify(
          'Đã lưu $importedCount tệp gốc 100% HD vào "${widget.service.snapshot.folderPathLabel(_currentFolderId)}"!',
          color: AppTheme.accentEmerald,
        );
      } else {
        widget.onNotify(
          'Không đọc được tệp đã chọn, vui lòng thử lại.',
          color: AppTheme.accentWarm,
        );
      }
    } catch (_) {
      widget.onNotify(
        'Không thể mở trình chọn tệp trên thiết bị này.',
        color: AppTheme.accentWarm,
      );
    } finally {
      if (mounted) {
        setState(() {
          _importing = false;
          _importStatus = '';
        });
      }
    }
  }

  Future<void> _captureFromCamera({required bool isVideo}) async {
    if (_importing) return;
    try {
      final XFile? captured = isVideo
          ? await _imagePicker.pickVideo(source: ImageSource.camera)
          : await _imagePicker.pickImage(source: ImageSource.camera);
      if (captured == null) return;
      if (!mounted) return;
      setState(() {
        _importing = true;
        _importStatus =
            isVideo ? 'Đang lưu video gốc HD...' : 'Đang lưu ảnh gốc HD...';
      });
      final bytes = kIsWeb ? await captured.readAsBytes() : null;
      final fallbackName = captured.name.trim().isNotEmpty
          ? captured.name.trim()
          : (isVideo
              ? 'video_${DateTime.now().millisecondsSinceEpoch}.mp4'
              : 'anh_${DateTime.now().millisecondsSinceEpoch}.jpg');
      final saved = await widget.service.importLocalFile(
        sourcePath: kIsWeb ? null : captured.path,
        bytes: bytes,
        originalFileName: fallbackName,
        folderId: _currentFolderId,
      );
      if (saved != null) {
        SoundFeedbackService.instance.playTing();
        widget.onNotify(
          isVideo ? 'Đã lưu video gốc HD vào Kho!' : 'Đã lưu ảnh gốc HD vào Kho!',
          color: AppTheme.accentEmerald,
        );
      }
    } catch (_) {
      widget.onNotify(
        'Không thể mở máy ảnh trên thiết bị này.',
        color: AppTheme.accentWarm,
      );
    } finally {
      if (mounted) {
        setState(() {
          _importing = false;
          _importStatus = '';
        });
      }
    }
  }

  Future<void> _openVoiceRecorder() async {
    final recorded = await showVaultVoiceRecorderSheet(
      context: context,
      service: widget.service,
      targetFolderId: _currentFolderId,
      targetFolderLabel:
          widget.service.snapshot.folderPathLabel(_currentFolderId),
    );
    if (recorded != null) {
      widget.onNotify(
        'Đã lưu bản ghi âm "${recorded.title}" (${recorded.formattedSize})!',
        color: AppTheme.accentEmerald,
      );
    }
  }

  // ===========================================================================
  // LƯU RA MÁY / CHIA SẺ / SỬA / XÓA / XEM TOÀN MÀN HÌNH
  // ===========================================================================

  Future<void> _exportItemToDevice(VaultItemModel item) async {
    final path = await widget.service.getItemFilePath(item);
    String? saved;
    if (item.kind == VaultMediaKind.image || item.kind == VaultMediaKind.video) {
      if (path != null && path.isNotEmpty) {
        saved = await DeviceBridgeService.instance.saveMediaFromPathToDevice(
          sourcePath: path,
          fileName: item.originalFileName,
          mimeType: item.mimeType,
          isVideo: item.kind == VaultMediaKind.video,
        );
      } else {
        final bytes = await widget.service.readItemBytes(item);
        if (bytes != null && bytes.isNotEmpty) {
          saved = await DeviceBridgeService.instance.saveMediaToDevice(
            bytes: bytes,
            baseName: item.originalFileName,
            isVideoHint: item.kind == VaultMediaKind.video,
          );
        }
      }
    } else {
      if (path != null && path.isNotEmpty) {
        saved = await DeviceBridgeService.instance.saveFileFromPathToDownloads(
          sourcePath: path,
          fileName: item.originalFileName,
          mimeType: item.mimeType,
        );
      } else {
        final bytes = await widget.service.readItemBytes(item);
        if (bytes != null && bytes.isNotEmpty) {
          saved = await DeviceBridgeService.instance.saveFileToDownloads(
            bytes: bytes,
            fileName: item.originalFileName,
            mimeType: item.mimeType,
          );
        }
      }
    }
    if (saved != null && saved.isNotEmpty) {
      SoundFeedbackService.instance.playTing();
      widget.onNotify('Đã lưu tệp gốc vào $saved', color: AppTheme.accentEmerald);
    } else {
      await _shareOrOpenItem(item);
    }
  }

  Future<void> _shareOrOpenItem(VaultItemModel item) async {
    final path = await widget.service.getItemFilePath(item);
    Uint8List? bytes;
    if (path == null || path.isEmpty) {
      bytes = await widget.service.readItemBytes(item);
    }
    final ok = await DeviceBridgeService.instance.shareOrOpenLocalFile(
      filePath: path,
      bytes: bytes,
      fileName: item.originalFileName,
      mimeType: item.mimeType,
    );
    if (!ok) {
      widget.onNotify(
        'Không thể mở trình chia sẻ trên thiết bị này.',
        color: AppTheme.accentWarm,
      );
    }
  }

  Future<void> _openItemEditor(VaultItemModel item) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VaultItemEditorSheet(
        service: widget.service,
        item: item,
        onNotify: widget.onNotify,
      ),
    );
  }

  Future<void> _confirmDeleteItem(VaultItemModel item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa khỏi Kho Lưu Trữ?'),
        content: Text(
          'Xóa vĩnh viễn "${item.title}" (${item.formattedSize}) khỏi bộ nhớ điện thoại?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentCoral,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa hẳn'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.service.deleteItem(item.id);
    widget.onNotify(
      'Đã xóa "${item.title}" & giải phóng ${item.formattedSize}',
      color: AppTheme.accentWarm,
    );
  }

  void _openItemViewer(
    VaultItemModel item,
    List<VaultItemModel> visibleItems,
  ) {
    final siblingImages = item.kind == VaultMediaKind.image
        ? visibleItems.where((e) => e.kind == VaultMediaKind.image).toList()
        : const <VaultItemModel>[];
    showVaultItemViewerDialog(
      context: context,
      service: widget.service,
      item: item,
      folderPathLabel: widget.service.snapshot.folderPathLabel(item.folderId),
      siblingImages: siblingImages,
      onEdit: _openItemEditor,
      onMove: (cur) => _openMovePicker(itemToMove: cur),
      onToggleStar: (cur) => widget.service.toggleItemStar(cur.id),
      onDelete: _confirmDeleteItem,
      onNotify: widget.onNotify,
    );
  }

  // ===========================================================================
  // BUILD UI (KIỂU KHOẢNH KHẮC + HEADER TASKBAR PHẦN / MỤC NHỎ KÉO THẢ)
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<VaultCatalogSnapshot>(
      valueListenable: widget.service.catalogNotifier,
      builder: (context, catalog, _) {
        final currentFolder = catalog.folderById(_currentFolderId);
        final effectiveFolderId = currentFolder?.id;
        final breadcrumbs = catalog.breadcrumbPath(effectiveFolderId);
        final activeRootId = breadcrumbs.isNotEmpty ? breadcrumbs.first.id : null;
        final rootFolders = catalog.childFoldersOf(null);
        final childFolders = effectiveFolderId != null
            ? catalog.childFoldersOf(effectiveFolderId)
            : const <VaultFolderModel>[];
        final query = _searchCtrl.text.trim();

        // Nguồn tệp hiển thị:
        // - Trên tab "Tất cả" (effectiveFolderId == null): hiển thị toàn bộ nội dung trong Kho
        // - Khi chọn 1 Phần / Mục nhỏ: mặc định gộp cả mục con bên trong để mọi thứ hiện ngay,
        //   hoặc lọc riêng "Chỉ mục này" nếu người dùng chọn
        List<VaultItemModel> visibleItems;
        if (query.isNotEmpty && _searchWholeVault) {
          visibleItems = List<VaultItemModel>.from(catalog.items);
        } else if (effectiveFolderId == null) {
          visibleItems = List<VaultItemModel>.from(catalog.items);
        } else if (_includeSubfolderItems) {
          visibleItems = catalog.itemsInSubtree(effectiveFolderId);
        } else {
          visibleItems = catalog.itemsInFolder(effectiveFolderId);
        }

        if (_kindFilter != null) {
          visibleItems =
              visibleItems.where((i) => i.kind == _kindFilter).toList();
        }
        if (_starredOnly) {
          visibleItems = visibleItems.where((i) => i.isStarred).toList();
        }
        if (query.isNotEmpty) {
          visibleItems = visibleItems
              .where(
                (i) => matchesExactSearchPhrase(
                  [
                    i.title,
                    i.note ?? '',
                    i.originalFileName,
                    i.extension,
                    i.kind.label,
                    catalog.folderPathLabel(i.folderId),
                  ],
                  query,
                ),
              )
              .toList();
        }

        visibleItems.sort((a, b) {
          switch (_sortMode) {
            case _VaultSortMode.newest:
              return b.createdAt.compareTo(a.createdAt);
            case _VaultSortMode.oldest:
              return a.createdAt.compareTo(b.createdAt);
            case _VaultSortMode.nameAsc:
              return a.title.toLowerCase().compareTo(b.title.toLowerCase());
            case _VaultSortMode.largest:
              return b.sizeBytes.compareTo(a.sizeBytes);
            case _VaultSortMode.starredFirst:
              if (a.isStarred != b.isStarred) return a.isStarred ? -1 : 1;
              return b.createdAt.compareTo(a.createdAt);
          }
        });

        final isCompletelyEmpty =
            catalog.folders.isEmpty && catalog.items.isEmpty;
        final hasActiveFilter =
            query.isNotEmpty || _kindFilter != null || _starredOnly;

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. HEADER + THANH TASKBAR PHẦN & MỤC NHỎ KÉO THẢ + BỘ LỌC
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StaggeredFadeSlide(
                      index: 0,
                      child: _buildHeaderAndTaskbarCard(
                        catalog: catalog,
                        currentFolder: currentFolder,
                        breadcrumbs: breadcrumbs,
                        activeRootId: activeRootId,
                        rootFolders: rootFolders,
                        childFolders: childFolders,
                        query: query,
                        isDark: isDark,
                      ),
                    ),
                    if (_importing) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: kVaultGold.withValues(
                            alpha: isDark ? 0.18 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: kVaultGold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: kVaultGold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _importStatus.isEmpty
                                    ? 'Đang sao chép tệp gốc HD vào máy...'
                                    : _importStatus,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.2,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // 2. NỘI DUNG HIỂN THỊ TRỰC TIẾP (FEED KIỂU KHOẢNH KHẮC / LƯỚI ẢNH)
            if (isCompletelyEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                sliver: SliverToBoxAdapter(
                  child: _buildEmptyVaultStarterCard(isDark: isDark),
                ),
              )
            else if (visibleItems.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                sliver: SliverToBoxAdapter(
                  child: _buildEmptyFolderItemsHint(
                    currentFolder: currentFolder,
                    hasFilter: hasActiveFilter,
                    isDark: isDark,
                  ),
                ),
              )
            else if (_viewMode == _VaultViewMode.feed)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                sliver: SliverList.separated(
                  itemCount: visibleItems.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (ctx, i) {
                    final item = visibleItems[i];
                    return _buildFeedPostCard(
                      item: item,
                      allVisible: visibleItems,
                      catalog: catalog,
                      currentFolder: currentFolder,
                      isDark: isDark,
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 104),
                sliver: SliverGrid.builder(
                  itemCount: visibleItems.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _gridColumns,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: _gridColumns == 2 ? 0.84 : 0.94,
                  ),
                  itemBuilder: (ctx, i) => _buildItemGridTile(
                    item: visibleItems[i],
                    allVisible: visibleItems,
                    isDark: isDark,
                    compact: _gridColumns >= 3,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // HEADER & THANH PHẦN / MỤC NHỎ DẠNG TASKBAR NGANG KÉO THẢ
  // ===========================================================================

  Widget _buildHeaderAndTaskbarCard({
    required VaultCatalogSnapshot catalog,
    required VaultFolderModel? currentFolder,
    required List<VaultFolderModel> breadcrumbs,
    required String? activeRootId,
    required List<VaultFolderModel> rootFolders,
    required List<VaultFolderModel> childFolders,
    required String query,
    required bool isDark,
  }) {
    final accent =
        currentFolder != null ? colorFromHex(currentFolder.colorHex) : kVaultGold;
    final directItemsCount = currentFolder != null
        ? catalog.itemsInFolder(currentFolder.id).length
        : 0;
    final subtreeStats = currentFolder != null
        ? catalog.statsForFolder(currentFolder.id)
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.34 : 0.26),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Tiêu đề + Nút Tải lên & Ghi âm nhanh (kiểu Khoảnh khắc)
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: accent,
                child: const Icon(
                  Icons.folder_special_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kho Lưu Trữ Cá Nhân',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${catalog.items.length} mục · ${catalog.formattedTotalSize} trên máy · 100% gốc HD',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.2,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'Ghi âm trực tiếp',
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: _importing ? null : _openVoiceRecorder,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              BouncyTap(
                onTap: _importing ? () {} : _openUploadPickerSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Tải lên',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),

          // 2. THANH PHẦN CHÍNH (TASKBAR NGANG — ẤN CHUYỂN & GIỮ KÉO SẮP XẾP)
          SizedBox(
            height: 42,
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const _VaultProgressiveDragScrollPhysics(),
              autoScrollerVelocityScalar: 2.8,
              buildDefaultDragHandles: false,
              proxyDecorator: _buildSectionDragProxy,
              header: Padding(
                padding: const EdgeInsets.only(right: 7),
                child: Center(
                  child: _VaultTaskbarChip(
                    title: 'Tất cả',
                    count: catalog.items.length,
                    icon: Icons.auto_awesome_motion_rounded,
                    color: kVaultGold,
                    active: currentFolder == null,
                    onTap: () => _selectFolder(null),
                  ),
                ),
              ),
              footer: Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _openFolderEditor(parentIdOverride: null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: isDark
                          ? AppTheme.darkSubtleSurface
                          : const Color(0xFFFFFBEB),
                      border: Border.all(
                        color: kVaultGold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.create_new_folder_outlined,
                          size: 14,
                          color: kVaultGold,
                        ),
                        SizedBox(width: 4),
                        Text(
                          '+ Phần mới',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: kVaultGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              itemCount: rootFolders.length,
              onReorderItem: (oldIdx, newIdx) => _handleReorderFolders(
                parentId: null,
                currentSiblings: rootFolders,
                oldIdx: oldIdx,
                newIdx: newIdx,
              ),
              itemBuilder: (ctx, idx) {
                final folder = rootFolders[idx];
                final isSelectedRoot = activeRootId == folder.id;
                final fStats = catalog.statsForFolder(folder.id);
                final fColor = colorFromHex(folder.colorHex);
                return ReorderableDelayedDragStartListener(
                  key: ValueKey('vault_root_tab_${folder.id}'),
                  index: idx,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: Center(
                      child: _VaultTaskbarChip(
                        title: folder.name,
                        count: fStats.totalItems,
                        icon: VisualIcons.resolve(
                          iconKey: folder.iconKey,
                          fallbackText: folder.name,
                        ).icon,
                        color: fColor,
                        active: isSelectedRoot,
                        isStarred: folder.isStarred,
                        onTap: () => _selectFolder(folder.id),
                        onManageTap: isSelectedRoot
                            ? () => _openFolderManageSheet(folder)
                            : null,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. THANH MỤC NHỎ (SUB-TASKBAR KÉO THẢ KHI ĐANG CHỌN 1 PHẦN / MỤC NHỎ)
          if (currentFolder != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.11 : 0.06),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: accent.withValues(alpha: isDark ? 0.28 : 0.20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Breadcrumb khi lồng sâu >= 2 tầng (VD: Meme › Meme Mèo)
                  if (breadcrumbs.length >= 2) ...[
                    Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _selectFolder(currentFolder.parentId),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 16,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (int i = 0; i < breadcrumbs.length; i++) ...[
                                  if (i > 0)
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 15,
                                      color: Colors.grey.shade400,
                                    ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(6),
                                    onTap: i == breadcrumbs.length - 1
                                        ? null
                                        : () =>
                                            _selectFolder(breadcrumbs[i].id),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 2,
                                      ),
                                      child: Text(
                                        breadcrumbs[i].name,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight:
                                              i == breadcrumbs.length - 1
                                                  ? FontWeight.w900
                                                  : FontWeight.w700,
                                          color: i == breadcrumbs.length - 1
                                              ? accent
                                              : Colors.grey.shade500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _openFolderManageSheet(currentFolder),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.tune_rounded,
                              size: 16,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                  ],

                  // Thanh Mục nhỏ kéo thả ngang
                  SizedBox(
                    height: 36,
                    child: ReorderableListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const _VaultProgressiveDragScrollPhysics(),
                      autoScrollerVelocityScalar: 2.8,
                      buildDefaultDragHandles: false,
                      proxyDecorator: _buildSectionDragProxy,
                      header: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _VaultTaskbarChip(
                                title: childFolders.isNotEmpty
                                    ? 'Tất cả mục nhỏ'
                                    : currentFolder.name,
                                count: subtreeStats?.totalItems ?? 0,
                                icon: Icons.layers_rounded,
                                color: accent,
                                active: _includeSubfolderItems,
                                compact: true,
                                onTap: () => setState(
                                  () => _includeSubfolderItems = true,
                                ),
                              ),
                              if (childFolders.isNotEmpty &&
                                  directItemsCount > 0) ...[
                                const SizedBox(width: 6),
                                _VaultTaskbarChip(
                                  title: 'Chỉ mục này',
                                  count: directItemsCount,
                                  icon: Icons.folder_open_rounded,
                                  color: accent,
                                  active: !_includeSubfolderItems,
                                  compact: true,
                                  onTap: () => setState(
                                    () => _includeSubfolderItems = false,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      footer: Center(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _openFolderEditor(
                            parentIdOverride: currentFolder.id,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: isDark
                                  ? AppTheme.darkCardSurface
                                  : Colors.white,
                              border: Border.all(
                                color: accent.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  size: 14,
                                  color: accent,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '+ Mục nhỏ',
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
                      ),
                      itemCount: childFolders.length,
                      onReorderItem: (oldIdx, newIdx) => _handleReorderFolders(
                        parentId: currentFolder.id,
                        currentSiblings: childFolders,
                        oldIdx: oldIdx,
                        newIdx: newIdx,
                      ),
                      itemBuilder: (ctx, idx) {
                        final sub = childFolders[idx];
                        final subStats = catalog.statsForFolder(sub.id);
                        final subColor = colorFromHex(sub.colorHex);
                        return ReorderableDelayedDragStartListener(
                          key: ValueKey('vault_sub_tab_${sub.id}'),
                          index: idx,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Center(
                              child: _VaultTaskbarChip(
                                title: sub.name,
                                count: subStats.totalItems,
                                icon: VisualIcons.resolve(
                                  iconKey: sub.iconKey,
                                  fallbackText: sub.name,
                                ).icon,
                                color: subColor,
                                active: false,
                                isStarred: sub.isStarred,
                                compact: true,
                                onTap: () => _selectFolder(sub.id),
                                onManageTap: () => _openFolderManageSheet(sub),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (rootFolders.length >= 2 || childFolders.length >= 2) ...[
            const SizedBox(height: 5),
            Text(
              'Chạm để chuyển phần · Nhấn giữ & kéo ngang để đổi vị trí',
              style: TextStyle(
                fontSize: 10.3,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ],

          const SizedBox(height: 10),

          // 4. HÀNG LỌC NHANH & CHUYỂN CHẾ ĐỘ XEM (FEED KIỂU KHOẢNH KHẮC <-> LƯỚI)
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      PopupMenuButton<_VaultSortMode>(
                        tooltip: 'Sắp xếp',
                        initialValue: _sortMode,
                        onSelected: (m) => setState(() => _sortMode = m),
                        itemBuilder: (_) => _VaultSortMode.values
                            .map(
                              (m) => PopupMenuItem<_VaultSortMode>(
                                value: m,
                                child: Row(
                                  children: [
                                    Icon(
                                      m == _sortMode
                                          ? Icons.check_rounded
                                          : Icons.sort_rounded,
                                      size: 16,
                                      color: m == _sortMode ? kVaultGold : null,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      m.label,
                                      style: TextStyle(
                                        fontWeight: m == _sortMode
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        child: _VaultFilterPill(
                          icon: Icons.sort_rounded,
                          label: _sortMode.label,
                          active: _sortMode != _VaultSortMode.newest,
                          accent: kVaultGold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _VaultFilterPill(
                        icon: _showSearch || query.isNotEmpty
                            ? Icons.search_off_rounded
                            : Icons.search_rounded,
                        label: query.isNotEmpty ? 'Đang tìm' : 'Tìm',
                        active: _showSearch || query.isNotEmpty,
                        accent: AppTheme.aquaSplashDeep,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (_showSearch) {
                              _showSearch = false;
                              _searchCtrl.clear();
                              _searchWholeVault = false;
                            } else {
                              _showSearch = true;
                            }
                          });
                        },
                      ),
                      const SizedBox(width: 6),
                      _VaultFilterPill(
                        icon: Icons.star_rounded,
                        label: 'Sao',
                        active: _starredOnly,
                        accent: const Color(0xFFEAB308),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _starredOnly = !_starredOnly);
                        },
                      ),
                      for (final k in VaultMediaKind.values) ...[
                        const SizedBox(width: 6),
                        _VaultFilterPill(
                          icon: k.icon,
                          label: k.label,
                          active: _kindFilter == k,
                          accent: k.color,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(
                              () => _kindFilter = _kindFilter == k ? null : k,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Nút chuyển Bình thường (Feed Khoảnh khắc) <-> Ô lưới
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.darkSubtleSurface
                      : const Color(0xFFEAF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _VaultModeIconBtn(
                      icon: Icons.view_agenda_outlined,
                      tooltip: 'Hiển thị trực tiếp kiểu Khoảnh khắc',
                      active: _viewMode == _VaultViewMode.feed,
                      accent: accent,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _viewMode = _VaultViewMode.feed);
                      },
                    ),
                    _VaultModeIconBtn(
                      icon: Icons.grid_view_rounded,
                      tooltip: 'Hiển thị dạng ô lưới',
                      active: _viewMode == _VaultViewMode.grid,
                      accent: accent,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _viewMode = _VaultViewMode.grid);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Ô tìm kiếm nhanh khi bật nút "Tìm"
          if (_showSearch) ...[
            const SizedBox(height: 9),
            TextField(
              controller: _searchCtrl,
              maxLength: 80,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                counterText: '',
                hintText: _searchWholeVault
                    ? 'Tìm chính xác toàn bộ Kho...'
                    : 'Tìm theo tên, ghi chú, đuôi tệp...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: AppTheme.aquaSplashDeep,
                ),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded, size: 17),
                      )
                    : null,
              ),
            ),
            if (query.isNotEmpty && currentFolder != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    label: const Text('Trong mục này'),
                    selected: !_searchWholeVault,
                    onSelected: (_) =>
                        setState(() => _searchWholeVault = false),
                    visualDensity: VisualDensity.compact,
                  ),
                  ChoiceChip(
                    label: const Text('Toàn bộ kho'),
                    selected: _searchWholeVault,
                    onSelected: (_) => setState(() => _searchWholeVault = true),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ],

          // Tùy chọn số cột khi đang ở chế độ Ô lưới
          if (_viewMode == _VaultViewMode.grid) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Số ô ngang:',
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(width: 8),
                for (final cols in const [2, 3]) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _gridColumns = cols);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _gridColumns == cols
                            ? accent
                            : (isDark
                                ? AppTheme.darkSubtleSurface
                                : AppTheme.lightSubtleSurface),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _gridColumns == cols
                              ? accent
                              : (isDark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder),
                        ),
                      ),
                      child: Text(
                        '$cols ô',
                        style: AppTheme.monoStyle(
                          fontSize: 10.8,
                          fontWeight: FontWeight.w800,
                          color: _gridColumns == cols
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
    );
  }

  // ===========================================================================
  // THẺ HIỂN THỊ TRỰC TIẾP KIỂU KHOẢNH KHẮC (FEED POST CARD)
  // ===========================================================================

  Widget _buildFeedPostCard({
    required VaultItemModel item,
    required List<VaultItemModel> allVisible,
    required VaultCatalogSnapshot catalog,
    required VaultFolderModel? currentFolder,
    required bool isDark,
  }) {
    final itemFolder = catalog.folderById(item.folderId);
    final folderPath = catalog.folderPathLabel(item.folderId);
    final showFolderTag = itemFolder != null &&
        (currentFolder == null || item.folderId != currentFolder.id);
    final createdLabel =
        '${AppDateUtils.formatVn(AppDateUtils.toIsoDate(item.createdAt))} · ${item.createdAt.hour.toString().padLeft(2, '0')}:${item.createdAt.minute.toString().padLeft(2, '0')}';

    Widget mediaStage;
    switch (item.kind) {
      case VaultMediaKind.image:
        mediaStage = VaultInlineImagePreview(
          key: ValueKey('img_${item.id}'),
          item: item,
          service: widget.service,
          onOpenFullscreen: () => _openItemViewer(item, allVisible),
        );
      case VaultMediaKind.video:
        mediaStage = VaultInlineVideoPlayer(
          key: ValueKey('vid_${item.id}'),
          item: item,
          service: widget.service,
          onOpenFullscreen: () => _openItemViewer(item, allVisible),
        );
      case VaultMediaKind.audio:
        mediaStage = VaultInlineAudioPlayer(
          key: ValueKey('aud_${item.id}'),
          item: item,
          service: widget.service,
          onOpenFullscreen: () => _openItemViewer(item, allVisible),
        );
      case VaultMediaKind.document:
      case VaultMediaKind.other:
        mediaStage = VaultInlineDocumentPreview(
          key: ValueKey('doc_${item.id}'),
          item: item,
          service: widget.service,
          onOpenViewer: () => _openItemViewer(item, allVisible),
          onShareOrOpen: () => _shareOrOpenItem(item),
          onNotify: widget.onNotify,
        );
    }

    return Container(
      key: ValueKey('vault_feed_${item.id}'),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nội dung trực tiếp sắc nét (Ảnh HD / Video phát ngay / Sóng ghi âm / Nội dung văn bản)
            mediaStage,

            // Phần tiêu đề, ghi chú & thao tác kiểu Khoảnh khắc
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _openItemViewer(item, allVisible),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '$createdLabel · ${item.upperExt} · ${item.formattedSize}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: item.isStarred ? 'Bỏ đánh sao' : 'Đánh dấu sao',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => widget.service.toggleItemStar(item.id),
                        icon: Icon(
                          item.isStarred
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 21,
                          color: item.isStarred
                              ? const Color(0xFFEAB308)
                              : Colors.grey.shade400,
                        ),
                      ),
                      _buildItemPopupMenu(item: item),
                    ],
                  ),
                  if (showFolderTag) ...[
                    const SizedBox(height: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => _selectFolder(itemFolder.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: colorFromHex(itemFolder.colorHex)
                              .withValues(alpha: isDark ? 0.22 : 0.12),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.folder_rounded,
                              size: 12.5,
                              color: colorFromHex(itemFolder.colorHex),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                folderPath,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : colorFromHex(itemFolder.colorHex),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (item.note != null && item.note!.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _openItemViewer(item, allVisible),
                      child: Text(
                        item.note!,
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.48,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? Colors.grey.shade200
                              : const Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  // Thanh thao tác nhanh gọn (Lưu về máy / Chia sẻ / Sửa / Chuyển mục)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _feedActionChip(
                          icon: Icons.download_rounded,
                          label: (item.kind == VaultMediaKind.image ||
                                  item.kind == VaultMediaKind.video)
                              ? 'Lưu Thư viện'
                              : 'Lưu Downloads',
                          color: AppTheme.accentEmerald,
                          isDark: isDark,
                          onTap: () => _exportItemToDevice(item),
                        ),
                        const SizedBox(width: 6),
                        _feedActionChip(
                          icon: Icons.share_rounded,
                          label: 'Chia sẻ',
                          color: AppTheme.aquaSplashDeep,
                          isDark: isDark,
                          onTap: () => _shareOrOpenItem(item),
                        ),
                        const SizedBox(width: 6),
                        _feedActionChip(
                          icon: Icons.edit_outlined,
                          label: 'Ghi chú',
                          color: kVaultGold,
                          isDark: isDark,
                          onTap: () => _openItemEditor(item),
                        ),
                        const SizedBox(width: 6),
                        _feedActionChip(
                          icon: Icons.drive_file_move_outlined,
                          label: 'Chuyển phần',
                          color: const Color(0xFF6366F1),
                          isDark: isDark,
                          onTap: () => _openMovePicker(itemToMove: item),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feedActionChip({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5.5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.09),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.5, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // CHẾ ĐỘ Ô LƯỚI (GRID) & TRẠNG THÁI TRỐNG
  // ===========================================================================

  Widget _buildItemGridTile({
    required VaultItemModel item,
    required List<VaultItemModel> allVisible,
    required bool isDark,
    required bool compact,
  }) {
    final accent = item.kind.color;
    return BouncyTap(
      scaleDown: 0.97,
      onTap: () => _openItemViewer(item, allVisible),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCardSurface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildGridPreviewSurface(
              item: item,
              accent: accent,
              isDark: isDark,
              compact: compact,
            ),
            Positioned(
              top: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.62),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.kind.icon, size: 10.5, color: Colors.white),
                    const SizedBox(width: 3),
                    Text(
                      item.upperExt,
                      style: AppTheme.monoStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (item.isStarred)
              const Positioned(
                top: 6,
                right: 6,
                child: Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: Color(0xFFFACC15),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(7, 14, 7, 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 10.5 : 11.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridPreviewSurface({
    required VaultItemModel item,
    required Color accent,
    required bool isDark,
    required bool compact,
  }) {
    if (item.kind == VaultMediaKind.image ||
        (item.kind == VaultMediaKind.video && item.thumbFileName != null)) {
      return FutureBuilder<Uint8List?>(
        future: _thumbFutureFor(item),
        builder: (ctx, snap) {
          final bytes = snap.data;
          if (bytes != null && bytes.isNotEmpty) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  cacheWidth: compact ? 240 : 420,
                  filterQuality: FilterQuality.medium,
                ),
                if (item.kind == VaultMediaKind.video)
                  Center(
                    child: CircleAvatar(
                      radius: compact ? 15 : 21,
                      backgroundColor: Colors.black.withValues(alpha: 0.56),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: compact ? 20 : 28,
                      ),
                    ),
                  ),
              ],
            );
          }
          return _buildKindFallbackBox(
            item: item,
            accent: accent,
            isDark: isDark,
            compact: compact,
          );
        },
      );
    }
    return _buildKindFallbackBox(
      item: item,
      accent: accent,
      isDark: isDark,
      compact: compact,
    );
  }

  Widget _buildKindFallbackBox({
    required VaultItemModel item,
    required Color accent,
    required bool isDark,
    required bool compact,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: isDark ? 0.30 : 0.16),
            accent.withValues(alpha: isDark ? 0.12 : 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          item.kind == VaultMediaKind.video
              ? Icons.play_circle_fill_rounded
              : item.kind.icon,
          color: accent,
          size: compact ? 30 : 42,
        ),
      ),
    );
  }

  Widget _buildEmptyVaultStarterCard({required bool isDark}) {
    return DepthCard(
      accentGlow: kVaultGold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: kVaultGold.withValues(alpha: 0.16),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: kVaultGold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kho Lưu Trữ của bạn đang sẵn sàng!',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Tạo Phần trên thanh đầu (VD: Meme, Mẹo vặt) → thêm Mục nhỏ → tải Video, Ảnh, Ghi âm HD xem trực tiếp như Khoảnh khắc.',
                      style: TextStyle(fontSize: 11.5, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Tạo nhanh 1 chạm các phần gợi ý:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final tpl in _kStarterTemplates)
                ActionChip(
                  avatar: Icon(
                    VisualIcons.resolve(iconKey: tpl.icon).icon,
                    size: 16,
                    color: colorFromHex(tpl.color),
                  ),
                  label: Text(
                    '+ ${tpl.name}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () async {
                    final created = await widget.service.createFolder(
                      name: tpl.name,
                      colorHex: tpl.color,
                      iconKey: tpl.icon,
                      description: tpl.desc,
                    );
                    SoundFeedbackService.instance.playPop();
                    if (mounted) {
                      setState(() {
                        _currentFolderId = created.id;
                        _includeSubfolderItems = true;
                      });
                    }
                    widget.onNotify(
                      'Đã tạo phần "${tpl.name}" trên thanh đầu! Bạn có thể tải tệp lên hoặc bấm "+ Mục nhỏ".',
                      color: kVaultGold,
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFolderItemsHint({
    required VaultFolderModel? currentFolder,
    required bool hasFilter,
    required bool isDark,
  }) {
    final accent =
        currentFolder != null ? colorFromHex(currentFolder.colorHex) : kVaultGold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: accent.withValues(alpha: 0.14),
            child: Icon(
              hasFilter
                  ? Icons.filter_alt_off_rounded
                  : Icons.perm_media_rounded,
              size: 26,
              color: accent,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hasFilter
                ? 'Không có nội dung nào khớp bộ lọc / từ khóa hiện tại.'
                : (currentFolder == null
                    ? 'Chưa có video, ảnh hay ghi âm nào trong Kho.'
                    : '"${currentFolder.name}" chưa có nội dung nào.'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            hasFilter
                ? 'Thử xóa từ khóa hoặc chuyển về bộ lọc Tất cả.'
                : 'Mọi ảnh, video, ghi âm tải lên sẽ hiển thị sắc nét trực tiếp ngay tại đây — 100% lưu trên máy, không giảm dung lượng.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          if (hasFilter)
            FilledButton.icon(
              onPressed: () {
                _searchCtrl.clear();
                setState(() {
                  _kindFilter = null;
                  _starredOnly = false;
                  _showSearch = false;
                  _searchWholeVault = false;
                });
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.aquaSplashDeep,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
              label: const Text('Xóa bộ lọc'),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _importing ? null : _openUploadPickerSheet,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.upload_file_rounded, size: 17),
                  label: const Text(
                    'Tải Video / Ảnh / Tệp',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                if (currentFolder != null)
                  OutlinedButton.icon(
                    onPressed: () => _openFolderEditor(
                      parentIdOverride: currentFolder.id,
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.create_new_folder_outlined, size: 17),
                    label: const Text(
                      'Tạo Mục nhỏ',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildItemPopupMenu({required VaultItemModel item}) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      iconSize: 19,
      onSelected: (action) async {
        if (action == 'edit') {
          await _openItemEditor(item);
        } else if (action == 'star') {
          await widget.service.toggleItemStar(item.id);
        } else if (action == 'move') {
          await _openMovePicker(itemToMove: item);
        } else if (action == 'export') {
          await _exportItemToDevice(item);
        } else if (action == 'share') {
          await _shareOrOpenItem(item);
        } else if (action == 'delete') {
          await _confirmDeleteItem(item);
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_rounded, size: 17),
              SizedBox(width: 8),
              Text('Sửa tên & ghi chú'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'star',
          child: Row(
            children: [
              Icon(
                item.isStarred ? Icons.star_border_rounded : Icons.star_rounded,
                size: 17,
              ),
              const SizedBox(width: 8),
              Text(item.isStarred ? 'Bỏ đánh sao' : 'Đánh dấu sao'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'move',
          child: Row(
            children: [
              Icon(Icons.drive_file_move_rounded, size: 17),
              SizedBox(width: 8),
              Text('Chuyển sang Phần / Mục khác'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'export',
          child: Row(
            children: [
              Icon(Icons.download_rounded, size: 17),
              SizedBox(width: 8),
              Text('Lưu ra Thư viện / Downloads'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'share',
          child: Row(
            children: [
              Icon(Icons.share_rounded, size: 17),
              SizedBox(width: 8),
              Text('Mở / Chia sẻ'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete_outline_rounded,
                size: 17,
                color: AppTheme.accentCoral,
              ),
              SizedBox(width: 8),
              Text(
                'Xóa khỏi máy',
                style: TextStyle(color: AppTheme.accentCoral),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// CÁC CHIP TASKBAR PHẦN / MỤC NHỎ & NÚT LỌC
// =============================================================================

class _VaultTaskbarChip extends StatelessWidget {
  const _VaultTaskbarChip({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.active,
    required this.onTap,
    this.isStarred = false,
    this.compact = false,
    this.onManageTap,
  });

  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final bool active;
  final bool isStarred;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback? onManageTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(compact ? 11 : 13),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 11,
            vertical: compact ? 5 : 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(compact ? 11 : 13),
            color: active
                ? color
                : (isDark
                    ? AppTheme.darkSubtleSurface
                    : const Color(0xFFF1F5F9)),
            border: Border.all(
              color: active
                  ? color
                  : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: compact ? 13.5 : 15,
                color: active ? Colors.white : color,
              ),
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: compact ? 120 : 145),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11.2 : 12,
                    fontWeight: FontWeight.w800,
                    color: active
                        ? Colors.white
                        : (isDark ? Colors.white : const Color(0xFF0F172A)),
                  ),
                ),
              ),
              if (isStarred) ...[
                const SizedBox(width: 3),
                Icon(
                  Icons.star_rounded,
                  size: 12,
                  color: active ? Colors.amber.shade200 : const Color(0xFFEAB308),
                ),
              ],
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: active
                      ? Colors.white.withValues(alpha: 0.24)
                      : color.withValues(alpha: isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$count',
                  style: AppTheme.monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: active ? Colors.white : color,
                  ),
                ),
              ),
              if (onManageTap != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onManageTap,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 13.5,
                      color: active ? Colors.white : color,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _VaultFilterPill extends StatelessWidget {
  const _VaultFilterPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.accent,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        color: active
            ? accent.withValues(alpha: isDark ? 0.28 : 0.16)
            : (isDark
                ? AppTheme.darkSubtleSurface
                : AppTheme.lightSubtleSurface),
        border: Border.all(
          color: active
              ? accent
              : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: active ? accent : Colors.grey),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.2,
              fontWeight: FontWeight.w800,
              color: active
                  ? (isDark ? Colors.white : accent)
                  : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return pill;
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: pill,
    );
  }
}

class _VaultModeIconBtn extends StatelessWidget {
  const _VaultModeIconBtn({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: active ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 16,
            color: active ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// SHEET TẠO / SỬA PHẦN & TỆP (QUẢN LÝ CONTROLLER AN TOÀN TRONG STATE)
// =============================================================================

class _VaultFolderEditorSheet extends StatefulWidget {
  const _VaultFolderEditorSheet({
    required this.service,
    required this.editing,
    required this.parentId,
    required this.parentFolder,
    required this.onNotify,
  });

  final VaultLocalService service;
  final VaultFolderModel? editing;
  final String? parentId;
  final VaultFolderModel? parentFolder;
  final void Function(String message, {Color color}) onNotify;

  @override
  State<_VaultFolderEditorSheet> createState() =>
      _VaultFolderEditorSheetState();
}

class _VaultFolderEditorSheetState extends State<_VaultFolderEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late String _colorHex;
  late String _iconKey;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.editing?.name ?? '');
    _descCtrl = TextEditingController(text: widget.editing?.description ?? '');
    _colorHex = widget.editing?.colorHex ?? '#F59E0B';
    _iconKey = widget.editing?.iconKey ?? 'folder';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing;
    final parentFolder = widget.parentFolder;
    final isSubfolder = parentFolder != null;
    final sheetTitle = editing != null
        ? (editing.isRoot ? 'Chỉnh sửa Phần' : 'Chỉnh sửa Mục nhỏ')
        : (isSubfolder
            ? 'Tạo Mục nhỏ trong "${parentFolder.name}"'
            : 'Tạo Phần lưu trữ mới');
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
                  VisualIconBadge(
                    preset: VisualIcons.resolve(iconKey: _iconKey),
                    overrideColor: colorFromHex(_colorHex),
                    size: 40,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sheetTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          isSubfolder
                              ? 'Mục nhỏ nằm trong: ${widget.service.snapshot.folderPathLabel(widget.parentId)}'
                              : 'Xuất hiện trên thanh Phần đầu trang, kéo thả đổi vị trí được',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                maxLength: 50,
                autofocus: editing == null,
                decoration: InputDecoration(
                  labelText: isSubfolder ? 'Tên mục nhỏ *' : 'Tên phần *',
                  hintText: isSubfolder
                      ? 'VD: Meme Mèo, Meme Game, Video hài 2026...'
                      : 'VD: Meme, Mẹo vặt, Ghi âm hay, Tài liệu...',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descCtrl,
                maxLength: 200,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Mô tả ngắn (tùy chọn)',
                  hintText: 'Ghi chú nội dung lưu trong mục này...',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              ColorPickerRow(
                label: 'Màu nhận diện',
                selectedHex: _colorHex,
                onChanged: (hex) => setState(() => _colorHex = hex),
              ),
              const SizedBox(height: 12),
              const Text(
                'Biểu tượng',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              VisualIconPicker(
                selectedKey: _iconKey,
                onSelected: (preset) => setState(() => _iconKey = preset.key),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  final title = _nameCtrl.text.trim();
                  if (title.isEmpty) return;
                  VaultFolderModel? result;
                  if (editing != null) {
                    await widget.service.updateFolder(
                      editing.copyWith(
                        name: title,
                        description: _descCtrl.text.trim().isEmpty
                            ? null
                            : _descCtrl.text.trim(),
                        clearDescription: _descCtrl.text.trim().isEmpty,
                        colorHex: _colorHex,
                        iconKey: _iconKey,
                      ),
                    );
                    widget.onNotify('Đã cập nhật "$title"', color: kVaultGold);
                  } else {
                    result = await widget.service.createFolder(
                      name: title,
                      parentId: widget.parentId,
                      colorHex: _colorHex,
                      iconKey: _iconKey,
                      description: _descCtrl.text.trim(),
                    );
                    SoundFeedbackService.instance.playPop();
                    widget.onNotify(
                      isSubfolder
                          ? 'Đã tạo mục nhỏ "$title"!'
                          : 'Đã tạo phần "$title"!',
                      color: kVaultGold,
                    );
                  }
                  if (context.mounted) Navigator.pop(context, result);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: kVaultGold,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: Icon(
                  editing != null
                      ? Icons.save_rounded
                      : Icons.create_new_folder_rounded,
                  size: 19,
                ),
                label: Text(
                  editing != null
                      ? 'Lưu thay đổi'
                      : (isSubfolder ? 'Tạo Mục nhỏ' : 'Tạo Phần mới'),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VaultItemEditorSheet extends StatefulWidget {
  const _VaultItemEditorSheet({
    required this.service,
    required this.item,
    required this.onNotify,
  });

  final VaultLocalService service;
  final VaultItemModel item;
  final void Function(String message, {Color color}) onNotify;

  @override
  State<_VaultItemEditorSheet> createState() => _VaultItemEditorSheetState();
}

class _VaultItemEditorSheetState extends State<_VaultItemEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item.title);
    _noteCtrl = TextEditingController(text: widget.item.note ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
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
                  Icon(item.kind.icon, color: item.kind.color, size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Sửa tên & Ghi chú',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề hiển thị *',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteCtrl,
                maxLength: 1000,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú / Mẹo vặt / Nguồn meme (tùy chọn)',
                  hintText: 'Ghi chú thêm để sau này tìm kiếm cực nhanh...',
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  final nextTitle = _titleCtrl.text.trim();
                  if (nextTitle.isEmpty) return;
                  final nextNote = _noteCtrl.text.trim();
                  await widget.service.updateItem(
                    item.copyWith(
                      title: nextTitle,
                      note: nextNote.isEmpty ? null : nextNote,
                      clearNote: nextNote.isEmpty,
                    ),
                  );
                  if (context.mounted) Navigator.pop(context);
                  widget.onNotify(
                    'Đã cập nhật thông tin mục lưu trữ',
                    color: AppTheme.accentEmerald,
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: kVaultGold,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text(
                  'Lưu thay đổi',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
