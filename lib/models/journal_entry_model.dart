import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';

/// 10 trạng thái Cảm xúc gắn với mỗi dòng Nhật ký (phục vụ Lịch nhiệt Cảm xúc & LifeLog Wrapped).
enum JournalMood {
  happy(
    value: 'happy',
    label: 'Rất vui',
    emoji: '😄',
    icon: Icons.sentiment_very_satisfied_rounded,
    color: Color(0xFFF59E0B),
  ),
  grateful(
    value: 'grateful',
    label: 'Biết ơn',
    emoji: '🥰',
    icon: Icons.favorite_rounded,
    color: Color(0xFFEC4899),
  ),
  excited(
    value: 'excited',
    label: 'Hào hứng',
    emoji: '🤩',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFF97316),
  ),
  proud(
    value: 'proud',
    label: 'Tự hào',
    emoji: '😎',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFF0EA5E9),
  ),
  peaceful(
    value: 'peaceful',
    label: 'Bình yên',
    emoji: '😌',
    icon: Icons.spa_rounded,
    color: Color(0xFF10B981),
  ),
  neutral(
    value: 'neutral',
    label: 'Bình thường',
    emoji: '🙂',
    icon: Icons.sentiment_neutral_rounded,
    color: Color(0xFF38BDF8),
  ),
  tired(
    value: 'tired',
    label: 'Mệt mỏi',
    emoji: '😴',
    icon: Icons.bedtime_rounded,
    color: Color(0xFF8B5CF6),
  ),
  sad(
    value: 'sad',
    label: 'Buồn bã',
    emoji: '😢',
    icon: Icons.water_drop_rounded,
    color: Color(0xFF6366F1),
  ),
  stressed(
    value: 'stressed',
    label: 'Căng thẳng',
    emoji: '😣',
    icon: Icons.bolt_rounded,
    color: Color(0xFFF43F5E),
  ),
  angry(
    value: 'angry',
    label: 'Bực bội',
    emoji: '😤',
    icon: Icons.whatshot_rounded,
    color: Color(0xFFDC2626),
  );

  const JournalMood({
    required this.value,
    required this.label,
    required this.emoji,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final String emoji;
  final IconData icon;
  final Color color;

  static JournalMood? fromValue(String? raw) {
    final clean = (raw ?? '').trim().toLowerCase();
    if (clean.isEmpty) return null;
    for (final m in JournalMood.values) {
      if (m.value == clean) return m;
    }
    return null;
  }
}

/// Một dòng viết trong cuốn Nhật ký hằng ngày dưới `users/{uid}/journal_entries/{id}`.
/// - Mỗi dòng gắn chặt với 1 ngày (`entryDate`: YYYY-MM-DD), thời điểm viết (`writtenTime`: HH:mm)
///   và tùy chọn cảm xúc (`mood`).
/// - Mỗi lần viết cộng +12 XP.
class JournalEntryModel {
  const JournalEntryModel({
    required this.id,
    required this.content,
    required this.entryDate,
    required this.writtenTime,
    this.mood,
    this.createdAt,
  });

  final String id;
  final String content;
  final String entryDate; // YYYY-MM-DD
  final String writtenTime; // HH:mm
  final JournalMood? mood;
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
      mood: JournalMood.fromValue(data['mood'] as String?),
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
    );
  }
}
