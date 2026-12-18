import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' show ValueNotifier;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/vault_model.dart';
import 'device_bridge_service.dart';
import 'local_media_store.dart';

/// Dịch vụ **Kho Lưu Trữ Cá Nhân 100% Cục Bộ** (`Personal Local Vault`):
/// - Toàn bộ video, ảnh, ghi âm & tài liệu đa định dạng được lưu **nguyên gốc 100% HD không nén**
///   trên bộ nhớ thiết bị (`lifelog_media/personal_vault_{uid}`), **0 byte tải lên Cloud Firestore**.
/// - Danh mục Phần / Mục nhỏ lồng nhiều cấp (`catalog.json`) lưu cục bộ theo `uid` + dự phòng `SharedPreferences`.
class VaultLocalService {
  VaultLocalService({required this.uid});

  final String uid;

  String get filesNamespace => 'personal_vault_$uid';
  String get thumbsNamespace => 'personal_vault_thumbs_$uid';
  String get metaNamespace => 'personal_vault_meta_$uid';
  String get _prefKey => 'lifelog_personal_vault_catalog_v1_$uid';
  static const String _catalogFileName = 'catalog.json';

  final ValueNotifier<VaultCatalogSnapshot> catalogNotifier =
      ValueNotifier<VaultCatalogSnapshot>(VaultCatalogSnapshot.empty);

  VaultCatalogSnapshot get snapshot => catalogNotifier.value;

  int _idSeq = 0;
  String _nextId(String prefix) {
    _idSeq += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idSeq';
  }

  /// Tải danh mục Kho Lưu Trữ từ bộ nhớ thiết bị.
  Future<VaultCatalogSnapshot> load() async {
    String? raw = await LocalMediaStore.instance.readTextDocument(
      metaNamespace,
      _catalogFileName,
    );
    if (raw == null || raw.trim().isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        raw = prefs.getString(_prefKey);
      } catch (_) {}
    }
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final loaded = VaultCatalogSnapshot.fromJson(
            Map<String, dynamic>.from(decoded),
          );
          catalogNotifier.value = loaded;
          return loaded;
        }
      } catch (_) {}
    }
    catalogNotifier.value = VaultCatalogSnapshot.empty;
    return VaultCatalogSnapshot.empty;
  }

  Future<void> _persist(VaultCatalogSnapshot next) async {
    catalogNotifier.value = next;
    final encoded = jsonEncode(next.toJson());
    try {
      await LocalMediaStore.instance.writeTextDocument(
        metaNamespace,
        _catalogFileName,
        encoded,
      );
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, encoded);
    } catch (_) {}
  }

  // ===========================================================================
  // QUẢN LÝ PHẦN & MỤC NHỎ (LỒNG NHIỀU CẤP)
  // ===========================================================================

  Future<VaultFolderModel> createFolder({
    required String name,
    String? parentId,
    required String colorHex,
    String? iconKey,
    String? description,
  }) async {
    final cleanName = name.trim();
    final now = DateTime.now();
    final siblings = snapshot.childFoldersOf(parentId);
    final minOrder = siblings.isEmpty
        ? 0
        : siblings.map((f) => f.sortOrder).reduce((a, b) => a < b ? a : b) - 1;
    final folder = VaultFolderModel(
      id: _nextId('vf'),
      name: cleanName.isEmpty ? 'Phần mới' : cleanName,
      parentId: (parentId == null || parentId.trim().isEmpty)
          ? null
          : parentId.trim(),
      colorHex: colorHex,
      iconKey: iconKey,
      description: (description ?? '').trim().isEmpty
          ? null
          : description!.trim(),
      sortOrder: minOrder,
      createdAt: now,
      updatedAt: now,
    );
    await _persist(
      VaultCatalogSnapshot(
        folders: [folder, ...snapshot.folders],
        items: snapshot.items,
      ),
    );
    return folder;
  }

  Future<void> updateFolder(VaultFolderModel updated) async {
    final nextFolders = snapshot.folders
        .map(
          (f) => f.id == updated.id
              ? updated.copyWith(updatedAt: DateTime.now())
              : f,
        )
        .toList();
    await _persist(
      VaultCatalogSnapshot(folders: nextFolders, items: snapshot.items),
    );
  }

  Future<void> toggleFolderStar(String folderId) async {
    final target = snapshot.folderById(folderId);
    if (target == null) return;
    await updateFolder(target.copyWith(isStarred: !target.isStarred));
  }

  /// Lưu lại thứ tự mới sau khi người dùng giữ & kéo thả sắp xếp các Phần (gốc)
  /// hoặc các Mục nhỏ cùng cấp trên thanh taskbar ngang.
  Future<void> reorderSiblingFolders({
    required String? parentId,
    required List<String> orderedFolderIds,
  }) async {
    final normalizedParent =
        (parentId == null || parentId.trim().isEmpty) ? null : parentId.trim();
    final rankById = <String, int>{};
    for (int i = 0; i < orderedFolderIds.length; i++) {
      rankById[orderedFolderIds[i]] = i;
    }
    int tailOrder = orderedFolderIds.length;
    final nextFolders = snapshot.folders.map((f) {
      if (f.parentId != normalizedParent) return f;
      final nextOrder = rankById[f.id] ?? tailOrder++;
      if (f.sortOrder == nextOrder) return f;
      return f.copyWith(sortOrder: nextOrder);
    }).toList();
    await _persist(
      VaultCatalogSnapshot(folders: nextFolders, items: snapshot.items),
    );
  }

  Future<bool> moveFolder({
    required String folderId,
    required String? targetParentId,
  }) async {
    if (!snapshot.canMoveFolder(
      folderId: folderId,
      targetParentId: targetParentId,
    )) {
      return false;
    }
    final target = snapshot.folderById(folderId);
    if (target == null) return false;
    final cleanParent =
        (targetParentId == null || targetParentId.trim().isEmpty)
            ? null
            : targetParentId.trim();
    await updateFolder(
      target.copyWith(
        parentId: cleanParent,
        clearParent: cleanParent == null,
      ),
    );
    return true;
  }

  /// Xóa Phần / Mục nhỏ cùng toàn bộ mục con và tệp gốc trên bộ nhớ máy (giải phóng 100% dung lượng).
  Future<({int deletedFolders, int deletedItems, int freedBytes})>
      deleteFolderRecursive(String folderId) async {
    final subtreeIds = <String>{
      folderId,
      ...snapshot.descendantFolderIds(folderId),
    };
    final itemsToDelete = snapshot.items
        .where((i) => i.folderId != null && subtreeIds.contains(i.folderId))
        .toList();
    int freed = 0;
    for (final item in itemsToDelete) {
      freed += item.sizeBytes;
      await _deleteItemDiskFiles(item);
    }
    final remainingFolders =
        snapshot.folders.where((f) => !subtreeIds.contains(f.id)).toList();
    final remainingItems = snapshot.items
        .where((i) => i.folderId == null || !subtreeIds.contains(i.folderId))
        .toList();
    await _persist(
      VaultCatalogSnapshot(folders: remainingFolders, items: remainingItems),
    );
    return (
      deletedFolders: subtreeIds.length,
      deletedItems: itemsToDelete.length,
      freedBytes: freed,
    );
  }

  // ===========================================================================
  // TẢI LÊN, GHI ÂM & QUẢN LÝ TỆP ĐA ĐỊNH DẠNG (100% GỐC KHÔNG NÉN)
  // ===========================================================================

  /// Lưu 1 tệp gốc (Ảnh / Video / Ghi âm / PDF / ZIP / Mọi định dạng) trực tiếp vào bộ nhớ máy:
  /// - Ưu tiên sao chép luồng từ `sourcePath` hoặc ghi luồng `byteStream` (streaming — 0 nén, 0 tràn RAM cho video lớn).
  /// - Dự phòng ghi từ `bytes` nếu nguồn là dữ liệu đã đọc sẵn.
  Future<VaultItemModel?> importLocalFile({
    String? sourcePath,
    Stream<Uint8List>? byteStream,
    Uint8List? bytes,
    required String originalFileName,
    String? folderId,
    String? customTitle,
    String? note,
    int? durationMs,
  }) async {
    final cleanOriginal = originalFileName.trim().isEmpty
        ? 'tep_${DateTime.now().millisecondsSinceEpoch}.bin'
        : originalFileName.trim();
    final resolved = VaultFileTypeHelper.resolve(
      fileName: cleanOriginal,
      bytes: bytes,
    );
    final itemId = _nextId('vi');
    final storedFileName = '$itemId.${resolved.ext}';

    String? savedPath;
    int sizeBytes = 0;

    if (sourcePath != null && sourcePath.trim().isNotEmpty) {
      final copied = await LocalMediaStore.instance.copyRawFileFromPath(
        filesNamespace,
        storedFileName,
        sourcePath.trim(),
      );
      savedPath = copied.path;
      sizeBytes = copied.sizeBytes;
    }

    if (sizeBytes <= 0 && byteStream != null) {
      final streamed = await LocalMediaStore.instance.writeRawFileFromStream(
        filesNamespace,
        storedFileName,
        byteStream,
      );
      savedPath = streamed.path;
      sizeBytes = streamed.sizeBytes;
    }

    if (sizeBytes <= 0 && bytes != null && bytes.isNotEmpty) {
      final written = await LocalMediaStore.instance.writeRawFile(
        filesNamespace,
        storedFileName,
        bytes,
      );
      savedPath = written.path;
      sizeBytes = written.sizeBytes;
    }

    if (sizeBytes <= 0) return null;

    // Tạo ảnh bìa xem trước nhỏ riêng cho Video (tệp video gốc vẫn nguyên vẹn 100% không chạm tới)
    String? thumbFileName;
    if (resolved.kind == VaultMediaKind.video &&
        savedPath != null &&
        savedPath.isNotEmpty) {
      final thumbBytes = await DeviceBridgeService.instance
          .extractVideoThumbnail(savedPath, maxWidth: 420);
      if (thumbBytes != null && thumbBytes.isNotEmpty) {
        final thumbName = '$itemId.jpg';
        await LocalMediaStore.instance.writeRawFile(
          thumbsNamespace,
          thumbName,
          thumbBytes,
        );
        thumbFileName = thumbName;
      }
    }

    final now = DateTime.now();
    final fallbackTitle = VaultFileTypeHelper.stripExtension(cleanOriginal);
    final finalTitle = (customTitle ?? '').trim().isNotEmpty
        ? customTitle!.trim()
        : (fallbackTitle.isNotEmpty ? fallbackTitle : cleanOriginal);
    final cleanFolderId =
        (folderId == null || folderId.trim().isEmpty) ? null : folderId.trim();

    final item = VaultItemModel(
      id: itemId,
      folderId: cleanFolderId,
      title: finalTitle,
      note: (note ?? '').trim().isEmpty ? null : note!.trim(),
      kind: resolved.kind,
      originalFileName: cleanOriginal,
      extension: resolved.ext,
      mimeType: resolved.mimeType,
      storedFileName: storedFileName,
      thumbFileName: thumbFileName,
      sizeBytes: sizeBytes,
      durationMs: durationMs,
      createdAt: now,
      updatedAt: now,
    );

    await _persist(
      VaultCatalogSnapshot(
        folders: snapshot.folders,
        items: [item, ...snapshot.items],
      ),
    );
    return item;
  }

  /// Chuẩn bị đường dẫn lưu thẳng tệp ghi âm AAC `.m4a` trên bộ nhớ máy.
  Future<({String itemId, String storedFileName, String? filePath})>
      prepareVoiceRecordingTarget() async {
    final itemId = _nextId('vi');
    final storedFileName = '$itemId.m4a';
    final path = await LocalMediaStore.instance.prepareRawFilePath(
      filesNamespace,
      storedFileName,
    );
    return (itemId: itemId, storedFileName: storedFileName, filePath: path);
  }

  /// Đăng ký bản ghi âm vừa thu xong trực tiếp trên máy vào Kho.
  Future<VaultItemModel> registerRecordedAudio({
    required String itemId,
    required String storedFileName,
    required int sizeBytes,
    required int durationMs,
    String? folderId,
    required String title,
    String? note,
  }) async {
    final now = DateTime.now();
    final cleanTitle = title.trim().isEmpty ? 'Ghi âm mới' : title.trim();
    final safeBase = cleanTitle
        .replaceAll(RegExp(r'[^\p{L}\p{N}_ -]', unicode: true), '_')
        .trim();
    final originalName = '${safeBase.isEmpty ? itemId : safeBase}.m4a';
    final cleanFolderId =
        (folderId == null || folderId.trim().isEmpty) ? null : folderId.trim();
    final item = VaultItemModel(
      id: itemId,
      folderId: cleanFolderId,
      title: cleanTitle,
      note: (note ?? '').trim().isEmpty ? null : note!.trim(),
      kind: VaultMediaKind.audio,
      originalFileName: originalName,
      extension: 'm4a',
      mimeType: 'audio/mp4',
      storedFileName: storedFileName,
      sizeBytes: sizeBytes,
      durationMs: durationMs,
      createdAt: now,
      updatedAt: now,
    );
    await _persist(
      VaultCatalogSnapshot(
        folders: snapshot.folders,
        items: [item, ...snapshot.items],
      ),
    );
    return item;
  }

  Future<void> updateItem(VaultItemModel updated) async {
    final nextItems = snapshot.items
        .map(
          (i) => i.id == updated.id
              ? updated.copyWith(updatedAt: DateTime.now())
              : i,
        )
        .toList();
    await _persist(
      VaultCatalogSnapshot(folders: snapshot.folders, items: nextItems),
    );
  }

  Future<void> toggleItemStar(String itemId) async {
    for (final item in snapshot.items) {
      if (item.id == itemId) {
        await updateItem(item.copyWith(isStarred: !item.isStarred));
        return;
      }
    }
  }

  Future<void> moveItem({
    required String itemId,
    required String? targetFolderId,
  }) async {
    final cleanTarget =
        (targetFolderId == null || targetFolderId.trim().isEmpty)
            ? null
            : targetFolderId.trim();
    for (final item in snapshot.items) {
      if (item.id == itemId) {
        await updateItem(
          item.copyWith(
            folderId: cleanTarget,
            clearFolder: cleanTarget == null,
          ),
        );
        return;
      }
    }
  }

  Future<void> deleteItem(String itemId) async {
    VaultItemModel? target;
    for (final item in snapshot.items) {
      if (item.id == itemId) {
        target = item;
        break;
      }
    }
    if (target != null) {
      await _deleteItemDiskFiles(target);
    }
    final nextItems = snapshot.items.where((i) => i.id != itemId).toList();
    await _persist(
      VaultCatalogSnapshot(folders: snapshot.folders, items: nextItems),
    );
  }

  Future<void> _deleteItemDiskFiles(VaultItemModel item) async {
    if (item.storedFileName.isNotEmpty) {
      await LocalMediaStore.instance.deleteRawFile(
        filesNamespace,
        item.storedFileName,
      );
    }
    if (item.thumbFileName != null && item.thumbFileName!.isNotEmpty) {
      await LocalMediaStore.instance.deleteRawFile(
        thumbsNamespace,
        item.thumbFileName!,
      );
    }
  }

  Future<String?> getItemFilePath(VaultItemModel item) =>
      LocalMediaStore.instance.getRawFilePath(
        filesNamespace,
        item.storedFileName,
      );

  Future<Uint8List?> readItemBytes(VaultItemModel item) =>
      LocalMediaStore.instance.readRawFileBytes(
        filesNamespace,
        item.storedFileName,
      );

  Future<Uint8List?> readThumbnailBytes(VaultItemModel item) async {
    if (item.kind == VaultMediaKind.image) {
      return LocalMediaStore.instance.readRawFileBytes(
        filesNamespace,
        item.storedFileName,
      );
    }
    if (item.thumbFileName != null && item.thumbFileName!.isNotEmpty) {
      return LocalMediaStore.instance.readRawFileBytes(
        thumbsNamespace,
        item.thumbFileName!,
      );
    }
    return null;
  }

  /// Đọc tối đa 128 KB đầu của tệp văn bản (TXT / MD / JSON / CSV / mã nguồn) để xem nhanh an toàn.
  Future<String?> readItemTextPreview(VaultItemModel item) async {
    if (!VaultFileTypeHelper.isTextPreviewable(item.extension)) return null;
    final head = await LocalMediaStore.instance.readRawFileHead(
      filesNamespace,
      item.storedFileName,
      128 * 1024,
    );
    if (head == null || head.isEmpty) return null;
    return utf8.decode(head, allowMalformed: true);
  }

  Future<LocalMediaStats> getDiskStats() =>
      LocalMediaStore.instance.getStats(filesNamespace);

  /// Dọn toàn bộ dữ liệu Kho Lưu Trữ Cá Nhân trên thiết bị (chỉ gọi khi người dùng chủ động Reset toàn bộ dữ liệu).
  Future<void> clearAllLocalVaultData() async {
    for (final item in snapshot.items) {
      await _deleteItemDiskFiles(item);
    }
    try {
      final files = await LocalMediaStore.instance.listFiles(filesNamespace);
      for (final f in files) {
        await LocalMediaStore.instance.deleteRawFile(filesNamespace, f.key);
      }
    } catch (_) {}
    try {
      final thumbs = await LocalMediaStore.instance.listFiles(thumbsNamespace);
      for (final f in thumbs) {
        await LocalMediaStore.instance.deleteRawFile(thumbsNamespace, f.key);
      }
    } catch (_) {}
    await _persist(VaultCatalogSnapshot.empty);
  }

  void dispose() {
    catalogNotifier.dispose();
  }
}
