import '../../models/study_model.dart';
import 'german_vocab_a1.dart';
import 'german_vocab_a2_b1.dart';
import 'german_vocab_b2.dart';
import 'german_vocab_c1.dart';
import 'german_vocab_extra_a1_b1.dart';

/// Giáo trình Tiếng Đức trọn bộ tích hợp sẵn chuẩn **Goethe CEFR A1 → A2 → B1 → B2 → C1**:
/// - **28 chủ đề thực tế & học thuật** (9 A1 · 7 A2 · 5 B1 · 4 B2 · 3 C1).
/// - **614 từ vựng chọn lọc** đầy đủ `der/die/das`, số nhiều / chia động từ,
///   phiên âm IPA, nhiều nghĩa tiếng Việt, giải thích chuẩn trình độ & ví dụ phát âm `de-DE`.
abstract final class GermanCurriculum {
  static const List<GermanTopic> topics = <GermanTopic>[
    // ---- A1 (9 chủ đề · 198 từ) ----
    GermanTopic(
      id: 'a1_greetings',
      title: 'Chào hỏi & Giao tiếp',
      germanSubtitle: 'Begrüßung & Alltag',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Lời chào, cảm ơn, xin lỗi & động từ mở đầu cuộc trò chuyện.',
      iconKey: 'chat',
      colorHex: '#10B981',
    ),
    GermanTopic(
      id: 'a1_family',
      title: 'Gia đình & Con người',
      germanSubtitle: 'Familie & Menschen',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Thành viên gia đình, bạn bè, đồng nghiệp & tính từ mô tả.',
      iconKey: 'heart',
      colorHex: '#DC2626',
    ),
    GermanTopic(
      id: 'a1_time',
      title: 'Thời gian & Lịch',
      germanSubtitle: 'Zeit, Uhr & Kalender',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Giờ giấc, các buổi trong ngày, trạng từ tần suất A1.',
      iconKey: 'clock',
      colorHex: '#0284C7',
    ),
    GermanTopic(
      id: 'a1_food',
      title: 'Ăn uống & Nhà hàng',
      germanSubtitle: 'Essen & Trinken',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Món ăn, đồ uống, gọi món và thanh toán tại nhà hàng Đức.',
      iconKey: 'coffee',
      colorHex: '#D97706',
    ),
    GermanTopic(
      id: 'a1_home',
      title: 'Nhà cửa & Đồ vật',
      germanSubtitle: 'Wohnen & Möbel',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Căn hộ, các phòng, nội thất, tiền thuê nhà & mô tả không gian.',
      iconKey: 'home',
      colorHex: '#0EA5E9',
    ),
    GermanTopic(
      id: 'a1_transport',
      title: 'Đi lại & Thành phố',
      germanSubtitle: 'Verkehr & Stadt',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Tàu xe công cộng, địa điểm trong thành phố & động từ tách A1.',
      iconKey: 'compass',
      colorHex: '#14B8A6',
    ),
    GermanTopic(
      id: 'a1_shopping',
      title: 'Mua sắm & Quần áo',
      germanSubtitle: 'Einkaufen & Kleidung',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Giá cả, thanh toán, trang phục & hội thoại tại cửa hàng.',
      iconKey: 'gift',
      colorHex: '#E11D48',
    ),
    GermanTopic(
      id: 'a1_hobbies',
      title: 'Sở thích & Thể thao',
      germanSubtitle: 'Hobbys, Sport & Freizeit',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Âm nhạc, phim ảnh, đọc sách, thể thao & động từ giải trí A1.',
      iconKey: 'music',
      colorHex: '#10B981',
    ),
    GermanTopic(
      id: 'a1_colors_basics',
      title: 'Màu sắc & Tính từ cốt lõi',
      germanSubtitle: 'Farben, Tiere & Adjektive',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Màu cờ Đức, thú cưng, thiên nhiên gần gũi & cặp tính từ cơ bản.',
      iconKey: 'star',
      colorHex: '#EAB308',
    ),

    // ---- A2 (7 chủ đề · 144 từ) ----
    GermanTopic(
      id: 'a2_work',
      title: 'Công việc & Nghề nghiệp',
      germanSubtitle: 'Arbeit & Beruf',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Hồ sơ xin việc, phỏng vấn, hợp đồng, lương & văn hóa công sở.',
      iconKey: 'briefcase',
      colorHex: '#0369A1',
    ),
    GermanTopic(
      id: 'a2_education',
      title: 'Học tập & Trường lớp',
      germanSubtitle: 'Studium & Lernen',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Đại học, kỳ thi Goethe, điểm số & kỹ năng học hiệu quả.',
      iconKey: 'book',
      colorHex: '#0284C7',
    ),
    GermanTopic(
      id: 'a2_health',
      title: 'Sức khỏe & Cơ thể',
      germanSubtitle: 'Gesundheit & Körper',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Bộ phận cơ thể, triệu chứng, khám bác sĩ & mua thuốc.',
      iconKey: 'fitness',
      colorHex: '#10B981',
    ),
    GermanTopic(
      id: 'a2_travel',
      title: 'Thời tiết & Du lịch',
      germanSubtitle: 'Wetter, Natur & Reisen',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Khí hậu bốn mùa, thiên nhiên, đặt phòng & hành trang du lịch.',
      iconKey: 'sun',
      colorHex: '#F59E0B',
    ),
    GermanTopic(
      id: 'a2_feelings',
      title: 'Cảm xúc & Tính cách',
      germanSubtitle: 'Gefühle & Charakter',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Diễn đạt tâm trạng, phản thân sich freuen/ärgern & nêu quan điểm.',
      iconKey: 'heart',
      colorHex: '#DC2626',
    ),
    GermanTopic(
      id: 'a2_daily_life',
      title: 'Sinh hoạt & Dịch vụ',
      germanSubtitle: 'Alltag, Haushalt & Service',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Việc nhà, bưu điện, ngân hàng, biểu mẫu & sửa chữa hằng ngày.',
      iconKey: 'home',
      colorHex: '#0EA5E9',
    ),
    GermanTopic(
      id: 'a2_celebrations',
      title: 'Lễ hội & Văn hóa',
      germanSubtitle: 'Feste, Kultur & Kontakte',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Sinh nhật, đám cưới, Giáng sinh, lời mời & văn hóa ứng xử Đức.',
      iconKey: 'cake',
      colorHex: '#E11D48',
    ),

    // ---- B1 (5 chủ đề · 104 từ) ----
    GermanTopic(
      id: 'b1_tech',
      title: 'Công nghệ & Truyền thông',
      germanSubtitle: 'Technik & Medien',
      cefrLevel: GermanCefrLevel.b1,
      description: 'Internet, bảo mật dữ liệu (Datenschutz), mạng xã hội & số hóa.',
      iconKey: 'bolt',
      colorHex: '#0284C7',
    ),
    GermanTopic(
      id: 'b1_society',
      title: 'Xã hội & Môi trường',
      germanSubtitle: 'Gesellschaft & Umwelt',
      cefrLevel: GermanCefrLevel.b1,
      description: 'Khí hậu, tái chế, trách nhiệm, ưu nhược điểm cho bài nói/viết B1.',
      iconKey: 'leaf',
      colorHex: '#D97706',
    ),
    GermanTopic(
      id: 'b1_economy_finance',
      title: 'Kinh tế & Tài chính',
      germanSubtitle: 'Wirtschaft & Finanzen',
      cefrLevel: GermanCefrLevel.b1,
      description: 'Thuế, bảo hiểm, đầu tư, khiếu nại hàng hóa & tiêu dùng thông minh.',
      iconKey: 'money',
      colorHex: '#B45309',
    ),
    GermanTopic(
      id: 'b1_media_opinions',
      title: 'Báo chí & Lập luận B1',
      germanSubtitle: 'Medien & Argumentation',
      cefrLevel: GermanCefrLevel.b1,
      description: 'Luận điểm, đồng ý/phản bác, đề xuất & tư duy phản biện thi B1.',
      iconKey: 'chat',
      colorHex: '#DC2626',
    ),
    GermanTopic(
      id: 'b1_career_living',
      title: 'Sự nghiệp & Hội nhập Đức',
      germanSubtitle: 'Karriere & Leben in DE',
      cefrLevel: GermanCefrLevel.b1,
      description: 'Ausbildung, Anmeldung, cư trú, tình nguyện & kỹ năng công sở Đức.',
      iconKey: 'rocket',
      colorHex: '#14B8A6',
    ),

    // ---- B2 (4 chủ đề · 96 từ) ----
    GermanTopic(
      id: 'b2_science_innovation',
      title: 'Khoa học, AI & Sáng tạo',
      germanSubtitle: 'Wissenschaft & KI',
      cefrLevel: GermanCefrLevel.b2,
      description: 'Nghiên cứu, thí nghiệm, phát minh, AI (KI), tối ưu hóa & tự động hóa.',
      iconKey: 'code',
      colorHex: '#DC2626',
    ),
    GermanTopic(
      id: 'b2_business_leadership',
      title: 'Quản trị & Khởi nghiệp B2',
      germanSubtitle: 'Management & Start-up',
      cefrLevel: GermanCefrLevel.b2,
      description: 'Chiến lược, năng suất, rủi ro, đàm phán, lãnh đạo & cạnh tranh.',
      iconKey: 'briefcase',
      colorHex: '#B91C1C',
    ),
    GermanTopic(
      id: 'b2_psychology_society',
      title: 'Tâm lý & Đời sống hiện đại',
      germanSubtitle: 'Psychologie & Gesellschaft',
      cefrLevel: GermanCefrLevel.b2,
      description: 'Ý thức, động lực, thói quen, vượt áp lực, định kiến & lòng thấu cảm.',
      iconKey: 'meditate',
      colorHex: '#E11D48',
    ),
    GermanTopic(
      id: 'b2_environment_global',
      title: 'Toàn cầu hóa & Chính sách',
      germanSubtitle: 'Globalisierung & Politik',
      cefrLevel: GermanCefrLevel.b2,
      description: 'Sinh thái, phát thải, dân chủ, cải cách, khủng hoảng & di cư.',
      iconKey: 'compass',
      colorHex: '#991B1B',
    ),

    // ---- C1 (3 chủ đề · 72 từ) ----
    GermanTopic(
      id: 'c1_academic_discourse',
      title: 'Học thuật & Luận văn C1',
      germanSubtitle: 'Wissenschaftssprache C1',
      cefrLevel: GermanCefrLevel.c1,
      description: 'Giả thuyết, luận đề, tương tác, phản biện, chứng minh & TestDaF/DSH.',
      iconKey: 'study',
      colorHex: '#B45309',
    ),
    GermanTopic(
      id: 'c1_connectors_precision',
      title: 'Liên kết & Diễn đạt sắc bén',
      germanSubtitle: 'Konnektoren & Stilmittel',
      cefrLevel: GermanCefrLevel.c1,
      description: 'dennoch, hingegen, folglich, keineswegs, ambivalent & động từ C1.',
      iconKey: 'target',
      colorHex: '#CA8A04',
    ),
    GermanTopic(
      id: 'c1_culture_philosophy',
      title: 'Văn hóa, Triết học & Luật',
      germanSubtitle: 'Kultur, Ethik & Recht',
      cefrLevel: GermanCefrLevel.c1,
      description: 'Nhân phẩm (Würde), đạo đức, bản sắc, hiến pháp, Zeitgeist & sức bền.',
      iconKey: 'book',
      colorHex: '#92400E',
    ),
  ];

  static final List<GermanVocabWord> words = List<GermanVocabWord>.unmodifiable(
    <GermanVocabWord>[
      ...kGermanVocabA1,
      ...kGermanVocabA2B1,
      ...kGermanVocabExtraA1B1,
      ...kGermanVocabB2,
      ...kGermanVocabC1,
    ],
  );

  static final Map<String, GermanTopic> _topicMap = <String, GermanTopic>{
    for (final t in topics) t.id: t,
  };

  static final Map<String, GermanVocabWord> _wordMap =
      <String, GermanVocabWord>{
    for (final w in words) w.id: w,
  };

  static GermanTopic? topicById(String id) => _topicMap[id];

  static GermanVocabWord? wordById(String id) => _wordMap[id];

  static List<GermanTopic> topicsForLevel(GermanCefrLevel? level) {
    if (level == null) return topics;
    return topics.where((t) => t.cefrLevel == level).toList();
  }

  static List<GermanVocabWord> wordsForTopic(String topicId) =>
      words.where((w) => w.topicId == topicId).toList();

  static List<GermanVocabWord> wordsForLevel(GermanCefrLevel? level) {
    if (level == null) return words;
    return words.where((w) => w.cefrLevel == level).toList();
  }

  /// Danh sách các danh từ có mạo từ `der/die/das` phục vụ game **Săn mạo từ**.
  static List<GermanVocabWord> nounsWithArticle({
    GermanCefrLevel? level,
    String? topicId,
  }) {
    return words.where((w) {
      if (w.article == null) return false;
      if (level != null && w.cefrLevel != level) return false;
      if (topicId != null && w.topicId != topicId) return false;
      return true;
    }).toList();
  }
}
