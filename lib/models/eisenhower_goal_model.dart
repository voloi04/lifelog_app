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
    this.remindBeforeMinutes,
    this.completedAt,
    this.createdAt,
  });

  final String id;
  final String title;
  final String? note;
  final EisenhowerQuadrant quadrant;
  final bool isCompleted;
  final DateTime? dueDate;

  /// Số phút thông báo trước thời hạn:
  /// - `null` hoặc `0`: thông báo đúng giờ hạn
  /// - `> 0`: thông báo trước X phút (VD: `16` -> hạn 20:00 báo lúc 19:44)
  /// - `-1`: tắt thông báo cho mục này
  final int? remindBeforeMinutes;
  final DateTime? completedAt;
  final DateTime? createdAt;

  /// Số phút nhắc trước hiệu lực (`null` khi không có hạn hoặc người dùng tắt thông báo).
  int? get effectiveRemindBeforeMinutes {
    if (dueDate == null) return null;
    if (remindBeforeMinutes != null && remindBeforeMinutes! < 0) return null;
    return remindBeforeMinutes ?? 0;
  }

  /// Thời điểm chính xác bắn thông báo Ma Trận.
  DateTime? get scheduledReminderTime {
    final mins = effectiveRemindBeforeMinutes;
    if (dueDate == null || mins == null) return null;
    return dueDate!.subtract(Duration(minutes: mins));
  }

  /// Nhãn ngắn gọn hiển thị cài đặt nhắc trước.
  static String formatRemindBeforeLabel(int? minutes) {
    if (minutes != null && minutes < 0) return 'Không thông báo';
    final m = minutes ?? 0;
    if (m == 0) return 'Đúng giờ hạn';
    if (m % 1440 == 0) return 'Trước ${m ~/ 1440} ngày';
    if (m % 60 == 0) return 'Trước ${m ~/ 60} giờ';
    return 'Trước $m phút';
  }

  factory EisenhowerGoalModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final dueRaw = data['dueDate'];
    final completedRaw = data['completedAt'];
    final createdRaw = data['createdAt'];
    final remindRaw = data['remindBeforeMinutes'];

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
      remindBeforeMinutes: remindRaw is num ? remindRaw.toInt() : null,
      completedAt: parseTs(completedRaw),
      createdAt: parseTs(createdRaw),
    );
  }
}
