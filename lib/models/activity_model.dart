import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';

/// Mô hình Hoạt động (+1) dưới `users/{uid}/activities/{id}`.
/// Mặc định khi tạo mới: hiển thị Tháng + Năm + Tổng (Tuần bỏ chọn, người dùng tự bật).
class ActivityModel {
  const ActivityModel({
    required this.id,
    required this.name,
    required this.colorHex,
    this.iconKey,
    required this.showWeek,
    required this.showMonth,
    required this.showYear,
    required this.showTotal,
    required this.isArchived,
    this.createdAt,
  });

  final String id;
  final String name;
  final String colorHex;
  final String? iconKey;
  final bool showWeek;
  final bool showMonth;
  final bool showYear;
  final bool showTotal;
  final bool isArchived;
  final DateTime? createdAt;

  factory ActivityModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    return ActivityModel(
      id: doc.id,
      name: (data['name'] as String? ?? '').trim(),
      colorHex: (data['color'] as String? ?? '#10B981').trim(),
      iconKey: data['icon'] as String?,
      showWeek: data['showWeek'] as bool? ?? false,
      showMonth: data['showMonth'] as bool? ?? true,
      showYear: data['showYear'] as bool? ?? true,
      showTotal: data['showTotal'] as bool? ?? true,
      isArchived: data['isArchived'] as bool? ?? false,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}

/// Mô hình một lần tương tác `+1` của hoạt động dưới `users/{uid}/activity_logs/{id}`.
class ActivityLogModel {
  const ActivityLogModel({
    required this.id,
    required this.activityId,
    required this.loggedDate,
    this.loggedTime,
    required this.count,
    this.note,
    this.createdAt,
  });

  final String id;
  final String activityId;
  final String loggedDate; // YYYY-MM-DD
  final String? loggedTime; // HH:mm
  final int count;
  final String? note;
  final DateTime? createdAt;

  factory ActivityLogModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    return ActivityLogModel(
      id: doc.id,
      activityId: data['activityId'] as String? ?? '',
      loggedDate: data['loggedDate'] as String? ?? '',
      loggedTime: data['loggedTime'] as String?,
      count: (data['count'] as num?)?.toInt() ?? 1,
      note: data['note'] as String?,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}

/// Thống kê đếm Tuần / Tháng / Năm / Tổng của 1 hoạt động tại ngày đang chọn.
class ActivityWithStats {
  const ActivityWithStats({
    required this.activity,
    required this.weekCount,
    required this.monthCount,
    required this.monthNumber,
    required this.yearCount,
    required this.yearNumber,
    required this.allTimeCount,
  });

  final ActivityModel activity;
  final int weekCount;
  final int monthCount;
  final int monthNumber;
  final int yearCount;
  final int yearNumber;
  final int allTimeCount;

  static ActivityWithStats compute({
    required ActivityModel activity,
    required List<ActivityLogModel> allLogs,
    required String selectedDate,
  }) {
    final parsed = AppDateUtils.parseIsoDate(selectedDate);
    final yearStr = parsed.year.toString().padLeft(4, '0');
    final monthPrefix = '$yearStr-${parsed.month.toString().padLeft(2, '0')}';
    final week = AppDateUtils.weekRangeFor(selectedDate);

    int weekCount = 0;
    int monthCount = 0;
    int yearCount = 0;
    int allTimeCount = 0;

    for (final log in allLogs) {
      if (log.activityId != activity.id) continue;
      final c = log.count;
      allTimeCount += c;
      if (log.loggedDate.startsWith(yearStr)) {
        yearCount += c;
      }
      if (log.loggedDate.startsWith(monthPrefix)) {
        monthCount += c;
      }
      if (log.loggedDate.compareTo(week.startIso) >= 0 &&
          log.loggedDate.compareTo(week.endIso) <= 0) {
        weekCount += c;
      }
    }

    return ActivityWithStats(
      activity: activity,
      weekCount: weekCount,
      monthCount: monthCount,
      monthNumber: parsed.month,
      yearCount: yearCount,
      yearNumber: parsed.year,
      allTimeCount: allTimeCount,
    );
  }
}
