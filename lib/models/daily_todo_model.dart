import 'package:cloud_firestore/cloud_firestore.dart';

/// Mô hình "Việc cần làm hôm nay" (lưu theo từng ngày YYYY-MM-DD trong Firestore).
class DailyTodoModel {
  const DailyTodoModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.targetDate,
    this.completedAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final bool isCompleted;
  final String targetDate; // YYYY-MM-DD
  final DateTime? completedAt;
  final DateTime? createdAt;

  factory DailyTodoModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    final completedTs = data['completedAt'];
    return DailyTodoModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      isCompleted: data['isCompleted'] as bool? ?? false,
      targetDate: data['targetDate'] as String? ?? '',
      completedAt: completedTs is Timestamp ? completedTs.toDate() : null,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}
