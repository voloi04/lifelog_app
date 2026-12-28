import 'package:cloud_firestore/cloud_firestore.dart';

/// Một phần (thư mục / chủ đề) trong Ghi chú Vĩnh viễn, ví dụ: "Học tập", "Ý tưởng", "Tài chính"...
class PermanentNoteSectionModel {
  static const String kGeneralTabId = '__general__';

  const PermanentNoteSectionModel({
    required this.id,
    required this.title,
    required this.colorHex,
    this.iconKey,
    this.sortOrder,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String colorHex;
  final String? iconKey;
  final int? sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PermanentNoteSectionModel copyWith({
    String? title,
    String? colorHex,
    String? iconKey,
    int? sortOrder,
  }) {
    return PermanentNoteSectionModel(
      id: id,
      title: title ?? this.title,
      colorHex: colorHex ?? this.colorHex,
      iconKey: iconKey ?? this.iconKey,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Sắp xếp danh sách Phần Ghi chú:
  /// - Ưu tiên thứ tự kéo thả `sortOrder` tăng dần (nhỏ hơn đứng trước).
  /// - Phần mới tạo (không có hoặc có `sortOrder` nhỏ hơn / `createdAt` mới hơn) luôn xuất hiện ở đầu.
  static List<PermanentNoteSectionModel> sortSections(
    List<PermanentNoteSectionModel> items,
  ) {
    final sorted = List<PermanentNoteSectionModel>.from(items);
    sorted.sort((a, b) {
      final ao = a.sortOrder;
      final bo = b.sortOrder;
      if (ao != null && bo != null && ao != bo) {
        return ao.compareTo(bo);
      }
      if (ao != null && bo == null) return -1;
      if (ao == null && bo != null) return 1;
      final ac = a.createdAt;
      final bc = b.createdAt;
      if (ac != null && bc != null) {
        final cmp = bc.compareTo(ac);
        if (cmp != 0) return cmp;
      } else if (ac != null) {
        return -1;
      } else if (bc != null) {
        return 1;
      }
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  /// Hợp nhất thứ tự toàn bộ thanh Phần Ghi chú (bao gồm cả "Ghi chú chung" mặc định
  /// và các Phần tùy chỉnh):
  /// - Tôn trọng thứ tự người dùng đã giữ-kéo (`savedOrder`).
  /// - Phần tùy chỉnh mới tạo chưa có trong `savedOrder` luôn xuất hiện lên đầu.
  static List<String> resolveTabOrder({
    required List<PermanentNoteSectionModel> customSections,
    List<String> savedOrder = const <String>[],
  }) {
    final sortedCustom = sortSections(customSections);
    final customIds = sortedCustom.map((s) => s.id).toList();
    final validIds = <String>{kGeneralTabId, ...customIds};

    if (savedOrder.isEmpty) {
      return <String>[kGeneralTabId, ...customIds];
    }

    final seen = <String>{};
    final existingOrdered = <String>[];
    for (final rawId in savedOrder) {
      final id = rawId.trim();
      if (id.isNotEmpty && validIds.contains(id) && seen.add(id)) {
        existingOrdered.add(id);
      }
    }

    final newlyAddedCustom = <String>[
      for (final id in customIds)
        if (!seen.contains(id)) id,
    ];
    final result = <String>[...newlyAddedCustom, ...existingOrdered];
    if (!seen.contains(kGeneralTabId)) {
      result.insert(newlyAddedCustom.length, kGeneralTabId);
    }
    return result;
  }

  factory PermanentNoteSectionModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return PermanentNoteSectionModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      colorHex: data['color'] as String? ?? '#14B8A6',
      iconKey: data['icon'] as String?,
      sortOrder: (data['sortOrder'] as num?)?.toInt(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Tệp đính kèm (ảnh chụp / ảnh thư viện / video) nằm trong nội dung Ghi chú Vĩnh viễn.
/// Dữ liệu gốc được lưu 100% cục bộ trên máy qua `LocalMediaStore`.
class NoteMediaAttachment {
  const NoteMediaAttachment({
    required this.id,
    required this.type,
    this.fileName,
  });

  final String id;
  final String type; // 'image' | 'video'
  final String? fileName;

  bool get isVideo => type == 'video';
  bool get isImage => type != 'video';

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'type': type,
        if (fileName != null && fileName!.trim().isNotEmpty)
          'fileName': fileName!.trim(),
      };

  factory NoteMediaAttachment.fromMap(Map<String, dynamic> map) {
    return NoteMediaAttachment(
      id: (map['id'] as String? ?? '').trim(),
      type: (map['type'] as String? ?? 'image').trim(),
      fileName: (map['fileName'] as String?)?.trim(),
    );
  }
}

/// Ghi chú vĩnh viễn:
/// - Thuộc 1 Phần (`sectionId`, null = "Ghi chú chung"), hiển thị bền vững tới khi người dùng xóa.
/// - Hỗ trợ bật tự do dấu tick hoàn thành (`hasDoneCheckbox` + `isDone`) trong trình Chi tiết khi cần.
/// - Hỗ trợ đính kèm Ảnh & Video lưu cục bộ.
class PermanentNoteModel {
  const PermanentNoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.extraContent,
    required this.colorHex,
    this.iconKey,
    this.sectionId,
    this.hasDoneCheckbox = false,
    this.isDone = false,
    this.isStarred = false,
    this.mediaItems = const <NoteMediaAttachment>[],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final String? extraContent;
  final String colorHex;
  final String? iconKey;
  final String? sectionId; // null hoặc rỗng = phần mặc định "Ghi chú chung"
  final bool hasDoneCheckbox;
  final bool isDone;
  final bool isStarred;
  final List<NoteMediaAttachment> mediaItems;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get normalizedSectionId => (sectionId ?? '').trim();
  String get sectionTabId => normalizedSectionId.isEmpty
      ? PermanentNoteSectionModel.kGeneralTabId
      : normalizedSectionId;
  String get trimmedExtraContent => (extraContent ?? '').trim();
  bool get hasExtraContent => trimmedExtraContent.isNotEmpty;
  bool get hasMedia => mediaItems.isNotEmpty;
  int get imageCount => mediaItems.where((m) => m.isImage).length;
  int get videoCount => mediaItems.where((m) => m.isVideo).length;

  String get displayHeadline {
    if (title.trim().isNotEmpty) return title.trim();
    if (content.trim().isNotEmpty) return content.trim();
    return 'Ghi chú';
  }

  PermanentNoteModel copyWith({
    bool? isStarred,
    bool? hasDoneCheckbox,
    bool? isDone,
  }) {
    return PermanentNoteModel(
      id: id,
      title: title,
      content: content,
      extraContent: extraContent,
      colorHex: colorHex,
      iconKey: iconKey,
      sectionId: sectionId,
      hasDoneCheckbox: hasDoneCheckbox ?? this.hasDoneCheckbox,
      isDone: isDone ?? this.isDone,
      isStarred: isStarred ?? this.isStarred,
      mediaItems: mediaItems,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory PermanentNoteModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawMedia = data['mediaItems'];
    final parsedMedia = <NoteMediaAttachment>[];
    if (rawMedia is List) {
      for (final item in rawMedia) {
        if (item is Map) {
          final att =
              NoteMediaAttachment.fromMap(Map<String, dynamic>.from(item));
          if (att.id.isNotEmpty) parsedMedia.add(att);
        }
      }
    }
    final rawSec = (data['sectionId'] as String? ?? '').trim();
    final rawExtra = (data['extraContent'] as String? ?? '').trim();
    return PermanentNoteModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      content: (data['content'] as String? ?? '').trim(),
      extraContent: rawExtra.isEmpty ? null : rawExtra,
      colorHex: data['color'] as String? ?? '#F59E0B',
      iconKey: data['icon'] as String?,
      sectionId: rawSec.isEmpty ? null : rawSec,
      hasDoneCheckbox: data['hasDoneCheckbox'] == true,
      isDone: data['isDone'] == true,
      isStarred: data['isStarred'] == true,
      mediaItems: parsedMedia,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
