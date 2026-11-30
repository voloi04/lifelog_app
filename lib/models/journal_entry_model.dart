import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';

/// Một dòng viết trong cuốn Nhật ký hằng ngày dưới `users/{uid}/journal_entries/{id}`.
/// - Mỗi dòng gắn chặt với 1 ngày (`entryDate`: YYYY-MM-DD) và thời điểm viết (`writtenTime`: HH:mm).
/// - Mỗi lần viết cộng +12 XP.
class JournalEntryModel {
  const JournalEntryModel({
    required this.id,
    required this.content,
    required this.entryDate,
    required this.writtenTime,
    this.createdAt,
  });

  final String id;
  final String content;
  final String entryDate; // YYYY-MM-DD
  final String writtenTime; // HH:mm
  final DateTime? createdAt;

  /// Chuỗi thời gian đăng đầy đủ khi bấm xem chi tiết dòng nhật ký
  String get displayPostedAt {
    if (createdAt != null) {
      return AppDateUtils.formatDateTimeVn(createdAt!);
    }
    final timePart = writtenTime.trim().isNotEmpty ? writtenTime.trim() : '--:--';
    return '$timePart · ${AppDateUtils.formatVn(entryDate)}';
  }

  /// Giờ viết gọn hiển thị ở lề dòng
  String get displayShortTime {
    if (writtenTime.trim().isNotEmpty) return writtenTime.trim();
    if (createdAt != null) {
      final local = createdAt!.toLocal();
      final hh = local.hour.toString().padLeft(2, '0');
      final mm = local.minute.toString().padLeft(2, '0');
      return '$hh:$mm';
    }
    return '';
  }

  factory JournalEntryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    return JournalEntryModel(
      id: doc.id,
      content: (data['content'] as String? ?? '').trim(),
      entryDate: (data['entryDate'] as String? ?? '').trim(),
      writtenTime: (data['writtenTime'] as String? ?? '').trim(),
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}
