import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../services/local_media_store.dart';

/// Phân loại tệp lưu trong Kho Lưu Trữ Cá Nhân (100% bộ nhớ máy, giữ nguyên gốc HD không nén).
enum VaultMediaKind {
  video('video', 'Video', Icons.videocam_rounded, Color(0xFFE11D48)),
  image('image', 'Ảnh', Icons.image_rounded, Color(0xFF0EA5E9)),
  audio('audio', 'Ghi âm', Icons.graphic_eq_rounded, Color(0xFF8B5CF6)),
  document('document', 'Tài liệu', Icons.description_rounded, Color(0xFF10B981)),
  other('other', 'Tệp khác', Icons.insert_drive_file_rounded, Color(0xFFD97706));

  const VaultMediaKind(this.key, this.label, this.icon, this.color);

  final String key;
  final String label;
  final IconData icon;
  final Color color;

  static VaultMediaKind fromKey(String? raw) {
    final k = (raw ?? '').trim().toLowerCase();
    for (final v in VaultMediaKind.values) {
      if (v.key == k) return v;
    }
    return VaultMediaKind.other;
  }
}

/// Bộ nhận diện chính xác phần mở rộng, loại media và MIME từ tên tệp (và byte đầu nếu cần).
class VaultFileTypeHelper {
  VaultFileTypeHelper._();

  static const Set<String> _videoExts = {
    'mp4',
    'mov',
    'mkv',
    'webm',
    'avi',
    'm4v',
    '3gp',
    '3g2',
    'flv',
    'wmv',
    'ts',
    'mts',
    'mpeg',
    'mpg',
  };

  static const Set<String> _imageExts = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'bmp',
    'heic',
    'heif',
    'avif',
    'tif',
    'tiff',
    'ico',
  };

  static const Set<String> _audioExts = {
    'm4a',
    'mp3',
    'wav',
    'aac',
    'ogg',
    'oga',
    'opus',
    'flac',
    'amr',
    'wma',
    'aiff',
    'aif',
    'mid',
    'midi',
  };

  static const Set<String> _documentExts = {
    'pdf',
    'txt',
    'md',
    'markdown',
    'json',
    'csv',
    'xml',
    'yaml',
    'yml',
    'log',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'ppt',
    'pptx',
    'rtf',
    'odt',
    'ods',
    'odp',
    'epub',
    'html',
    'htm',
    'css',
    'js',
    'ts',
    'dart',
    'py',
    'kt',
    'java',
    'sql',
    'ini',
  };

  static const Set<String> _textPreviewExts = {
    'txt',
    'md',
    'markdown',
    'json',
    'csv',
    'xml',
    'yaml',
    'yml',
    'log',
    'html',
    'htm',
    'css',
    'js',
    'dart',
    'py',
    'kt',
    'java',
    'sql',
    'ini',
  };

  static String extractExtension(String fileName) {
    final clean = fileName.trim();
    final dot = clean.lastIndexOf('.');
    if (dot <= 0 || dot >= clean.length - 1) return '';
    final ext = clean.substring(dot + 1).toLowerCase().replaceAll(
          RegExp(r'[^a-z0-9]'),
          '',
        );
    return ext.length > 10 ? ext.substring(0, 10) : ext;
  }

  static String stripExtension(String fileName) {
    final clean = fileName.trim();
    final dot = clean.lastIndexOf('.');
    if (dot <= 0) return clean;
    return clean.substring(0, dot).trim();
  }

  static bool isTextPreviewable(String ext) =>
      _textPreviewExts.contains(ext.trim().toLowerCase());

  static ({VaultMediaKind kind, String ext, String mimeType}) resolve({
    required String fileName,
    Uint8List? bytes,
  }) {
    String ext = extractExtension(fileName);
    if (ext.isEmpty && bytes != null && bytes.length >= 12) {
      if (isLikelyVideoBytes(bytes)) {
        ext = 'mp4';
      } else if (bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47) {
        ext = 'png';
      } else if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
        ext = 'jpg';
      } else if (bytes[0] == 0x47 &&
          bytes[1] == 0x49 &&
          bytes[2] == 0x46 &&
          bytes[3] == 0x38) {
        ext = 'gif';
      } else if (bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46) {
        ext = 'pdf';
      }
    }

    final VaultMediaKind kind;
    if (_videoExts.contains(ext)) {
      kind = VaultMediaKind.video;
    } else if (_imageExts.contains(ext)) {
      kind = VaultMediaKind.image;
    } else if (_audioExts.contains(ext)) {
      kind = VaultMediaKind.audio;
    } else if (_documentExts.contains(ext)) {
      kind = VaultMediaKind.document;
    } else if (bytes != null && isLikelyVideoBytes(bytes)) {
      kind = VaultMediaKind.video;
    } else {
      kind = VaultMediaKind.other;
    }

    return (
      kind: kind,
      ext: ext.isEmpty ? 'bin' : ext,
      mimeType: mimeTypeForExtension(ext, kind),
    );
  }

  static String mimeTypeForExtension(String ext, VaultMediaKind kind) {
    switch (ext.toLowerCase()) {
      case 'mp4':
      case 'm4v':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'mkv':
        return 'video/x-matroska';
      case 'avi':
        return 'video/x-msvideo';
      case '3gp':
        return 'video/3gpp';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'heic':
      case 'heif':
        return 'image/heic';
      case 'bmp':
        return 'image/bmp';
      case 'm4a':
        return 'audio/mp4';
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      case 'aac':
        return 'audio/aac';
      case 'ogg':
      case 'oga':
        return 'audio/ogg';
      case 'opus':
        return 'audio/opus';
      case 'flac':
        return 'audio/flac';
      case 'amr':
        return 'audio/amr';
      case 'pdf':
        return 'application/pdf';
      case 'txt':
      case 'log':
      case 'md':
      case 'markdown':
        return 'text/plain';
      case 'json':
        return 'application/json';
      case 'csv':
        return 'text/csv';
      case 'html':
      case 'htm':
        return 'text/html';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'zip':
        return 'application/zip';
      case 'rar':
        return 'application/vnd.rar';
      case '7z':
        return 'application/x-7z-compressed';
      case 'apk':
        return 'application/vnd.android.package-archive';
      default:
        switch (kind) {
          case VaultMediaKind.video:
            return 'video/*';
          case VaultMediaKind.image:
            return 'image/*';
          case VaultMediaKind.audio:
            return 'audio/*';
          case VaultMediaKind.document:
          case VaultMediaKind.other:
            return 'application/octet-stream';
        }
    }
  }

  static String formatDurationMs(int? durationMs) {
    if (durationMs == null || durationMs <= 0) return '';
    final totalSec = (durationMs / 1000).round();
    final hours = totalSec ~/ 3600;
    final mins = (totalSec % 3600) ~/ 60;
    final secs = totalSec % 60;
    if (hours > 0) {
      return '$hours:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

/// Một Phần (thư mục gốc, `parentId == null`) hoặc Mục nhỏ lồng bên trong (`parentId != null`)
/// của Kho Lưu Trữ Cá Nhân — hỗ trợ lồng nhiều cấp (VD: `Meme › Meme Mèo`).
class VaultFolderModel {
  const VaultFolderModel({
    required this.id,
    required this.name,
    this.parentId,
    required this.colorHex,
    this.iconKey,
    this.description,
    this.isStarred = false,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String? parentId;
  final String colorHex;
  final String? iconKey;
  final String? description;
  final bool isStarred;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isRoot => parentId == null || parentId!.trim().isEmpty;

  VaultFolderModel copyWith({
    String? id,
    String? name,
    String? parentId,
    bool clearParent = false,
    String? colorHex,
    String? iconKey,
    String? description,
    bool clearDescription = false,
    bool? isStarred,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VaultFolderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: clearParent ? null : (parentId ?? this.parentId),
      colorHex: colorHex ?? this.colorHex,
      iconKey: iconKey ?? this.iconKey,
      description:
          clearDescription ? null : (description ?? this.description),
      isStarred: isStarred ?? this.isStarred,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        if (parentId != null && parentId!.isNotEmpty) 'parentId': parentId,
        'colorHex': colorHex,
        if (iconKey != null && iconKey!.isNotEmpty) 'iconKey': iconKey,
        if (description != null && description!.isNotEmpty)
          'description': description,
        'isStarred': isStarred,
        'sortOrder': sortOrder,
        'createdAtMs': createdAt.millisecondsSinceEpoch,
        'updatedAtMs': updatedAt.millisecondsSinceEpoch,
      };

  factory VaultFolderModel.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final createdMs = (json['createdAtMs'] as num?)?.toInt();
    final updatedMs = (json['updatedAtMs'] as num?)?.toInt();
    final rawParent = (json['parentId'] as String?)?.trim();
    final rawDesc = (json['description'] as String?)?.trim();
    final rawIcon = (json['iconKey'] as String?)?.trim();
    return VaultFolderModel(
      id: (json['id'] as String? ?? '').trim(),
      name: (json['name'] as String? ?? 'Mục chưa đặt tên').trim(),
      parentId: (rawParent == null || rawParent.isEmpty) ? null : rawParent,
      colorHex: (json['colorHex'] as String? ?? '#D97706').trim(),
      iconKey: (rawIcon == null || rawIcon.isEmpty) ? null : rawIcon,
      description: (rawDesc == null || rawDesc.isEmpty) ? null : rawDesc,
      isStarred: json['isStarred'] == true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: createdMs != null
          ? DateTime.fromMillisecondsSinceEpoch(createdMs)
          : now,
      updatedAt: updatedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(updatedMs)
          : now,
    );
  }
}

/// Một tệp Media / Ghi âm / Ảnh / Video / Tài liệu lưu 100% nguyên gốc HD trên bộ nhớ máy.
class VaultItemModel {
  const VaultItemModel({
    required this.id,
    this.folderId,
    required this.title,
    this.note,
    required this.kind,
    required this.originalFileName,
    required this.extension,
    required this.mimeType,
    required this.storedFileName,
    this.thumbFileName,
    required this.sizeBytes,
    this.durationMs,
    this.isStarred = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? folderId;
  final String title;
  final String? note;
  final VaultMediaKind kind;
  final String originalFileName;
  final String extension;
  final String mimeType;
  final String storedFileName;
  final String? thumbFileName;
  final int sizeBytes;
  final int? durationMs;
  final bool isStarred;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get formattedSize => formatMediaByteSize(sizeBytes);
  String get formattedDuration =>
      VaultFileTypeHelper.formatDurationMs(durationMs);
  String get upperExt =>
      extension.trim().isEmpty ? 'FILE' : extension.trim().toUpperCase();

  VaultItemModel copyWith({
    String? id,
    String? folderId,
    bool clearFolder = false,
    String? title,
    String? note,
    bool clearNote = false,
    VaultMediaKind? kind,
    String? originalFileName,
    String? extension,
    String? mimeType,
    String? storedFileName,
    String? thumbFileName,
    int? sizeBytes,
    int? durationMs,
    bool? isStarred,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VaultItemModel(
      id: id ?? this.id,
      folderId: clearFolder ? null : (folderId ?? this.folderId),
      title: title ?? this.title,
      note: clearNote ? null : (note ?? this.note),
      kind: kind ?? this.kind,
      originalFileName: originalFileName ?? this.originalFileName,
      extension: extension ?? this.extension,
      mimeType: mimeType ?? this.mimeType,
      storedFileName: storedFileName ?? this.storedFileName,
      thumbFileName: thumbFileName ?? this.thumbFileName,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      durationMs: durationMs ?? this.durationMs,
      isStarred: isStarred ?? this.isStarred,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        if (folderId != null && folderId!.isNotEmpty) 'folderId': folderId,
        'title': title,
        if (note != null && note!.isNotEmpty) 'note': note,
        'kind': kind.key,
        'originalFileName': originalFileName,
        'extension': extension,
        'mimeType': mimeType,
        'storedFileName': storedFileName,
        if (thumbFileName != null && thumbFileName!.isNotEmpty)
          'thumbFileName': thumbFileName,
        'sizeBytes': sizeBytes,
        if (durationMs != null && durationMs! > 0) 'durationMs': durationMs,
        'isStarred': isStarred,
        'createdAtMs': createdAt.millisecondsSinceEpoch,
        'updatedAtMs': updatedAt.millisecondsSinceEpoch,
      };

  factory VaultItemModel.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final createdMs = (json['createdAtMs'] as num?)?.toInt();
    final updatedMs = (json['updatedAtMs'] as num?)?.toInt();
    final rawFolder = (json['folderId'] as String?)?.trim();
    final rawNote = (json['note'] as String?)?.trim();
    final rawThumb = (json['thumbFileName'] as String?)?.trim();
    final originalName =
        (json['originalFileName'] as String? ?? 'tep_luu_tru.bin').trim();
    final ext = (json['extension'] as String? ??
            VaultFileTypeHelper.extractExtension(originalName))
        .trim()
        .toLowerCase();
    final kind = VaultMediaKind.fromKey(json['kind'] as String?);
    return VaultItemModel(
      id: (json['id'] as String? ?? '').trim(),
      folderId: (rawFolder == null || rawFolder.isEmpty) ? null : rawFolder,
      title: (json['title'] as String? ?? originalName).trim(),
      note: (rawNote == null || rawNote.isEmpty) ? null : rawNote,
      kind: kind,
      originalFileName: originalName,
      extension: ext,
      mimeType: (json['mimeType'] as String? ??
              VaultFileTypeHelper.mimeTypeForExtension(ext, kind))
          .trim(),
      storedFileName: (json['storedFileName'] as String? ?? '').trim(),
      thumbFileName:
          (rawThumb == null || rawThumb.isEmpty) ? null : rawThumb,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      durationMs: (json['durationMs'] as num?)?.toInt(),
      isStarred: json['isStarred'] == true,
      createdAt: createdMs != null
          ? DateTime.fromMillisecondsSinceEpoch(createdMs)
          : now,
      updatedAt: updatedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(updatedMs)
          : now,
    );
  }
}

/// Thống kê tổng hợp (đệ quy toàn bộ mục con) của 1 Phần / Mục nhỏ trong Kho.
class VaultFolderStats {
  const VaultFolderStats({
    required this.directSubfolders,
    required this.totalSubfolders,
    required this.directItems,
    required this.totalItems,
    required this.totalBytes,
  });

  final int directSubfolders;
  final int totalSubfolders;
  final int directItems;
  final int totalItems;
  final int totalBytes;

  String get formattedSize => formatMediaByteSize(totalBytes);
}

/// Ảnh chụp toàn bộ danh mục Phần, Mục nhỏ và Tệp trong Kho Lưu Trữ Cá Nhân.
class VaultCatalogSnapshot {
  const VaultCatalogSnapshot({
    this.folders = const <VaultFolderModel>[],
    this.items = const <VaultItemModel>[],
  });

  static const VaultCatalogSnapshot empty = VaultCatalogSnapshot();

  final List<VaultFolderModel> folders;
  final List<VaultItemModel> items;

  int get totalBytes => items.fold<int>(0, (sum, i) => sum + i.sizeBytes);
  String get formattedTotalSize => formatMediaByteSize(totalBytes);

  VaultFolderModel? folderById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final f in folders) {
      if (f.id == id) return f;
    }
    return null;
  }

  List<VaultFolderModel> childFoldersOf(String? parentId) {
    final normalized = (parentId == null || parentId.isEmpty) ? null : parentId;
    final list = folders.where((f) => f.parentId == normalized).toList();
    list.sort((a, b) {
      final orderCmp = a.sortOrder.compareTo(b.sortOrder);
      if (orderCmp != 0) return orderCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  List<VaultItemModel> itemsInFolder(String? folderId) {
    final normalized = (folderId == null || folderId.isEmpty) ? null : folderId;
    return items.where((i) => i.folderId == normalized).toList();
  }

  /// Trả về toàn bộ tệp thuộc `folderId` cùng mọi mục nhỏ con cháu bên trong
  /// (nếu `folderId == null` trả về toàn bộ tệp của cả Kho Lưu Trữ).
  List<VaultItemModel> itemsInSubtree(String? folderId) {
    final normalized = (folderId == null || folderId.isEmpty) ? null : folderId;
    if (normalized == null) return List<VaultItemModel>.from(items);
    final subtree = <String>{normalized, ...descendantFolderIds(normalized)};
    return items
        .where((i) => i.folderId != null && subtree.contains(i.folderId))
        .toList();
  }

  /// Trả về chuỗi đường dẫn từ Phần gốc tới thư mục hiện tại (chống vòng lặp an toàn).
  List<VaultFolderModel> breadcrumbPath(String? folderId) {
    if (folderId == null || folderId.isEmpty) return const <VaultFolderModel>[];
    final byId = <String, VaultFolderModel>{for (final f in folders) f.id: f};
    final chain = <VaultFolderModel>[];
    final visited = <String>{};
    String? cursor = folderId;
    while (cursor != null && cursor.isNotEmpty && !visited.contains(cursor)) {
      visited.add(cursor);
      final node = byId[cursor];
      if (node == null) break;
      chain.add(node);
      cursor = node.parentId;
    }
    return chain.reversed.toList();
  }

  String folderPathLabel(String? folderId) {
    final crumbs = breadcrumbPath(folderId);
    if (crumbs.isEmpty) return 'Kho gốc';
    return crumbs.map((f) => f.name).join(' › ');
  }

  /// Tập toàn bộ ID mục nhỏ con cháu nằm dưới `folderId` (dùng để thống kê, xóa đệ quy & chặn di chuyển vòng tròn).
  Set<String> descendantFolderIds(String folderId) {
    final result = <String>{};
    final queue = <String>[folderId];
    while (queue.isNotEmpty) {
      final current = queue.removeLast();
      for (final f in folders) {
        if (f.parentId == current && !result.contains(f.id)) {
          result.add(f.id);
          queue.add(f.id);
        }
      }
    }
    return result;
  }

  /// Kiểm tra có thể di chuyển `folderId` vào `targetParentId` hay không (cấm chuyển vào chính nó hoặc con của nó).
  bool canMoveFolder({
    required String folderId,
    required String? targetParentId,
  }) {
    if (targetParentId == null || targetParentId.isEmpty) return true;
    if (targetParentId == folderId) return false;
    return !descendantFolderIds(folderId).contains(targetParentId);
  }

  VaultFolderStats statsForFolder(String folderId) {
    final descendants = descendantFolderIds(folderId);
    final subtree = <String>{folderId, ...descendants};
    int directSub = 0;
    for (final f in folders) {
      if (f.parentId == folderId) directSub += 1;
    }
    int directItems = 0;
    int totalItems = 0;
    int totalBytes = 0;
    for (final item in items) {
      if (item.folderId == folderId) directItems += 1;
      if (item.folderId != null && subtree.contains(item.folderId)) {
        totalItems += 1;
        totalBytes += item.sizeBytes;
      }
    }
    return VaultFolderStats(
      directSubfolders: directSub,
      totalSubfolders: descendants.length,
      directItems: directItems,
      totalItems: totalItems,
      totalBytes: totalBytes,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'version': 1,
        'folders': folders.map((f) => f.toJson()).toList(),
        'items': items.map((i) => i.toJson()).toList(),
      };

  factory VaultCatalogSnapshot.fromJson(Map<String, dynamic>? json) {
    if (json == null) return VaultCatalogSnapshot.empty;
    final rawFolders = json['folders'];
    final rawItems = json['items'];
    final parsedFolders = <VaultFolderModel>[];
    if (rawFolders is List) {
      for (final f in rawFolders.whereType<Map>()) {
        final model = VaultFolderModel.fromJson(Map<String, dynamic>.from(f));
        if (model.id.isNotEmpty) parsedFolders.add(model);
      }
    }
    final parsedItems = <VaultItemModel>[];
    if (rawItems is List) {
      for (final i in rawItems.whereType<Map>()) {
        final model = VaultItemModel.fromJson(Map<String, dynamic>.from(i));
        if (model.id.isNotEmpty) parsedItems.add(model);
      }
    }
    return VaultCatalogSnapshot(folders: parsedFolders, items: parsedItems);
  }
}
