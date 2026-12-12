import 'package:cloud_firestore/cloud_firestore.dart';

/// Một phần (thư mục / chủ đề) trong Ghi chú Vĩnh viễn, ví dụ: "Học tập", "Ý tưởng", "Tài chính"...
class PermanentNoteSectionModel {
  const PermanentNoteSectionModel({
    required this.id,
    required this.title,
    required this.colorHex,
    this.iconKey,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String colorHex;
  final String? iconKey;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PermanentNoteSectionModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return PermanentNoteSectionModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      colorHex: data['color'] as String? ?? '#14B8A6',
      iconKey: data['icon'] as String?,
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

/// Ghi chú vĩnh viễn: thuộc 1 Phần (`sectionId`, null = "Ghi chú chung"),
/// luôn hiển thị mỗi ngày cho tới khi người dùng xóa, hỗ trợ đính kèm Ảnh & Video.
class PermanentNoteModel {
  const PermanentNoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.extraContent,
    required this.colorHex,
    this.iconKey,
    this.sectionId,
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
  final bool isStarred;
  final List<NoteMediaAttachment> mediaItems;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get normalizedSectionId => (sectionId ?? '').trim();
  String get trimmedExtraContent => (extraContent ?? '').trim();
  bool get hasExtraContent => trimmedExtraContent.isNotEmpty;
  bool get hasMedia => mediaItems.isNotEmpty;
  int get imageCount => mediaItems.where((m) => m.isImage).length;
  int get videoCount => mediaItems.where((m) => m.isVideo).length;

  String get displayHeadline =>
      title.trim().isNotEmpty ? title.trim() : content.trim();

  PermanentNoteModel copyWith({bool? isStarred}) {
    return PermanentNoteModel(
      id: id,
      title: title,
      content: content,
      extraContent: extraContent,
      colorHex: colorHex,
      iconKey: iconKey,
      sectionId: sectionId,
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
      isStarred: data['isStarred'] == true,
      mediaItems: parsedMedia,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
