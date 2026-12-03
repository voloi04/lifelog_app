import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';

/// Chu kỳ lặp tự động cho "Việc cần làm hằng ngày".
enum TodoRecurrenceKind {
  none(value: 'NONE', label: 'Một lần', shortLabel: 'Một lần'),
  daily(value: 'DAILY', label: 'Lặp mỗi ngày', shortLabel: 'Mỗi ngày'),
  weekdays(
    value: 'WEEKDAYS',
    label: 'Thứ 2 – Thứ 6',
    shortLabel: 'T2 – T6',
  ),
  weekends(
    value: 'WEEKENDS',
    label: 'Cuối tuần (T7 – CN)',
    shortLabel: 'Cuối tuần',
  ),
  weekly(value: 'WEEKLY', label: 'Hằng tuần', shortLabel: 'Hằng tuần'),
  monthly(value: 'MONTHLY', label: 'Hằng tháng', shortLabel: 'Hằng tháng');

  const TodoRecurrenceKind({
    required this.value,
    required this.label,
    required this.shortLabel,
  });

  final String value;
  final String label;
  final String shortLabel;

  static TodoRecurrenceKind fromValue(String? raw) {
    final clean = (raw ?? '').trim().toUpperCase();
    for (final k in TodoRecurrenceKind.values) {
      if (k.value == clean) return k;
    }
    return TodoRecurrenceKind.none;
  }
}

/// Quy tắc tạo việc lặp tự động lưu tại `users/{uid}/recurring_todos/{id}`.
class RecurringTodoRuleModel {
  const RecurringTodoRuleModel({
    required this.id,
    required this.title,
    required this.kind,
    required this.startDate,
    this.weekday,
    this.dayOfMonth,
    this.isActive = true,
    this.skippedDates = const <String>[],
    this.createdAt,
  });

  final String id;
  final String title;
  final TodoRecurrenceKind kind;
  final String startDate; // YYYY-MM-DD
  final int? weekday; // 1 (Mon) .. 7 (Sun)
  final int? dayOfMonth; // 1..31
  final bool isActive;
  final List<String> skippedDates; // Các ngày user chủ động xóa bản tự sinh
  final DateTime? createdAt;

  static const List<String> _weekdayNames = <String>[
    'Thứ 2',
    'Thứ 3',
    'Thứ 4',
    'Thứ 5',
    'Thứ 6',
    'Thứ 7',
    'Chủ nhật',
  ];

  static String weekdayLabel(int weekday) {
    final idx = (weekday - 1).clamp(0, 6);
    return _weekdayNames[idx];
  }

  /// Nhãn ngắn gọn hiển thị cạnh việc lặp (VD: "Mỗi ngày", "Thứ 2–6", "Ngày 5 hằng tháng").
  String get scheduleLabel {
    switch (kind) {
      case TodoRecurrenceKind.none:
        return 'Một lần';
      case TodoRecurrenceKind.daily:
        return 'Mỗi ngày';
      case TodoRecurrenceKind.weekdays:
        return 'Thứ 2 – Thứ 6';
      case TodoRecurrenceKind.weekends:
        return 'Cuối tuần';
      case TodoRecurrenceKind.weekly:
        return 'Mỗi ${weekdayLabel(weekday ?? DateTime.monday)}';
      case TodoRecurrenceKind.monthly:
        return 'Ngày ${(dayOfMonth ?? 1).clamp(1, 31)} hằng tháng';
    }
  }

  /// Kiểm tra quy tắc có tự động sinh việc cho ngày `isoDate` (YYYY-MM-DD) hay không.
  bool matchesDate(String isoDate) {
    if (!isActive || kind == TodoRecurrenceKind.none) return false;
    if (isoDate.length < 10) return false;
    if (startDate.isNotEmpty && isoDate.compareTo(startDate) < 0) {
      return false;
    }
    if (skippedDates.contains(isoDate)) return false;

    final dt = AppDateUtils.parseIsoDate(isoDate);
    switch (kind) {
      case TodoRecurrenceKind.none:
        return false;
      case TodoRecurrenceKind.daily:
        return true;
      case TodoRecurrenceKind.weekdays:
        return dt.weekday >= DateTime.monday && dt.weekday <= DateTime.friday;
      case TodoRecurrenceKind.weekends:
        return dt.weekday == DateTime.saturday ||
            dt.weekday == DateTime.sunday;
      case TodoRecurrenceKind.weekly:
        return dt.weekday == (weekday ?? DateTime.monday);
      case TodoRecurrenceKind.monthly:
        final lastDayOfMonth = DateTime(dt.year, dt.month + 1, 0).day;
        final desired = (dayOfMonth ?? 1).clamp(1, lastDayOfMonth);
        return dt.day == desired;
    }
  }

  /// ID cố định cho từng bản việc tự sinh theo ngày -> đảm bảo 100% không bao giờ trùng lặp!
  String generatedTodoIdForDate(String isoDate) => 'rec_${id}_$isoDate';

  factory RecurringTodoRuleModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    final rawSkipped = data['skippedDates'];
    final skipped = rawSkipped is List
        ? rawSkipped
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];
    return RecurringTodoRuleModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      kind: TodoRecurrenceKind.fromValue(data['kind'] as String?),
      startDate: (data['startDate'] as String? ?? '').trim(),
      weekday: (data['weekday'] as num?)?.toInt(),
      dayOfMonth: (data['dayOfMonth'] as num?)?.toInt(),
      isActive: data['isActive'] as bool? ?? true,
      skippedDates: skipped,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}

/// Mô hình "Việc cần làm hôm nay" (lưu theo từng ngày YYYY-MM-DD trong Firestore).
class DailyTodoModel {
  const DailyTodoModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.targetDate,
    this.completedAt,
    this.createdAt,
    this.recurrenceRuleId,
    this.recurrenceLabel,
  });

  final String id;
  final String title;
  final bool isCompleted;
  final String targetDate; // YYYY-MM-DD
  final DateTime? completedAt;
  final DateTime? createdAt;
  final String? recurrenceRuleId;
  final String? recurrenceLabel;

  bool get isRecurringInstance =>
      (recurrenceRuleId ?? '').trim().isNotEmpty;

  factory DailyTodoModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    final completedTs = data['completedAt'];
    final rawRuleId = (data['recurrenceRuleId'] as String? ?? '').trim();
    final rawRecLabel = (data['recurrenceLabel'] as String? ?? '').trim();
    return DailyTodoModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      isCompleted: data['isCompleted'] as bool? ?? false,
      targetDate: data['targetDate'] as String? ?? '',
      completedAt: completedTs is Timestamp ? completedTs.toDate() : null,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
      recurrenceRuleId: rawRuleId.isEmpty ? null : rawRuleId,
      recurrenceLabel: rawRecLabel.isEmpty ? null : rawRecLabel,
    );
  }
}
