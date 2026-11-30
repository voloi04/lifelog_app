import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Mô hình 1 Chỉ số cá nhân dưới `users/{uid}/metrics/{id}`.
class MetricModel {
  const MetricModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.colorHex,
    required this.isArchived,
    this.createdAt,
  });

  final String id;
  final String name;
  final String unit;
  final String colorHex;
  final bool isArchived;
  final DateTime? createdAt;

  factory MetricModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    return MetricModel(
      id: doc.id,
      name: (data['name'] as String? ?? '').trim(),
      unit: (data['unit'] as String? ?? '').trim(),
      colorHex: (data['color'] as String? ?? '#0EA5E9').trim(),
      isArchived: data['isArchived'] as bool? ?? false,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}

/// Một bản ghi đo đạc của Chỉ số dưới `users/{uid}/metric_logs/{id}`.
class MetricLogModel {
  const MetricLogModel({
    required this.id,
    required this.metricId,
    required this.value,
    required this.recordedDate,
    this.note,
    this.createdAt,
  });

  final String id;
  final String metricId;
  final double value;
  final String recordedDate; // YYYY-MM-DD
  final String? note;
  final DateTime? createdAt;

  factory MetricLogModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final createdTs = data['createdAt'];
    return MetricLogModel(
      id: doc.id,
      metricId: data['metricId'] as String? ?? '',
      value: (data['value'] as num?)?.toDouble() ?? 0.0,
      recordedDate: data['recordedDate'] as String? ?? '',
      note: (data['note'] as String?)?.trim(),
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}

/// Chỉ số kèm danh sách log đã sắp xếp mới nhất → cũ nhất, giá trị hiện tại & độ biến thiên.
class MetricWithLogs {
  const MetricWithLogs({
    required this.metric,
    required this.logs,
    required this.latestValue,
    required this.latestDate,
    required this.delta,
  });

  final MetricModel metric;
  final List<MetricLogModel> logs; // mới nhất trước
  final double? latestValue;
  final String? latestDate;
  final double? delta;

  static MetricWithLogs compute({
    required MetricModel metric,
    required List<MetricLogModel> allLogs,
  }) {
    final logs = allLogs.where((l) => l.metricId == metric.id).toList()
      ..sort((a, b) {
        final cmp = b.recordedDate.compareTo(a.recordedDate);
        if (cmp != 0) return cmp;
        final aTs = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTs = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTs.compareTo(aTs);
      });

    final latest = logs.isNotEmpty ? logs.first : null;
    final prev = logs.length >= 2 ? logs[1] : null;
    final double? delta = (latest != null && prev != null)
        ? double.parse((latest.value - prev.value).toStringAsFixed(2))
        : null;

    return MetricWithLogs(
      metric: metric,
      logs: logs,
      latestValue: latest?.value,
      latestDate: latest?.recordedDate,
      delta: delta,
    );
  }

  /// Định dạng số đẹp gọn (có dấu phẩy ngăn cách nghìn cho tiền tệ VND/USD hoặc số lớn)
  static String formatValue(double value, String unit) {
    final upper = unit.toUpperCase();
    if (upper == 'VND' || value.abs() >= 10000) {
      return NumberFormat('#,##0.##', 'en_US').format(value);
    }
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
}

/// Chỉ số khối cơ thể BMI tự tính từ Cân nặng (kg) & Chiều cao (cm).
class BmiInfo {
  const BmiInfo({
    required this.bmi,
    required this.label,
    required this.color,
  });

  final double bmi;
  final String label;
  final Color color;

  static BmiInfo? compute({
    double? weightKg,
    double? heightCm,
    String? heightUnit,
  }) {
    if (weightKg == null || heightCm == null || weightKg <= 0 || heightCm <= 0) {
      return null;
    }
    final normalizedUnit = (heightUnit ?? '').trim().toLowerCase();
    final bool isMeters = normalizedUnit == 'm' ||
        normalizedUnit == 'mét' ||
        normalizedUnit == 'met' ||
        heightCm < 3.0;
    final hMeters = isMeters ? heightCm : heightCm / 100.0;
    if (hMeters <= 0) return null;
    final bmi = double.parse((weightKg / (hMeters * hMeters)).toStringAsFixed(1));
    if (bmi < 18.5) {
      return BmiInfo(bmi: bmi, label: 'Thiếu cân', color: const Color(0xFF0EA5E9));
    }
    if (bmi < 23.0) {
      return BmiInfo(bmi: bmi, label: 'Cân đối', color: const Color(0xFF10B981));
    }
    if (bmi < 25.0) {
      return BmiInfo(bmi: bmi, label: 'Hơi dư nhẹ', color: const Color(0xFFF59E0B));
    }
    return BmiInfo(bmi: bmi, label: 'Cần lưu ý', color: const Color(0xFFE11D48));
  }
}
