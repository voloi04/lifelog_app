import 'package:cloud_firestore/cloud_firestore.dart';

/// Mô hình câu nói truyền cảm hứng cá nhân (hoặc câu mặc định hệ thống).
class QuoteModel {
  const QuoteModel({
    required this.id,
    required this.content,
    this.author,
    this.explanation,
    this.isSystem = false,
    this.isStarred = false,
    this.createdAt,
    this.deletedAt,
  });

  final String id;
  final String content;
  final String? author;
  final String? explanation;
  final bool isSystem;
  final bool isStarred;
  final DateTime? createdAt;
  final DateTime? deletedAt;

  /// `true` khi câu cá nhân đã được xóa lần 1 và đang nằm trong mục Khôi phục.
  bool get isDeleted => deletedAt != null;

  QuoteModel copyWith({
    String? content,
    String? author,
    bool clearAuthor = false,
    String? explanation,
    bool clearExplanation = false,
    bool? isStarred,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return QuoteModel(
      id: id,
      content: content ?? this.content,
      author: clearAuthor ? null : (author ?? this.author),
      explanation: clearExplanation ? null : (explanation ?? this.explanation),
      isSystem: isSystem,
      isStarred: isStarred ?? this.isStarred,
      createdAt: createdAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  factory QuoteModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['createdAt'];
    final deletedTs = data['deletedAt'];
    final rawExplanation = (data['explanation'] as String?)?.trim();
    return QuoteModel(
      id: doc.id,
      content: (data['content'] as String? ?? '').trim(),
      author: (data['author'] as String?)?.trim(),
      explanation: (rawExplanation == null || rawExplanation.isEmpty)
          ? null
          : rawExplanation,
      isSystem: false,
      isStarred: data['isStarred'] == true,
      createdAt: ts is Timestamp ? ts.toDate() : null,
      deletedAt: deletedTs is Timestamp ? deletedTs.toDate() : null,
    );
  }
}
