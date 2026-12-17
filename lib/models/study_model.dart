import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';

/// Khung tham chiếu trình độ tiếng Đức chuẩn châu Âu (Goethe-Zertifikat CEFR).
enum GermanCefrLevel {
  a1(
    code: 'A1',
    shortLabel: 'A1',
    fullLabel: 'A1 · Sơ cấp',
    goetheBadge: 'Chuẩn Goethe A1',
    color: Color(0xFF10B981),
    description:
        'Trình độ sơ cấp (Start Deutsch 1): từ vựng & cấu trúc nền tảng nhất để giao tiếp hằng ngày.',
  ),
  a2(
    code: 'A2',
    shortLabel: 'A2',
    fullLabel: 'A2 · Cơ bản',
    goetheBadge: 'Chuẩn Goethe A2',
    color: Color(0xFF0284C7),
    description:
        'Trình độ cơ bản: mở rộng vốn từ về công việc, học tập, sức khỏe, du lịch và cảm xúc.',
  ),
  b1(
    code: 'B1',
    shortLabel: 'B1',
    fullLabel: 'B1 · Trung cấp',
    goetheBadge: 'Chuẩn Goethe B1',
    color: Color(0xFFD97706),
    description:
        'Trình độ trung cấp: diễn đạt quan điểm, thảo luận công nghệ, kinh tế, xã hội và tương lai.',
  ),
  b2(
    code: 'B2',
    shortLabel: 'B2',
    fullLabel: 'B2 · Trung cao cấp',
    goetheBadge: 'Chuẩn Goethe B2',
    color: Color(0xFFDC2626),
    description:
        'Trình độ trung cao cấp: thảo luận khoa học, quản trị, tâm lý, chính sách & toàn cầu hóa trôi chảy.',
  ),
  c1(
    code: 'C1',
    shortLabel: 'C1',
    fullLabel: 'C1 · Cao cấp',
    goetheBadge: 'Chuẩn Goethe C1 / TestDaF',
    color: Color(0xFFB45309),
    description:
        'Trình độ cao cấp học thuật: từ vựng sắc bén cho luận văn, phản biện, triết học, luật pháp & TestDaF.',
  ),
  c2(
    code: 'C2',
    shortLabel: 'C2',
    fullLabel: 'C2 · Thành thạo',
    goetheBadge: 'Chuẩn Goethe C2 / GDS',
    color: Color(0xFF991B1B),
    description:
        'Trình độ cao nhất (Großes Deutsches Sprachdiplom): sắc thái bản ngữ, thành ngữ tinh tế, công nghệ tương lai & hùng biện học thuật.',
  );

  const GermanCefrLevel({
    required this.code,
    required this.shortLabel,
    required this.fullLabel,
    required this.goetheBadge,
    required this.color,
    required this.description,
  });

  final String code;
  final String shortLabel;
  final String fullLabel;
  final String goetheBadge;
  final Color color;
  final String description;

  static GermanCefrLevel fromCode(String? raw) {
    switch ((raw ?? '').trim().toUpperCase()) {
      case 'A2':
        return GermanCefrLevel.a2;
      case 'B1':
        return GermanCefrLevel.b1;
      case 'B2':
        return GermanCefrLevel.b2;
      case 'C1':
        return GermanCefrLevel.c1;
      case 'C2':
        return GermanCefrLevel.c2;
      default:
        return GermanCefrLevel.a1;
    }
  }
}

/// Mạo từ xác định tiếng Đức phân màu trực quan chuẩn:
/// - `der` (Maskulinum — giống đực): Xanh dương
/// - `die` (Femininum — giống cái): Đỏ hồng
/// - `das` (Neutrum — giống trung): Xanh ngọc
enum GermanArticle {
  der(
    label: 'der',
    indefinite: 'ein',
    genderVi: 'Giống đực',
    genderDe: 'Maskulinum',
    color: Color(0xFF0284C7),
  ),
  die(
    label: 'die',
    indefinite: 'eine',
    genderVi: 'Giống cái',
    genderDe: 'Femininum',
    color: Color(0xFFE11D48),
  ),
  das(
    label: 'das',
    indefinite: 'ein',
    genderVi: 'Giống trung',
    genderDe: 'Neutrum',
    color: Color(0xFF10B981),
  );

  const GermanArticle({
    required this.label,
    required this.indefinite,
    required this.genderVi,
    required this.genderDe,
    required this.color,
  });

  final String label;
  final String indefinite;
  final String genderVi;
  final String genderDe;
  final Color color;

  static GermanArticle? fromString(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'der':
        return GermanArticle.der;
      case 'die':
        return GermanArticle.die;
      case 'das':
        return GermanArticle.das;
      default:
        return null;
    }
  }
}

/// Phân loại từ vựng tiếng Đức.
enum StudyWordType {
  noun(
    key: 'noun',
    label: 'Danh từ',
    germanLabel: 'Nomen',
    shortLabel: 'Nomen',
    color: Color(0xFF0284C7),
  ),
  verb(
    key: 'verb',
    label: 'Động từ',
    germanLabel: 'Verb',
    shortLabel: 'Verb',
    color: Color(0xFF10B981),
  ),
  adjective(
    key: 'adjective',
    label: 'Tính từ',
    germanLabel: 'Adjektiv',
    shortLabel: 'Adj.',
    color: Color(0xFFD97706),
  ),
  adverb(
    key: 'adverb',
    label: 'Trạng từ',
    germanLabel: 'Adverb',
    shortLabel: 'Adv.',
    color: Color(0xFF0EA5E9),
  ),
  phrase(
    key: 'phrase',
    label: 'Cụm giao tiếp',
    germanLabel: 'Redewendung',
    shortLabel: 'Cụm',
    color: Color(0xFFE11D48),
  ),
  preposition(
    key: 'preposition',
    label: 'Giới từ',
    germanLabel: 'Präposition',
    shortLabel: 'Präp.',
    color: Color(0xFF14B8A6),
  ),
  conjunction(
    key: 'conjunction',
    label: 'Liên từ',
    germanLabel: 'Konjunktion',
    shortLabel: 'Konj.',
    color: Color(0xFF0369A1),
  );

  const StudyWordType({
    required this.key,
    required this.label,
    required this.germanLabel,
    required this.shortLabel,
    required this.color,
  });

  final String key;
  final String label;
  final String germanLabel;
  final String shortLabel;
  final Color color;

  static StudyWordType fromKey(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    for (final v in StudyWordType.values) {
      if (v.key == lower) return v;
    }
    return StudyWordType.noun;
  }
}

/// Mức đánh giá lặp lại ngắt quãng (SRS) sau mỗi lượt ôn từ.
enum StudyReviewGrade {
  again(
    label: 'Chưa nhớ',
    hint: 'Ôn lại ngay',
    color: Color(0xFFE11D48),
    icon: Icons.refresh_rounded,
  ),
  good(
    label: 'Hơi nhớ',
    hint: 'Nhắc sau 1–3 ngày',
    color: Color(0xFFD97706),
    icon: Icons.thumb_up_alt_rounded,
  ),
  mastered(
    label: 'Đã thuộc',
    hint: 'Giãn 7–30 ngày',
    color: Color(0xFF10B981),
    icon: Icons.verified_rounded,
  );

  const StudyReviewGrade({
    required this.label,
    required this.hint,
    required this.color,
    required this.icon,
  });

  final String label;
  final String hint;
  final Color color;
  final IconData icon;
}

/// Ký tự đặc biệt tiếng Đức dùng trên thanh gõ nhanh.
const List<String> kGermanQuickChars = <String>[
  'ä',
  'ö',
  'ü',
  'ß',
  'Ä',
  'Ö',
  'Ü',
];

/// Một câu ví dụ tiếng Đức (hoặc câu ghép mở rộng) kèm bản dịch tiếng Việt.
class StudyExampleSentence {
  const StudyExampleSentence({
    required this.sentence,
    required this.translation,
  });

  final String sentence;
  final String translation;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'sentence': sentence.trim(),
        'translation': translation.trim(),
      };

  factory StudyExampleSentence.fromMap(Map<String, dynamic> data) {
    return StudyExampleSentence(
      sentence: (data['sentence'] as String? ?? '').trim(),
      translation: (data['translation'] as String? ?? '').trim(),
    );
  }
}

/// Chủ đề từ vựng tiếng Đức (hỗ trợ cả giáo trình tích hợp sẵn lẫn chủ đề thêm thủ công).
class GermanTopic {
  const GermanTopic({
    required this.id,
    required this.title,
    required this.germanSubtitle,
    required this.cefrLevel,
    required this.description,
    required this.iconKey,
    required this.colorHex,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String germanSubtitle;
  final GermanCefrLevel cefrLevel;
  final String description;
  final String iconKey;
  final String colorHex;
  final bool isCustom;

  Map<String, dynamic> toJsonMap() => <String, dynamic>{
        'id': id,
        'title': title.trim(),
        'germanSubtitle': germanSubtitle.trim(),
        'cefrLevel': cefrLevel.code,
        'description': description.trim(),
        'iconKey': iconKey.trim().isEmpty ? 'study' : iconKey.trim(),
        'colorHex': colorHex.trim().isEmpty ? '#DC2626' : colorHex.trim(),
      };

  Map<String, dynamic> toMap() => <String, dynamic>{
        'title': title.trim(),
        'germanSubtitle': germanSubtitle.trim(),
        'cefrLevel': cefrLevel.code,
        'description': description.trim(),
        'iconKey': iconKey.trim().isEmpty ? 'study' : iconKey.trim(),
        'colorHex': colorHex.trim().isEmpty ? '#DC2626' : colorHex.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  GermanTopic copyWith({
    String? id,
    String? title,
    String? germanSubtitle,
    GermanCefrLevel? cefrLevel,
    String? description,
    String? iconKey,
    String? colorHex,
    bool? isCustom,
  }) {
    return GermanTopic(
      id: id ?? this.id,
      title: title ?? this.title,
      germanSubtitle: germanSubtitle ?? this.germanSubtitle,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  factory GermanTopic.fromMap(
    String id,
    Map<String, dynamic> data, {
    bool isCustom = true,
  }) {
    return GermanTopic(
      id: id,
      title: (data['title'] as String? ?? 'Chủ đề mới').trim(),
      germanSubtitle: (data['germanSubtitle'] as String? ?? '').trim(),
      cefrLevel: GermanCefrLevel.fromCode(data['cefrLevel'] as String?),
      description: (data['description'] as String? ?? '').trim(),
      iconKey: (data['iconKey'] as String? ?? 'study').trim(),
      colorHex: (data['colorHex'] as String? ?? '#DC2626').trim(),
      isCustom: isCustom,
    );
  }

  factory GermanTopic.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return GermanTopic.fromMap(
      doc.id,
      doc.data() ?? const <String, dynamic>{},
      isCustom: true,
    );
  }
}

/// Một mục từ vựng tiếng Đức chuẩn CEFR (tích hợp sẵn hoặc thêm thủ công với nhiều câu ghép/ví dụ).
class GermanVocabWord {
  const GermanVocabWord({
    required this.id,
    required this.topicId,
    required this.cefrLevel,
    required this.word,
    this.article,
    required this.wordType,
    this.grammarForm,
    required this.phonetic,
    required this.meanings,
    required this.explanation,
    required this.examples,
    this.isCustom = false,
  });

  final String id;
  final String topicId;
  final GermanCefrLevel cefrLevel;
  final String word;
  final GermanArticle? article;
  final StudyWordType wordType;
  final String? grammarForm;
  final String phonetic;
  final List<String> meanings;
  final String explanation;
  final List<StudyExampleSentence> examples;
  final bool isCustom;

  Map<String, dynamic> toJsonMap() => <String, dynamic>{
        'id': id,
        'topicId': topicId.trim(),
        'cefrLevel': cefrLevel.code,
        'word': word.trim(),
        if (article != null) 'article': article!.label,
        'wordType': wordType.key,
        if (grammarForm != null && grammarForm!.trim().isNotEmpty)
          'grammarForm': grammarForm!.trim(),
        'phonetic': phonetic.trim(),
        'meanings': meanings
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'explanation': explanation.trim(),
        'examples': examples
            .where((e) => e.sentence.trim().isNotEmpty)
            .map((e) => e.toMap())
            .toList(),
      };

  Map<String, dynamic> toMap() => <String, dynamic>{
        'topicId': topicId.trim(),
        'cefrLevel': cefrLevel.code,
        'word': word.trim(),
        if (article != null) 'article': article!.label,
        'wordType': wordType.key,
        if (grammarForm != null && grammarForm!.trim().isNotEmpty)
          'grammarForm': grammarForm!.trim(),
        'phonetic': phonetic.trim(),
        'meanings': meanings
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'explanation': explanation.trim(),
        'examples': examples
            .where((e) => e.sentence.trim().isNotEmpty)
            .map((e) => e.toMap())
            .toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  GermanVocabWord copyWith({
    String? id,
    String? topicId,
    GermanCefrLevel? cefrLevel,
    String? word,
    GermanArticle? article,
    bool clearArticle = false,
    StudyWordType? wordType,
    String? grammarForm,
    String? phonetic,
    List<String>? meanings,
    String? explanation,
    List<StudyExampleSentence>? examples,
    bool? isCustom,
  }) {
    return GermanVocabWord(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      word: word ?? this.word,
      article: clearArticle ? null : (article ?? this.article),
      wordType: wordType ?? this.wordType,
      grammarForm: grammarForm ?? this.grammarForm,
      phonetic: phonetic ?? this.phonetic,
      meanings: meanings ?? this.meanings,
      explanation: explanation ?? this.explanation,
      examples: examples ?? this.examples,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  factory GermanVocabWord.fromMap(
    String id,
    Map<String, dynamic> data, {
    bool isCustom = true,
  }) {
    final rawMeanings = (data['meanings'] as List<dynamic>?) ?? const [];
    final parsedMeanings = rawMeanings
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final rawExamples = (data['examples'] as List<dynamic>?) ?? const [];
    final parsedExamples = <StudyExampleSentence>[];
    for (final item in rawExamples) {
      if (item is Map) {
        final ex = StudyExampleSentence.fromMap(Map<String, dynamic>.from(item));
        if (ex.sentence.isNotEmpty) parsedExamples.add(ex);
      }
    }
    return GermanVocabWord(
      id: id,
      topicId: (data['topicId'] as String? ?? '').trim(),
      cefrLevel: GermanCefrLevel.fromCode(data['cefrLevel'] as String?),
      word: (data['word'] as String? ?? '').trim(),
      article: GermanArticle.fromString(data['article'] as String?),
      wordType: StudyWordType.fromKey(data['wordType'] as String?),
      grammarForm: (data['grammarForm'] as String?)?.trim(),
      phonetic: (data['phonetic'] as String? ?? '').trim(),
      meanings: parsedMeanings.isEmpty ? const <String>['(Chưa có nghĩa)'] : parsedMeanings,
      explanation: (data['explanation'] as String? ?? '').trim(),
      examples: parsedExamples,
      isCustom: isCustom,
    );
  }

  factory GermanVocabWord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return GermanVocabWord.fromMap(
      doc.id,
      doc.data() ?? const <String, dynamic>{},
      isCustom: true,
    );
  }

  /// Từ hiển thị đầy đủ kèm mạo từ `der/die/das` (nếu là danh từ đếm được).
  String get displayWordWithArticle {
    if (article == null) return word;
    final lower = word.toLowerCase();
    if (lower.startsWith('der ') ||
        lower.startsWith('die ') ||
        lower.startsWith('das ')) {
      return word;
    }
    return '${article!.label} $word';
  }

  /// Phần từ lõi không có mạo từ `der/die/das`.
  String get bareWordWithoutArticle {
    final trimmed = word.trim();
    final lower = trimmed.toLowerCase();
    for (final prefix in const <String>['der ', 'die ', 'das ']) {
      if (lower.startsWith(prefix)) {
        return trimmed.substring(prefix.length).trim();
      }
    }
    return trimmed;
  }

  String get primaryMeaning => meanings.isNotEmpty ? meanings.first : '';

  Color get accentColor => article?.color ?? wordType.color;

  /// Kiểm tra đáp án người dùng gõ trong chế độ **Xem nghĩa viết chữ**.
  /// - Không phân biệt hoa/thường và khoảng trắng thừa.
  /// - Khi `requireArticle == true` (và từ có `der/die/das`), bắt buộc đúng cả mạo từ.
  /// - Khi `requireArticle == false`, chấp nhận gõ đúng phần từ lõi HOẶC kèm mạo từ đúng.
  bool matchesTypedAnswer(
    String userInput, {
    bool requireArticle = false,
  }) {
    String norm(String s) =>
        s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

    final typed = norm(userInput);
    if (typed.isEmpty) return false;

    final fullTarget = norm(displayWordWithArticle);
    final bareTarget = norm(bareWordWithoutArticle);

    if (requireArticle && article != null) {
      return typed == fullTarget;
    }
    return typed == fullTarget || typed == bareTarget;
  }
}

/// Tiến độ học tập cá nhân của người dùng cho từng từ vựng tiếng Đức (SRS + đánh sao).
class GermanWordProgress {
  const GermanWordProgress({
    required this.wordId,
    this.isStarred = false,
    this.masteryLevel = 0,
    this.reviewCount = 0,
    this.correctCount = 0,
    this.nextReviewAt,
    this.lastReviewedAt,
  });

  final String wordId;
  final bool isStarred;
  final int masteryLevel; // 0..5 (3+ = Đã thuộc)
  final int reviewCount;
  final int correctCount;
  final DateTime? nextReviewAt;
  final DateTime? lastReviewedAt;

  bool get isMastered => masteryLevel >= 3;

  bool get isDefault =>
      !isStarred &&
      masteryLevel == 0 &&
      reviewCount == 0 &&
      correctCount == 0 &&
      nextReviewAt == null &&
      lastReviewedAt == null;

  /// Từ nằm trong danh sách **Cần ôn** khi người dùng chủ động đánh dấu `Chưa nhớ` / `Hơi nhớ`
  /// đã đến hạn (và CHƯA được đánh dấu `Đã thuộc`). Các trò chơi luyện tập tuyệt đối không tự
  /// thêm hay xóa từ khỏi `Cần ôn` hoặc `Đã thuộc`.
  bool isDueForReview(DateTime now) {
    if (isMastered || nextReviewAt == null) return false;
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(
      nextReviewAt!.year,
      nextReviewAt!.month,
      nextReviewAt!.day,
    );
    return !dueDay.isAfter(today);
  }

  /// Ghi nhận 1 lượt trả lời trong các chế độ chơi (Điền từ, Săn mạo từ, Ghép cặp, Gõ chữ, Trắc nghiệm).
  /// **TUYỆT ĐỐI giữ nguyên** `masteryLevel` (`Đã thuộc`) và `nextReviewAt` (`Cần ôn`)
  /// để trạng thái chỉ thay đổi khi người dùng tự thao tác thủ công.
  GermanWordProgress recordGameAttempt({
    required bool isCorrect,
    required DateTime now,
  }) {
    return GermanWordProgress(
      wordId: wordId,
      isStarred: isStarred,
      masteryLevel: masteryLevel,
      reviewCount: reviewCount + 1,
      correctCount: isCorrect ? correctCount + 1 : correctCount,
      nextReviewAt: nextReviewAt,
      lastReviewedAt: now,
    );
  }

  /// Áp dụng SRS chuẩn:
  /// - `again` → level 0, ôn lại ngay trong ngày.
  /// - `good` → +1 ngày (lv 1) hoặc +3 ngày (lv 2).
  /// - `mastered` → +7 ngày (lv 3), +14 ngày (lv 4), +30 ngày (lv 5).
  GermanWordProgress applyGrade(StudyReviewGrade grade, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    int nextMastery = masteryLevel;
    int intervalDays = 0;
    int nextCorrect = correctCount;

    switch (grade) {
      case StudyReviewGrade.again:
        nextMastery = 0;
        intervalDays = 0;
        break;
      case StudyReviewGrade.good:
        nextMastery = (masteryLevel + 1).clamp(1, 2);
        intervalDays = nextMastery == 1 ? 1 : 3;
        nextCorrect = correctCount + 1;
        break;
      case StudyReviewGrade.mastered:
        nextMastery = (masteryLevel + 1).clamp(3, 5);
        intervalDays = nextMastery == 3
            ? 7
            : (nextMastery == 4 ? 14 : 30);
        nextCorrect = correctCount + 1;
        break;
    }

    return GermanWordProgress(
      wordId: wordId,
      isStarred: isStarred,
      masteryLevel: nextMastery,
      reviewCount: reviewCount + 1,
      correctCount: nextCorrect,
      nextReviewAt: today.add(Duration(days: intervalDays)),
      lastReviewedAt: now,
    );
  }

  GermanWordProgress copyWith({
    bool? isStarred,
    int? masteryLevel,
    int? reviewCount,
    int? correctCount,
    DateTime? nextReviewAt,
    DateTime? lastReviewedAt,
  }) {
    return GermanWordProgress(
      wordId: wordId,
      isStarred: isStarred ?? this.isStarred,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      reviewCount: reviewCount ?? this.reviewCount,
      correctCount: correctCount ?? this.correctCount,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        if (isStarred) 's': true,
        if (masteryLevel > 0) 'm': masteryLevel,
        if (reviewCount > 0) 'r': reviewCount,
        if (correctCount > 0) 'c': correctCount,
        if (nextReviewAt != null) 'n': AppDateUtils.toIsoDate(nextReviewAt!),
        if (lastReviewedAt != null) 'l': lastReviewedAt!.millisecondsSinceEpoch,
      };

  static GermanWordProgress fromMap(String wordId, Map<String, dynamic> data) {
    DateTime? parseIso(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) {
        return DateTime.tryParse(raw.trim());
      }
      if (raw is Timestamp) return raw.toDate();
      return null;
    }

    DateTime? parseEpoch(dynamic raw) {
      if (raw is int && raw > 0) {
        return DateTime.fromMillisecondsSinceEpoch(raw);
      }
      if (raw is Timestamp) return raw.toDate();
      return null;
    }

    return GermanWordProgress(
      wordId: wordId,
      isStarred: data['s'] as bool? ?? false,
      masteryLevel: ((data['m'] as num?)?.toInt() ?? 0).clamp(0, 5),
      reviewCount: (data['r'] as num?)?.toInt() ?? 0,
      correctCount: (data['c'] as num?)?.toInt() ?? 0,
      nextReviewAt: parseIso(data['n']),
      lastReviewedAt: parseEpoch(data['l']),
    );
  }
}

/// Một phần nội dung cấu trúc bên trong Bài Ngữ pháp tiếng Đức.
class GermanGrammarSection {
  const GermanGrammarSection({
    required this.heading,
    required this.body,
    this.tableHeaders = const <String>[],
    this.tableRows = const <List<String>>[],
    this.examples = const <StudyExampleSentence>[],
    this.tip,
  });

  final String heading;
  final String body;
  final List<String> tableHeaders;
  final List<List<String>> tableRows;
  final List<StudyExampleSentence> examples;
  final String? tip;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'heading': heading.trim(),
        'body': body.trim(),
        if (tableHeaders.isNotEmpty) 'tableHeaders': tableHeaders,
        if (tableRows.isNotEmpty) 'tableRows': tableRows,
        if (examples.isNotEmpty)
          'examples': examples
              .where((e) => e.sentence.trim().isNotEmpty)
              .map((e) => e.toMap())
              .toList(),
        if (tip != null && tip!.trim().isNotEmpty) 'tip': tip!.trim(),
      };

  factory GermanGrammarSection.fromMap(Map<String, dynamic> data) {
    final headers = ((data['tableHeaders'] as List<dynamic>?) ?? const [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final rows = <List<String>>[];
    final rawRows = (data['tableRows'] as List<dynamic>?) ?? const [];
    for (final row in rawRows) {
      if (row is List) {
        rows.add(row.map((c) => c.toString().trim()).toList());
      }
    }
    final exList = <StudyExampleSentence>[];
    final rawExamples = (data['examples'] as List<dynamic>?) ?? const [];
    for (final item in rawExamples) {
      if (item is Map) {
        final ex = StudyExampleSentence.fromMap(Map<String, dynamic>.from(item));
        if (ex.sentence.isNotEmpty) exList.add(ex);
      }
    }
    final rawTip = (data['tip'] as String?)?.trim();
    return GermanGrammarSection(
      heading: (data['heading'] as String? ?? 'Nội dung chính').trim(),
      body: (data['body'] as String? ?? '').trim(),
      tableHeaders: headers,
      tableRows: rows,
      examples: exList,
      tip: (rawTip != null && rawTip.isNotEmpty) ? rawTip : null,
    );
  }
}

/// Một câu hỏi kiểm tra nhanh cuối bài Ngữ pháp.
class GermanGrammarQuizQuestion {
  const GermanGrammarQuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'prompt': prompt.trim(),
        'options': options.map((o) => o.trim()).toList(),
        'correctIndex': correctIndex,
        'explanation': explanation.trim(),
      };

  factory GermanGrammarQuizQuestion.fromMap(Map<String, dynamic> data) {
    final opts = ((data['options'] as List<dynamic>?) ?? const <dynamic>[])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final safeOpts = opts.length >= 2 ? opts : const <String>['A', 'B'];
    final idx = ((data['correctIndex'] as num?)?.toInt() ?? 0)
        .clamp(0, safeOpts.length - 1);
    return GermanGrammarQuizQuestion(
      prompt: (data['prompt'] as String? ?? '').trim(),
      options: safeOpts,
      correctIndex: idx,
      explanation: (data['explanation'] as String? ?? '').trim(),
    );
  }
}

/// Một câu hỏi Trắc nghiệm / Thử thách tùy chỉnh do Admin tạo cho Đấu trường Tiếng Đức.
class AdminStudyQuizQuestion {
  const AdminStudyQuizQuestion({
    required this.id,
    required this.cefrLevel,
    required this.topicTag,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.germanAudioText,
  });

  final String id;
  final GermanCefrLevel cefrLevel;
  final String topicTag;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? germanAudioText;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'cefrLevel': cefrLevel.code,
        'topicTag': topicTag.trim(),
        'prompt': prompt.trim(),
        'options': options.map((e) => e.trim()).toList(),
        'correctIndex': correctIndex,
        'explanation': explanation.trim(),
        if (germanAudioText != null && germanAudioText!.trim().isNotEmpty)
          'germanAudioText': germanAudioText!.trim(),
      };

  factory AdminStudyQuizQuestion.fromMap(Map<String, dynamic> data) {
    final opts = ((data['options'] as List<dynamic>?) ?? const <dynamic>[])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final safeOpts = opts.length >= 2 ? opts : const <String>['Đáp án A', 'Đáp án B'];
    final idx = ((data['correctIndex'] as num?)?.toInt() ?? 0)
        .clamp(0, safeOpts.length - 1);
    return AdminStudyQuizQuestion(
      id: (data['id'] as String? ?? 'q_${DateTime.now().millisecondsSinceEpoch}')
          .trim(),
      cefrLevel: GermanCefrLevel.fromCode(data['cefrLevel'] as String?),
      topicTag: (data['topicTag'] as String? ?? 'Tổng hợp').trim(),
      prompt: (data['prompt'] as String? ?? '').trim(),
      options: safeOpts,
      correctIndex: idx,
      explanation: (data['explanation'] as String? ?? '').trim(),
      germanAudioText: (data['germanAudioText'] as String?)?.trim(),
    );
  }
}

/// Cấu hình Quản trị Admin toàn diện (CMS tự chủ) cho Học Tiếng Đức:
/// - Tùy chỉnh luật & thông số cả 6 Trò chơi
/// - Chỉnh sửa / Thêm ví dụ / Ẩn-Khôi phục MỌI Từ vựng & Chủ đề có sẵn (1.020+ từ · 46+ chủ đề)
/// - Chỉnh sửa toàn bộ nội dung lý thuyết + mini-quiz 27 bài Ngữ pháp & Thêm bài Ngữ pháp mới
/// - Bộ câu hỏi Thử thách riêng của Admin & Xuất/Nhập JSON hàng loạt
class GermanStudyAdminConfig {
  const GermanStudyAdminConfig({
    this.artikelRoundCount = 15,
    this.artikelHearts = 3,
    this.artikelPointsPerHit = 100,
    this.speedMatchSeconds = 60,
    this.speedMatchPairsPerRound = 5,
    this.speedMatchBonusSeconds = 5,
    this.flashcardBatchSize = 15,
    this.typingBatchSize = 12,
    this.typingRequireArticleDefault = false,
    this.quizBatchSize = 12,
    this.fillBlankBatchSize = 12,
    this.minCardsForXp = 5,
    this.grammarQuizOverrides = const <String, List<GermanGrammarQuizQuestion>>{},
    this.customQuizQuestions = const <AdminStudyQuizQuestion>[],
    this.wordOverrides = const <String, GermanVocabWord>{},
    this.hiddenWordIds = const <String>{},
    this.topicOverrides = const <String, GermanTopic>{},
    this.hiddenTopicIds = const <String>{},
    this.grammarLessonOverrides = const <String, GermanGrammarLesson>{},
    this.customGrammarLessons = const <GermanGrammarLesson>[],
    this.hiddenGrammarLessonIds = const <String>{},
  });

  static const GermanStudyAdminConfig defaults = GermanStudyAdminConfig();

  final int artikelRoundCount;
  final int artikelHearts;
  final int artikelPointsPerHit;
  final int speedMatchSeconds;
  final int speedMatchPairsPerRound;
  final int speedMatchBonusSeconds;
  final int flashcardBatchSize;
  final int typingBatchSize;
  final bool typingRequireArticleDefault;
  final int quizBatchSize;
  final int fillBlankBatchSize;
  final int minCardsForXp;
  final Map<String, List<GermanGrammarQuizQuestion>> grammarQuizOverrides;
  final List<AdminStudyQuizQuestion> customQuizQuestions;
  final Map<String, GermanVocabWord> wordOverrides;
  final Set<String> hiddenWordIds;
  final Map<String, GermanTopic> topicOverrides;
  final Set<String> hiddenTopicIds;
  final Map<String, GermanGrammarLesson> grammarLessonOverrides;
  final List<GermanGrammarLesson> customGrammarLessons;
  final Set<String> hiddenGrammarLessonIds;

  bool hasWordOverride(String wordId) => wordOverrides.containsKey(wordId);
  bool hasTopicOverride(String topicId) => topicOverrides.containsKey(topicId);
  bool hasGrammarLessonOverride(String lessonId) =>
      grammarLessonOverrides.containsKey(lessonId);

  bool hasGrammarOverride(String lessonId) =>
      (grammarQuizOverrides.containsKey(lessonId) &&
          grammarQuizOverrides[lessonId]!.isNotEmpty) ||
      grammarLessonOverrides.containsKey(lessonId);

  /// Trả về bộ câu hỏi cho bài Ngữ pháp (ưu tiên override câu hỏi riêng, sau đó bản bài đã sửa, rồi gốc).
  List<GermanGrammarQuizQuestion> quizForLesson(GermanGrammarLesson lesson) {
    final override = grammarQuizOverrides[lesson.id];
    if (override != null && override.isNotEmpty) return override;
    final lessonOv = grammarLessonOverrides[lesson.id];
    if (lessonOv != null && lessonOv.quiz.isNotEmpty) return lessonOv.quiz;
    return lesson.quiz;
  }

  /// Hợp nhất Chủ đề tích hợp sẵn (áp dụng sửa & ẩn của Admin) + Chủ đề thủ công.
  List<GermanTopic> resolveTopics(
    List<GermanTopic> builtInTopics,
    List<GermanTopic> customTopics,
  ) {
    final resolvedBuiltIn = <GermanTopic>[];
    for (final t in builtInTopics) {
      if (hiddenTopicIds.contains(t.id)) continue;
      final ov = topicOverrides[t.id];
      resolvedBuiltIn.add(ov != null ? ov.copyWith(isCustom: false) : t);
    }
    if (customTopics.isEmpty) return resolvedBuiltIn;
    return <GermanTopic>[...customTopics, ...resolvedBuiltIn];
  }

  /// Hợp nhất Từ vựng tích hợp sẵn (áp dụng sửa/thêm ví dụ & ẩn của Admin) + Từ thủ công.
  List<GermanVocabWord> resolveWords(
    List<GermanVocabWord> builtInWords,
    List<GermanVocabWord> customWords,
  ) {
    final resolvedBuiltIn = <GermanVocabWord>[];
    for (final w in builtInWords) {
      if (hiddenWordIds.contains(w.id) || hiddenTopicIds.contains(w.topicId)) {
        continue;
      }
      final ov = wordOverrides[w.id];
      resolvedBuiltIn.add(ov != null ? ov.copyWith(isCustom: false) : w);
    }
    if (customWords.isEmpty) return resolvedBuiltIn;
    return <GermanVocabWord>[...customWords, ...resolvedBuiltIn];
  }

  /// Hợp nhất 27 bài Ngữ pháp tích hợp sẵn (áp dụng chỉnh sửa lý thuyết/ẩn của Admin) + Bài Ngữ pháp mới do Admin tạo.
  List<GermanGrammarLesson> resolveGrammarLessons(
    List<GermanGrammarLesson> builtInLessons,
  ) {
    final list = <GermanGrammarLesson>[];
    for (final l in builtInLessons) {
      if (hiddenGrammarLessonIds.contains(l.id)) continue;
      final ov = grammarLessonOverrides[l.id];
      list.add(ov ?? l);
    }
    list.addAll(customGrammarLessons);
    return list;
  }

  GermanStudyAdminConfig copyWith({
    int? artikelRoundCount,
    int? artikelHearts,
    int? artikelPointsPerHit,
    int? speedMatchSeconds,
    int? speedMatchPairsPerRound,
    int? speedMatchBonusSeconds,
    int? flashcardBatchSize,
    int? typingBatchSize,
    bool? typingRequireArticleDefault,
    int? quizBatchSize,
    int? fillBlankBatchSize,
    int? minCardsForXp,
    Map<String, List<GermanGrammarQuizQuestion>>? grammarQuizOverrides,
    List<AdminStudyQuizQuestion>? customQuizQuestions,
    Map<String, GermanVocabWord>? wordOverrides,
    Set<String>? hiddenWordIds,
    Map<String, GermanTopic>? topicOverrides,
    Set<String>? hiddenTopicIds,
    Map<String, GermanGrammarLesson>? grammarLessonOverrides,
    List<GermanGrammarLesson>? customGrammarLessons,
    Set<String>? hiddenGrammarLessonIds,
  }) {
    return GermanStudyAdminConfig(
      artikelRoundCount: (artikelRoundCount ?? this.artikelRoundCount).clamp(5, 30),
      artikelHearts: (artikelHearts ?? this.artikelHearts).clamp(1, 5),
      artikelPointsPerHit: (artikelPointsPerHit ?? this.artikelPointsPerHit).clamp(20, 500),
      speedMatchSeconds: (speedMatchSeconds ?? this.speedMatchSeconds).clamp(20, 180),
      speedMatchPairsPerRound:
          (speedMatchPairsPerRound ?? this.speedMatchPairsPerRound).clamp(3, 7),
      speedMatchBonusSeconds:
          (speedMatchBonusSeconds ?? this.speedMatchBonusSeconds).clamp(0, 20),
      flashcardBatchSize: (flashcardBatchSize ?? this.flashcardBatchSize).clamp(5, 40),
      typingBatchSize: (typingBatchSize ?? this.typingBatchSize).clamp(5, 30),
      typingRequireArticleDefault:
          typingRequireArticleDefault ?? this.typingRequireArticleDefault,
      quizBatchSize: (quizBatchSize ?? this.quizBatchSize).clamp(5, 30),
      fillBlankBatchSize:
          (fillBlankBatchSize ?? this.fillBlankBatchSize).clamp(5, 30),
      minCardsForXp: (minCardsForXp ?? this.minCardsForXp).clamp(1, 20),
      grammarQuizOverrides: grammarQuizOverrides ?? this.grammarQuizOverrides,
      customQuizQuestions: customQuizQuestions ?? this.customQuizQuestions,
      wordOverrides: wordOverrides ?? this.wordOverrides,
      hiddenWordIds: hiddenWordIds ?? this.hiddenWordIds,
      topicOverrides: topicOverrides ?? this.topicOverrides,
      hiddenTopicIds: hiddenTopicIds ?? this.hiddenTopicIds,
      grammarLessonOverrides:
          grammarLessonOverrides ?? this.grammarLessonOverrides,
      customGrammarLessons: customGrammarLessons ?? this.customGrammarLessons,
      hiddenGrammarLessonIds:
          hiddenGrammarLessonIds ?? this.hiddenGrammarLessonIds,
    );
  }

  Map<String, dynamic> toJsonMap() {
    final gramMap = <String, dynamic>{};
    for (final entry in grammarQuizOverrides.entries) {
      if (entry.value.isNotEmpty) {
        gramMap[entry.key] = entry.value.map((q) => q.toMap()).toList();
      }
    }
    final wordOvMap = <String, dynamic>{
      for (final e in wordOverrides.entries) e.key: e.value.toJsonMap(),
    };
    final topicOvMap = <String, dynamic>{
      for (final e in topicOverrides.entries) e.key: e.value.toJsonMap(),
    };
    final gramLessonOvMap = <String, dynamic>{
      for (final e in grammarLessonOverrides.entries) e.key: e.value.toMap(),
    };
    return <String, dynamic>{
      'artikelRoundCount': artikelRoundCount,
      'artikelHearts': artikelHearts,
      'artikelPointsPerHit': artikelPointsPerHit,
      'speedMatchSeconds': speedMatchSeconds,
      'speedMatchPairsPerRound': speedMatchPairsPerRound,
      'speedMatchBonusSeconds': speedMatchBonusSeconds,
      'flashcardBatchSize': flashcardBatchSize,
      'typingBatchSize': typingBatchSize,
      'typingRequireArticleDefault': typingRequireArticleDefault,
      'quizBatchSize': quizBatchSize,
      'fillBlankBatchSize': fillBlankBatchSize,
      'minCardsForXp': minCardsForXp,
      'grammarQuizOverrides': gramMap,
      'customQuizQuestions': customQuizQuestions.map((q) => q.toMap()).toList(),
      if (wordOvMap.isNotEmpty) 'wordOverrides': wordOvMap,
      if (hiddenWordIds.isNotEmpty) 'hiddenWordIds': hiddenWordIds.toList(),
      if (topicOvMap.isNotEmpty) 'topicOverrides': topicOvMap,
      if (hiddenTopicIds.isNotEmpty) 'hiddenTopicIds': hiddenTopicIds.toList(),
      if (gramLessonOvMap.isNotEmpty) 'grammarLessonOverrides': gramLessonOvMap,
      if (customGrammarLessons.isNotEmpty)
        'customGrammarLessons':
            customGrammarLessons.map((l) => l.toMap()).toList(),
      if (hiddenGrammarLessonIds.isNotEmpty)
        'hiddenGrammarLessonIds': hiddenGrammarLessonIds.toList(),
    };
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        ...toJsonMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory GermanStudyAdminConfig.fromMap(Map<String, dynamic>? data) {
    if (data == null || data.isEmpty) return GermanStudyAdminConfig.defaults;
    final rawOverrides = data['grammarQuizOverrides'];
    final overrides = <String, List<GermanGrammarQuizQuestion>>{};
    if (rawOverrides is Map) {
      for (final entry in rawOverrides.entries) {
        final key = entry.key.toString().trim();
        if (key.isEmpty || entry.value is! List) continue;
        final list = <GermanGrammarQuizQuestion>[];
        for (final item in (entry.value as List)) {
          if (item is Map) {
            final q = GermanGrammarQuizQuestion.fromMap(
              Map<String, dynamic>.from(item),
            );
            if (q.prompt.isNotEmpty) list.add(q);
          }
        }
        if (list.isNotEmpty) overrides[key] = list;
      }
    }

    final rawCustom = (data['customQuizQuestions'] as List<dynamic>?) ?? const [];
    final customList = <AdminStudyQuizQuestion>[];
    for (final item in rawCustom) {
      if (item is Map) {
        final q = AdminStudyQuizQuestion.fromMap(
          Map<String, dynamic>.from(item),
        );
        if (q.prompt.isNotEmpty) customList.add(q);
      }
    }

    final parsedWordOverrides = <String, GermanVocabWord>{};
    final rawWordOv = data['wordOverrides'];
    if (rawWordOv is Map) {
      for (final e in rawWordOv.entries) {
        final k = e.key.toString().trim();
        if (k.isNotEmpty && e.value is Map) {
          parsedWordOverrides[k] = GermanVocabWord.fromMap(
            k,
            Map<String, dynamic>.from(e.value as Map),
            isCustom: false,
          );
        }
      }
    }

    final parsedTopicOverrides = <String, GermanTopic>{};
    final rawTopicOv = data['topicOverrides'];
    if (rawTopicOv is Map) {
      for (final e in rawTopicOv.entries) {
        final k = e.key.toString().trim();
        if (k.isNotEmpty && e.value is Map) {
          parsedTopicOverrides[k] = GermanTopic.fromMap(
            k,
            Map<String, dynamic>.from(e.value as Map),
            isCustom: false,
          );
        }
      }
    }

    final parsedLessonOverrides = <String, GermanGrammarLesson>{};
    final rawLessonOv = data['grammarLessonOverrides'];
    if (rawLessonOv is Map) {
      for (final e in rawLessonOv.entries) {
        final k = e.key.toString().trim();
        if (k.isNotEmpty && e.value is Map) {
          parsedLessonOverrides[k] = GermanGrammarLesson.fromMap(
            k,
            Map<String, dynamic>.from(e.value as Map),
            isCustom: false,
          );
        }
      }
    }

    final parsedCustomLessons = <GermanGrammarLesson>[];
    final rawCustomLessons =
        (data['customGrammarLessons'] as List<dynamic>?) ?? const [];
    for (int i = 0; i < rawCustomLessons.length; i++) {
      final item = rawCustomLessons[i];
      if (item is Map) {
        final m = Map<String, dynamic>.from(item);
        final lid = (m['id'] as String? ?? 'custom_gram_$i').trim();
        final lesson = GermanGrammarLesson.fromMap(lid, m, isCustom: true);
        if (lesson.title.isNotEmpty) parsedCustomLessons.add(lesson);
      }
    }

    Set<String> parseIdSet(dynamic raw) {
      if (raw is! List) return const <String>{};
      return raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toSet();
    }

    return GermanStudyAdminConfig(
      artikelRoundCount:
          ((data['artikelRoundCount'] as num?)?.toInt() ?? 15).clamp(5, 30),
      artikelHearts: ((data['artikelHearts'] as num?)?.toInt() ?? 3).clamp(1, 5),
      artikelPointsPerHit:
          ((data['artikelPointsPerHit'] as num?)?.toInt() ?? 100).clamp(20, 500),
      speedMatchSeconds:
          ((data['speedMatchSeconds'] as num?)?.toInt() ?? 60).clamp(20, 180),
      speedMatchPairsPerRound:
          ((data['speedMatchPairsPerRound'] as num?)?.toInt() ?? 5).clamp(3, 7),
      speedMatchBonusSeconds:
          ((data['speedMatchBonusSeconds'] as num?)?.toInt() ?? 5).clamp(0, 20),
      flashcardBatchSize:
          ((data['flashcardBatchSize'] as num?)?.toInt() ?? 15).clamp(5, 40),
      typingBatchSize:
          ((data['typingBatchSize'] as num?)?.toInt() ?? 12).clamp(5, 30),
      typingRequireArticleDefault:
          data['typingRequireArticleDefault'] as bool? ?? false,
      quizBatchSize: ((data['quizBatchSize'] as num?)?.toInt() ?? 12).clamp(5, 30),
      fillBlankBatchSize:
          ((data['fillBlankBatchSize'] as num?)?.toInt() ?? 12).clamp(5, 30),
      minCardsForXp: ((data['minCardsForXp'] as num?)?.toInt() ?? 5).clamp(1, 20),
      grammarQuizOverrides: overrides,
      customQuizQuestions: customList,
      wordOverrides: parsedWordOverrides,
      hiddenWordIds: parseIdSet(data['hiddenWordIds']),
      topicOverrides: parsedTopicOverrides,
      hiddenTopicIds: parseIdSet(data['hiddenTopicIds']),
      grammarLessonOverrides: parsedLessonOverrides,
      customGrammarLessons: parsedCustomLessons,
      hiddenGrammarLessonIds: parseIdSet(data['hiddenGrammarLessonIds']),
    );
  }
}

/// Bài học Ngữ pháp tiếng Đức chuẩn CEFR (A1 → C2, tích hợp sẵn hoặc do Admin tạo/tùy chỉnh).
class GermanGrammarLesson {
  const GermanGrammarLesson({
    required this.id,
    required this.cefrLevel,
    required this.order,
    required this.title,
    required this.germanTitle,
    required this.summary,
    required this.readMinutes,
    required this.iconKey,
    required this.colorHex,
    required this.sections,
    required this.quiz,
    this.isCustom = false,
  });

  final String id;
  final GermanCefrLevel cefrLevel;
  final int order;
  final String title;
  final String germanTitle;
  final String summary;
  final int readMinutes;
  final String iconKey;
  final String colorHex;
  final List<GermanGrammarSection> sections;
  final List<GermanGrammarQuizQuestion> quiz;
  final bool isCustom;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'cefrLevel': cefrLevel.code,
        'order': order,
        'title': title.trim(),
        'germanTitle': germanTitle.trim(),
        'summary': summary.trim(),
        'readMinutes': readMinutes,
        'iconKey': iconKey.trim().isEmpty ? 'study' : iconKey.trim(),
        'colorHex': colorHex.trim().isEmpty ? '#DC2626' : colorHex.trim(),
        'sections': sections.map((s) => s.toMap()).toList(),
        'quiz': quiz.map((q) => q.toMap()).toList(),
      };

  factory GermanGrammarLesson.fromMap(
    String id,
    Map<String, dynamic> data, {
    bool isCustom = false,
  }) {
    final parsedSections = <GermanGrammarSection>[];
    final rawSec = (data['sections'] as List<dynamic>?) ?? const [];
    for (final item in rawSec) {
      if (item is Map) {
        parsedSections.add(
          GermanGrammarSection.fromMap(Map<String, dynamic>.from(item)),
        );
      }
    }
    final parsedQuiz = <GermanGrammarQuizQuestion>[];
    final rawQuiz = (data['quiz'] as List<dynamic>?) ?? const [];
    for (final item in rawQuiz) {
      if (item is Map) {
        final q = GermanGrammarQuizQuestion.fromMap(
          Map<String, dynamic>.from(item),
        );
        if (q.prompt.isNotEmpty) parsedQuiz.add(q);
      }
    }
    return GermanGrammarLesson(
      id: id,
      cefrLevel: GermanCefrLevel.fromCode(data['cefrLevel'] as String?),
      order: ((data['order'] as num?)?.toInt() ?? 28).clamp(1, 999),
      title: (data['title'] as String? ?? 'Bài ngữ pháp mới').trim(),
      germanTitle: (data['germanTitle'] as String? ?? '').trim(),
      summary: (data['summary'] as String? ?? '').trim(),
      readMinutes: ((data['readMinutes'] as num?)?.toInt() ?? 5).clamp(1, 60),
      iconKey: (data['iconKey'] as String? ?? 'study').trim(),
      colorHex: (data['colorHex'] as String? ?? '#DC2626').trim(),
      sections: parsedSections.isEmpty
          ? const [
              GermanGrammarSection(
                heading: '1. Nội dung chính',
                body: 'Tóm tắt công thức và cách dùng.',
              ),
            ]
          : parsedSections,
      quiz: parsedQuiz,
      isCustom: isCustom,
    );
  }
}

/// Trạng thái học tiếng Đức tổng hợp của người dùng (lưu gọn 1 tài liệu Firestore
/// `users/{uid}/study_state/german_progress` để chỉ tốn 1 lượt đọc mỗi khi mở app).
class GermanStudyProgress {
  const GermanStudyProgress({
    this.wordProgress = const <String, GermanWordProgress>{},
    this.completedGrammarIds = const <String>{},
    this.gameHighScores = const <String, int>{},
    this.completedCycleByMode = const <String, Set<String>>{},
    this.totalGamesPlayed = 0,
  });

  static const GermanStudyProgress empty = GermanStudyProgress();

  final Map<String, GermanWordProgress> wordProgress;
  final Set<String> completedGrammarIds;
  final Map<String, int> gameHighScores;

  /// Theo dõi các từ ĐÃ LÀM ĐÚNG trong vòng chơi hiện tại theo từng chế độ (`mode.key`)
  /// để từ làm đúng KHÔNG lặp lại cho tới khi hoàn thành toàn bộ phạm vi (câu sai vẫn có thể xuất hiện lại).
  final Map<String, Set<String>> completedCycleByMode;
  final int totalGamesPlayed;

  GermanWordProgress progressFor(String wordId) =>
      wordProgress[wordId] ?? GermanWordProgress(wordId: wordId);

  Set<String> completedCycleIdsFor(String modeKey) =>
      completedCycleByMode[modeKey] ?? const <String>{};

  bool isStarred(String wordId) => wordProgress[wordId]?.isStarred ?? false;

  bool isMastered(String wordId) => wordProgress[wordId]?.isMastered ?? false;

  bool isWeak(String wordId) {
    final p = wordProgress[wordId];
    if (p == null || p.reviewCount <= 0) return false;
    return p.masteryLevel < 3 || p.correctCount < p.reviewCount;
  }

  bool isDue(String wordId, DateTime now) =>
      wordProgress[wordId]?.isDueForReview(now) ?? false;

  bool isGrammarCompleted(String lessonId) =>
      completedGrammarIds.contains(lessonId);

  int highScoreFor(String modeKey) => gameHighScores[modeKey] ?? 0;

  int get starredCount =>
      wordProgress.values.where((p) => p.isStarred).length;

  int get masteredCount =>
      wordProgress.values.where((p) => p.isMastered).length;

  int dueCount(DateTime now) =>
      wordProgress.values.where((p) => p.isDueForReview(now)).length;

  GermanStudyProgress copyWith({
    Map<String, GermanWordProgress>? wordProgress,
    Set<String>? completedGrammarIds,
    Map<String, int>? gameHighScores,
    Map<String, Set<String>>? completedCycleByMode,
    int? totalGamesPlayed,
  }) {
    return GermanStudyProgress(
      wordProgress: wordProgress ?? this.wordProgress,
      completedGrammarIds: completedGrammarIds ?? this.completedGrammarIds,
      gameHighScores: gameHighScores ?? this.gameHighScores,
      completedCycleByMode: completedCycleByMode ?? this.completedCycleByMode,
      totalGamesPlayed: totalGamesPlayed ?? this.totalGamesPlayed,
    );
  }

  Map<String, dynamic> toMap() {
    final compactWords = <String, dynamic>{};
    for (final entry in wordProgress.entries) {
      if (!entry.value.isDefault) {
        compactWords[entry.key] = entry.value.toMap();
      }
    }
    final compactCycle = <String, List<String>>{};
    for (final entry in completedCycleByMode.entries) {
      if (entry.value.isNotEmpty) {
        compactCycle[entry.key] = entry.value.toList();
      }
    }
    return <String, dynamic>{
      'words': compactWords,
      'completedGrammarIds': completedGrammarIds.toList(),
      'gameHighScores': gameHighScores,
      if (compactCycle.isNotEmpty) 'cycle': compactCycle,
      'totalGamesPlayed': totalGamesPlayed,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory GermanStudyProgress.fromMap(Map<String, dynamic>? data) {
    if (data == null) return GermanStudyProgress.empty;
    final wordsMap = <String, GermanWordProgress>{};
    final rawWords = data['words'];
    if (rawWords is Map) {
      for (final entry in rawWords.entries) {
        final key = entry.key.toString();
        if (entry.value is Map) {
          wordsMap[key] = GermanWordProgress.fromMap(
            key,
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
      }
    }

    final grammarIds = ((data['completedGrammarIds'] as List<dynamic>?) ??
            const <dynamic>[])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    final highScores = <String, int>{};
    final rawScores = data['gameHighScores'];
    if (rawScores is Map) {
      for (final entry in rawScores.entries) {
        final score = (entry.value as num?)?.toInt() ?? 0;
        if (score > 0) highScores[entry.key.toString()] = score;
      }
    }

    final cycleMap = <String, Set<String>>{};
    final rawCycle = data['cycle'];
    if (rawCycle is Map) {
      for (final entry in rawCycle.entries) {
        if (entry.value is List) {
          final ids = (entry.value as List)
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toSet();
          if (ids.isNotEmpty) {
            cycleMap[entry.key.toString()] = ids;
          }
        }
      }
    }

    return GermanStudyProgress(
      wordProgress: wordsMap,
      completedGrammarIds: grammarIds,
      gameHighScores: highScores,
      completedCycleByMode: cycleMap,
      totalGamesPlayed: (data['totalGamesPlayed'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Một phiên luyện tập / trò chơi tiếng Đức đã hoàn thành — phục vụ cộng XP (+10 XP/phiên,
/// tối đa 3 phiên nhận XP/ngày chống spam) & đồng bộ Streak / Ngày hoạt động.
class StudyPracticeSessionModel {
  const StudyPracticeSessionModel({
    required this.id,
    required this.mode,
    required this.cardsReviewed,
    required this.correctCount,
    required this.score,
    required this.dateKey,
    this.topicId,
    required this.completedAt,
  });

  static const int kMinCardsForXp = 5;
  static const int kMaxXpSessionsPerDay = 3;

  final String id;
  final String mode;
  final int cardsReviewed;
  final int correctCount;
  final int score;
  final String dateKey;
  final String? topicId;
  final DateTime completedAt;

  bool get isEligibleForXp => cardsReviewed >= kMinCardsForXp;

  /// Alias tương thích ngược với StatsTab / Wrapped / Gamification.
  bool get isXpEligible => isEligibleForXp;
  String get practicedDate => dateKey;
  int get totalCards => cardsReviewed;

  double get accuracy =>
      cardsReviewed <= 0 ? 0.0 : (correctCount / cardsReviewed).clamp(0.0, 1.0);

  String get modeDisplayName {
    switch (mode) {
      case 'flashcard':
        return 'Flashcard 3D';
      case 'artikel_sprint':
        return 'Săn mạo từ der/die/das';
      case 'typing':
        return 'Xem nghĩa gõ chữ';
      case 'quiz':
        return 'Trắc nghiệm & Nghe';
      case 'fill_blank':
        return 'Điền từ vào câu';
      case 'speed_match':
        return 'Ghép cặp tốc độ';
      case 'grammar_quiz':
        return 'Kiểm tra Ngữ pháp';
      default:
        return 'Luyện tiếng Đức';
    }
  }

  /// Đếm tổng số phiên luyện hợp lệ được tính XP sau khi áp trần 3 phiên/ngày.
  static int computeCappedXpSessions(
    List<StudyPracticeSessionModel> sessions,
  ) {
    final perDay = <String, int>{};
    for (final s in sessions) {
      if (!s.isEligibleForXp) continue;
      final key = s.dateKey.trim().isNotEmpty
          ? s.dateKey.trim()
          : AppDateUtils.toIsoDate(s.completedAt);
      final current = perDay[key] ?? 0;
      if (current < kMaxXpSessionsPerDay) {
        perDay[key] = current + 1;
      }
    }
    int total = 0;
    for (final count in perDay.values) {
      total += count;
    }
    return total;
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'mode': mode,
        'cardsReviewed': cardsReviewed,
        'correctCount': correctCount,
        'score': score,
        'dateKey': dateKey,
        'topicId': topicId,
        'completedAt': Timestamp.fromDate(completedAt),
      };

  factory StudyPracticeSessionModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final completed = (data['completedAt'] as Timestamp?)?.toDate() ??
        DateTime.now();
    return StudyPracticeSessionModel(
      id: doc.id,
      mode: (data['mode'] as String?) ?? 'flashcard',
      cardsReviewed: (data['cardsReviewed'] as num?)?.toInt() ?? 0,
      correctCount: (data['correctCount'] as num?)?.toInt() ?? 0,
      score: (data['score'] as num?)?.toInt() ?? 0,
      dateKey:
          (data['dateKey'] as String?) ?? AppDateUtils.toIsoDate(completed),
      topicId: data['topicId'] as String?,
      completedAt: completed,
    );
  }
}
