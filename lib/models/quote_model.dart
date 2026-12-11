import 'package:cloud_firestore/cloud_firestore.dart';

/// Mô hình câu nói truyền cảm hứng cá nhân (hoặc câu mặc định hệ thống).
class QuoteModel {
  const QuoteModel({
    required this.id,
    required this.content,
    this.author,
    this.explanation,
    this.isSystem = false,
    this.createdAt,
  });

  final String id;
  final String content;
  final String? author;
  final String? explanation;
  final bool isSystem;
  final DateTime? createdAt;

  QuoteModel copyWith({
    String? content,
    String? author,
    String? explanation,
    bool clearExplanation = false,
  }) {
    return QuoteModel(
      id: id,
      content: content ?? this.content,
      author: author ?? this.author,
      explanation: clearExplanation ? null : (explanation ?? this.explanation),
      isSystem: isSystem,
      createdAt: createdAt,
    );
  }

  factory QuoteModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['createdAt'];
    final rawExplanation = (data['explanation'] as String?)?.trim();
    return QuoteModel(
      id: doc.id,
      content: (data['content'] as String? ?? '').trim(),
      author: (data['author'] as String?)?.trim(),
      explanation: (rawExplanation == null || rawExplanation.isEmpty)
          ? null
          : rawExplanation,
      isSystem: false,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}
