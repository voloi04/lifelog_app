import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';
import 'permanent_note_model.dart';

/// Thư gửi cho bản thân trong tương lai dưới `users/{uid}/future_letters/{id}`.
/// Quy tắc niêm phong & thời hạn chỉnh sửa nghiêm ngặt:
/// - Sau khi viết, nội dung thư BỊ ẨN hoàn toàn cho tới đúng ngày nhận (`deliverDate`).
///   Trên danh sách chỉ hiển thị tiêu đề, ngày gửi (viết) và ngày dự kiến mở thư.
/// - Quy tắc thời hạn chỉnh sửa tính từ ngày viết (`writtenDate`):
///   1) Gửi tương lai TRÊN 1 NĂM (`deliverDate - writtenDate > 365 ngày`):
///      được chỉnh sửa trong **30 ngày** đầu kể từ ngày viết; sau 30 ngày khóa tuyệt đối
///      (không chỉnh sửa, không xem nội dung, không xóa).
///   2) Gửi tương lai TỪ 7 NGÀY ĐẾN 1 NĂM (`7 <= diff <= 365 ngày`):
///      chỉ được chỉnh sửa trong **7 ngày** đầu kể từ ngày viết; sau 7 ngày khóa tuyệt đối.
///   3) Gửi tương lai DƯỚI 7 NGÀY (`diff < 7 ngày`):
///      **không được chỉnh sửa** — niêm phong ngay lập tức cho tới ngày nhận.
/// - Khi tới ngày nhận (`today >= deliverDate`): thư mở khóa trong Hộp thư (Header),
///   cho phép đọc trọn vẹn nội dung, lưu trữ (Archive/Khôi phục) và xóa.
class FutureLetterModel {
  const FutureLetterModel({
    required this.id,
    required this.title,
    required this.content,
    required this.writtenDate,
    required this.writtenTime,
    required this.deliverDate,
    this.mediaItems = const <NoteMediaAttachment>[],
    this.isRead = false,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final String writtenDate; // YYYY-MM-DD (ngày viết/gửi gốc)
  final String writtenTime; // HH:mm
  final String deliverDate; // YYYY-MM-DD (ngày nhận thư tương lai)
  final List<NoteMediaAttachment> mediaItems;
  final bool isRead;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasMedia => mediaItems.isNotEmpty;
  int get imageCount => mediaItems.where((m) => m.isImage).length;
  int get videoCount => mediaItems.where((m) => m.isVideo).length;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime get _writtenDay => _dateOnly(AppDateUtils.parseIsoDate(writtenDate));
  DateTime get _deliverDay => _dateOnly(AppDateUtils.parseIsoDate(deliverDate));

  /// Tổng số ngày chờ từ lúc viết đến ngày nhận thư
  int get totalWaitDays => _deliverDay.difference(_writtenDay).inDays;

  /// Thời hạn được phép chỉnh sửa (ngày) tính từ ngày viết ban đầu:
  /// > 365 ngày => 30 ngày | 7..365 ngày => 7 ngày | < 7 ngày => 0 ngày
  int get editWindowDays {
    final wait = totalWaitDays;
    if (wait > 365) return 30;
    if (wait >= 7) return 7;
    return 0;
  }

  /// Đã tới (hoặc qua) ngày nhận thư chưa
  bool isDelivered([DateTime? now]) {
    final today = _dateOnly(now ?? DateTime.now());
    return !today.isBefore(_deliverDay);
  }

  /// Số ngày còn lại cho tới ngày mở thư (0 nếu đã tới ngày nhận)
  int daysUntilDelivery([DateTime? now]) {
    final today = _dateOnly(now ?? DateTime.now());
    return math.max(0, _deliverDay.difference(today).inDays);
  }

  /// Số ngày đã trôi qua kể từ ngày viết thư
  int daysSinceWritten([DateTime? now]) {
    final today = _dateOnly(now ?? DateTime.now());
    return math.max(0, today.difference(_writtenDay).inDays);
  }

  /// Số ngày còn lại trong thời hạn được phép chỉnh sửa (0 nếu đã hết hạn hoặc không được chỉnh)
  int remainingEditDays([DateTime? now]) {
    if (isDelivered(now)) return 0;
    final window = editWindowDays;
    if (window <= 0) return 0;
    final elapsed = daysSinceWritten(now);
    return math.max(0, window - elapsed);
  }

  /// Chỉ được ĐỌC nội dung khi đã tới ngày nhận thư!
  bool canRead([DateTime? now]) => isDelivered(now);

  /// Chỉ được CHỈNH SỬA trước ngày nhận thư khi vẫn còn trong thời hạn (30 ngày / 7 ngày)
  bool canEdit([DateTime? now]) => !isDelivered(now) && remainingEditDays(now) > 0;

  /// Trước ngày nhận: chỉ xóa được khi còn trong thời hạn chỉnh sửa; đã khóa niêm phong thì KHÔNG được xóa!
  /// Sau khi đã tới ngày nhận: có thể xóa thoải mái.
  bool canDelete([DateTime? now]) => isDelivered(now) || canEdit(now);

  /// Có thể lưu trữ (Archive / Khôi phục) khi đã tới ngày nhận thư
  bool canArchive([DateTime? now]) => isDelivered(now);

  /// Đang ở trạng thái niêm phong tuyệt đối (chưa tới ngày nhận & không thể sửa / xem / xóa)
  bool isStrictlySealed([DateTime? now]) => !isDelivered(now) && !canEdit(now);

  /// Mô tả ngắn quy tắc niêm phong áp dụng cho bức thư này
  String get lockRuleLabel {
    final wait = totalWaitDays;
    if (wait > 365) return 'Trên 1 năm · Cho sửa 30 ngày đầu';
    if (wait >= 7) return 'Dưới 1 năm · Cho sửa 7 ngày đầu';
    return 'Dưới 7 ngày · Niêm phong ngay';
  }

  factory FutureLetterModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    final updatedTs = data['updatedAt'];
    final parsedMedia = <NoteMediaAttachment>[];
    final rawMedia = data['mediaItems'];
    if (rawMedia is List) {
      for (final m in rawMedia) {
        if (m is Map) {
          final item =
              NoteMediaAttachment.fromMap(Map<String, dynamic>.from(m));
          if (item.id.isNotEmpty) parsedMedia.add(item);
        }
      }
    }
    return FutureLetterModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      content: (data['content'] as String? ?? '').trim(),
      writtenDate: (data['writtenDate'] as String? ?? '').trim(),
      writtenTime: (data['writtenTime'] as String? ?? '').trim(),
      deliverDate: (data['deliverDate'] as String? ?? '').trim(),
      mediaItems: parsedMedia,
      isRead: data['isRead'] as bool? ?? false,
      isArchived: data['isArchived'] as bool? ?? false,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
      updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : null,
    );
  }
}
