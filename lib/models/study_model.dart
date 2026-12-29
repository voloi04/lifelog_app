import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Loại bộ thẻ / cuốn Album học tập.
/// Tiếng Đức là mặc định trung tâm, đồng thời hỗ trợ mở rộng Ngoại ngữ khác & Đa chủ đề.
enum StudyDeckType {
  german(
    'GERMAN',
    'Tiếng Đức',
    'Tiếng Đức',
    Icons.translate_rounded,
    Color(0xFF18181B),
    'de-DE',
  ),
  language(
    'LANGUAGE',
    'Ngoại ngữ khác',
    'Ngoại ngữ',
    Icons.language_rounded,
    Color(0xFFDC2626),
    'en-US',
  ),
  general(
    'GENERAL',
    'Học tập đa chủ đề',
    'Đa chủ đề',
    Icons.lightbulb_rounded,
    Color(0xFFCA8A04),
    'vi-VN',
  );

  const StudyDeckType(
    this.firestoreValue,
    this.label,
    this.shortLabel,
    this.colorIcon,
    this.color,
    this.defaultTtsLocale,
  );

  final String firestoreValue;
  final String label;
  final String shortLabel;
  final IconData colorIcon;
  final Color color;
  final String defaultTtsLocale;

  bool get isGerman => this == StudyDeckType.german;
  bool get isLanguageLike =>
      this == StudyDeckType.german || this == StudyDeckType.language;

  String get frontFieldLabel => switch (this) {
        StudyDeckType.german => 'Từ vựng tiếng Đức',
        StudyDeckType.language => 'Từ vựng / Cụm từ gốc',
        StudyDeckType.general => 'Khái niệm / Câu hỏi (Mặt trước)',
      };

  String get meaningViFieldLabel => switch (this) {
        StudyDeckType.german => 'Nghĩa tiếng Việt',
        StudyDeckType.language => 'Nghĩa tiếng Việt',
        StudyDeckType.general => 'Đáp án / Định nghĩa chính',
      };

  String get meaningEnFieldLabel => switch (this) {
        StudyDeckType.german => 'Nghĩa tiếng Anh (tùy chọn)',
        StudyDeckType.language => 'Nghĩa tiếng Anh / Nghĩa phụ (tùy chọn)',
        StudyDeckType.general => 'Tóm tắt ngắn / Từ khóa Anh (tùy chọn)',
      };

  String get extraFormsFieldLabel => switch (this) {
        StudyDeckType.german => 'Số nhiều / Chia động từ (VD: die Äpfel)',
        StudyDeckType.language => 'Phiên âm / Cách đọc (VD: /ˈæp.əl/)',
        StudyDeckType.general => 'Công thức / Cú pháp bổ sung',
      };

  String get partOfSpeechFieldLabel => switch (this) {
        StudyDeckType.german => 'Từ loại',
        StudyDeckType.language => 'Từ loại',
        StudyDeckType.general => 'Nhãn phân loại',
      };

  List<String> get suggestedPartsOfSpeech => switch (this) {
        StudyDeckType.german || StudyDeckType.language => const <String>[
            'Danh từ',
            'Động từ',
            'Tính từ',
            'Trạng từ',
            'Cụm từ',
            'Giới từ',
            'Liên từ',
            'Đại từ',
            'Thành ngữ',
          ],
        StudyDeckType.general => const <String>[
            'Khái niệm',
            'Công thức',
            'Quy tắc',
            'Câu hỏi',
            'Thuật ngữ',
            'Mẹo nhớ',
          ],
      };

  static StudyDeckType fromFirestore(String? raw) {
    final cleaned = (raw ?? '').trim().toUpperCase();
    for (final t in StudyDeckType.values) {
      if (t.firestoreValue == cleaned) return t;
    }
    return StudyDeckType.german;
  }
}

/// Ngôn ngữ giọng đọc TTS (sử dụng native Android TTS sẵn có trong DeviceBridgeService).
class StudyTtsLanguageOption {
  const StudyTtsLanguageOption({
    required this.tag,
    required this.label,
    required this.shortCode,
  });

  final String tag;
  final String label;
  final String shortCode;
}

const List<StudyTtsLanguageOption> kStudyTtsLanguageOptions =
    <StudyTtsLanguageOption>[
  StudyTtsLanguageOption(tag: 'de-DE', label: 'Tiếng Đức (DE)', shortCode: 'DE'),
  StudyTtsLanguageOption(tag: 'en-US', label: 'Tiếng Anh (EN)', shortCode: 'EN'),
  StudyTtsLanguageOption(tag: 'vi-VN', label: 'Tiếng Việt (VI)', shortCode: 'VI'),
  StudyTtsLanguageOption(tag: 'ja-JP', label: 'Tiếng Nhật (JA)', shortCode: 'JA'),
  StudyTtsLanguageOption(tag: 'ko-KR', label: 'Tiếng Hàn (KO)', shortCode: 'KO'),
  StudyTtsLanguageOption(tag: 'fr-FR', label: 'Tiếng Pháp (FR)', shortCode: 'FR'),
  StudyTtsLanguageOption(tag: 'zh-CN', label: 'Tiếng Trung (ZH)', shortCode: 'ZH'),
  StudyTtsLanguageOption(tag: 'es-ES', label: 'Tiếng Tây Ban Nha (ES)', shortCode: 'ES'),
];

/// Mạo từ giống danh từ tiếng Đức với bảng màu tiêu chuẩn giúp ghi nhớ bằng thị giác:
/// - `der` (giống đực): Xanh dương
/// - `die` (giống cái): Hồng đỏ
/// - `das` (giống trung): Xanh ngọc lục bảo
/// - `die (Pl.)` (số nhiều): Hổ phách
enum GermanArticle {
  der('der', 'der', 'Giống đực', Color(0xFF334155)),
  die('die', 'die', 'Giống cái', Color(0xFFDC2626)),
  das('das', 'das', 'Giống trung', Color(0xFF15803D)),
  plural('die (Pl.)', 'die (Pl.)', 'Số nhiều', Color(0xFFCA8A04));

  const GermanArticle(
    this.value,
    this.badgeText,
    this.meaningLabel,
    this.color,
  );

  final String value;
  final String badgeText;
  final String meaningLabel;
  final Color color;

  bool get isSingularGender =>
      this == GermanArticle.der ||
      this == GermanArticle.die ||
      this == GermanArticle.das;

  static GermanArticle? tryParse(String? raw) {
    final cleaned = (raw ?? '').trim().toLowerCase();
    if (cleaned.isEmpty) return null;
    if (cleaned == 'der') return GermanArticle.der;
    if (cleaned == 'die') return GermanArticle.die;
    if (cleaned == 'das') return GermanArticle.das;
    if (cleaned == 'die (pl.)' || cleaned == 'pl' || cleaned == 'plural') {
      return GermanArticle.plural;
    }
    return null;
  }

  /// Tách nhanh mạo từ đứng đầu nếu người dùng gõ thẳng "der Apfel" hoặc "die Schule".
  static ({GermanArticle? article, String word}) extractLeading(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(
      r'^(der|die|das)\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (match == null) {
      return (article: null, word: trimmed);
    }
    final art = tryParse(match.group(1));
    final rest = (match.group(2) ?? '').trim();
    if (art == null || rest.isEmpty) {
      return (article: null, word: trimmed);
    }
    return (article: art, word: rest);
  }
}

/// Mức độ thành thạo của 1 thẻ kiến thức / từ vựng (Spaced Repetition nhẹ).
enum StudyMasteryLevel {
  fresh(0, 'Mới', Icons.fiber_new_rounded, Color(0xFF52525B)),
  learning(1, 'Đang học', Icons.bolt_rounded, Color(0xFFCA8A04)),
  familiar(2, 'Quen thuộc', Icons.thumb_up_alt_rounded, Color(0xFF18181B)),
  mastered(3, 'Thành thạo', Icons.verified_rounded, Color(0xFF15803D));

  const StudyMasteryLevel(this.level, this.label, this.icon, this.color);

  final int level;
  final String label;
  final IconData icon;
  final Color color;

  static StudyMasteryLevel fromLevel(int level) {
    final clamped = level.clamp(0, 3);
    for (final m in StudyMasteryLevel.values) {
      if (m.level == clamped) return m;
    }
    return StudyMasteryLevel.fresh;
  }
}

/// Đánh giá kết quả ôn tập 1 thẻ trong phiên Flashcard / Quiz / Nối từ (hoặc gán tay trong chi tiết thẻ).
enum StudyReviewRating {
  forgot('FORGOT', 'Chưa nhớ', Icons.replay_rounded, Color(0xFFDC2626)),
  hard('HARD', 'Hơi quên', Icons.schedule_rounded, Color(0xFFCA8A04)),
  good('GOOD', 'Đã thuộc', Icons.check_circle_rounded, Color(0xFF15803D));

  const StudyReviewRating(
    this.firestoreValue,
    this.label,
    this.icon,
    this.color,
  );

  final String firestoreValue;
  final String label;
  final IconData icon;
  final Color color;

  static StudyReviewRating? tryFromFirestore(String? raw) {
    final cleaned = (raw ?? '').trim().toUpperCase();
    for (final r in StudyReviewRating.values) {
      if (r.firestoreValue == cleaned) return r;
    }
    return null;
  }
}

/// Một cuốn Album / Bộ thẻ học tập dưới `users/{uid}/study_decks/{id}`.
class StudyDeckModel {
  const StudyDeckModel({
    required this.id,
    required this.title,
    this.description,
    this.deckType = StudyDeckType.german,
    this.groupName,
    this.colorHex = '#18181B',
    this.iconKey = 'study',
    this.ttsLanguageTag,
    this.sortOrder,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String? description;
  final StudyDeckType deckType;
  final String? groupName;
  final String colorHex;
  final String? iconKey;
  final String? ttsLanguageTag;
  final int? sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get normalizedGroupName => (groupName ?? '').trim();
  String get effectiveTtsLocale {
    final raw = (ttsLanguageTag ?? '').trim();
    if (raw.isNotEmpty) return raw;
    return deckType.defaultTtsLocale;
  }

  StudyDeckModel copyWith({
    String? title,
    String? description,
    StudyDeckType? deckType,
    String? groupName,
    String? colorHex,
    String? iconKey,
    String? ttsLanguageTag,
    int? sortOrder,
  }) {
    return StudyDeckModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      deckType: deckType ?? this.deckType,
      groupName: groupName ?? this.groupName,
      colorHex: colorHex ?? this.colorHex,
      iconKey: iconKey ?? this.iconKey,
      ttsLanguageTag: ttsLanguageTag ?? this.ttsLanguageTag,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Sắp xếp danh sách Album: ưu tiên `sortOrder` kéo thả, album tạo mới hiện lên đầu.
  static List<StudyDeckModel> sortDecks(List<StudyDeckModel> items) {
    final sorted = List<StudyDeckModel>.from(items);
    sorted.sort((a, b) {
      final ao = a.sortOrder;
      final bo = b.sortOrder;
      if (ao != null && bo != null && ao != bo) {
        return ao.compareTo(bo);
      }
      if (ao != null && bo == null) return -1;
      if (ao == null && bo != null) return 1;
      final ac = a.createdAt;
      final bc = b.createdAt;
      if (ac != null && bc != null) {
        final cmp = bc.compareTo(ac);
        if (cmp != 0) return cmp;
      } else if (ac != null) {
        return -1;
      } else if (bc != null) {
        return 1;
      }
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  factory StudyDeckModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawDesc = (data['description'] as String? ?? '').trim();
    final rawGroup = (data['groupName'] as String? ?? '').trim();
    final rawTts = (data['ttsLanguageTag'] as String? ?? '').trim();
    return StudyDeckModel(
      id: doc.id,
      title: (data['title'] as String? ?? '').trim(),
      description: rawDesc.isEmpty ? null : rawDesc,
      deckType: StudyDeckType.fromFirestore(data['deckType'] as String?),
      groupName: rawGroup.isEmpty ? null : rawGroup,
      colorHex: (data['color'] as String? ?? '#18181B').trim(),
      iconKey: (data['icon'] as String?)?.trim(),
      ttsLanguageTag: rawTts.isEmpty ? null : rawTts,
      sortOrder: (data['sortOrder'] as num?)?.toInt(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Một thẻ từ vựng / kiến thức nằm trong Album dưới `users/{uid}/study_cards/{id}`.
class StudyCardModel {
  const StudyCardModel({
    required this.id,
    required this.deckId,
    required this.front,
    required this.meaningVi,
    this.meaningEn,
    this.article,
    this.partOfSpeech,
    this.extraForms,
    this.example,
    this.exampleVi,
    this.note,
    this.customDistractors = const <String>[],
    this.masteryLevel = 0,
    this.correctStreak = 0,
    this.wrongCount = 0,
    this.reviewCount = 0,
    this.lastRating,
    this.nextReviewAt,
    this.lastReviewedAt,
    this.isStarred = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String deckId;
  final String front;
  final String meaningVi;
  final String? meaningEn;
  final String? article;
  final String? partOfSpeech;
  final String? extraForms;
  final String? example;
  final String? exampleVi;
  final String? note;
  final List<String> customDistractors;
  final int masteryLevel;
  final int correctStreak;
  final int wrongCount;
  final int reviewCount;
  final StudyReviewRating? lastRating;
  final DateTime? nextReviewAt;
  final DateTime? lastReviewedAt;
  final bool isStarred;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  GermanArticle? get germanArticle => GermanArticle.tryParse(article);
  StudyMasteryLevel get mastery => StudyMasteryLevel.fromLevel(masteryLevel);

  String get trimmedMeaningEn => (meaningEn ?? '').trim();
  bool get hasMeaningEn => trimmedMeaningEn.isNotEmpty;
  String get trimmedPartOfSpeech => (partOfSpeech ?? '').trim();
  String get trimmedExtraForms => (extraForms ?? '').trim();
  String get trimmedExample => (example ?? '').trim();
  String get trimmedExampleVi => (exampleVi ?? '').trim();
  String get trimmedNote => (note ?? '').trim();

  /// Trạng thái ghi nhớ thực tế (tương thích cả dữ liệu cũ chưa có `lastRating`):
  /// - `isKnown`: Đã thuộc (được đánh dấu Đã thuộc/Đã nhớ hoặc đạt Thành thạo)
  /// - `isHard`: Hơi quên
  /// - `isForgot`: Chưa nhớ (được đánh dấu Chưa nhớ hoặc từng làm sai và đang ở mức 0)
  bool get isKnown =>
      lastRating == StudyReviewRating.good ||
      (lastRating == null && (masteryLevel >= 3 || correctStreak > 0));
  bool get isHard => lastRating == StudyReviewRating.hard;
  bool get isForgot =>
      lastRating == StudyReviewRating.forgot ||
      (lastRating == null && wrongCount > 0 && masteryLevel == 0);

  /// Nhãn trạng thái ngắn gọn hiển thị trên thẻ (ưu tiên `lastRating` rõ ràng).
  ({String label, Color color}) get statusBadge {
    if (isForgot) {
      return (
        label: StudyReviewRating.forgot.label,
        color: StudyReviewRating.forgot.color,
      );
    }
    if (isHard) {
      return (
        label: StudyReviewRating.hard.label,
        color: StudyReviewRating.hard.color,
      );
    }
    if (isKnown) {
      return (
        label: StudyReviewRating.good.label,
        color: StudyReviewRating.good.color,
      );
    }
    return (label: mastery.label, color: mastery.color);
  }

  /// Văn bản mặt trước đã bỏ mạo từ dẫn đầu (dùng khi đã hiện badge mạo từ riêng hoặc đố mạo từ).
  String get plainFrontWithoutArticle {
    final cleanFront = front.trim();
    if (germanArticle == null) return cleanFront;
    final extracted = GermanArticle.extractLeading(cleanFront);
    return extracted.word.isEmpty ? cleanFront : extracted.word;
  }

  /// Hiển thị đầy đủ kèm mạo từ tiếng Đức (VD: "der Apfel") mà không lặp mạo từ.
  String get displayFront {
    final cleanFront = front.trim();
    final art = germanArticle;
    if (art == null) return cleanFront;
    final prefix = art == GermanArticle.plural ? 'die' : art.value;
    if (cleanFront.toLowerCase().startsWith('$prefix ')) {
      return cleanFront;
    }
    return '${art.badgeText} $cleanFront';
  }

  /// Văn bản chuẩn để đọc giọng nói TTS (loại bỏ ký hiệu "(Pl.)").
  String get spokenFront {
    final cleanFront = front.trim();
    final art = germanArticle;
    if (art == null) return cleanFront;
    final prefix = art == GermanArticle.plural ? 'die' : art.value;
    if (cleanFront.toLowerCase().startsWith('$prefix ')) {
      return cleanFront;
    }
    return '$prefix $cleanFront';
  }

  /// Kiểm tra thẻ đã đến hạn ôn tập theo SRS hay chưa.
  bool isDueForReview([DateTime? now]) {
    final ref = now ?? DateTime.now();
    if (nextReviewAt == null) return masteryLevel < 3;
    return !nextReviewAt!.isAfter(ref);
  }

  /// Thẻ có đang thực sự "Cần ôn" tại thời điểm [now] hay không:
  /// - Bấm "Chưa nhớ" (`isForgot`): luôn cần ôn ngay.
  /// - Chưa từng ôn lần nào (`reviewCount == 0 && lastRating == null`): luôn cần ôn.
  /// - Đã bấm "Đã thuộc" hoặc "Hơi quên": rời ngay khỏi "Cần ôn" cho đến khi tới hạn `nextReviewAt`
  ///   (lịch SRS tự giãn 1 → 3 → 7 → 14 → 30 ngày sau mỗi lần làm đúng liên tiếp).
  /// - Với dữ liệu cũ chưa có `nextReviewAt`: không còn cần ôn nếu đã `isKnown`.
  bool needsReview([DateTime? now]) {
    final ref = now ?? DateTime.now();
    if (isForgot) return true;
    if (reviewCount == 0 && lastRating == null) return true;
    if (nextReviewAt == null) return !isKnown;
    return !nextReviewAt!.isAfter(ref);
  }

  /// Nhóm "Mới thêm" — giúp tách riêng mẻ từ mới nhập khỏi kho từ cũ:
  /// - Nếu chưa ôn lần nào (`reviewCount == 0 && lastRating == null`): LUÔN còn ở "Mới thêm".
  /// - Nếu đã làm đúng nhiều lần (`correctStreak >= 3` hoặc `masteryLevel >= 3`): tự rời khỏi "Mới thêm" ngay.
  /// - Nếu đã ôn 1–2 lần: có hiệu lực trong vòng 3 ngày kể từ `createdAt`.
  bool isNewlyAdded([DateTime? now]) {
    if (reviewCount == 0 && lastRating == null) return true;
    if (correctStreak >= 3 || masteryLevel >= 3) return false;
    final created = createdAt;
    if (created == null) return false;
    final ref = now ?? DateTime.now();
    return ref.difference(created) < const Duration(days: 3);
  }

  /// Thẻ đã được thêm từ lâu (từ [days] ngày trở lên, VD: 30 ngày) — hỗ trợ lọc rà soát / chuyển Album lưu trữ.
  bool isOlderThanDays(int days, [DateTime? now]) {
    final created = createdAt;
    if (created == null) return false;
    final ref = now ?? DateTime.now();
    return ref.difference(created) >= Duration(days: days);
  }

  /// Thẻ còn yếu / hay nhầm cần ưu tiên ôn lại.
  bool get isWeak => masteryLevel < 2 || wrongCount > correctStreak;

  /// Tính trạng thái SRS mới sau 1 lượt ôn tập.
  StudyCardModel applyReviewOutcome(
    StudyReviewRating rating, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    const srsDaysByStreak = <int>[1, 3, 7, 14, 30];

    switch (rating) {
      case StudyReviewRating.forgot:
        return copyWith(
          masteryLevel: 0,
          correctStreak: 0,
          wrongCount: wrongCount + 1,
          reviewCount: reviewCount + 1,
          lastRating: StudyReviewRating.forgot,
          lastReviewedAt: ref,
          nextReviewAt: ref,
        );
      case StudyReviewRating.hard:
        final nextLevel = masteryLevel == 0 ? 1 : masteryLevel.clamp(1, 2);
        return copyWith(
          masteryLevel: nextLevel,
          correctStreak: 1,
          reviewCount: reviewCount + 1,
          lastRating: StudyReviewRating.hard,
          lastReviewedAt: ref,
          nextReviewAt: ref.add(const Duration(days: 1)),
        );
      case StudyReviewRating.good:
        final nextStreak = correctStreak + 1;
        final nextLevel = (masteryLevel + 1).clamp(1, 3);
        final idx = (nextStreak - 1).clamp(0, srsDaysByStreak.length - 1);
        final waitDays = srsDaysByStreak[idx];
        return copyWith(
          masteryLevel: nextLevel,
          correctStreak: nextStreak,
          reviewCount: reviewCount + 1,
          lastRating: StudyReviewRating.good,
          lastReviewedAt: ref,
          nextReviewAt: ref.add(Duration(days: waitDays)),
        );
    }
  }

  StudyCardModel copyWith({
    String? deckId,
    String? front,
    String? meaningVi,
    String? meaningEn,
    String? article,
    String? partOfSpeech,
    String? extraForms,
    String? example,
    String? exampleVi,
    String? note,
    List<String>? customDistractors,
    int? masteryLevel,
    int? correctStreak,
    int? wrongCount,
    int? reviewCount,
    StudyReviewRating? lastRating,
    DateTime? nextReviewAt,
    DateTime? lastReviewedAt,
    bool? isStarred,
    DateTime? updatedAt,
  }) {
    return StudyCardModel(
      id: id,
      deckId: deckId ?? this.deckId,
      front: front ?? this.front,
      meaningVi: meaningVi ?? this.meaningVi,
      meaningEn: meaningEn ?? this.meaningEn,
      article: article ?? this.article,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      extraForms: extraForms ?? this.extraForms,
      example: example ?? this.example,
      exampleVi: exampleVi ?? this.exampleVi,
      note: note ?? this.note,
      customDistractors: customDistractors ?? this.customDistractors,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      correctStreak: correctStreak ?? this.correctStreak,
      wrongCount: wrongCount ?? this.wrongCount,
      reviewCount: reviewCount ?? this.reviewCount,
      lastRating: lastRating ?? this.lastRating,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      isStarred: isStarred ?? this.isStarred,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory StudyCardModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    String? optStr(String key) {
      final s = (data[key] as String? ?? '').trim();
      return s.isEmpty ? null : s;
    }

    final rawDistractors = data['customDistractors'];
    final distractors = <String>[];
    if (rawDistractors is List) {
      for (final item in rawDistractors) {
        final text = item.toString().trim();
        if (text.isNotEmpty && !distractors.contains(text)) {
          distractors.add(text);
        }
      }
    }

    return StudyCardModel(
      id: doc.id,
      deckId: (data['deckId'] as String? ?? '').trim(),
      front: (data['front'] as String? ?? '').trim(),
      meaningVi: (data['meaningVi'] as String? ?? '').trim(),
      meaningEn: optStr('meaningEn'),
      article: optStr('article'),
      partOfSpeech: optStr('partOfSpeech'),
      extraForms: optStr('extraForms'),
      example: optStr('example'),
      exampleVi: optStr('exampleVi'),
      note: optStr('note'),
      customDistractors: distractors,
      masteryLevel: ((data['masteryLevel'] as num?)?.toInt() ?? 0).clamp(0, 3),
      correctStreak: ((data['correctStreak'] as num?)?.toInt() ?? 0).clamp(0, 9999),
      wrongCount: ((data['wrongCount'] as num?)?.toInt() ?? 0).clamp(0, 9999),
      reviewCount: ((data['reviewCount'] as num?)?.toInt() ?? 0).clamp(0, 9999),
      lastRating: StudyReviewRating.tryFromFirestore(
        data['lastRating'] as String?,
      ),
      nextReviewAt: (data['nextReviewAt'] as Timestamp?)?.toDate(),
      lastReviewedAt: (data['lastReviewedAt'] as Timestamp?)?.toDate(),
      isStarred: data['isStarred'] == true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

// =============================================================================
// BỘ SINH TRẮC NGHIỆM 4 ĐÁP ÁN THÔNG MINH (4-TIER SMART DISTRACTOR CASCADE)
// =============================================================================

/// Chiều hỏi trong chế độ Trắc nghiệm.
enum StudyQuizDirection {
  frontToVi('Từ → Nghĩa Việt', 'Nhìn từ gốc, chọn nghĩa tiếng Việt đúng'),
  viToFront('Nghĩa Việt → Từ', 'Nhìn nghĩa tiếng Việt, chọn từ gốc đúng'),
  frontToEn('Từ → Tiếng Anh', 'Nhìn từ gốc, chọn nghĩa tiếng Anh tương ứng'),
  enToFront('Tiếng Anh → Từ', 'Nhìn nghĩa tiếng Anh, chọn từ gốc đúng'),
  germanArticle(
    'Mạo từ der / die / das',
    'Đặc sản tiếng Đức: luyện đoán giống danh từ',
  );

  const StudyQuizDirection(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

/// Một câu hỏi Trắc nghiệm đã được sinh đáp án nhiễu sạch & không trùng lặp.
class StudyQuizQuestion {
  const StudyQuizQuestion({
    required this.card,
    required this.direction,
    required this.prompt,
    this.promptSub,
    required this.options,
    required this.correctIndex,
    this.borrowedFromOtherDecks = false,
  });

  final StudyCardModel card;
  final StudyQuizDirection direction;
  final String prompt;
  final String? promptSub;
  final List<String> options;
  final int correctIndex;
  final bool borrowedFromOtherDecks;

  String get correctOption => options[correctIndex];
  bool get hasFullFourOptions =>
      direction == StudyQuizDirection.germanArticle
          ? options.length == 3
          : options.length >= 4;
}

class StudyQuizEngine {
  StudyQuizEngine._();

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  static String _sideText(
    StudyCardModel card,
    StudyQuizDirection direction, {
    required bool isAnswer,
  }) {
    switch (direction) {
      case StudyQuizDirection.frontToVi:
        return isAnswer ? card.meaningVi.trim() : card.displayFront;
      case StudyQuizDirection.viToFront:
        return isAnswer ? card.displayFront : card.meaningVi.trim();
      case StudyQuizDirection.frontToEn:
        return isAnswer ? card.trimmedMeaningEn : card.displayFront;
      case StudyQuizDirection.enToFront:
        return isAnswer ? card.displayFront : card.trimmedMeaningEn;
      case StudyQuizDirection.germanArticle:
        return isAnswer
            ? (card.germanArticle?.value ?? '')
            : card.front.trim();
    }
  }

  /// Sinh danh sách câu hỏi Trắc nghiệm với chiến lược 4 tầng đáp án nhiễu:
  /// - Tầng 0: Bẫy nhiễu thủ công (`customDistractors`) nếu người dùng tự gắn trên thẻ.
  /// - Tầng 1: Các thẻ khác trong cùng Album & **cùng từ loại** (`partOfSpeech`).
  /// - Tầng 2: Các thẻ khác trong cùng Album (khác từ loại).
  /// - Tầng 3: Các thẻ khác thuộc **cùng loại chủ đề (`deckType`)** ở các Album khác
  ///   (giúp Album mới chỉ có 1–3 từ vẫn đủ 4 đáp án chất lượng!).
  /// - Tầng 4: Nếu toàn bộ kho cùng loại vẫn < 4 thẻ khác nghĩa, linh hoạt sinh 2–3 lựa chọn
  ///   (không bao giờ lỗi hay sinh đáp án trùng).
  /// - Riêng chế độ `germanArticle` (`der / die / das`): luôn có 3 đáp án chuẩn dù chỉ có 1 danh từ!
  static List<StudyQuizQuestion> buildQuestions({
    required List<StudyCardModel> targetCards,
    required List<StudyCardModel> deckPoolCards,
    List<StudyCardModel> sameTypePoolCards = const <StudyCardModel>[],
    required StudyQuizDirection direction,
    Random? random,
  }) {
    final rng = random ?? Random();
    final questions = <StudyQuizQuestion>[];
    final orderedTargets = List<StudyCardModel>.from(targetCards)..shuffle(rng);

    for (final card in orderedTargets) {
      if (direction == StudyQuizDirection.germanArticle) {
        final art = card.germanArticle;
        if (art == null || !art.isSingularGender) continue;
        final options = <String>['der', 'die', 'das'];
        final correctIdx = options.indexOf(art.value);
        if (correctIdx < 0) continue;
        questions.add(
          StudyQuizQuestion(
            card: card,
            direction: direction,
            prompt: card.plainFrontWithoutArticle,
            promptSub: card.meaningVi.trim(),
            options: options,
            correctIndex: correctIdx,
          ),
        );
        continue;
      }

      if ((direction == StudyQuizDirection.frontToEn ||
              direction == StudyQuizDirection.enToFront) &&
          !card.hasMeaningEn) {
        continue;
      }

      final prompt = _sideText(card, direction, isAnswer: false);
      final correct = _sideText(card, direction, isAnswer: true);
      if (prompt.isEmpty || correct.isEmpty) continue;

      final usedNorms = <String>{_norm(correct)};
      final distractors = <String>[];
      bool borrowed = false;

      void tryAddCandidate(String raw, {bool fromExternal = false}) {
        if (distractors.length >= 3) return;
        final trimmed = raw.trim();
        if (trimmed.isEmpty) return;
        final key = _norm(trimmed);
        if (usedNorms.add(key)) {
          distractors.add(trimmed);
          if (fromExternal) borrowed = true;
        }
      }

      // Tầng 0: Bẫy nhiễu thủ công do người dùng tự đặt (áp dụng cho chiều hỏi nghĩa)
      if (direction == StudyQuizDirection.frontToVi ||
          direction == StudyQuizDirection.frontToEn) {
        final customCopy = List<String>.from(card.customDistractors)
          ..shuffle(rng);
        for (final trap in customCopy) {
          tryAddCandidate(trap);
        }
      }

      final cardPos = _norm(card.trimmedPartOfSpeech);
      final sameDeckOthers = deckPoolCards
          .where((c) => c.id != card.id)
          .toList()
        ..shuffle(rng);

      // Tầng 1: Cùng Album & cùng Từ loại
      if (cardPos.isNotEmpty) {
        for (final other in sameDeckOthers) {
          if (_norm(other.trimmedPartOfSpeech) == cardPos) {
            tryAddCandidate(_sideText(other, direction, isAnswer: true));
          }
        }
      }

      // Tầng 2: Cùng Album (mọi từ loại)
      for (final other in sameDeckOthers) {
        tryAddCandidate(_sideText(other, direction, isAnswer: true));
      }

      // Tầng 3: Mượn từ các Album khác cùng loại chủ đề (khi Album hiện tại < 4 từ)
      if (distractors.length < 3 && sameTypePoolCards.isNotEmpty) {
        final deckIds = <String>{for (final c in deckPoolCards) c.id};
        final externalOthers = sameTypePoolCards
            .where((c) => c.id != card.id && !deckIds.contains(c.id))
            .toList()
          ..shuffle(rng);
        // Ưu tiên cùng từ loại trước cả trong kho ngoài
        if (cardPos.isNotEmpty) {
          for (final other in externalOthers) {
            if (_norm(other.trimmedPartOfSpeech) == cardPos) {
              tryAddCandidate(
                _sideText(other, direction, isAnswer: true),
                fromExternal: true,
              );
            }
          }
        }
        for (final other in externalOthers) {
          tryAddCandidate(
            _sideText(other, direction, isAnswer: true),
            fromExternal: true,
          );
        }
      }

      // Cần ít nhất 2 lựa chọn (1 đáp án đúng + >= 1 đáp án nhiễu) để tạo câu hỏi trắc nghiệm
      if (distractors.isEmpty) continue;

      final options = <String>[correct, ...distractors]..shuffle(rng);
      final correctIdx = options.indexOf(correct);

      String? subHint;
      if (direction == StudyQuizDirection.frontToVi &&
          card.trimmedPartOfSpeech.isNotEmpty) {
        subHint = card.trimmedPartOfSpeech;
      } else if (direction == StudyQuizDirection.viToFront &&
          card.hasMeaningEn) {
        subHint = 'EN: ${card.trimmedMeaningEn}';
      } else if (direction == StudyQuizDirection.frontToEn &&
          card.trimmedPartOfSpeech.isNotEmpty) {
        subHint = card.trimmedPartOfSpeech;
      } else if (direction == StudyQuizDirection.enToFront) {
        subHint = 'VI: ${card.meaningVi.trim()}';
      }

      questions.add(
        StudyQuizQuestion(
          card: card,
          direction: direction,
          prompt: prompt,
          promptSub: subHint,
          options: options,
          correctIndex: correctIdx,
          borrowedFromOtherDecks: borrowed,
        ),
      );
    }

    return questions;
  }
}

// =============================================================================
// BỘ CHIA VÒNG NỐI TỪ (MATCHING ROUNDS ENGINE)
// =============================================================================

class StudyMatchTile {
  const StudyMatchTile({
    required this.cardId,
    required this.label,
    this.badge,
    this.badgeColor,
  });

  final String cardId;
  final String label;
  final String? badge;
  final Color? badgeColor;
}

class StudyMatchingRound {
  const StudyMatchingRound({
    required this.roundIndex,
    required this.totalRounds,
    required this.leftTiles,
    required this.rightTiles,
    required this.cardsById,
  });

  final int roundIndex;
  final int totalRounds;
  final List<StudyMatchTile> leftTiles;
  final List<StudyMatchTile> rightTiles;
  final Map<String, StudyCardModel> cardsById;
}

class StudyMatchingEngine {
  StudyMatchingEngine._();

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Chia danh sách thẻ thành các vòng Nối từ vừa vặn màn hình điện thoại (tối đa 5 cặp/vòng,
  /// tự cân bằng tránh vòng cuối chỉ còn 1 cặp lẻ loi).
  static List<StudyMatchingRound> buildRounds({
    required List<StudyCardModel> cards,
    bool useEnglishSide = false,
    int maxPairsPerRound = 5,
    Random? random,
  }) {
    final rng = random ?? Random();
    final safeMax = maxPairsPerRound.clamp(2, 6);

    // Lọc các thẻ hợp lệ & không trùng lặp mặt trái/phải để tránh mơ hồ khi nối
    final eligible = <StudyCardModel>[];
    final seenLeft = <String>{};
    final seenRight = <String>{};
    final shuffled = List<StudyCardModel>.from(cards)..shuffle(rng);

    for (final c in shuffled) {
      final left = c.displayFront.trim();
      final right =
          useEnglishSide ? c.trimmedMeaningEn : c.meaningVi.trim();
      if (left.isEmpty || right.isEmpty) continue;
      final lk = _norm(left);
      final rk = _norm(right);
      if (seenLeft.contains(lk) || seenRight.contains(rk)) continue;
      seenLeft.add(lk);
      seenRight.add(rk);
      eligible.add(c);
    }

    if (eligible.length < 2) return const <StudyMatchingRound>[];

    // Cân bằng số cặp giữa các vòng để không bị vòng cuối lẻ 1 cặp
    final roundCount = (eligible.length / safeMax).ceil();
    final chunks = <List<StudyCardModel>>[];
    int cursor = 0;
    for (int r = 0; r < roundCount; r++) {
      final remainingItems = eligible.length - cursor;
      final remainingRounds = roundCount - r;
      final take = (remainingItems / remainingRounds).ceil();
      chunks.add(eligible.sublist(cursor, cursor + take));
      cursor += take;
    }

    final rounds = <StudyMatchingRound>[];
    for (int i = 0; i < chunks.length; i++) {
      final chunk = chunks[i];
      final leftTiles = <StudyMatchTile>[
        for (final c in chunk)
          StudyMatchTile(
            cardId: c.id,
            label: c.germanArticle != null
                ? c.plainFrontWithoutArticle
                : c.displayFront,
            badge: c.germanArticle?.badgeText,
            badgeColor: c.germanArticle?.color,
          ),
      ]..shuffle(rng);

      final rightTiles = <StudyMatchTile>[
        for (final c in chunk)
          StudyMatchTile(
            cardId: c.id,
            label: useEnglishSide ? c.trimmedMeaningEn : c.meaningVi.trim(),
          ),
      ]..shuffle(rng);

      rounds.add(
        StudyMatchingRound(
          roundIndex: i,
          totalRounds: chunks.length,
          leftTiles: leftTiles,
          rightTiles: rightTiles,
          cardsById: <String, StudyCardModel>{for (final c in chunk) c.id: c},
        ),
      );
    }
    return rounds;
  }
}

// =============================================================================
// BỘ PHÂN TÍCH DÁN NHANH HÀNG LOẠT (BULK PASTE PARSER)
// =============================================================================

class StudyBulkCardDraft {
  const StudyBulkCardDraft({
    required this.front,
    required this.meaningVi,
    this.meaningEn,
    this.article,
    this.partOfSpeech,
    this.extraForms,
    this.example,
    this.exampleVi,
  });

  final String front;
  final String meaningVi;
  final String? meaningEn;
  final String? article;
  final String? partOfSpeech;
  final String? extraForms;
  final String? example;
  final String? exampleVi;
}

class StudyBulkParseResult {
  const StudyBulkParseResult({
    required this.drafts,
    required this.skippedLines,
  });

  final List<StudyBulkCardDraft> drafts;
  final int skippedLines;
}

/// Phân tích văn bản dán hàng loạt (mỗi dòng 1 thẻ, phân tách bằng `|`, `Tab` hoặc `;`):
/// `der Apfel | Quả táo | Apple | Danh từ | die Äpfel | Ich esse einen Apfel.`
class StudyBulkImportParser {
  StudyBulkImportParser._();

  static StudyBulkParseResult parse(
    String rawText, {
    required StudyDeckType deckType,
  }) {
    final drafts = <StudyBulkCardDraft>[];
    int skipped = 0;

    final lines = rawText.split(RegExp(r'\r?\n'));
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#') || line.startsWith('//')) {
        continue;
      }

      List<String> cols;
      if (line.contains('|')) {
        cols = line.split('|');
      } else if (line.contains('\t')) {
        cols = line.split('\t');
      } else if (line.contains(';')) {
        cols = line.split(';');
      } else {
        skipped++;
        continue;
      }

      final cleanCols = cols.map((c) => c.trim()).toList();
      if (cleanCols.length < 2 ||
          cleanCols[0].isEmpty ||
          cleanCols[1].isEmpty) {
        skipped++;
        continue;
      }

      String front = cleanCols[0];
      final meaningVi = cleanCols[1];
      String? meaningEn =
          cleanCols.length >= 3 && cleanCols[2].isNotEmpty ? cleanCols[2] : null;
      String? partOfSpeech =
          cleanCols.length >= 4 && cleanCols[3].isNotEmpty ? cleanCols[3] : null;
      String? extraForms =
          cleanCols.length >= 5 && cleanCols[4].isNotEmpty ? cleanCols[4] : null;
      String? example =
          cleanCols.length >= 6 && cleanCols[5].isNotEmpty ? cleanCols[5] : null;
      String? exampleVi =
          cleanCols.length >= 7 && cleanCols[6].isNotEmpty ? cleanCols[6] : null;
      String? article;

      if (deckType == StudyDeckType.german) {
        final extracted = GermanArticle.extractLeading(front);
        if (extracted.article != null) {
          article = extracted.article!.value;
          front = extracted.word;
          partOfSpeech ??= 'Danh từ';
        }
      }

      drafts.add(
        StudyBulkCardDraft(
          front: front.length > 240 ? front.substring(0, 240) : front,
          meaningVi:
              meaningVi.length > 400 ? meaningVi.substring(0, 400) : meaningVi,
          meaningEn: meaningEn != null && meaningEn.length > 300
              ? meaningEn.substring(0, 300)
              : meaningEn,
          article: article,
          partOfSpeech: partOfSpeech != null && partOfSpeech.length > 40
              ? partOfSpeech.substring(0, 40)
              : partOfSpeech,
          extraForms: extraForms != null && extraForms.length > 200
              ? extraForms.substring(0, 200)
              : extraForms,
          example: example != null && example.length > 500
              ? example.substring(0, 500)
              : example,
          exampleVi: exampleVi != null && exampleVi.length > 500
              ? exampleVi.substring(0, 500)
              : exampleVi,
        ),
      );
    }

    return StudyBulkParseResult(drafts: drafts, skippedLines: skipped);
  }
}

// =============================================================================
// BỘ CHỌN MẪU PHIÊN HỌC THÔNG MINH (10 / 20 / 30 / TẤT CẢ — ƯU TIÊN TỪ CHƯA THUỘC)
// =============================================================================

class StudySessionSampler {
  StudySessionSampler._();

  /// Các mốc số thẻ mỗi phiên học (`null` = Tất cả thẻ trong phạm vi).
  static const List<int?> kSizeOptions = <int?>[10, 20, 30, null];

  /// Chọn ngẫu nhiên [limit] thẻ từ [cards] nhưng ưu tiên mạnh thẻ còn yếu:
  /// `Chưa nhớ → Hơi quên → Mới / Đến hạn → Đã thuộc`, sau đó xáo trộn hoàn toàn thứ tự phiên.
  static List<StudyCardModel> pickCards({
    required List<StudyCardModel> cards,
    required int? limit,
    DateTime? now,
    Random? random,
  }) {
    if (cards.isEmpty) return const <StudyCardModel>[];
    final rng = random ?? Random();
    if (limit == null || limit <= 0 || limit >= cards.length) {
      return List<StudyCardModel>.from(cards)..shuffle(rng);
    }

    final ref = now ?? DateTime.now();
    final forgot = <StudyCardModel>[];
    final hard = <StudyCardModel>[];
    final dueOrFresh = <StudyCardModel>[];
    final known = <StudyCardModel>[];

    for (final c in cards) {
      if (c.isForgot) {
        forgot.add(c);
      } else if (c.isHard) {
        hard.add(c);
      } else if (c.isNewlyAdded(ref) || c.needsReview(ref)) {
        dueOrFresh.add(c);
      } else {
        known.add(c);
      }
    }

    forgot.shuffle(rng);
    hard.shuffle(rng);
    dueOrFresh.shuffle(rng);
    known.shuffle(rng);

    final orderedPool = <StudyCardModel>[
      ...forgot,
      ...hard,
      ...dueOrFresh,
      ...known,
    ];
    final picked = orderedPool.take(limit).toList()..shuffle(rng);
    return picked;
  }
}

// =============================================================================
// BỘ PHÁT HIỆN TỪ TRÙNG TRONG ALBUM (SINGLE + BULK PASTE)
// =============================================================================

class StudyBulkDuplicatePartition {
  const StudyBulkDuplicatePartition({
    required this.uniqueDrafts,
    required this.duplicatesWithExisting,
    required this.internalDuplicateCount,
  });

  final List<StudyBulkCardDraft> uniqueDrafts;
  final List<({StudyBulkCardDraft draft, StudyCardModel existing})>
      duplicatesWithExisting;
  final int internalDuplicateCount;

  int get totalDuplicateCount =>
      duplicatesWithExisting.length + internalDuplicateCount;
}

class StudyDuplicateFinder {
  StudyDuplicateFinder._();

  static String _normSpace(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  static ({String plainWord, String? article}) _extractNormalized({
    required String front,
    String? article,
    required StudyDeckType deckType,
  }) {
    var cleanFront = front.trim();
    var art = GermanArticle.tryParse(article)?.value;
    if (deckType == StudyDeckType.german) {
      final extracted = GermanArticle.extractLeading(cleanFront);
      if (extracted.article != null) {
        art ??= extracted.article!.value;
        cleanFront = extracted.word;
      }
    }
    return (plainWord: _normSpace(cleanFront), article: art);
  }

  static bool _sameEntry(
    ({String plainWord, String? article}) a,
    ({String plainWord, String? article}) b,
  ) {
    if (a.plainWord.isEmpty || b.plainWord.isEmpty) return false;
    if (a.plainWord != b.plainWord) return false;
    // Tiếng Đức có cặp danh từ khác giống khác nghĩa (VD: der See = hồ vs die See = biển)
    if (a.article != null && b.article != null && a.article != b.article) {
      return false;
    }
    return true;
  }

  /// Tìm thẻ đã tồn tại trong cùng Album khớp với [front] (+ [article]).
  static StudyCardModel? findDuplicateInDeck({
    required String front,
    String? article,
    required StudyDeckType deckType,
    required List<StudyCardModel> deckCards,
    String? excludeCardId,
  }) {
    final target = _extractNormalized(
      front: front,
      article: article,
      deckType: deckType,
    );
    if (target.plainWord.isEmpty) return null;

    for (final existing in deckCards) {
      if (excludeCardId != null && existing.id == excludeCardId) continue;
      final candidate = _extractNormalized(
        front: existing.front,
        article: existing.article,
        deckType: deckType,
      );
      if (_sameEntry(target, candidate)) {
        return existing;
      }
    }
    return null;
  }

  /// Phân tách danh sách dán hàng loạt thành: thẻ hoàn toàn mới, thẻ trùng với thẻ đã có trong Album,
  /// và số dòng trùng lặp nội bộ ngay trong đoạn văn bản vừa dán.
  static StudyBulkDuplicatePartition partitionBulkDrafts({
    required List<StudyBulkCardDraft> drafts,
    required StudyDeckType deckType,
    required List<StudyCardModel> existingDeckCards,
  }) {
    final unique = <StudyBulkCardDraft>[];
    final dupWithExisting =
        <({StudyBulkCardDraft draft, StudyCardModel existing})>[];
    final seenInBatch = <({String plainWord, String? article})>[];
    int internalDups = 0;

    for (final draft in drafts) {
      final norm = _extractNormalized(
        front: draft.front,
        article: draft.article,
        deckType: deckType,
      );
      if (norm.plainWord.isEmpty) continue;

      final alreadySeen = seenInBatch.any((s) => _sameEntry(s, norm));
      if (alreadySeen) {
        internalDups++;
        continue;
      }
      seenInBatch.add(norm);

      final existing = findDuplicateInDeck(
        front: draft.front,
        article: draft.article,
        deckType: deckType,
        deckCards: existingDeckCards,
      );
      if (existing != null) {
        dupWithExisting.add((draft: draft, existing: existing));
      } else {
        unique.add(draft);
      }
    }

    return StudyBulkDuplicatePartition(
      uniqueDrafts: unique,
      duplicatesWithExisting: dupWithExisting,
      internalDuplicateCount: internalDups,
    );
  }
}

// =============================================================================
// BỘ XUẤT ALBUM SANG VĂN BẢN DẠNG `|` (TƯƠNG THÍCH 100% BULK PASTE)
// =============================================================================

class StudyBulkExporter {
  StudyBulkExporter._();

  static String _sanitizeCell(String raw) => raw
      .replaceAll('|', '/')
      .replaceAll(RegExp(r'[\r\n]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Xuất danh sách thẻ thành chuỗi chuẩn 7 cột phân tách bằng `|`,
  /// tự cắt bỏ các cột trống ở cuối dòng để dễ chỉnh sửa trên Excel / AI và dán lại 100% không lỗi.
  static String exportDeckToPipeText(List<StudyCardModel> cards) {
    final lines = <String>[];
    for (final c in cards) {
      final cols = <String>[
        _sanitizeCell(c.displayFront),
        _sanitizeCell(c.meaningVi),
        _sanitizeCell(c.trimmedMeaningEn),
        _sanitizeCell(c.trimmedPartOfSpeech),
        _sanitizeCell(c.trimmedExtraForms),
        _sanitizeCell(c.trimmedExample),
        _sanitizeCell(c.trimmedExampleVi),
      ];
      while (cols.length > 2 && cols.last.isEmpty) {
        cols.removeLast();
      }
      if (cols[0].isEmpty || cols[1].isEmpty) continue;
      lines.add(cols.join(' | '));
    }
    return lines.join('\n');
  }
}

// =============================================================================
// BỘ CHẤM ĐIỂM CHẾ ĐỘ GÕ TỪ (TYPING RECALL + MẠO TỪ DER / DIE / DAS)
// =============================================================================

class StudyTypingEvaluation {
  const StudyTypingEvaluation({
    required this.isCorrect,
    required this.isExactMatch,
    required this.articleMismatch,
    required this.wordMismatch,
    required this.capitalizationNotice,
    required this.expectedDisplay,
  });

  final bool isCorrect;
  final bool isExactMatch;
  final bool articleMismatch;
  final bool wordMismatch;
  final bool capitalizationNotice;
  final String expectedDisplay;
}

class StudyTypingEvaluator {
  StudyTypingEvaluator._();

  static String _collapseSpaces(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  static StudyTypingEvaluation evaluate({
    required StudyCardModel card,
    required String typedWord,
    String? pickedArticle,
    required bool requireArticle,
  }) {
    final expectedArt = card.germanArticle;
    final needsArticle =
        requireArticle && expectedArt != null && expectedArt.isSingularGender;
    final expectedWord = _collapseSpaces(
      expectedArt != null ? card.plainFrontWithoutArticle : card.front,
    );

    var cleanInput = _collapseSpaces(typedWord);
    var effectivePickedArt = GermanArticle.tryParse(pickedArticle)?.value;

    // Nếu người dùng gõ thẳng "der Apfel" vào ô nhập từ, tự tách thông minh
    if (expectedArt != null) {
      final extracted = GermanArticle.extractLeading(cleanInput);
      if (extracted.article != null) {
        effectivePickedArt ??= extracted.article!.value;
        cleanInput = _collapseSpaces(extracted.word);
      }
    }

    final articleOk =
        !needsArticle || effectivePickedArt == expectedArt.value;
    final wordExact = cleanInput == expectedWord;
    final wordCaseInsensitive =
        cleanInput.toLowerCase() == expectedWord.toLowerCase();
    final isGermanNoun = expectedArt != null ||
        card.trimmedPartOfSpeech.toLowerCase().contains('danh từ');

    final isCorrect = articleOk && wordCaseInsensitive && cleanInput.isNotEmpty;
    final capitalizationNotice =
        isCorrect && !wordExact && isGermanNoun && expectedWord.isNotEmpty;

    return StudyTypingEvaluation(
      isCorrect: isCorrect,
      isExactMatch: articleOk && wordExact,
      articleMismatch: !articleOk,
      wordMismatch: !wordCaseInsensitive || cleanInput.isEmpty,
      capitalizationNotice: capitalizationNotice,
      expectedDisplay: card.displayFront,
    );
  }
}

// =============================================================================
// BỘ MÃ HÓA / GIẢI MÃ SAO LƯU RIÊNG HỌC TẬP (.JSON NHẸ, ĐỘC LẬP)
// =============================================================================

class StudyJsonBackupPayload {
  const StudyJsonBackupPayload({
    required this.exportedAtIso,
    required this.decks,
    required this.cards,
  });

  final String exportedAtIso;
  final List<StudyDeckModel> decks;
  final List<StudyCardModel> cards;
}

class StudyJsonCodec {
  StudyJsonCodec._();

  static const String kFormat = 'lifelog_study_v1';

  static String encode({
    required List<StudyDeckModel> decks,
    required List<StudyCardModel> cards,
    DateTime? exportedAt,
  }) {
    final stamp = (exportedAt ?? DateTime.now()).toIso8601String();
    final deckList = <Map<String, dynamic>>[
      for (final d in decks)
        <String, dynamic>{
          'id': d.id,
          'title': d.title,
          if (d.description != null && d.description!.trim().isNotEmpty)
            'description': d.description!.trim(),
          'deckType': d.deckType.firestoreValue,
          if (d.normalizedGroupName.isNotEmpty)
            'groupName': d.normalizedGroupName,
          'color': d.colorHex,
          if (d.iconKey != null && d.iconKey!.trim().isNotEmpty)
            'icon': d.iconKey!.trim(),
          'ttsLanguageTag': d.effectiveTtsLocale,
          if (d.sortOrder != null) 'sortOrder': d.sortOrder,
        },
    ];

    final cardList = <Map<String, dynamic>>[
      for (final c in cards)
        <String, dynamic>{
          'id': c.id,
          'deckId': c.deckId,
          'front': c.front,
          'meaningVi': c.meaningVi,
          if (c.hasMeaningEn) 'meaningEn': c.trimmedMeaningEn,
          if (c.article != null && c.article!.trim().isNotEmpty)
            'article': c.article!.trim(),
          if (c.trimmedPartOfSpeech.isNotEmpty)
            'partOfSpeech': c.trimmedPartOfSpeech,
          if (c.trimmedExtraForms.isNotEmpty) 'extraForms': c.trimmedExtraForms,
          if (c.trimmedExample.isNotEmpty) 'example': c.trimmedExample,
          if (c.trimmedExampleVi.isNotEmpty) 'exampleVi': c.trimmedExampleVi,
          if (c.trimmedNote.isNotEmpty) 'note': c.trimmedNote,
          if (c.customDistractors.isNotEmpty)
            'customDistractors': c.customDistractors,
          if (c.masteryLevel > 0) 'masteryLevel': c.masteryLevel,
          if (c.correctStreak > 0) 'correctStreak': c.correctStreak,
          if (c.wrongCount > 0) 'wrongCount': c.wrongCount,
          if (c.reviewCount > 0) 'reviewCount': c.reviewCount,
          if (c.lastRating != null) 'lastRating': c.lastRating!.firestoreValue,
          if (c.isStarred) 'isStarred': true,
        },
    ];

    return const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
      'format': kFormat,
      'exportedAt': stamp,
      'decks': deckList,
      'cards': cardList,
    });
  }

  static StudyDeckModel? _deckFromMap(String id, Map<String, dynamic> m) {
    final title = (m['title'] as String? ?? '').trim();
    if (title.isEmpty) return null;
    String? opt(String k) {
      final s = (m[k] as String? ?? '').trim();
      return s.isEmpty ? null : s;
    }

    return StudyDeckModel(
      id: id,
      title: title,
      description: opt('description'),
      deckType: StudyDeckType.fromFirestore(m['deckType'] as String?),
      groupName: opt('groupName'),
      colorHex: (m['color'] as String? ?? '#18181B').trim(),
      iconKey: opt('icon'),
      ttsLanguageTag: opt('ttsLanguageTag'),
      sortOrder: (m['sortOrder'] as num?)?.toInt(),
    );
  }

  static StudyCardModel? _cardFromMap(String id, Map<String, dynamic> m) {
    final deckId = (m['deckId'] as String? ?? '').trim();
    final front = (m['front'] as String? ?? '').trim();
    final meaningVi = (m['meaningVi'] as String? ?? '').trim();
    if (deckId.isEmpty || front.isEmpty || meaningVi.isEmpty) return null;

    String? opt(String k) {
      final s = (m[k] as String? ?? '').trim();
      return s.isEmpty ? null : s;
    }

    final rawDistractors = m['customDistractors'];
    final distractors = <String>[];
    if (rawDistractors is List) {
      for (final item in rawDistractors) {
        final s = item.toString().trim();
        if (s.isNotEmpty && !distractors.contains(s)) distractors.add(s);
      }
    }

    return StudyCardModel(
      id: id,
      deckId: deckId,
      front: front,
      meaningVi: meaningVi,
      meaningEn: opt('meaningEn'),
      article: opt('article'),
      partOfSpeech: opt('partOfSpeech'),
      extraForms: opt('extraForms'),
      example: opt('example'),
      exampleVi: opt('exampleVi'),
      note: opt('note'),
      customDistractors: distractors,
      masteryLevel: ((m['masteryLevel'] as num?)?.toInt() ?? 0).clamp(0, 3),
      correctStreak: ((m['correctStreak'] as num?)?.toInt() ?? 0).clamp(0, 9999),
      wrongCount: ((m['wrongCount'] as num?)?.toInt() ?? 0).clamp(0, 9999),
      reviewCount: ((m['reviewCount'] as num?)?.toInt() ?? 0).clamp(0, 9999),
      lastRating: StudyReviewRating.tryFromFirestore(m['lastRating'] as String?),
      isStarred: m['isStarred'] == true,
    );
  }

  /// Giải mã tệp sao lưu Học tập (`lifelog_study_v1`), đồng thời linh hoạt đọc luôn
  /// `study_decks` & `study_cards` nếu người dùng chọn nhầm file sao lưu tổng `lifelog_backup_v1`.
  static StudyJsonBackupPayload decode(String jsonText) {
    final raw = jsonDecode(jsonText);
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Tệp không đúng định dạng JSON.');
    }

    final format = raw['format']?.toString() ?? '';
    final decks = <StudyDeckModel>[];
    final cards = <StudyCardModel>[];

    if (format == kFormat) {
      final rawDecks = raw['decks'];
      if (rawDecks is List) {
        int idx = 0;
        for (final item in rawDecks.whereType<Map>()) {
          final m = Map<String, dynamic>.from(item);
          final id = (m['id']?.toString() ?? '').trim();
          final d = _deckFromMap(id.isEmpty ? 'deck_${idx++}' : id, m);
          if (d != null) decks.add(d);
        }
      }
      final rawCards = raw['cards'];
      if (rawCards is List) {
        int idx = 0;
        for (final item in rawCards.whereType<Map>()) {
          final m = Map<String, dynamic>.from(item);
          final id = (m['id']?.toString() ?? '').trim();
          final c = _cardFromMap(id.isEmpty ? 'card_${idx++}' : id, m);
          if (c != null) cards.add(c);
        }
      }
    } else if (format == 'lifelog_backup_v1' && raw['collections'] is Map) {
      final cols = raw['collections'] as Map;
      final rawDecks = cols['study_decks'];
      if (rawDecks is List) {
        for (final item in rawDecks.whereType<Map>()) {
          final id = (item['id']?.toString() ?? '').trim();
          final data = item['data'];
          if (id.isNotEmpty && data is Map) {
            final d = _deckFromMap(id, Map<String, dynamic>.from(data));
            if (d != null) decks.add(d);
          }
        }
      }
      final rawCards = cols['study_cards'];
      if (rawCards is List) {
        for (final item in rawCards.whereType<Map>()) {
          final id = (item['id']?.toString() ?? '').trim();
          final data = item['data'];
          if (id.isNotEmpty && data is Map) {
            final c = _cardFromMap(id, Map<String, dynamic>.from(data));
            if (c != null) cards.add(c);
          }
        }
      }
    } else {
      throw const FormatException(
        'Tệp này không phải gói sao lưu Học tập hợp lệ của LifeLog.',
      );
    }

    return StudyJsonBackupPayload(
      exportedAtIso: raw['exportedAt']?.toString() ?? '',
      decks: decks,
      cards: cards,
    );
  }
}
