import 'package:cloud_firestore/cloud_firestore.dart';

/// Mô hình câu nói truyền cảm hứng cá nhân (hoặc câu mặc định hệ thống).
class QuoteModel {
  const QuoteModel({
    required this.id,
    required this.content,
    this.author,
    this.isSystem = false,
    this.createdAt,
  });

  final String id;
  final String content;
  final String? author;
  final bool isSystem;
  final DateTime? createdAt;

  factory QuoteModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['createdAt'];
    return QuoteModel(
      id: doc.id,
      content: (data['content'] as String? ?? '').trim(),
      author: (data['author'] as String?)?.trim(),
      isSystem: false,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}
