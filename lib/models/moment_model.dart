import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';

const List<String> _kMomentWeekdaysVn = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật',
];

/// Một bài đăng Khoảnh khắc (nhật ký ảnh) dưới `users/{uid}/moments/{id}`.
/// - Mỗi khoảnh khắc lưu 1 hoặc nhiều ảnh (`photoIds` giữ đúng thứ tự, ảnh đầu tiên là ảnh bìa).
/// - Dữ liệu ảnh được lưu tách riêng tại `users/{uid}/moment_photos/{photoId}` để danh sách
///   siêu nhẹ và mỗi lần đăng được nhiều ảnh mà không chạm giới hạn 1 MiB của Firestore.
class MomentModel {
  const MomentModel({
    required this.id,
    required this.caption,
    required this.momentDate,
    required this.momentTime,
    required this.photoIds,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String caption;
  final String momentDate; // YYYY-MM-DD
  final String momentTime; // HH:mm
  final List<String> photoIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get photoCount => photoIds.length;
  bool get hasMultiplePhotos => photoIds.length > 1;
  String get coverPhotoId => photoIds.isNotEmpty ? photoIds.first : '';

  /// Chuỗi ngày + giờ đầy đủ kiểu nhật ký: "Thứ Hai, 30/11/2026 · 13:45"
  String get fullDateTimeLabel {
    final dt = AppDateUtils.parseIsoDate(momentDate);
    final weekday = _kMomentWeekdaysVn[(dt.weekday - 1).clamp(0, 6)];
    final dateVn = AppDateUtils.formatVn(momentDate);
    if (momentTime.trim().isNotEmpty) {
      return '$weekday, $dateVn · ${momentTime.trim()}';
    }
    return '$weekday, $dateVn';
  }

  /// Ngày gọn cho nhãn nhỏ trên ô lưới: "30/11/26"
  String get shortDateLabel {
    final parts = momentDate.split('-');
    if (parts.length == 3 && parts[0].length >= 4) {
      return '${parts[2]}/${parts[1]}/${parts[0].substring(2)}';
    }
    return AppDateUtils.formatVn(momentDate);
  }

  /// Sắp xếp danh sách Khoảnh khắc theo bộ lọc Mới nhất (mặc định) hoặc Cũ nhất
  static List<MomentModel> sortMoments(
    List<MomentModel> input, {
    required bool newestFirst,
  }) {
    final sorted = [...input];
    sorted.sort((a, b) {
      int cmp = a.momentDate.compareTo(b.momentDate);
      if (cmp == 0) {
        cmp = a.momentTime.compareTo(b.momentTime);
      }
      if (cmp == 0) {
        final aMs = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bMs = b.createdAt?.millisecondsSinceEpoch ?? 0;
        cmp = aMs.compareTo(bMs);
      }
      return newestFirst ? -cmp : cmp;
    });
    return sorted;
  }

  factory MomentModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    final updatedTs = data['updatedAt'];
    final rawIds = data['photoIds'];
    final ids = <String>[];
    if (rawIds is List) {
      for (final item in rawIds) {
        if (item is String && item.trim().isNotEmpty) {
          ids.add(item.trim());
        }
      }
    }
    return MomentModel(
      id: doc.id,
      caption: (data['caption'] as String? ?? '').trim(),
      momentDate: (data['momentDate'] as String? ?? '').trim(),
      momentTime: (data['momentTime'] as String? ?? '').trim(),
      photoIds: ids,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
      updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : null,
    );
  }
}
