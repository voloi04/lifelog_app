import '../../models/study_model.dart';

/// Mở rộng đầy đủ các chủ đề cốt lõi chuẩn Goethe **A1, A2 và B1** (7 chủ đề · 150 từ):
/// - A1: Sở thích & Thể thao (22 từ), Màu sắc & Tính từ thiết yếu (22 từ)
/// - A2: Sinh hoạt, Việc nhà & Dịch vụ (22 từ), Lễ hội & Văn hóa (20 từ)
/// - B1: Kinh tế & Tài chính (22 từ), Báo chí & Lập luận B1 (22 từ), Sự nghiệp & Hội nhập Đức (20 từ)
const List<GermanVocabWord> kGermanVocabExtraA1B1 = <GermanVocabWord>[
  // ===========================================================================
  // A1 — SỞ THÍCH, THỂ THAO & GIẢI TRÍ (a1_hobbies) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_hob_01',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Hobby',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hobbys',
    phonetic: '/ˈhɔbi/',
    meanings: ['Sở thích cá nhân'],
    explanation:
        'Thuộc chuẩn A1. Chú ý chính tả số nhiều tiếng Đức: thêm thẳng "-s" thành "die Hobbys" (KHÔNG đổi y thành ies như tiếng Anh!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Was sind deine Hobbys in der Freizeit?',
        translation: 'Sở thích của bạn trong thời gian rảnh là gì?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_02',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Sport',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ʃpɔʁt/',
    meanings: ['Thể thao'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Cụm chuẩn người Đức: "Sport machen" hoặc "Sport treiben" (tập thể thao).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich mache dreimal pro Woche Sport.',
        translation: 'Tôi tập thể thao ba lần mỗi tuần.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_03',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Musik',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/muˈziːk/',
    meanings: ['Âm nhạc'],
    explanation:
        'Thuộc chuẩn A1. Đuôi "-ik" thường mang giống cái (die). Cụm: "Musik hören" (nghe nhạc), "Musik machen" (chơi nhạc).',
    examples: [
      StudyExampleSentence(
        sentence: 'Beim Lernen höre ich gern ruhige Musik.',
        translation: 'Khi học bài tôi thích nghe nhạc nhẹ nhàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_04',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Buch',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Bücher',
    phonetic: '/buːx/',
    meanings: ['Quyển sách'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều đổi u → ü thêm "-er" (die Bücher).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich lese gerade ein spannendes Buch.',
        translation: 'Tôi đang đọc một cuốn sách rất lôi cuốn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_05',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Film',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Filme',
    phonetic: '/fɪlm/',
    meanings: ['Bộ phim'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Cụm quen thuộc: "einen Film sehen / anschauen" (xem phim).',
    examples: [
      StudyExampleSentence(
        sentence: 'Heute Abend schauen wir einen deutschen Film.',
        translation: 'Tối nay chúng tôi sẽ xem một bộ phim Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_06',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kino',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kinos',
    phonetic: '/ˈkiːno/',
    meanings: ['Rạp chiếu phim'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Dùng "ins Kino gehen" (đi xem rạp — Akkusativ) và "im Kino sein" (đang ở rạp — Dativ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gehen wir am Samstagabend zusammen ins Kino?',
        translation: 'Tối thứ Bảy chúng ta cùng đi xem phim rạp nhé?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_07',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Spiel',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Spiele',
    phonetic: '/ʃpiːl/',
    meanings: ['Trò chơi', 'Trận đấu thể thao'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Mở rộng: das Brettspiel (trò chơi bàn cờ), das Fußballspiel (trận bóng đá).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Spiel war bis zur letzten Minute spannend.',
        translation: 'Trận đấu hồi hộp đến tận phút cuối cùng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_08',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Fußball',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fußbälle',
    phonetic: '/ˈfuːsbal/',
    meanings: ['Bóng đá', 'Quả bóng đá'],
    explanation:
        'Thuộc chuẩn A1. Môn thể thao số 1 tại Đức! Ghép từ "der Fuß" + "der Ball" → giống đực (der).',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Wochenende spiele ich mit Freunden Fußball.',
        translation: 'Cuối tuần tôi đá bóng cùng bạn bè.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_09',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Schwimmbad',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schwimmbäder',
    phonetic: '/ˈʃvɪmbaːt/',
    meanings: ['Hồ bơi', 'Bể bơi công cộng'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "schwimmen" + "das Bad" → giống trung (das). Hồ bơi ngoài trời gọi là "das Freibad".',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Sommer gehen viele Familien ins Schwimmbad.',
        translation: 'Mùa hè nhiều gia đình đi ra hồ bơi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_10',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Gitarre',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gitarren',
    phonetic: '/ɡiˈtaʁə/',
    meanings: ['Đàn ghi-ta'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Chơi nhạc cụ dùng không mạo từ: "Gitarre spielen", "Klavier spielen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Er spielt schon seit fünf Jahren Gitarre.',
        translation: 'Anh ấy đã chơi đàn ghi-ta được năm năm rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_11',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Foto',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fotos',
    phonetic: '/ˈfoːto/',
    meanings: ['Bức ảnh', 'Tấm hình'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều thêm "-s". Cụm: "ein Foto machen" (chụp một tấm ảnh).',
    examples: [
      StudyExampleSentence(
        sentence: 'Darf ich hier ein Foto machen?',
        translation: 'Tôi có được phép chụp một bức ảnh ở đây không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_12',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Zeitung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Zeitungen',
    phonetic: '/ˈtsaɪ̯tʊŋ/',
    meanings: ['Tờ báo giấy / Báo chí'],
    explanation:
        'Thuộc chuẩn A1. Đuôi "-ung" luôn giống cái (die). Tạp chí là "die Zeitschrift".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Opa liest jeden Morgen die Zeitung.',
        translation: 'Ông tôi đọc báo mỗi buổi sáng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_13',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'lesen',
    wordType: StudyWordType.verb,
    grammarForm: 'liest · hat gelesen',
    phonetic: '/ˈleːzn̩/',
    meanings: ['Đọc (sách, báo, tin nhắn)'],
    explanation:
        'Thuộc chuẩn A1. Động từ đổi nguyên âm e → ie ở ngôi du/er/sie/es (du liest, er liest).',
    examples: [
      StudyExampleSentence(
        sentence: 'Vor dem Schlafen lese ich immer zehn Seiten.',
        translation: 'Trước khi ngủ tôi luôn đọc mười trang sách.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_14',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'schreiben',
    wordType: StudyWordType.verb,
    grammarForm: 'schreibt · hat geschrieben',
    phonetic: '/ˈʃʁaɪ̯bn̩/',
    meanings: ['Viết', 'Nhắn tin / Soạn thư'],
    explanation:
        'Thuộc chuẩn A1. Perfekt bất quy tắc "hat geschrieben". Gửi cho ai dùng Dativ ("Ich schreibe dir eine E-Mail").',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich schreibe jeden Abend kurz in mein Tagebuch.',
        translation: 'Mỗi tối tôi viết vài dòng vào nhật ký của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_15',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'hören',
    wordType: StudyWordType.verb,
    grammarForm: 'hört · hat gehört',
    phonetic: '/ˈhøːʁən/',
    meanings: ['Nghe', 'Nghe thấy'],
    explanation:
        'Thuộc chuẩn A1. Động từ có quy tắc. Nếu muốn nói "chăm chú lắng nghe ai", dùng động từ tách "zuhören + Dativ".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich höre morgens gern einen deutschen Podcast.',
        translation: 'Buổi sáng tôi thích nghe một kênh podcast tiếng Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_16',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'sehen',
    wordType: StudyWordType.verb,
    grammarForm: 'sieht · hat gesehen',
    phonetic: '/ˈzeːən/',
    meanings: ['Nhìn thấy', 'Xem'],
    explanation:
        'Thuộc chuẩn A1. Đổi e → ie (du siehst, er sieht). Xem TV có động từ tách riêng là "fernsehen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Hast du diesen neuen Film schon gesehen?',
        translation: 'Bạn đã xem bộ phim mới này chưa?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_17',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'spielen',
    wordType: StudyWordType.verb,
    grammarForm: 'spielt · hat gespielt',
    phonetic: '/ˈʃpiːlən/',
    meanings: ['Chơi (trò chơi, thể thao, nhạc cụ)'],
    explanation:
        'Thuộc chuẩn A1. Động từ có quy tắc hoàn toàn, dùng cực đa năng cho thể thao, nhạc cụ và game.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir spielen heute Abend zusammen Schach.',
        translation: 'Tối nay chúng tôi sẽ chơi cờ vua cùng nhau.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_18',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'schwimmen',
    wordType: StudyWordType.verb,
    grammarForm: 'schwimmt · ist/hat geschwommen',
    phonetic: '/ˈʃvɪmən/',
    meanings: ['Bơi lội'],
    explanation:
        'Thuộc chuẩn A1. Ở Perfekt dùng "ist geschwommen" khi chỉ bơi di chuyển quãng đường/hướng tới đích.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich schwimme im Sommer fast jeden Tag im See.',
        translation: 'Mùa hè hầu như ngày nào tôi cũng bơi ở hồ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_19',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'singen',
    wordType: StudyWordType.verb,
    grammarForm: 'singt · hat gesungen',
    phonetic: '/ˈzɪŋən/',
    meanings: ['Hát', 'Ca hát'],
    explanation:
        'Thuộc chuẩn A1. Perfekt bất quy tắc "hat gesungen". Ca sĩ là "der Sänger / die Sängerin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Meine Schwester singt in einem Chor.',
        translation: 'Em gái tôi hát trong một dàn hợp xướng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_20',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'tanzen',
    wordType: StudyWordType.verb,
    grammarForm: 'tanzt · hat getanzt',
    phonetic: '/ˈtantsn̩/',
    meanings: ['Nhảy múa', 'Khiêu vũ'],
    explanation:
        'Thuộc chuẩn A1. Gốc kết thúc bằng "-z" nên ngôi "du" chỉ thêm "-t" (du tanzt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Auf der Hochzeit haben alle bis Mitternacht getanzt.',
        translation: 'Trong đám cưới mọi người đã nhảy múa đến tận nửa đêm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_21',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'fotografieren',
    wordType: StudyWordType.verb,
    grammarForm: 'fotografiert · hat fotografiert',
    phonetic: '/fotoɡʁaˈfiːʁən/',
    meanings: ['Chụp ảnh', 'Nhiếp ảnh'],
    explanation:
        'Thuộc chuẩn A1. Đuôi "-ieren" không thêm "ge-" ở Perfekt (hat fotografiert).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Urlaub fotografiere ich am liebsten Landschaften.',
        translation: 'Khi đi du lịch tôi thích chụp ảnh phong cảnh nhất.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_hob_22',
    topicId: 'a1_hobbies',
    cefrLevel: GermanCefrLevel.a1,
    word: 'interessant',
    wordType: StudyWordType.adjective,
    grammarForm: 'interessanter · am interessantesten',
    phonetic: '/ɪntəʁɛˈsant/',
    meanings: ['Thú vị', 'Hấp dẫn'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa là "langweilig" (nhàm chán).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Ausstellung im Museum war wirklich sehr interessant.',
        translation: 'Buổi triển lãm trong bảo tàng thật sự rất thú vị.',
      ),
    ],
  ),

  // ===========================================================================
  // A1 — MÀU SẮC, THIÊN NHIÊN GẦN & TÍNH TỪ THIẾT YẾU (a1_colors_basics) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_col_01',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Farbe',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Farben',
    phonetic: '/ˈfaʁbə/',
    meanings: ['Màu sắc', 'Sơn màu'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Màu yêu thích là "die Lieblingsfarbe".',
    examples: [
      StudyExampleSentence(
        sentence: 'Welche Farbe hat deine neue Tasche?',
        translation: 'Chiếc túi mới của bạn màu gì?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_02',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Hund',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hunde',
    phonetic: '/hʊnt/',
    meanings: ['Con chó'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Người Đức rất yêu chó và hay dắt chó đi dạo ("mit dem Hund spazieren gehen").',
    examples: [
      StudyExampleSentence(
        sentence: 'Unser Hund freut sich immer über Spaziergänge.',
        translation: 'Chú chó nhà tôi lúc nào cũng thích thú khi được đi dạo.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_03',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Katze',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Katzen',
    phonetic: '/ˈkatsə/',
    meanings: ['Con mèo'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Mèo đực riêng gọi là "der Kater".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die kleine Katze schläft auf dem Sofa.',
        translation: 'Chú mèo nhỏ đang ngủ trên ghế sofa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_04',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Vogel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Vögel',
    phonetic: '/ˈfoːɡl̩/',
    meanings: ['Con chim'],
    explanation:
        'Thuộc chuẩn A1. Chữ "V" đọc là /f/, số nhiều đổi o → ö (die Vögel).',
    examples: [
      StudyExampleSentence(
        sentence: 'Am frühen Morgen singen die Vögel im Garten.',
        translation: 'Sáng sớm đàn chim hót líu lo ngoài vườn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_05',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tier',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Tiere',
    phonetic: '/tiːɐ̯/',
    meanings: ['Động vật', 'Con vật'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Thú cưng trong nhà là "das Haustier".',
    examples: [
      StudyExampleSentence(
        sentence: 'Hast du ein Haustier zu Hause?',
        translation: 'Ở nhà bạn có nuôi thú cưng không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_06',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Blume',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Blumen',
    phonetic: '/ˈbluːmə/',
    meanings: ['Bông hoa'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều "die Blumen". Ở Đức tặng hoa thường chọn số lẻ (3, 5, 7 bông).',
    examples: [
      StudyExampleSentence(
        sentence: 'Auf dem Tisch stehen frische gelbe Blumen.',
        translation: 'Trên bàn có cắm những bông hoa vàng tươi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_07',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Baum',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Bäume',
    phonetic: '/baʊ̯m/',
    meanings: ['Cái cây (thân gỗ)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều đổi au → äu (die Bäume).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Herbst werden die Blätter der Bäume bunt.',
        translation: 'Vào mùa thu lá cây chuyển sang đủ sắc màu rực rỡ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_08',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'See',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Seen',
    phonetic: '/zeː/',
    meanings: ['Hồ nước (der See)'],
    explanation:
        'Thuộc chuẩn A1. Cặp giống cực hay thi: "der See" (giống đực) = hồ nước ngọt (der Bodensee); còn "die See" (giống cái) = biển (die Nordsee)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Sonntag machen wir ein Picknick am See.',
        translation: 'Chủ nhật chúng tôi tổ chức dã ngoại bên hồ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_09',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'schwarz',
    wordType: StudyWordType.adjective,
    grammarForm: 'schwärzer · am schwärzesten',
    phonetic: '/ʃvaʁts/',
    meanings: ['Màu đen'],
    explanation:
        'Thuộc chuẩn A1. Màu đầu tiên trên quốc kỳ Đức (Schwarz-Rot-Gold)! Cà phê đen không sữa là "schwarzer Kaffee".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die deutsche Flagge ist schwarz, rot und gold.',
        translation: 'Quốc kỳ nước Đức có ba màu đen, đỏ và vàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_10',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'rot',
    wordType: StudyWordType.adjective,
    grammarForm: 'röter · am rötesten',
    phonetic: '/ʁoːt/',
    meanings: ['Màu đỏ'],
    explanation:
        'Thuộc chuẩn A1. Màu ở giữa cờ Đức. Đèn đỏ giao thông nói: "Die Ampel ist rot".',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei Rot muss man an der Ampel warten.',
        translation: 'Gặp đèn đỏ phải dừng chờ ở cột đèn giao thông.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_11',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'gelb',
    wordType: StudyWordType.adjective,
    grammarForm: 'gelber · am gelbsten',
    phonetic: '/ɡɛlp/',
    meanings: ['Màu vàng'],
    explanation:
        'Thuộc chuẩn A1. Màu vàng tươi; sắc vàng kim trên cờ Đức gọi là "gold / goldgelb".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Sonne und die Blumen leuchten gelb.',
        translation: 'Mặt trời và những bông hoa tỏa sáng sắc vàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_12',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'blau',
    wordType: StudyWordType.adjective,
    grammarForm: 'blauer · am blausten',
    phonetic: '/blaʊ̯/',
    meanings: ['Màu xanh dương'],
    explanation:
        'Thuộc chuẩn A1. Màu đại diện cho mạo từ giống đực (der) trong giáo trình tiếng Đức!',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Himmel ist heute strahlend blau.',
        translation: 'Bầu trời hôm nay xanh trong rực rỡ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_13',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'grün',
    wordType: StudyWordType.adjective,
    grammarForm: 'grüner · am grünsten',
    phonetic: '/ɡʁyːn/',
    meanings: ['Màu xanh lá cây'],
    explanation:
        'Thuộc chuẩn A1. Màu đại diện cho mạo từ giống trung (das) và lối sống xanh.',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Frühling werden alle Parks wieder grün.',
        translation: 'Mùa xuân mọi công viên lại phủ xanh trở lại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_14',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'weiß',
    wordType: StudyWordType.adjective,
    phonetic: '/vaɪ̯s/',
    meanings: ['Màu trắng'],
    explanation:
        'Thuộc chuẩn A1. Trùng mặt chữ với "ich weiß" (tôi biết), cần nhìn vị trí và ngữ cảnh trong câu.',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Winter bedeckt weißer Schnee die Dächer.',
        translation: 'Mùa đông tuyết trắng phủ kín các mái nhà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_15',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'neu',
    wordType: StudyWordType.adjective,
    grammarForm: 'neuer · am neuesten',
    phonetic: '/nɔɪ̯/',
    meanings: ['Mới'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa với "alt" (cũ). Cụm: "etwas Neues" (điều gì đó mới mẻ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir haben eine neue Kaffeemaschine gekauft.',
        translation: 'Chúng tôi vừa mua một chiếc máy pha cà phê mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_16',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'schön',
    wordType: StudyWordType.adjective,
    grammarForm: 'schöner · am schönsten',
    phonetic: '/ʃøːn/',
    meanings: ['Đẹp', 'Tuyệt vời / Dễ chịu'],
    explanation:
        'Thuộc chuẩn A1. Dùng khen cảnh đẹp, người đẹp, thời tiết đẹp và trong lời chúc "Schönes Wochenende!" (Chúc cuối tuần vui vẻ!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Vielen Dank für den schönen Abend!',
        translation: 'Cảm ơn rất nhiều vì buổi tối thật đẹp!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_17',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'gut',
    wordType: StudyWordType.adjective,
    grammarForm: 'besser · am besten',
    phonetic: '/ɡuːt/',
    meanings: ['Tốt', 'Giỏi', 'Ổn'],
    explanation:
        'Thuộc chuẩn A1. Tính từ so sánh bất quy tắc cực kỳ quan trọng: gut → besser → am besten.',
    examples: [
      StudyExampleSentence(
        sentence: 'Das ist eine wirklich gute Idee!',
        translation: 'Đó thật sự là một ý tưởng rất hay!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_18',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'schlecht',
    wordType: StudyWordType.adjective,
    grammarForm: 'schlechter · am schlechtesten',
    phonetic: '/ʃlɛçt/',
    meanings: ['Xấu', 'Tệ', 'Kém'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa trực tiếp của "gut". Cụm: "schlechtes Wetter" (thời tiết xấu), "Mir ist schlecht" (tôi thấy buồn nôn/khó chịu).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei schlechtem Wetter bleiben wir lieber drinnen.',
        translation: 'Trời xấu thì chúng tôi thích ở trong nhà hơn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_19',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'schnell',
    wordType: StudyWordType.adjective,
    grammarForm: 'schneller · am schnellsten',
    phonetic: '/ʃnɛl/',
    meanings: ['Nhanh', 'Mau chóng'],
    explanation:
        'Thuộc chuẩn A1. Vừa dùng làm tính từ vừa làm trạng từ ("Bitte sprechen Sie nicht so schnell!").',
    examples: [
      StudyExampleSentence(
        sentence: 'Der ICE-Zug fährt sehr schnell.',
        translation: 'Tàu cao tốc ICE chạy rất nhanh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_20',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'langsam',
    wordType: StudyWordType.adjective,
    grammarForm: 'langsamer · am langsamsten',
    phonetic: '/ˈlaŋzaːm/',
    meanings: ['Chậm', 'Từ tốn'],
    explanation:
        'Thuộc chuẩn A1. Câu cứu cánh sống còn cho người học A1 ở Đức: "Können Sie bitte etwas langsamer sprechen?".',
    examples: [
      StudyExampleSentence(
        sentence: 'Bitte sprich etwas langsamer, ich lerne noch Deutsch.',
        translation: 'Làm ơn nói chậm lại một chút nhé, tôi vẫn đang học tiếng Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_21',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'leicht',
    wordType: StudyWordType.adjective,
    grammarForm: 'leichter · am leichtesten',
    phonetic: '/laɪ̯çt/',
    meanings: ['Dễ dàng', 'Nhẹ (trọng lượng)'],
    explanation:
        'Thuộc chuẩn A1. Mang cả 2 nghĩa "dễ" (einfach) và "nhẹ" (không nặng). Trái nghĩa là "schwer".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mit täglicher Übung wird die Grammatik viel leichter.',
        translation: 'Với việc luyện tập mỗi ngày, ngữ pháp sẽ trở nên dễ hơn nhiều.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_col_22',
    topicId: 'a1_colors_basics',
    cefrLevel: GermanCefrLevel.a1,
    word: 'schwer',
    wordType: StudyWordType.adjective,
    grammarForm: 'schwerer · am schwersten',
    phonetic: '/ʃveːɐ̯/',
    meanings: ['Khó khăn', 'Nặng (trọng lượng)'],
    explanation:
        'Thuộc chuẩn A1. Dùng cho cả vật nặng ("ein schwerer Koffer") và bài thi khó ("eine schwere Aufgabe").',
    examples: [
      StudyExampleSentence(
        sentence: 'Aller Anfang ist schwer, aber es lohnt sich!',
        translation: 'Vạn sự khởi đầu nan, nhưng rất xứng đáng!',
      ),
    ],
  ),

  // ===========================================================================
  // A2 — SINH HOẠT, VIỆC NHÀ & DỊCH VỤ (a2_daily_life) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a2_day_01',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Alltag',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈaltaːk/',
    meanings: ['Cuộc sống hằng ngày', 'Thường nhật'],
    explanation:
        'Thuộc chuẩn A2. Ghép từ "all" + "der Tag" → giống đực (der). Cụm: "im Alltag" (trong đời sống hằng ngày).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Alltag helfen mir feste Routinen sehr.',
        translation: 'Trong cuộc sống hằng ngày, các thói quen cố định giúp ích cho tôi rất nhiều.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_02',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Haushalt',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Haushalte',
    phonetic: '/ˈhaʊ̯shalt/',
    meanings: ['Việc nhà', 'Hộ gia đình'],
    explanation:
        'Thuộc chuẩn A2. Cụm chuẩn: "den Haushalt machen / im Haushalt helfen" (làm việc nhà).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei uns teilen sich alle die Aufgaben im Haushalt.',
        translation: 'Nhà chúng tôi mọi người cùng chia sẻ việc nhà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_03',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Wäsche',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈvɛʃə/',
    meanings: ['Quần áo giặt', 'Đồ giặt'],
    explanation:
        'Thuộc chuẩn A2. Cụm quen thuộc: "Wäsche waschen" (giặt đồ), "Wäsche aufhängen" (phơi đồ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Samstag wasche ich immer meine Wäsche.',
        translation: 'Thứ Bảy tôi luôn giặt quần áo.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_04',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Geschirr',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɡəˈʃɪʁ/',
    meanings: ['Chén bát đĩa'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "Ge-" mang giống trung (das). Rửa bát nói "das Geschirr spülen / abwaschen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach dem Abendessen spülen wir sofort das Geschirr.',
        translation: 'Sau bữa tối chúng tôi rửa bát đĩa ngay lập tức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_05',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Ordnung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ordnungen',
    phonetic: '/ˈɔʁdnʊŋ/',
    meanings: ['Sự ngăn nắp', 'Trật tự', 'Ổn rồi (In Ordnung!)'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ung" giống cái (die). Câu đồng ý cực tự nhiên ở Đức: "Alles in Ordnung!" (Mọi thứ ổn cả!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Kein Problem, alles ist in Ordnung!',
        translation: 'Không sao đâu, mọi thứ đều ổn cả!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_06',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Post',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/pɔst/',
    meanings: ['Bưu điện', 'Thư từ gửi qua bưu điện'],
    explanation:
        'Thuộc chuẩn A2. Ở Đức giấy tờ quan trọng (ngân hàng, bảo hiểm, cơ quan nhà nước) phần lớn vẫn gửi bằng thư giấy qua "die Post"!',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich muss heute noch ein Paket zur Post bringen.',
        translation: 'Hôm nay tôi còn phải mang một kiện hàng ra bưu điện.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_07',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Paket',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Pakete',
    phonetic: '/paˈkeːt/',
    meanings: ['Bưu kiện', 'Gói hàng'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das). Cụm: "ein Paket schicken / abholen" (gửi / đi lấy bưu kiện).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein bestelltes Paket ist endlich angekommen.',
        translation: 'Kiện hàng tôi đặt cuối cùng cũng đã giao tới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_08',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Brief',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Briefe',
    phonetic: '/bʁiːf/',
    meanings: ['Bức thư'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Hòm thư trước cửa nhà là "der Briefkasten", tem thư là "die Briefmarke".',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Briefkasten liegt ein wichtiger Brief von der Bank.',
        translation: 'Trong hòm thư có một lá thư quan trọng từ ngân hàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_09',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Formular',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Formulare',
    phonetic: '/fɔʁmuˈlaːɐ̯/',
    meanings: ['Biểu mẫu', 'Tờ khai giấy tờ'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das), luôn đi với động từ tách "ausfüllen" (điền vào biểu mẫu).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bitte füllen Sie dieses Formular vollständig aus.',
        translation: 'Xin vui lòng điền đầy đủ thông tin vào biểu mẫu này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_10',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Ausweis',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ausweise',
    phonetic: '/ˈaʊ̯svaɪ̯s/',
    meanings: ['Thẻ căn cước / Giấy tờ tùy thân'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Thẻ căn cước công dân là "der Personalausweis", thẻ sinh viên là "der Studentenausweis".',
    examples: [
      StudyExampleSentence(
        sentence: 'Kann ich bitte kurz Ihren Ausweis sehen?',
        translation: 'Xin vui lòng cho tôi xem giấy tờ tùy thân của ông/bà một chút?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_11',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Gebühr',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gebühren',
    phonetic: '/ɡəˈbyːɐ̯/',
    meanings: ['Lệ phí', 'Phí dịch vụ'],
    explanation:
        'Thuộc chuẩn A2. Ngoại lệ giống cái (die) dù bắt đầu bằng "Ge-". Hay gặp: "die Prüfungsgebühr" (lệ phí thi), "gebührenfrei" (miễn phí).',
    examples: [
      StudyExampleSentence(
        sentence: 'Für den neuen Ausweis muss man eine kleine Gebühr zahlen.',
        translation: 'Để làm thẻ căn cước mới phải đóng một khoản lệ phí nhỏ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_12',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Reparatur',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Reparaturen',
    phonetic: '/ʁepaʁaˈtuːɐ̯/',
    meanings: ['Việc sửa chữa'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ur" luôn giống cái (die). Động từ tương ứng là "reparieren".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Reparatur des Fahrrads dauert nur zwei Tage.',
        translation: 'Việc sửa chiếc xe đạp chỉ mất hai ngày thôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_13',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Konto',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Konten',
    phonetic: '/ˈkɔnto/',
    meanings: ['Tài khoản ngân hàng', 'Tài khoản người dùng'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das), số nhiều bất quy tắc "die Konten". Mở tài khoản nói "ein Konto eröffnen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich möchte bei Ihrer Bank ein Girokonto eröffnen.',
        translation: 'Tôi muốn mở một tài khoản thanh toán tại ngân hàng của ông/bà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_14',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Überweisung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Überweisungen',
    phonetic: '/yːbɐˈvaɪ̯zʊŋ/',
    meanings: ['Giao dịch chuyển khoản', 'Giấy chuyển viện (y tế)'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ung" giống cái (die). Vừa dùng ở ngân hàng (chuyển khoản) vừa dùng ở phòng khám bác sĩ (giấy giới thiệu khám chuyên khoa).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich bezahle die Miete monatlich per Überweisung.',
        translation: 'Hằng tháng tôi trả tiền thuê nhà bằng chuyển khoản.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_15',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'aufräumen',
    wordType: StudyWordType.verb,
    grammarForm: 'räumt auf · hat aufgeräumt',
    phonetic: '/ˈaʊ̯fˌʁɔɪ̯mən/',
    meanings: ['Dọn dẹp gọn gàng'],
    explanation:
        'Thuộc chuẩn A2. Động từ tách: "Ich räume mein Zimmer auf" (Tôi dọn dẹp phòng của mình).',
    examples: [
      StudyExampleSentence(
        sentence: 'Vor dem Besuch räumen wir noch schnell das Wohnzimmer auf.',
        translation: 'Trước khi khách đến chúng tôi tranh thủ dọn gọn phòng khách.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_16',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'putzen',
    wordType: StudyWordType.verb,
    grammarForm: 'putzt · hat geputzt',
    phonetic: '/ˈpʊtsn̩/',
    meanings: ['Lau chùi sạch sẽ', 'Đánh răng (Zähne putzen)'],
    explanation:
        'Thuộc chuẩn A2. Dùng cho lau nhà/cửa sổ VÀ đánh răng ("Ich putze mir die Zähne").',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Wochenende putzen wir das Bad und die Fenster.',
        translation: 'Cuối tuần chúng tôi lau dọn phòng tắm và cửa sổ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_17',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'waschen',
    wordType: StudyWordType.verb,
    grammarForm: 'wäscht · hat gewaschen',
    phonetic: '/ˈvaʃn̩/',
    meanings: ['Giặt', 'Rửa (tay, mặt, rau quả)'],
    explanation:
        'Thuộc chuẩn A2. Đổi a → ä ở ngôi du/er/sie/es (du wäschst, er wäscht).',
    examples: [
      StudyExampleSentence(
        sentence: 'Vergiss nicht, vor dem Essen die Hände zu waschen.',
        translation: 'Đừng quên rửa tay trước khi ăn nhé.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_18',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'bügeln',
    wordType: StudyWordType.verb,
    grammarForm: 'bügelt · hat gebügelt',
    phonetic: '/ˈbyːɡl̩n/',
    meanings: ['Là / Ủi quần áo'],
    explanation:
        'Thuộc chuẩn A2. Động từ có quy tắc đuôi "-eln". Bàn là là "das Bügeleisen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Für das Vorstellungsgespräch bügle ich mein weißes Hemd.',
        translation: 'Để đi phỏng vấn tôi ủi chiếc áo sơ mi trắng của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_19',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'ausfüllen',
    wordType: StudyWordType.verb,
    grammarForm: 'füllt aus · hat ausgefüllt',
    phonetic: '/ˈaʊ̯sˌfʏlən/',
    meanings: ['Điền (vào đơn từ, biểu mẫu)'],
    explanation:
        'Thuộc chuẩn A2. Động từ tách cực hay gặp trong các thủ tục hành chính ở Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe das Anmeldeformular schon online ausgefüllt.',
        translation: 'Tôi đã điền đơn đăng ký trực tuyến xong rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_20',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'abholen',
    wordType: StudyWordType.verb,
    grammarForm: 'holt ab · hat abgeholt',
    phonetic: '/ˈapˌhoːlən/',
    meanings: ['Đón (ai đó ở ga/sân bay)', 'Đi lấy (hàng, giấy tờ)'],
    explanation:
        'Thuộc chuẩn A2. Động từ tách cực kỳ phổ biến trong đời sống hằng ngày.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich hole dich morgen um 18 Uhr am Bahnhof ab.',
        translation: 'Ngày mai 18 giờ tôi sẽ ra nhà ga đón bạn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_21',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'reparieren',
    wordType: StudyWordType.verb,
    grammarForm: 'repariert · hat repariert',
    phonetic: '/ʁepaˈʁiːʁən/',
    meanings: ['Sửa chữa', 'Khắc phục hư hỏng'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ieren" không thêm "ge-" ở Perfekt (hat repariert).',
    examples: [
      StudyExampleSentence(
        sentence: 'Kann man mein kaputtes Handy noch reparieren?',
        translation: 'Chiếc điện thoại hỏng của tôi có còn sửa được không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_day_22',
    topicId: 'a2_daily_life',
    cefrLevel: GermanCefrLevel.a2,
    word: 'überweisen',
    wordType: StudyWordType.verb,
    grammarForm: 'überweist · hat überwiesen',
    phonetic: '/yːbɐˈvaɪ̯zn̩/',
    meanings: ['Chuyển khoản tiền'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "über-" ở đây KHÔNG tách → Perfekt là "hat überwiesen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe den Betrag heute Morgen überwiesen.',
        translation: 'Sáng nay tôi đã chuyển khoản số tiền đó rồi.',
      ),
    ],
  ),

  // ===========================================================================
  // A2 — LỄ HỘI, VĂN HÓA & MỐI QUAN HỆ (a2_celebrations) — 20 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a2_cel_01',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Fest',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Feste',
    phonetic: '/fɛst/',
    meanings: ['Lễ hội', 'Bữa tiệc lớn'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das). Viết thường "fest" là tính từ nghĩa là "chắc chắn / cố định".',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Oktoberfest in München ist weltberühmt.',
        translation: 'Lễ hội tháng Mười ở Munich nổi tiếng khắp thế giới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_02',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Geburtstag',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Geburtstage',
    phonetic: '/ɡəˈbuːɐ̯tstaːk/',
    meanings: ['Ngày sinh nhật'],
    explanation:
        'Thuộc chuẩn A1–A2. Ghép với "der Tag" → giống đực (der). Câu chúc chuẩn: "Alles Gute zum Geburtstag!" (Chúc mừng sinh nhật!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Herzlichen Glückwunsch zum Geburtstag!',
        translation: 'Chúc mừng sinh nhật thật nồng nhiệt!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_03',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Hochzeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hochzeiten',
    phonetic: '/ˈhɔxtsaɪ̯t/',
    meanings: ['Đám cưới', 'Lễ thành hôn'],
    explanation:
        'Thuộc chuẩn A2. Ghép với "die Zeit" → giống cái (die). Động từ cưới là "heiraten".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir sind zur Hochzeit meiner Cousine eingeladen.',
        translation: 'Chúng tôi được mời dự đám cưới của chị họ tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_04',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Weihnachten',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Thường không dùng mạo từ',
    phonetic: '/ˈvaɪ̯naxtn̩/',
    meanings: ['Lễ Giáng sinh'],
    explanation:
        'Thuộc chuẩn A2. Ngày lễ quan trọng nhất nước Đức (24–26/12). Lời chúc chuẩn: "Frohe Weihnachten!" (Giáng sinh an lành!).',
    examples: [
      StudyExampleSentence(
        sentence: 'An Weihnachten besucht die ganze Familie die Großeltern.',
        translation: 'Vào dịp Giáng sinh cả gia đình về thăm ông bà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_05',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Geschenk',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Geschenke',
    phonetic: '/ɡəˈʃɛŋk/',
    meanings: ['Món quà'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "Ge-" giống trung (das). Động từ tương ứng là "schenken" (tặng quà).',
    examples: [
      StudyExampleSentence(
        sentence: 'Vielen Dank für das liebevolle Geschenk!',
        translation: 'Cảm ơn rất nhiều vì món quà đầy tình cảm này!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_06',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Einladung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Einladungen',
    phonetic: '/ˈaɪ̯nˌlaːdʊŋ/',
    meanings: ['Lời mời', 'Thiệp mời'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ung" giống cái (die). Câu cảm ơn lịch sự kinh điển: "Vielen Dank für die Einladung!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Danke für die Einladung, ich komme sehr gern!',
        translation: 'Cảm ơn vì lời mời, tôi rất vui lòng đến dự!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_07',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Gast',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gäste',
    phonetic: '/ɡast/',
    meanings: ['Vị khách', 'Khách mời / Thực khách'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der), số nhiều "die Gäste". Chủ nhà là "der Gastgeber".',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Samstagabend kommen zehn Gäste zu uns.',
        translation: 'Tối thứ Bảy sẽ có mười vị khách đến nhà chúng tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_08',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Tradition',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Traditionen',
    phonetic: '/tʁadiˈtsjoːn/',
    meanings: ['Truyền thống', 'Phong tục lâu đời'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-tion" luôn mang giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das gemeinsame Essen am Sonntag ist bei uns eine schöne Tradition.',
        translation: 'Bữa cơm sum họp ngày Chủ nhật là một truyền thống đẹp ở nhà chúng tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_09',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Konzert',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Konzerte',
    phonetic: '/kɔnˈtsɛʁt/',
    meanings: ['Buổi hòa nhạc', 'Đêm nhạc'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das). Dùng "ins Konzert gehen" hoặc "auf ein Konzert gehen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Karten für das Konzert waren schnell ausverkauft.',
        translation: 'Vé xem đêm nhạc đã nhanh chóng bán hết sạch.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_10',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Museum',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Museen',
    phonetic: '/muˈzeːʊm/',
    meanings: ['Viện bảo tàng'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-um" luôn giống trung (das), số nhiều đổi "-um" thành "-en" (die Museen).',
    examples: [
      StudyExampleSentence(
        sentence: 'In Berlin gibt es über 170 Museen.',
        translation: 'Ở Berlin có hơn 170 viện bảo tàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_11',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Theater',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Theater',
    phonetic: '/teˈaːtɐ/',
    meanings: ['Nhà hát', 'Sân khấu kịch'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das), chữ "Th" trong tiếng Đức đọc thành /t/ dứt khoát.',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Freitagabend gehen wir ins Theater.',
        translation: 'Tối thứ Sáu chúng tôi đi xem kịch ở nhà hát.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_12',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'gratulieren',
    wordType: StudyWordType.verb,
    grammarForm: 'gratuliert · hat gratuliert',
    phonetic: '/ɡʁatuˈliːʁən/',
    meanings: ['Chúc mừng'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ieren" không thêm "ge-" ở Perfekt VÀ LUÔN đi với Dativ + zu (Ich gratuliere dir zum Geburtstag!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich gratuliere dir herzlich zur bestandenen Prüfung!',
        translation: 'Tôi nồng nhiệt chúc mừng bạn đã thi đậu!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_13',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'einladen',
    wordType: StudyWordType.verb,
    grammarForm: 'lädt ein · hat eingeladen',
    phonetic: '/ˈaɪ̯nˌlaːdn̩/',
    meanings: ['Mời (tới tiệc)', 'Khao / Bao tiền ăn uống'],
    explanation:
        'Thuộc chuẩn A2. Động từ tách đổi a → ä (du lädst ein, er lädt ein). "Ich lade dich ein" ở quán ăn có nghĩa là "Để mình trả tiền khao bạn!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich möchte dich zu meiner Geburtstagsparty einladen.',
        translation: 'Tôi muốn mời bạn đến dự tiệc sinh nhật của tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_14',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'feiern',
    wordType: StudyWordType.verb,
    grammarForm: 'feiert · hat gefeiert',
    phonetic: '/ˈfaɪ̯ɐn/',
    meanings: ['Tổ chức tiệc', 'Ăn mừng'],
    explanation:
        'Thuộc chuẩn A2. Lưu ý văn hóa Đức: KHÔNG BAO GIỜ chúc mừng sinh nhật sớm trước ngày thật (tránh xui theo quan niệm Đức)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir feiern Silvester gemeinsam mit unseren Freunden.',
        translation: 'Chúng tôi đón giao thừa cùng nhóm bạn bè.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_15',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'schenken',
    wordType: StudyWordType.verb,
    grammarForm: 'schenkt · hat geschenkt',
    phonetic: '/ˈʃɛŋkn̩/',
    meanings: ['Tặng quà'],
    explanation:
        'Thuộc chuẩn A2. Cấu trúc chuẩn 2 tân ngữ: jemandem (Dativ) etwas (Akkusativ) schenken.',
    examples: [
      StudyExampleSentence(
        sentence: 'Was schenkst du deiner Mutter zum Muttertag?',
        translation: 'Ngày của Mẹ bạn tặng quà gì cho mẹ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_16',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'mitbringen',
    wordType: StudyWordType.verb,
    grammarForm: 'bringt mit · hat mitgebracht',
    phonetic: '/ˈmɪtˌbʁɪŋən/',
    meanings: ['Mang theo (đến cho ai / góp vui buổi tiệc)'],
    explanation:
        'Thuộc chuẩn A2. Động từ tách, Perfekt bất quy tắc "hat mitgebracht". Câu hỏi siêu lịch sự khi được mời tới nhà: "Soll ich etwas mitbringen?".',
    examples: [
      StudyExampleSentence(
        sentence: 'Soll ich einen Kuchen zur Party mitbringen?',
        translation: 'Mình có nên mang theo một chiếc bánh ngọt tới bữa tiệc không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_17',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'sich treffen',
    wordType: StudyWordType.verb,
    grammarForm: 'trifft sich · hat sich getroffen',
    phonetic: '/zɪç ˈtʁɛfn̩/',
    meanings: ['Gặp gỡ nhau', 'Hẹn gặp'],
    explanation:
        'Thuộc chuẩn A2. Đổi e → i (trifft). Dùng "sich treffen mit + Dativ" hoặc "jemanden (Akk) treffen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir treffen uns heute Nachmittag im Café.',
        translation: 'Chiều nay chúng ta hẹn gặp nhau ở quán cà phê nhé.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_18',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'sich verlieben',
    wordType: StudyWordType.verb,
    grammarForm: 'verliebt sich · hat sich verliebt',
    phonetic: '/zɪç fɛɐ̯ˈliːbn̩/',
    meanings: ['Phải lòng', 'Đem lòng yêu ai'],
    explanation:
        'Thuộc chuẩn A2. Giới từ cố định: "sich verlieben in + Akkusativ" (phải lòng ai / nơi nào).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe mich sofort in diese kleine Stadt verliebt.',
        translation: 'Tôi đã phải lòng thành phố nhỏ này ngay từ cái nhìn đầu tiên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_19',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'herzlich',
    wordType: StudyWordType.adjective,
    grammarForm: 'herzlicher · am herzlichsten',
    phonetic: '/ˈhɛʁtslɪç/',
    meanings: ['Nồng nhiệt', 'Chân thành', 'Thân ái'],
    explanation:
        'Thuộc chuẩn A2. Gặp khắp nơi trong giao tiếp lịch sự: "Herzlich willkommen!" (Chào mừng nồng nhiệt!), "Herzliche Grüße" (Thân ái!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Herzlich willkommen in unserem neuen Zuhause!',
        translation: 'Chào mừng nồng nhiệt đến với tổ ấm mới của chúng tôi!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_cel_20',
    topicId: 'a2_celebrations',
    cefrLevel: GermanCefrLevel.a2,
    word: 'dankbar',
    wordType: StudyWordType.adjective,
    grammarForm: 'dankbarer · am dankbarsten',
    phonetic: '/ˈdaŋkbaːɐ̯/',
    meanings: ['Biết ơn', 'Cảm kích'],
    explanation:
        'Thuộc chuẩn A2–B1. Cấu trúc: jemandem (Dativ) dankbar sein für + Akkusativ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich bin meinen Eltern für ihre Unterstützung sehr dankbar.',
        translation: 'Tôi vô cùng biết ơn bố mẹ vì sự ủng hộ của họ.',
      ),
    ],
  ),

  // ===========================================================================
  // B1 — KINH TẾ, TÀI CHÍNH & TIÊU DÙNG (b1_economy_finance) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b1_eco_01',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Wirtschaft',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wirtschaften',
    phonetic: '/ˈvɪʁtʃaft/',
    meanings: ['Nền kinh tế', 'Kinh tế học'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-schaft" luôn giống cái (die). Từ khóa thiết yếu khi đọc báo tiếng Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Eine starke Wirtschaft schafft viele neue Arbeitsplätze.',
        translation: 'Một nền kinh tế vững mạnh tạo ra nhiều việc làm mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_02',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Einkommen',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Einkommen',
    phonetic: '/ˈaɪ̯nkɔmən/',
    meanings: ['Thu nhập'],
    explanation:
        'Thuộc chuẩn B1. Danh từ hóa từ động từ nên mang giống trung (das). Bao gồm cả lương, đầu tư và thu nhập kinh doanh.',
    examples: [
      StudyExampleSentence(
        sentence: 'Mit einem stabilen Einkommen kann man langfristig planen.',
        translation: 'Với thu nhập ổn định người ta có thể lên kế hoạch dài hạn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_03',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Steuer',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Steuern',
    phonetic: '/ˈʃtɔɪ̯ɐ/',
    meanings: ['Tiền thuế (die Steuer)'],
    explanation:
        'Thuộc chuẩn B1. Chú ý đổi giống đổi nghĩa: "die Steuer" = tiền thuế (Steuern zahlen); còn "das Steuer" = vô-lăng tay lái ô tô!',
    examples: [
      StudyExampleSentence(
        sentence: 'In Deutschland macht man einmal im Jahr die Steuererklärung.',
        translation: 'Ở Đức mỗi năm người ta làm tờ khai quyết toán thuế một lần.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_04',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Versicherung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Versicherungen',
    phonetic: '/fɛɐ̯ˈzɪçəʁʊŋ/',
    meanings: ['Bảo hiểm'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Thiết yếu tại Đức: "die Krankenversicherung" (bảo hiểm y tế), "die Haftpflichtversicherung" (bảo hiểm trách nhiệm dân sự).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Krankenversicherung ist in Deutschland Pflicht.',
        translation: 'Bảo hiểm y tế là bắt buộc tại Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_05',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Kredit',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kredite',
    phonetic: '/kʁeˈdiːt/',
    meanings: ['Khoản vay tín dụng'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống đực (der). Cụm: "einen Kredit aufnehmen" (vay ngân hàng), "die Kreditkarte" (thẻ tín dụng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Für den Hauskauf hat die Familie einen Kredit aufgenommen.',
        translation: 'Để mua nhà, gia đình đã vay một khoản tín dụng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_06',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Schulden',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Plural (nợ nần)',
    phonetic: '/ˈʃʊldn̩/',
    meanings: ['Khoản nợ', 'Nợ nần'],
    explanation:
        'Thuộc chuẩn B1. Ở số nhiều "die Schulden" là nợ tiền; ở số ít "die Schuld" nghĩa là "lỗi lầm / trách nhiệm".',
    examples: [
      StudyExampleSentence(
        sentence: 'Er möchte alle seine Schulden bis Ende des Jahres abbezahlen.',
        translation: 'Anh ấy muốn trả hết mọi khoản nợ trước cuối năm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_07',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Kosten',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Plural',
    phonetic: '/ˈkɔstn̩/',
    meanings: ['Chi phí', 'Phí tổn'],
    explanation:
        'Thuộc chuẩn B1. Luôn dùng số nhiều "die Kosten". Rất hay gặp khi thuê nhà: "die Nebenkosten" (chi phí phụ điện/nước/rác).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Firma übernimmt alle Kosten für die Dienstreise.',
        translation: 'Công ty chi trả toàn bộ chi phí cho chuyến công tác.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_08',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Gewinn',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gewinne',
    phonetic: '/ɡəˈvɪn/',
    meanings: ['Lợi nhuận', 'Giải thưởng thắng được'],
    explanation:
        'Thuộc chuẩn B1. Ngoại lệ giống đực (der) dù bắt đầu bằng "Ge-". Trái nghĩa là "der Verlust" (thua lỗ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Unternehmen hat im letzten Jahr einen hohen Gewinn erzielt.',
        translation: 'Doanh nghiệp đã đạt lợi nhuận cao trong năm ngoái.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_09',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Verlust',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Verluste',
    phonetic: '/fɛɐ̯ˈlʊst/',
    meanings: ['Sự thua lỗ', 'Tổn thất / Mất mát'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống đực (der), dùng cho cả tài chính lẫn mất mát tinh thần/thời gian.',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Verlust des Reisepasses im Ausland ist sehr unangenehm.',
        translation: 'Việc mất hộ chiếu ở nước ngoài thật sự rất phiền toái.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_10',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Qualität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Qualitäten',
    phonetic: '/kvaliˈtɛːt/',
    meanings: ['Chất lượng', 'Phẩm chất'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-tät" luôn giống cái (die). Cụm: "hohe Qualität" (chất lượng cao).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei Schuhen achte ich besonders auf gute Qualität.',
        translation: 'Với giày dép tôi đặc biệt chú trọng chất lượng tốt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_11',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Garantie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Garantien',
    phonetic: '/ɡaʁanˈtiː/',
    meanings: ['Chế độ bảo hành', 'Sự đảm bảo'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ie" giống cái (die). Mua đồ điện tử ở Đức thường có 2 năm bảo hành ("zwei Jahre Garantie").',
    examples: [
      StudyExampleSentence(
        sentence: 'Auf diesen Laptop gibt es zwei Jahre Garantie.',
        translation: 'Chiếc máy tính xách tay này được bảo hành hai năm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_12',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Beschwerde',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Beschwerden',
    phonetic: '/bəˈʃveːɐ̯də/',
    meanings: ['Lời phàn nàn / Khiếu nại', 'Triệu chứng bệnh (số nhiều)'],
    explanation:
        'Thuộc chuẩn B1. Dạng đề thi viết B1 rất hay ra: viết thư khiếu nại ("eine Beschwerde schreiben / sich beschweren über + Akk").',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Kundenservice hat schnell auf unsere Beschwerde reagiert.',
        translation: 'Bộ phận chăm sóc khách hàng đã phản hồi nhanh chóng khiếu nại của chúng tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_13',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Kunde',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kunden',
    phonetic: '/ˈkʊndə/',
    meanings: ['Khách hàng (nam)'],
    explanation:
        'Thuộc chuẩn B1. Nhóm N-Deklination (den/dem Kunden); khách hàng nữ là "die Kundin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Zufriedene Kunden kommen immer gern wieder.',
        translation: 'Những khách hàng hài lòng sẽ luôn vui vẻ quay trở lại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_14',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Dienstleistung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Dienstleistungen',
    phonetic: '/ˈdiːnstˌlaɪ̯stʊŋ/',
    meanings: ['Dịch vụ'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Chỉ các dịch vụ thương mại, công nghệ, tư vấn.',
    examples: [
      StudyExampleSentence(
        sentence: 'Immer mehr Dienstleistungen lassen sich bequem per App nutzen.',
        translation: 'Ngày càng nhiều dịch vụ có thể sử dụng tiện lợi qua ứng dụng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_15',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'investieren',
    wordType: StudyWordType.verb,
    grammarForm: 'investiert · hat investiert',
    phonetic: '/ɪnvɛsˈtiːʁən/',
    meanings: ['Đầu tư (tiền bạc, thời gian, công sức)'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ieren" không thêm "ge-". Đi cùng giới từ "in + Akkusativ" (đầu tư vào lĩnh vực nào).',
    examples: [
      StudyExampleSentence(
        sentence: 'Es lohnt sich immer, Zeit in die eigene Bildung zu investieren.',
        translation: 'Đầu tư thời gian cho giáo dục của bản thân luôn xứng đáng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_16',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'ausgeben',
    wordType: StudyWordType.verb,
    grammarForm: 'gibt aus · hat ausgegeben',
    phonetic: '/ˈaʊ̯sˌɡeːbn̩/',
    meanings: ['Chi tiêu (tiền)'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách đổi e → i (gibt aus). Đi với "Geld ausgeben für + Akkusativ".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wie viel Geld gibst du im Monat für Lebensmittel aus?',
        translation: 'Mỗi tháng bạn chi bao nhiêu tiền cho thực phẩm?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_17',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'sich leisten',
    wordType: StudyWordType.verb,
    grammarForm: 'leistet sich · hat sich geleistet',
    phonetic: '/zɪç ˈlaɪ̯stn̩/',
    meanings: ['Đủ khả năng chi trả', 'Tự thưởng cho mình'],
    explanation:
        'Thuộc chuẩn B1. Phản thân ở DATIV (ich kann mir das leisten = tôi đủ tiền mua thứ đó).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach dem Abschluss möchte ich mir eine große Reise leisten.',
        translation: 'Sau khi tốt nghiệp tôi muốn tự thưởng cho mình một chuyến đi lớn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_18',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'umtauschen',
    wordType: StudyWordType.verb,
    grammarForm: 'tauscht um · hat umgetauscht',
    phonetic: '/ˈʊmˌtaʊ̯ʃn̩/',
    meanings: ['Đổi trả hàng hóa', 'Đổi tiền'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách cực kỳ thực tế khi mua quần áo không vừa size ở Đức (nhớ giữ hóa đơn "der Kassenbon").',
    examples: [
      StudyExampleSentence(
        sentence: 'Kann ich diese Jacke gegen eine größere Größe umtauschen?',
        translation: 'Tôi có thể đổi chiếc áo khoác này sang cỡ lớn hơn được không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_19',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'reklamieren',
    wordType: StudyWordType.verb,
    grammarForm: 'reklamiert · hat reklamiert',
    phonetic: '/ʁeklaˈmiːʁən/',
    meanings: ['Khiếu nại hàng lỗi / Yêu cầu bảo hành'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ieren" không thêm "ge-". Dùng khi sản phẩm bị hỏng/thiếu bộ phận.',
    examples: [
      StudyExampleSentence(
        sentence: 'Weil das Gerät defekt war, habe ich es sofort reklamiert.',
        translation: 'Vì thiết bị bị lỗi nên tôi đã khiếu nại ngay lập tức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_20',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'verhandeln',
    wordType: StudyWordType.verb,
    grammarForm: 'verhandelt · hat verhandelt',
    phonetic: '/fɛɐ̯ˈhandl̩n/',
    meanings: ['Thương lượng', 'Đàm phán (lương, giá cả)'],
    explanation:
        'Thuộc chuẩn B1. Tiền tố "ver-" không tách. Đi với "über + Akkusativ" (đàm phán về chuyện gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im zweiten Gespräch haben wir über das Gehalt verhandelt.',
        translation: 'Trong buổi phỏng vấn thứ hai chúng tôi đã đàm phán về mức lương.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_21',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'wirtschaftlich',
    wordType: StudyWordType.adjective,
    grammarForm: 'wirtschaftlicher · am wirtschaftlichsten',
    phonetic: '/ˈvɪʁtʃaftlɪç/',
    meanings: ['Thuộc về kinh tế', 'Tiết kiệm / Hiệu quả chi phí'],
    explanation:
        'Thuộc chuẩn B1. Tính từ ghép từ "die Wirtschaft" + "-lich".',
    examples: [
      StudyExampleSentence(
        sentence: 'Moderne Elektrogeräte arbeiten deutlich wirtschaftlicher.',
        translation: 'Các thiết bị điện hiện đại vận hành tiết kiệm hơn hẳn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_eco_22',
    topicId: 'b1_economy_finance',
    cefrLevel: GermanCefrLevel.b1,
    word: 'preiswert',
    wordType: StudyWordType.adjective,
    grammarForm: 'preiswerter · am preiswertesten',
    phonetic: '/ˈpʁaɪ̯sveːɐ̯t/',
    meanings: ['Đáng đồng tiền bát gạo', 'Giá hợp lý'],
    explanation:
        'Thuộc chuẩn B1. Mang sắc thái tích cực hơn "billig" (rẻ): giá vừa túi tiền nhưng chất lượng vẫn tốt!',
    examples: [
      StudyExampleSentence(
        sentence: 'Das kleine Restaurant bietet ein sehr preiswertes Mittagsmenü an.',
        translation: 'Nhà hàng nhỏ này có thực đơn bữa trưa rất hợp lý và ngon.',
      ),
    ],
  ),

  // ===========================================================================
  // B1 — BÁO CHÍ, THẢO LUẬN & LẬP LUẬN B1 (b1_media_opinions) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b1_med_01',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Diskussion',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Diskussionen',
    phonetic: '/dɪskʊˈsjoːn/',
    meanings: ['Cuộc thảo luận', 'Cuộc tranh luận'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-sion/-tion" luôn giống cái (die). Động từ là "diskutieren über + Akk".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Diskussion über künstliche Intelligenz war sehr spannend.',
        translation: 'Cuộc thảo luận về trí tuệ nhân tạo đã rất sôi nổi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_02',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Argument',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Argumente',
    phonetic: '/aʁɡuˈmɛnt/',
    meanings: ['Luận điểm', 'Lý lẽ lập luận'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ment" giống trung (das). Rất cần cho bài thi nói & viết Goethe B1!',
    examples: [
      StudyExampleSentence(
        sentence: 'Das ist ein überzeugendes Argument für diesen Plan.',
        translation: 'Đó là một luận điểm đầy thuyết phục cho kế hoạch này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_03',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Grund',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gründe',
    phonetic: '/ɡʁʊnt/',
    meanings: ['Lý do', 'Nguyên nhân'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống đực (der). Cụm ăn điểm: "aus diesem Grund" (vì lý do này).',
    examples: [
      StudyExampleSentence(
        sentence: 'Aus diesem Grund lerne ich jeden Tag dreißig Minuten.',
        translation: 'Chính vì lý do này mà mỗi ngày tôi đều học ba mươi phút.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_04',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Folge',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Folgen',
    phonetic: '/ˈfɔlɡə/',
    meanings: ['Hậu quả / Hệ quả', 'Tập phim (series)'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống cái (die). Dùng cho cả kết quả/hậu quả lẫn 1 tập phim truyền hình.',
    examples: [
      StudyExampleSentence(
        sentence: 'Zu wenig Schlaf hat oft negative Folgen für die Konzentration.',
        translation: 'Ngủ quá ít thường gây ra hậu quả xấu cho sự tập trung.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_05',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Problem',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Probleme',
    phonetic: '/pʁoˈbleːm/',
    meanings: ['Vấn đề', 'Khó khăn'],
    explanation:
        'Thuộc chuẩn A2–B1. Danh từ giống trung (das). Cụm: "ein Problem lösen" (giải quyết vấn đề), "Kein Problem!" (Không vấn đề gì!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gemeinsam finden wir bestimmt eine Lösung für das Problem.',
        translation: 'Cùng nhau chắc chắn chúng ta sẽ tìm ra cách giải quyết vấn đề.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_06',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Lösung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Lösungen',
    phonetic: '/ˈløːzʊŋ/',
    meanings: ['Giải pháp', 'Đáp án bài tập'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das scheint mir die beste Lösung für alle Beteiligten zu sein.',
        translation: 'Đó có vẻ là giải pháp tốt nhất cho tất cả các bên liên quan.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_07',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Vorschlag',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Vorschläge',
    phonetic: '/ˈfoːɐ̯ʃlaːk/',
    meanings: ['Lời đề xuất', 'Gợi ý'],
    explanation:
        'Thuộc chuẩn B1. Từ khóa tủ của phần thi nói B1 "Gemeinsam etwas planen": "Ich habe einen guten Vorschlag!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Dein Vorschlag gefällt mir sehr gut, machen wir es so!',
        translation: 'Đề xuất của bạn rất hay, chúng ta cứ làm theo cách đó đi!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_08',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Kompromiss',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kompromisse',
    phonetic: '/kɔmpʁoˈmɪs/',
    meanings: ['Sự thỏa hiệp', 'Phương án dung hòa'],
    explanation:
        'Thuộc chuẩn B1. Cụm chuẩn: "einen Kompromiss finden / schließen" (tìm ra điểm dung hòa).',
    examples: [
      StudyExampleSentence(
        sentence: 'In einer guten Zusammenarbeit muss man manchmal Kompromisse finden.',
        translation: 'Trong hợp tác tốt đôi khi phải tìm ra những điểm dung hòa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_09',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Kritik',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kritiken',
    phonetic: '/kʁiˈtiːk/',
    meanings: ['Sự phê bình', 'Lời nhận xét / Đánh giá'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ik" giống cái (die). Cụm: "Kritik üben an + Dativ" (phê bình điều gì), "konstruktive Kritik" (góp ý xây dựng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Konstruktive Kritik hilft uns, immer besser zu werden.',
        translation: 'Những góp ý mang tính xây dựng giúp chúng ta ngày càng tiến bộ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_10',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Bericht',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Berichte',
    phonetic: '/bəˈʁɪçt/',
    meanings: ['Bản báo cáo', 'Bài tường thuật'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống đực (der). Ghép: der Wetterbericht (bản tin dự báo thời tiết), der Erfahrungsbericht (bài chia sẻ trải nghiệm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe einen interessanten Bericht über das Studium in Wien gelesen.',
        translation: 'Tôi vừa đọc một bài tường thuật rất thú vị về việc du học ở Viên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_11',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Artikel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Artikel',
    phonetic: '/aʁˈtiːkl̩/',
    meanings: ['Bài báo', 'Mạo từ (der/die/das)', 'Mặt hàng'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống đực (der) có 3 nghĩa cực quen thuộc tùy ngữ cảnh: bài viết báo chí, mạo từ ngữ pháp và sản phẩm bán lẻ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Im heutigen Artikel geht es um nachhaltige Mobilität.',
        translation: 'Bài báo hôm nay nói về giao thông bền vững.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_12',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Sendung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Sendungen',
    phonetic: '/ˈzɛndʊŋ/',
    meanings: ['Chương trình phát sóng (TV/Radio)', 'Bưu phẩm gửi đi'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gestern lief eine spannende Sendung über die Alpen.',
        translation: 'Hôm qua có phát sóng một chương trình hấp dẫn về dãy Alps.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_13',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Interview',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Interviews',
    phonetic: '/ˈɪntɐvjuː/',
    meanings: ['Cuộc phỏng vấn (báo chí / truyền hình)'],
    explanation:
        'Thuộc chuẩn B1. Mang giống trung (das). Lưu ý: phỏng vấn xin việc hay gọi trang trọng là "das Vorstellungsgespräch".',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Interview sprach die Autorin über ihr neues Buch.',
        translation: 'Trong buổi phỏng vấn, nữ tác giả đã chia sẻ về cuốn sách mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_14',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Einfluss',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Einflüsse',
    phonetic: '/ˈaɪ̯nflʊs/',
    meanings: ['Sự ảnh hưởng', 'Tác động'],
    explanation:
        'Thuộc chuẩn B1. Cấu trúc chuẩn: "Einfluss haben auf + Akkusativ" (có ảnh hưởng tới điều gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gute Gewohnheiten haben einen großen Einfluss auf unsere Gesundheit.',
        translation: 'Thói quen tốt có tác động rất lớn tới sức khỏe của chúng ta.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_15',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'behaupten',
    wordType: StudyWordType.verb,
    grammarForm: 'behauptet · hat behauptet',
    phonetic: '/bəˈhaʊ̯ptn̩/',
    meanings: ['Khẳng định', 'Cho rằng (chưa chắc đã chứng minh)'],
    explanation:
        'Thuộc chuẩn B1. Tiền tố "be-" không tách. Hay dùng khi trích dẫn quan điểm cần thảo luận ("Manche Leute behaupten, dass...").',
    examples: [
      StudyExampleSentence(
        sentence: 'Viele behaupten, dass Deutsch sehr schwer sei.',
        translation: 'Nhiều người khẳng định rằng tiếng Đức rất khó.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_16',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'begründen',
    wordType: StudyWordType.verb,
    grammarForm: 'begründet · hat begründet',
    phonetic: '/bəˈɡʁʏndn̩/',
    meanings: ['Giải thích lý do', 'Chứng minh lập luận'],
    explanation:
        'Thuộc chuẩn B1. Từ khóa trong đề thi viết/nói Goethe B1: "Begründen Sie Ihre Meinung!" (Hãy giải thích lý do cho quan điểm của bạn!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bitte begründen Sie Ihre Entscheidung mit zwei Beispielen.',
        translation: 'Hãy giải thích quyết định của bạn bằng hai ví dụ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_17',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'überzeugen',
    wordType: StudyWordType.verb,
    grammarForm: 'überzeugt · hat überzeugt',
    phonetic: '/yːbɐˈtsɔɪ̯ɡn̩/',
    meanings: ['Thuyết phục'],
    explanation:
        'Thuộc chuẩn B1. Không tách (hat überzeugt). Cấu trúc: "überzeugt sein von + Dativ" (tin chắc vào điều gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Seine sachlichen Argumente haben mich vollkommen überzeugt.',
        translation: 'Những lập luận khách quan của anh ấy đã hoàn toàn thuyết phục tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_18',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'zustimmen',
    wordType: StudyWordType.verb,
    grammarForm: 'stimmt zu · hat zugestimmt',
    phonetic: '/ˈtsuːˌʃtɪmən/',
    meanings: ['Đồng ý', 'Tán thành'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách và LUÔN đi với DATIV ("Ich stimme dir voll und ganz zu!" = Tôi hoàn toàn đồng ý với bạn!).',
    examples: [
      StudyExampleSentence(
        sentence: 'In diesem Punkt stimme ich Ihnen völlig zu.',
        translation: 'Ở điểm này tôi hoàn toàn đồng ý với ông/bà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_19',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'widersprechen',
    wordType: StudyWordType.verb,
    grammarForm: 'widerspricht · hat widersprochen',
    phonetic: '/viːdɐˈʃpʁɛçn̩/',
    meanings: ['Phản đối', 'Phản bác ý kiến'],
    explanation:
        'Thuộc chuẩn B1. Tiền tố "wider-" KHÔNG tách (hat widersprochen) và đi với DATIV (trái nghĩa với "zustimmen").',
    examples: [
      StudyExampleSentence(
        sentence: 'Entschuldigung, aber hier muss ich dir leider widersprechen.',
        translation: 'Xin lỗi, nhưng ở chỗ này tôi buộc phải phản bác ý bạn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_20',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'vorschlagen',
    wordType: StudyWordType.verb,
    grammarForm: 'schlägt vor · hat vorgeschlagen',
    phonetic: '/ˈfoːɐ̯ˌʃlaːɡn̩/',
    meanings: ['Đề xuất', 'Gợi ý phương án'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách đổi a → ä (schlägt vor). Cực ăn điểm khi làm bài nói theo cặp B1!',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich schlage vor, dass wir uns am Freitag treffen.',
        translation: 'Tôi đề xuất rằng chúng ta gặp nhau vào thứ Sáu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_21',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'kritisch',
    wordType: StudyWordType.adjective,
    grammarForm: 'kritischer · am kritischsten',
    phonetic: '/ˈkʁiːtɪʃ/',
    meanings: ['Có tư duy phản biện', 'Nghiêm trọng / Nhạy cảm'],
    explanation:
        'Thuộc chuẩn B1. Trong học thuật Đức, "kritisch denken" (tư duy phản biện) là phẩm chất cực kỳ được đề cao.',
    examples: [
      StudyExampleSentence(
        sentence: 'Man sollte Nachrichten im Internet immer kritisch prüfen.',
        translation: 'Người ta luôn nên kiểm chứng tin tức trên mạng một cách phản biện.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_med_22',
    topicId: 'b1_media_opinions',
    cefrLevel: GermanCefrLevel.b1,
    word: 'objektiv',
    wordType: StudyWordType.adjective,
    grammarForm: 'objektiver · am objektivsten',
    phonetic: '/ɔpjɛkˈtiːf/',
    meanings: ['Khách quan', 'Công tâm'],
    explanation:
        'Thuộc chuẩn B1. Trái nghĩa với "subjektiv" (chủ quan).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gute Journalisten berichten sachlich und objektiv.',
        translation: 'Các nhà báo giỏi đưa tin thực tế và khách quan.',
      ),
    ],
  ),

  // ===========================================================================
  // B1 — SỰ NGHIỆP, ĐỜI SỐNG ĐỨC & HỘI NHẬP (b1_career_living) — 20 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b1_car_01',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Ausbildung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ausbildungen',
    phonetic: '/ˈaʊ̯sbɪldʊŋ/',
    meanings: ['Chương trình đào tạo nghề kép (tại Đức)'],
    explanation:
        'Thuộc chuẩn B1. Mô hình giáo dục đặc sản nổi tiếng toàn cầu của Đức: vừa học trường nghề vừa thực hành hưởng lương tại doanh nghiệp!',
    examples: [
      StudyExampleSentence(
        sentence: 'Viele junge Leute machen in Deutschland eine duale Ausbildung.',
        translation: 'Nhiều bạn trẻ theo học chương trình đào tạo nghề kép tại Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_02',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Praktikum',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Praktika',
    phonetic: '/ˈpʁaktikʊm/',
    meanings: ['Kỳ thực tập'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-um" luôn giống trung (das), số nhiều chuẩn học thuật là "die Praktika".',
    examples: [
      StudyExampleSentence(
        sentence: 'Während des Studiums absolviere ich ein sechsmonatiges Praktikum.',
        translation: 'Trong thời gian đại học tôi hoàn thành một kỳ thực tập sáu tháng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_03',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Karriere',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Karrieren',
    phonetic: '/kaˈʁi̯eːʁə/',
    meanings: ['Sự nghiệp', 'Con đường thăng tiến'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống cái (die). Cụm: "Karriere machen" (thăng tiến trong sự nghiệp).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gute Deutschkenntnisse öffnen viele Türen für die Karriere.',
        translation: 'Vốn tiếng Đức tốt mở ra rất nhiều cánh cửa cho sự nghiệp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_04',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Weiterbildung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Weiterbildungen',
    phonetic: '/ˈvaɪ̯tɐˌbɪldʊŋ/',
    meanings: ['Đào tạo nâng cao chuyên môn', 'Học tập suốt đời'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Rất được các công ty Đức khuyến khích và tài trợ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Arbeitgeber unterstützt regelmäßige Weiterbildungen.',
        translation: 'Công ty tôi hỗ trợ các khóa đào tạo nâng cao định kỳ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_05',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Überstunde',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Überstunden',
    phonetic: '/ˈyːbɐˌʃtʊndə/',
    meanings: ['Giờ làm thêm (OT)'],
    explanation:
        'Thuộc chuẩn B1. Thường dùng số nhiều: "Überstunden machen" (làm tăng ca), "Überstunden abbauen" (nghỉ bù giờ tăng ca).',
    examples: [
      StudyExampleSentence(
        sentence: 'In dieser Woche musste ich leider einige Überstunden machen.',
        translation: 'Tuần này tiếc là tôi phải làm thêm vài giờ tăng ca.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_06',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Teilzeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈtaɪ̯ltsaɪ̯t/',
    meanings: ['Bán thời gian (Part-time)'],
    explanation:
        'Thuộc chuẩn B1. Trái nghĩa với "die Vollzeit" (toàn thời gian). Dùng cụm "in Teilzeit arbeiten".',
    examples: [
      StudyExampleSentence(
        sentence: 'Neben dem Studium arbeite ich in Teilzeit.',
        translation: 'Song song với việc học đại học tôi đi làm bán thời gian.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_07',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Vollzeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈfɔltsaɪ̯t/',
    meanings: ['Toàn thời gian (Full-time, 38–40h/tuần)'],
    explanation:
        'Thuộc chuẩn B1. Cụm: "eine Vollzeitstelle" (vị trí làm việc toàn thời gian).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ab September beginne ich meine erste Vollzeitstelle.',
        translation: 'Từ tháng Chín tôi sẽ bắt đầu công việc toàn thời gian đầu tiên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_08',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Behörde',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Behörden',
    phonetic: '/bəˈhøːɐ̯də/',
    meanings: ['Cơ quan hành chính nhà nước'],
    explanation:
        'Thuộc chuẩn B1. Gặp liên tục khi sống ở Đức: "die Ausländerbehörde" (Sở Ngoại kiều), "das Bürgeramt" (Văn phòng cư dân).',
    examples: [
      StudyExampleSentence(
        sentence: 'Für einen Termin bei der Behörde muss man sich früh anmelden.',
        translation: 'Để đặt lịch hẹn ở cơ quan hành chính cần đăng ký từ sớm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_09',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Anmeldung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Anmeldungen',
    phonetic: '/ˈanmɛldʊŋ/',
    meanings: ['Giấy đăng ký địa chỉ cư trú / Sự đăng ký khóa học'],
    explanation:
        'Thuộc chuẩn B1. Tại Đức, chuyển tới chỗ ở mới BẮT BUỘC làm thủ tục "Anmeldung" trong vòng 14 ngày!',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach dem Umzug habe ich sofort meine Anmeldung erledigt.',
        translation: 'Sau khi chuyển nhà tôi đã làm ngay thủ tục đăng ký cư trú.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_10',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Aufenthaltserlaubnis',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Aufenthaltserlaubnisse',
    phonetic: '/ˈaʊ̯fʔɛnthaltsʔɛɐ̯ˌlaʊ̯pnɪs/',
    meanings: ['Giấy phép cư trú (thẻ cư trú Đức)'],
    explanation:
        'Thuộc chuẩn B1. Từ ghép siêu thiết thực cho du học sinh & người đi làm tại Đức (Aufenthalt + s + die Erlaubnis → giống cái die!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich muss meine Aufenthaltserlaubnis rechtzeitig verlängern.',
        translation: 'Tôi phải gia hạn giấy phép cư trú đúng thời hạn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_11',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Führerschein',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Führerscheine',
    phonetic: '/ˈfyːʁɐʃaɪ̯n/',
    meanings: ['Bằng lái xe'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống đực (der). Cụm: "den Führerschein machen" (học và thi bằng lái xe).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nächstes Jahr möchte ich meinen Führerschein machen.',
        translation: 'Năm sau tôi muốn thi lấy bằng lái xe.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_12',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Integration',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɪnteɡʁaˈtsjoːn/',
    meanings: ['Sự hội nhập'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-tion" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sprache ist der wichtigste Schlüssel zur Integration.',
        translation: 'Ngôn ngữ là chiếc chìa khóa quan trọng nhất để hội nhập.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_13',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Gleichberechtigung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈɡlaɪ̯çbəˌʁɛçtɪɡʊŋ/',
    meanings: ['Sự bình đẳng quyền lợi (bình đẳng giới / xã hội)'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Giá trị cốt lõi trong hiến pháp Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Gleichberechtigung am Arbeitsplatz ist ein wichtiges Ziel.',
        translation: 'Bình đẳng nơi công sở là một mục tiêu quan trọng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_14',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Ehrenamt',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ehrenämter',
    phonetic: '/ˈeːʁənʔamt/',
    meanings: ['Công việc tình nguyện vì cộng đồng'],
    explanation:
        'Thuộc chuẩn B1. Văn hóa cực phổ biến tại Đức: hàng triệu người làm tình nguyện ("ehrenamtlich arbeiten") cho câu lạc bộ thể thao, cứu hỏa, giáo dục.',
    examples: [
      StudyExampleSentence(
        sentence: 'In seiner Freizeit engagiert er sich im Ehrenamt.',
        translation: 'Trong thời gian rảnh anh ấy tham gia công tác tình nguyện.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_15',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'beantragen',
    wordType: StudyWordType.verb,
    grammarForm: 'beantragt · hat beantragt',
    phonetic: '/bəˈʔantʁaːɡn̩/',
    meanings: ['Nộp đơn xin cấp (visa, học bổng, giấy phép)'],
    explanation:
        'Thuộc chuẩn B1. Tiền tố "be-" không tách (hat beantragt). Danh từ là "der Antrag" (đơn xin).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe ein Stipendium für mein Masterstudium beantragt.',
        translation: 'Tôi đã nộp đơn xin học bổng cho chương trình thạc sĩ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_16',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'teilnehmen',
    wordType: StudyWordType.verb,
    grammarForm: 'nimmt teil · hat teilgenommen',
    phonetic: '/ˈtaɪ̯lˌneːmən/',
    meanings: ['Tham gia', 'Tham dự'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách đổi e → i (nimmt teil), luôn đi với giới từ cố định "an + Dativ" (an einem Kurs teilnehmen).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nimmst du nächste Woche am Workshop teil?',
        translation: 'Tuần tới bạn có tham gia buổi hội thảo không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_17',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'zusammenarbeiten',
    wordType: StudyWordType.verb,
    grammarForm: 'arbeitet zusammen · hat zusammengearbeitet',
    phonetic: '/tsuˈzamənˌʔaʁbaɪ̯tn̩/',
    meanings: ['Hợp tác làm việc cùng nhau'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách, đi với "mit + Dativ" (hợp tác với ai).',
    examples: [
      StudyExampleSentence(
        sentence: 'Unser Team arbeitet eng mit Kollegen aus ganz Europa zusammen.',
        translation: 'Nhóm chúng tôi hợp tác chặt chẽ với đồng nghiệp khắp châu Âu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_18',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'sich weiterbilden',
    wordType: StudyWordType.verb,
    grammarForm: 'bildet sich weiter · hat sich weitergebildet',
    phonetic: '/zɪç ˈvaɪ̯tɐˌbɪldn̩/',
    meanings: ['Tự trau dồi nâng cao trình độ'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách phản thân rất được chuộng khi phỏng vấn xin việc ở Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'In der IT-Branche muss man sich kontinuierlich weiterbilden.',
        translation: 'Trong ngành CNTT người ta phải không ngừng tự nâng cao trình độ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_19',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'selbstständig',
    wordType: StudyWordType.adjective,
    grammarForm: 'selbstständiger · am selbstständigsten',
    phonetic: '/ˈzɛlpstʃtɛndɪç/',
    meanings: ['Độc lập / Tự chủ', 'Làm nghề tự do (Freelancer)'],
    explanation:
        'Thuộc chuẩn B1. Vừa mô tả tác phong làm việc tự giác vừa chỉ người tự kinh doanh/freelancer.',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie arbeitet sehr strukturiert und selbstständig.',
        translation: 'Cô ấy làm việc rất có hệ thống và tự chủ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_car_20',
    topicId: 'b1_career_living',
    cefrLevel: GermanCefrLevel.b1,
    word: 'flexibel',
    wordType: StudyWordType.adjective,
    grammarForm: 'flexibler · am flexibelsten',
    phonetic: '/flɛˈksiːbl̩/',
    meanings: ['Linh hoạt', 'Dễ thích nghi'],
    explanation:
        'Thuộc chuẩn B1. Khi thêm đuôi tính từ, chữ "e" trước "l" rụng đi: "flexible Arbeitszeiten" (giờ làm việc linh hoạt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Flexible Arbeitszeiten sind für Familien ein großer Vorteil.',
        translation: 'Giờ làm việc linh hoạt là một lợi thế lớn đối với các gia đình.',
      ),
    ],
  ),
];
