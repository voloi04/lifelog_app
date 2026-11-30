import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// 4 góc phần tư chuẩn màu của Ma Trận Eisenhower:
/// - Q1 (Đỏ):          Khẩn cấp và Quan trọng
/// - Q2 (Vàng):        Không gấp mà Quan trọng
/// - Q3 (Xanh dương):  Khẩn cấp nhưng Không quan trọng
/// - Q4 (Xanh lá cây): Không quan trọng & Không khẩn cấp
enum EisenhowerQuadrant {
  doFirst(
    firestoreValue: 'DO_FIRST',
    code: 'Q1',
    title: 'Khẩn cấp và Quan trọng',
    actionLabel: 'Làm ngay',
    color: Color(0xFFEF4444),
  ),
  schedule(
    firestoreValue: 'SCHEDULE',
    code: 'Q2',
    title: 'Không gấp mà Quan trọng',
    actionLabel: 'Lên lịch',
    color: Color(0xFFF59E0B),
  ),
  delegate(
    firestoreValue: 'DELEGATE',
    code: 'Q3',
    title: 'Khẩn cấp nhưng Không quan trọng',
    actionLabel: 'Ủy quyền / Tối ưu',
    color: Color(0xFF3B82F6),
  ),
  eliminate(
    firestoreValue: 'ELIMINATE',
    code: 'Q4',
    title: 'Không quan trọng & Không khẩn cấp',
    actionLabel: 'Hạn chế / Để sau',
    color: Color(0xFF10B981),
  );

  const EisenhowerQuadrant({
    required this.firestoreValue,
    required this.code,
    required this.title,
    required this.actionLabel,
    required this.color,
  });

  final String firestoreValue;
  final String code;
  final String title;
  final String actionLabel;
  final Color color;

  static EisenhowerQuadrant fromFirestore(String? raw) {
    for (final q in EisenhowerQuadrant.values) {
      if (q.firestoreValue == raw) return q;
    }
    return EisenhowerQuadrant.doFirst;
  }
}

/// Một đầu mục trong Ma Trận Eisenhower dưới `users/{uid}/goals/{id}`.
class EisenhowerGoalModel {
  const EisenhowerGoalModel({
    required this.id,
    required this.title,
    this.note,
    required this.quadrant,
    required this.isCompleted,
    this.dueDate,
    this.completedAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final String? note;
  final EisenhowerQuadrant quadrant;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final DateTime? createdAt;

  factory EisenhowerGoalModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final dueRaw = data['dueDate'];
    final completedRaw = data['completedAt'];
    final createdRaw = data['createdAt'];

    DateTime? parseTs(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
      return null;
    }

    return EisenhowerGoalModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      note: (data['note'] as String?)?.trim(),
      quadrant: EisenhowerQuadrant.fromFirestore(data['quadrant'] as String?),
      isCompleted: data['isCompleted'] as bool? ?? false,
      dueDate: parseTs(dueRaw),
      completedAt: parseTs(completedRaw),
      createdAt: parseTs(createdRaw),
    );
  }
}
