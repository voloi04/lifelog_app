import '../../models/study_model.dart';
import 'german_vocab_a1.dart';
import 'german_vocab_a1_plus.dart';
import 'german_vocab_a2_b1.dart';
import 'german_vocab_a2_plus.dart';
import 'german_vocab_b2.dart';
import 'german_vocab_c1.dart';
import 'german_vocab_c2.dart';
import 'german_vocab_daily_ext.dart';
import 'german_vocab_extra_a1_b1.dart';
import 'german_vocab_tech_full.dart';

/// Giáo trình Tiếng Đức trọn bộ tích hợp sẵn chuẩn **Goethe CEFR A1 → A2 → B1 → B2 → C1 → C2**:
/// - **46 chủ đề thực tế, công nghệ & học thuật** (14 A1 · 13 A2 · 6 B1 · 6 B2 · 4 C1 · 3 C2).
/// - **1.020 từ vựng chọn lọc** đầy đủ `der/die/das`, số nhiều / chia động từ,
///   phiên âm IPA, nhiều nghĩa tiếng Việt, giải thích chuẩn trình độ & nhiều câu ghép/ví dụ phát âm `de-DE`.
abstract final class GermanCurriculum {
  static const List<GermanTopic> topics = <GermanTopic>[
    // ---- A1 (14 chủ đề · 318 từ) ----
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
    GermanTopic(
      id: 'a1_weather_nature',
      title: 'Thời tiết, Mùa & Thiên nhiên',
      germanSubtitle: 'Wetter, Jahreszeiten & Natur',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Nắng, mưa, tuyết, gió, 4 mùa xuân-hạ-thu-đông & cây cối, sông núi.',
      iconKey: 'sun',
      colorHex: '#F59E0B',
    ),
    GermanTopic(
      id: 'a1_clothing_appearance',
      title: 'Quần áo & Thời trang A1',
      germanSubtitle: 'Kleidung, Mode & Aussehen',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Trang phục hằng ngày, thử đồ tại cửa hàng & động từ anziehen/ausziehen.',
      iconKey: 'heart',
      colorHex: '#EC4899',
    ),
    GermanTopic(
      id: 'a1_body_hygiene',
      title: 'Cơ thể & Vệ sinh cá nhân A1',
      germanSubtitle: 'Körper & Körperpflege',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Bộ phận cơ thể cơ bản, đồ dùng phòng tắm & thói quen chăm sóc bản thân mỗi ngày.',
      iconKey: 'water',
      colorHex: '#0EA5E9',
    ),
    GermanTopic(
      id: 'a1_kitchen_cooking',
      title: 'Nhà bếp & Nấu ăn A1',
      germanSubtitle: 'Küche, Geschirr & Kochen',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Chén bát, dao muỗng nĩa, thiết bị bếp & các động từ nấu nướng quen thuộc.',
      iconKey: 'coffee',
      colorHex: '#EA580C',
    ),
    GermanTopic(
      id: 'a1_school_office',
      title: 'Trường học & Văn phòng phẩm A1',
      germanSubtitle: 'Schule, Kurs & Büro',
      cefrLevel: GermanCefrLevel.a1,
      description: 'Dụng cụ học tập, lớp học, bảng viết & động từ giao tiếp trên lớp chuẩn A1.',
      iconKey: 'study',
      colorHex: '#4F46E5',
    ),

    // ---- A2 (13 chủ đề · 276 từ) ----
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
    GermanTopic(
      id: 'a2_digital_apps',
      title: 'Điện thoại, Internet & App',
      germanSubtitle: 'Smartphone, WLAN & Apps',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Công nghệ hằng ngày: laptop, sạc, WLAN, mật khẩu, tải xuống, lưu & cập nhật.',
      iconKey: 'code',
      colorHex: '#0284C7',
    ),
    GermanTopic(
      id: 'a2_sports_fitness',
      title: 'Thể thao, Gym & Rèn luyện',
      germanSubtitle: 'Sport, Fitness & Training',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Phòng gym, khởi động, giãn cơ, chạy bộ, bóng đá, chiến thắng & sức bền.',
      iconKey: 'run',
      colorHex: '#10B981',
    ),
    GermanTopic(
      id: 'a2_banking_admin',
      title: 'Ngân hàng & Thủ tục Đức',
      germanSubtitle: 'Bank, Ausweis & Behörden',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Mở tài khoản, chuyển khoản, hộ chiếu, visa, Anmeldung, biểu mẫu & chữ ký.',
      iconKey: 'money',
      colorHex: '#0F766E',
    ),
    GermanTopic(
      id: 'a2_city_services',
      title: 'Dịch vụ & Tiện ích thành phố A2',
      germanSubtitle: 'Stadt, Service & Alltag',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Tiệm cắt tóc, giặt ủi, sửa xe, đồn cảnh sát, bưu cục & đặt lịch dịch vụ.',
      iconKey: 'flag',
      colorHex: '#2563EB',
    ),
    GermanTopic(
      id: 'a2_nature_animals',
      title: 'Thiên nhiên & Động vật A2',
      germanSubtitle: 'Natur, Landschaft & Tiere',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Cảnh quan, rừng núi, động vật, thực vật & bảo vệ môi trường ở trình độ A2.',
      iconKey: 'leaf',
      colorHex: '#16A34A',
    ),
    GermanTopic(
      id: 'a2_media_everyday',
      title: 'Truyền thông, Phim & Giải trí A2',
      germanSubtitle: 'Medien, Film & Freizeit',
      cefrLevel: GermanCefrLevel.a2,
      description: 'Tin tức, phim rạp, podcast, sân khấu, âm nhạc & thảo luận giải trí chuẩn A2.',
      iconKey: 'camera',
      colorHex: '#DB2777',
    ),

    // ---- B1 (6 chủ đề · 124 từ) ----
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
    GermanTopic(
      id: 'b1_relationships_communication',
      title: 'Giao tiếp & Mối quan hệ',
      germanSubtitle: 'Beziehungen & Kommunikation',
      cefrLevel: GermanCefrLevel.b1,
      description: 'Niềm tin, thỏa hiệp, lắng nghe, góp ý, hòa giải, tin cậy & kiên nhẫn.',
      iconKey: 'heart',
      colorHex: '#EA580C',
    ),

    // ---- B2 (6 chủ đề · 140 từ) ----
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
    GermanTopic(
      id: 'b2_software_dev',
      title: 'Lập trình & Phần mềm IT',
      germanSubtitle: 'Programmierung, Cloud & IT',
      cefrLevel: GermanCefrLevel.b2,
      description: 'Quellcode, API Schnittstelle, Datenbank, Server, Git, CPU, mã hóa & triển khai.',
      iconKey: 'code',
      colorHex: '#DC2626',
    ),
    GermanTopic(
      id: 'b2_law_politics',
      title: 'Pháp luật, Chính trị & Công dân',
      germanSubtitle: 'Recht, Demokratie & Gesetz',
      cefrLevel: GermanCefrLevel.b2,
      description: 'Hiến pháp Đức, Quốc hội, bầu cử, luật sư, bản quyền & quyền tự do ngôn luận.',
      iconKey: 'shield',
      colorHex: '#B91C1C',
    ),

    // ---- C1 (4 chủ đề · 96 từ) ----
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
    GermanTopic(
      id: 'c1_ai_cybersecurity',
      title: 'AI & An ninh mạng C1',
      germanSubtitle: 'Künstliche Intelligenz & Cyber',
      cefrLevel: GermanCefrLevel.c1,
      description: 'LLM Sprachmodell, mạng nơ-ron, 2FA, lỗ hổng, mã độc, DSGVO & thời gian thực.',
      iconKey: 'shield',
      colorHex: '#B45309',
    ),

    // ---- C2 (3 chủ đề · 66 từ) ----
    GermanTopic(
      id: 'c2_tech_ethics_future',
      title: 'Đạo đức Công nghệ & Lượng tử C2',
      germanSubtitle: 'Tech-Ethik, Quanten & Zukunft',
      cefrLevel: GermanCefrLevel.c2,
      description: 'Thuật toán hóa, ưu thế lượng tử, chủ quyền dữ liệu, Explainable AI & mật mã học.',
      iconKey: 'code',
      colorHex: '#991B1B',
    ),
    GermanTopic(
      id: 'c2_rhetoric_idioms',
      title: 'Thành ngữ & Hùng biện C2',
      germanSubtitle: 'Redewendungen & Rhetorik C2',
      cefrLevel: GermanCefrLevel.c2,
      description: 'auf den Punkt bringen, Fingerspitzengefühl, mitnichten, nichtsdestoweniger & sắc thái.',
      iconKey: 'star',
      colorHex: '#7C2D12',
    ),
    GermanTopic(
      id: 'c2_philosophy_critique',
      title: 'Phản biện, Luật & Học thuật C2',
      germanSubtitle: 'Philosophie, Recht & Diskurs',
      cefrLevel: GermanCefrLevel.c2,
      description: 'Paradigmenwechsel, Dialektik, Verhältnismäßigkeit, Präzedenzfall & lập luận C2.',
      iconKey: 'study',
      colorHex: '#14161A',
    ),
  ];

  static final List<GermanVocabWord> words = List<GermanVocabWord>.unmodifiable(
    <GermanVocabWord>[
      ...kGermanVocabA1,
      ...kGermanVocabA1Plus,
      ...kGermanVocabA2B1,
      ...kGermanVocabA2Plus,
      ...kGermanVocabExtraA1B1,
      ...kGermanVocabDailyExt,
      ...kGermanVocabTechFull,
      ...kGermanVocabB2,
      ...kGermanVocabC1,
      ...kGermanVocabC2,
    ],
  );

  /// Gộp danh sách chủ đề tích hợp sẵn (46 chủ đề) + chủ đề thủ công của người dùng.
  static List<GermanTopic> allTopicsWith(List<GermanTopic> customTopics) {
    if (customTopics.isEmpty) return topics;
    return <GermanTopic>[...customTopics, ...topics];
  }

  /// Gộp danh sách từ vựng tích hợp sẵn (1.020 từ) + từ vựng thủ công của người dùng.
  static List<GermanVocabWord> allWordsWith(List<GermanVocabWord> customWords) {
    if (customWords.isEmpty) return words;
    return <GermanVocabWord>[...customWords, ...words];
  }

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
