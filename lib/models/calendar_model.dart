import 'package:cloud_firestore/cloud_firestore.dart';

/// Sự kiện tự chỉnh của người dùng trên Lịch dưới `users/{uid}/calendar_events/{id}` (màu Xanh Sky).
class CalendarEventModel {
  const CalendarEventModel({
    required this.id,
    required this.title,
    required this.eventDate,
    required this.isRecurringYearly,
    this.note,
    this.createdAt,
  });

  final String id;
  final String title;
  final String eventDate; // YYYY-MM-DD
  final bool isRecurringYearly;
  final String? note;
  final DateTime? createdAt;

  /// Kiểm tra sự kiện có xuất hiện ở ngày (year, month, day) không
  bool matchesDate(int year, int month, int day) {
    final parts = eventDate.split('-');
    if (parts.length != 3) return false;
    final ey = int.tryParse(parts[0]);
    final em = int.tryParse(parts[1]);
    final ed = int.tryParse(parts[2]);
    if (ey == null || em == null || ed == null) return false;

    if (isRecurringYearly) {
      final maxDayInMonth = DateTime(year, month + 1, 0).day;
      final clampedDay = ed > maxDayInMonth ? maxDayInMonth : ed;
      return em == month && clampedDay == day;
    }
    return ey == year && em == month && ed == day;
  }

  factory CalendarEventModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    return CalendarEventModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      eventDate: data['eventDate'] as String? ?? '',
      isRecurringYearly: data['isRecurringYearly'] as bool? ?? false,
      note: (data['note'] as String?)?.trim(),
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}

/// Bản ghi Admin chỉnh sửa / thêm / ẩn ngày lễ hệ thống dưới
/// `users/{uid}/system_holiday_overrides/{id}`.
/// - Nếu trùng `baseHolidayId` của ngày lễ có sẵn: ghi đè tiêu đề/ghi chú hoặc ẩn (`isDeleted: true`).
/// - Nếu là ngày lễ hệ thống do Admin tự tạo (`isCustomSystem: true`): hỗ trợ lặp lại hằng năm theo Dương lịch hoặc Âm lịch!
class SystemHolidayOverrideModel {
  const SystemHolidayOverrideModel({
    required this.id,
    required this.title,
    required this.note,
    required this.month,
    required this.day,
    required this.isLunar,
    this.isDeleted = false,
    this.isCustomSystem = false,
  });

  final String id; // VD: "sys-s-0101" hoặc "sys-l-0101" hoặc id tự sinh "admin-..."
  final String title;
  final String note;
  final int month; // 1..12
  final int day; // 1..31
  final bool isLunar;
  final bool isDeleted;
  final bool isCustomSystem;

  factory SystemHolidayOverrideModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return SystemHolidayOverrideModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      note: (data['note'] as String? ?? '').trim(),
      month: (data['month'] as num?)?.toInt() ?? 1,
      day: (data['day'] as num?)?.toInt() ?? 1,
      isLunar: data['isLunar'] as bool? ?? false,
      isDeleted: data['isDeleted'] as bool? ?? false,
      isCustomSystem: data['isCustomSystem'] as bool? ?? false,
    );
  }
}

/// Ngày được người dùng đánh dấu sao ⭐ dưới `users/{uid}/starred_days/{isoDate}`.
class StarredDayModel {
  const StarredDayModel({
    required this.dateIso,
    this.createdAt,
  });

  final String dateIso; // YYYY-MM-DD (dùng luôn làm docId để tránh trùng lặp)
  final DateTime? createdAt;

  factory StarredDayModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    return StarredDayModel(
      dateIso: (data['date'] as String?)?.trim().isNotEmpty == true
          ? (data['date'] as String).trim()
          : doc.id,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}
