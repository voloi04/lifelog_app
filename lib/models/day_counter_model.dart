import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';

enum CounterMode {
  since('SINCE', 'Đã trôi qua'),
  until('UNTIL', 'Đếm ngược');

  const CounterMode(this.firestoreValue, this.label);

  final String firestoreValue;
  final String label;

  static CounterMode fromFirestore(String? raw) {
    if (raw == 'SINCE') return CounterMode.since;
    return CounterMode.until;
  }
}

/// Mô hình Đếm ngược (UNTIL) & Đếm ngày trôi qua (SINCE) dưới `users/{uid}/day_counters/{id}`.
class DayCounterModel {
  const DayCounterModel({
    required this.id,
    required this.title,
    required this.referenceDate,
    required this.mode,
    required this.colorHex,
    this.iconKey,
    required this.isArchived,
    this.createdAt,
  });

  final String id;
  final String title;
  final String referenceDate; // YYYY-MM-DD
  final CounterMode mode;
  final String colorHex;
  final String? iconKey;
  final bool isArchived;
  final DateTime? createdAt;

  /// Số ngày tính theo ngày hiện tại (trả về >= 0 để hiển thị đẹp)
  int get displayDays {
    final diff = AppDateUtils.daysDiffFromToday(
      referenceDate,
      isSince: mode == CounterMode.since,
    );
    return diff < 0 ? 0 : diff;
  }

  /// Chênh lệch gốc có dấu để biết đã tới ngày hoặc đã qua mốc chưa
  int get rawDiff => AppDateUtils.daysDiffFromToday(
        referenceDate,
        isSince: mode == CounterMode.since,
      );

  factory DayCounterModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    final mode = CounterMode.fromFirestore(data['mode'] as String?);
    return DayCounterModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      referenceDate: data['referenceDate'] as String? ?? AppDateUtils.todayIso(),
      mode: mode,
      colorHex: (data['color'] as String? ??
              (mode == CounterMode.since ? '#10B981' : '#F59E0B'))
          .trim(),
      iconKey: data['icon'] as String?,
      isArchived: data['isArchived'] as bool? ?? false,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}
