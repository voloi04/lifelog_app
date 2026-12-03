import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/date_utils.dart';
import 'permanent_note_model.dart';

const List<String> _kMomentWeekdaysVn = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật',
];

/// Một bài đăng Khoảnh khắc (nhật ký ảnh & video tự do) dưới `users/{uid}/moments/{id}`.
/// - Hỗ trợ tự do 1 hoặc nhiều ảnh, chỉ video, hoặc kết hợp ảnh + video trong cùng 1 khoảnh khắc
///   (`mediaItems` giữ đúng thứ tự, phần tử đầu tiên là ảnh/video bìa).
/// - Dữ liệu media gốc lưu cục bộ HD 100% trên bộ nhớ thiết bị để mở tức thì và không tốn Cloud.
class MomentModel {
  const MomentModel({
    required this.id,
    required this.caption,
    required this.momentDate,
    required this.momentTime,
    required this.photoIds,
    this.mediaItems = const <NoteMediaAttachment>[],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String caption;
  final String momentDate; // YYYY-MM-DD
  final String momentTime; // HH:mm
  final List<String> photoIds;
  final List<NoteMediaAttachment> mediaItems;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Danh sách media thống nhất (ảnh + video) theo đúng thứ tự người dùng chọn.
  /// Tương thích ngược 100% với các Khoảnh khắc cũ chỉ có `photoIds`.
  List<NoteMediaAttachment> get effectiveMediaItems {
    if (mediaItems.isNotEmpty) return mediaItems;
    return photoIds
        .map((pid) => NoteMediaAttachment(id: pid, type: 'image'))
        .toList();
  }

  List<String> get allMediaIds =>
      effectiveMediaItems.map((m) => m.id).toList();
  int get mediaCount => effectiveMediaItems.length;
  int get photoCount => effectiveMediaItems.where((m) => m.isImage).length;
  int get videoCount => effectiveMediaItems.where((m) => m.isVideo).length;
  bool get hasVideos => videoCount > 0;
  bool get hasMultipleMedia => effectiveMediaItems.length > 1;
  bool get hasMultiplePhotos => hasMultipleMedia;
  NoteMediaAttachment? get coverMedia =>
      effectiveMediaItems.isNotEmpty ? effectiveMediaItems.first : null;
  String get coverPhotoId => coverMedia?.id ?? '';

  /// Chuỗi tóm tắt media gọn cho chi tiết/xác nhận xóa (VD: "2 ảnh · 1 video" hoặc "1 video")
  String get mediaSummaryLabel {
    if (photoCount > 0 && videoCount > 0) {
      return '$photoCount ảnh · $videoCount video';
    }
    if (videoCount > 0) return '$videoCount video';
    return '$photoCount ảnh';
  }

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
    final parsedMedia = <NoteMediaAttachment>[];
    final rawMedia = data['mediaItems'];
    if (rawMedia is List) {
      for (final item in rawMedia) {
        if (item is Map) {
          final parsed =
              NoteMediaAttachment.fromMap(Map<String, dynamic>.from(item));
          if (parsed.id.isNotEmpty) parsedMedia.add(parsed);
        }
      }
    }
    return MomentModel(
      id: doc.id,
      caption: (data['caption'] as String? ?? '').trim(),
      momentDate: (data['momentDate'] as String? ?? '').trim(),
      momentTime: (data['momentTime'] as String? ?? '').trim(),
      photoIds: ids.isNotEmpty
          ? ids
          : parsedMedia.map((m) => m.id).toList(),
      mediaItems: parsedMedia,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
      updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : null,
    );
  }
}
