import '../../models/study_model.dart';

/// Toàn bộ từ vựng tiếng Đức trình độ **B2 (Goethe-Zertifikat B2 — Trung cao cấp)**
/// gồm 4 chủ đề chuyên sâu (96 từ chọn lọc), đầy đủ `der/die/das`, số nhiều / chia động từ,
/// phiên âm IPA, giải thích chuẩn B2 & câu ví dụ thực tế.
const List<GermanVocabWord> kGermanVocabB2 = <GermanVocabWord>[
  // ===========================================================================
  // B2 — KHOA HỌC, AI & ĐỔI MỚI SÁNG TẠO (b2_science_innovation) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b2_sci_01',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Wissenschaft',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wissenschaften',
    phonetic: '/ˈvɪsn̩ʃaft/',
    meanings: ['Khoa học', 'Giới nghiên cứu học thuật'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-schaft" luôn giống cái (die). Nhà khoa học là "der Wissenschaftler / die Wissenschaftlerin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die moderne Wissenschaft löst immer komplexere Aufgaben.',
        translation: 'Khoa học hiện đại đang giải quyết những bài toán ngày càng phức tạp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_02',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Forschung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Forschungen',
    phonetic: '/ˈfɔʁʃʊŋ/',
    meanings: ['Nghiên cứu khoa học'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" luôn giống cái (die). Cụm quen thuộc: "Forschung und Entwicklung" (R&D — Nghiên cứu và Phát triển).',
    examples: [
      StudyExampleSentence(
        sentence: 'Deutschland investiert viel Geld in die medizinische Forschung.',
        translation: 'Nước Đức đầu tư rất nhiều tiền vào nghiên cứu y khoa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_03',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Experiment',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Experimente',
    phonetic: '/ɛkspeʁiˈmɛnt/',
    meanings: ['Thí nghiệm', 'Thử nghiệm'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ment" giống trung (das). Cụm động từ chuẩn: "ein Experiment durchführen" (tiến hành thí nghiệm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Studierenden führten im Labor ein spannendes Experiment durch.',
        translation: 'Các sinh viên đã tiến hành một thí nghiệm thú vị trong phòng lab.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_04',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Entdeckung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Entdeckungen',
    phonetic: '/ɛntˈdɛkʊŋ/',
    meanings: ['Sự khám phá', 'Phát hiện mới'],
    explanation:
        'Thuộc chuẩn B2. Phân biệt rõ: "die Entdeckung" = phát hiện thứ đã có sẵn trong tự nhiên; "die Erfindung" = phát minh ra thứ chưa từng tồn tại!',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Entdeckung der Röntgenstrahlen veränderte die Medizin.',
        translation: 'Việc phát hiện ra tia X đã thay đổi toàn bộ ngành y học.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_05',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Erfindung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Erfindungen',
    phonetic: '/ɛɐ̯ˈfɪndʊŋ/',
    meanings: ['Phát minh', 'Sáng chế'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" giống cái (die). Động từ là "erfinden" (phát minh ra).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Buchdruck war eine der bedeutendsten Erfindungen der Geschichte.',
        translation: 'Máy in là một trong những phát minh vĩ đại nhất lịch sử.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_06',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Intelligenz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɪntɛliˈɡɛnts/',
    meanings: ['Trí thông minh', 'Trí tuệ (künstliche Intelligenz = AI)'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-enz" luôn mang giống cái (die). Viết tắt tiếng Đức của Trí tuệ nhân tạo là "KI" (künstliche Intelligenz).',
    examples: [
      StudyExampleSentence(
        sentence: 'Künstliche Intelligenz verändert viele Berufe rasant.',
        translation: 'Trí tuệ nhân tạo đang thay đổi rất nhanh nhiều ngành nghề.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_07',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Fortschritt',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fortschritte',
    phonetic: '/ˈfɔʁtʃʁɪt/',
    meanings: ['Sự tiến bộ', 'Bước tiến'],
    explanation:
        'Thuộc chuẩn B2. Cụm hay dùng cả cho công nghệ lẫn học tập: "große Fortschritte machen" (tiến bộ vượt bậc).',
    examples: [
      StudyExampleSentence(
        sentence: 'Du hast beim Deutschsprechen enorme Fortschritte gemacht!',
        translation: 'Bạn đã tiến bộ vượt bậc trong việc nói tiếng Đức đấy!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_08',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Entwicklung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Entwicklungen',
    phonetic: '/ɛntˈvɪklʊŋ/',
    meanings: ['Sự phát triển', 'Quá trình phát triển phần mềm/kỹ thuật'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" giống cái (die). Lập trình viên là "der Softwareentwickler".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die rasante Entwicklung der Technik bietet Chancen und Risiken.',
        translation: 'Sự phát triển chóng mặt của công nghệ mang đến cả cơ hội lẫn rủi ro.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_09',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Technologie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Technologien',
    phonetic: '/tɛçnoloˈɡiː/',
    meanings: ['Công nghệ'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ie" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Neue Technologien können den Energieverbrauch deutlich senken.',
        translation: 'Công nghệ mới có thể giảm rõ rệt mức tiêu thụ năng lượng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_10',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Verfahren',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Verfahren',
    phonetic: '/fɛɐ̯ˈfaːʁən/',
    meanings: ['Quy trình kỹ thuật / Phương pháp', 'Thủ tục pháp lý'],
    explanation:
        'Thuộc chuẩn B2. Danh từ hóa động từ nên giống trung (das), số ít và số nhiều giống nhau.',
    examples: [
      StudyExampleSentence(
        sentence: 'Dieses neue Verfahren spart Zeit und schont die Ressourcen.',
        translation: 'Quy trình mới này vừa tiết kiệm thời gian vừa bảo vệ tài nguyên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_11',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Analyse',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Analysen',
    phonetic: '/anaˈlyːzə/',
    meanings: ['Bài phân tích', 'Sự phân tích dữ liệu'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống cái (die). Động từ là "analysieren".',
    examples: [
      StudyExampleSentence(
        sentence: 'Eine genaue Analyse der Daten zeigt einen klaren Trend.',
        translation: 'Một phân tích chính xác về dữ liệu cho thấy một xu hướng rõ rệt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_12',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Ergebnis',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ergebnisse',
    phonetic: '/ɛɐ̯ˈɡeːpnɪs/',
    meanings: ['Kết quả (nghiên cứu, thi cử, trận đấu)'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-nis" giống trung (das), số nhiều "-nisse". Cụm hay gặp: "zu dem Ergebnis kommen, dass..." (đi tới kết luận rằng...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Ergebnisse der Studie wurden gestern veröffentlicht.',
        translation: 'Kết quả của nghiên cứu đã được công bố ngày hôm qua.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_13',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Quelle',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Quellen',
    phonetic: '/ˈkvɛlə/',
    meanings: ['Nguồn tài liệu / Nguồn tin', 'Con suối nguồn'],
    explanation:
        'Thuộc chuẩn B2. Bắt buộc biết khi viết bài luận B2/đại học: "eine zuverlässige Quelle" (nguồn tham khảo đáng tin cậy).',
    examples: [
      StudyExampleSentence(
        sentence: 'Prüfe immer, ob die Information aus einer seriösen Quelle stammt.',
        translation: 'Luôn kiểm tra xem thông tin có xuất phát từ nguồn uy tín hay không.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_14',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Beweis',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Beweise',
    phonetic: '/bəˈvaɪ̯s/',
    meanings: ['Bằng chứng', 'Chứng cứ'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống đực (der). Động từ tương ứng là "beweisen" (chứng minh).',
    examples: [
      StudyExampleSentence(
        sentence: 'Für diese Theorie gibt es bisher keinen eindeutigen Beweis.',
        translation: 'Cho đến nay vẫn chưa có bằng chứng rõ ràng nào cho giả thuyết này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_15',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'forschen',
    wordType: StudyWordType.verb,
    grammarForm: 'forscht · hat geforscht',
    phonetic: '/ˈfɔʁʃn̩/',
    meanings: ['Nghiên cứu chuyên sâu'],
    explanation:
        'Thuộc chuẩn B2. Đi với giới từ "nach + Dativ" hoặc "an + Dativ" (nghiên cứu về đề tài gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie forscht seit vier Jahren an klimafreundlichen Batterien.',
        translation: 'Cô ấy đã nghiên cứu bốn năm về pin thân thiện với khí hậu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_16',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'entdecken',
    wordType: StudyWordType.verb,
    grammarForm: 'entdeckt · hat entdeckt',
    phonetic: '/ɛntˈdɛkn̩/',
    meanings: ['Khám phá ra', 'Phát hiện thấy'],
    explanation:
        'Thuộc chuẩn B2. Tiền tố "ent-" KHÔNG tách (hat entdeckt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Auf dieser Reise haben wir viele versteckte Orte entdeckt.',
        translation: 'Trong chuyến đi này chúng tôi đã khám phá ra nhiều địa điểm ẩn mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_17',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'entwickeln',
    wordType: StudyWordType.verb,
    grammarForm: 'entwickelt · hat entwickelt',
    phonetic: '/ɛntˈvɪkl̩n/',
    meanings: ['Phát triển', 'Xây dựng (phần mềm, sản phẩm)'],
    explanation:
        'Thuộc chuẩn B2. Không tách (hat entwickelt). Phản thân "sich entwickeln" = phát triển, tiến triển.',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Team entwickelt eine App zum effektiven Vokabellernen.',
        translation: 'Nhóm đang phát triển một ứng dụng giúp học từ vựng hiệu quả.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_18',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'erforschen',
    wordType: StudyWordType.verb,
    grammarForm: 'erforscht · hat erforscht',
    phonetic: '/ɛɐ̯ˈfɔʁʃn̩/',
    meanings: ['Khảo cứu kỹ lưỡng', 'Thám hiểm nghiên cứu'],
    explanation:
        'Thuộc chuẩn B2. Tiền tố "er-" không tách, luôn đi trực tiếp với tân ngữ Akkusativ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Meeresbiologen erforschen die Tiefsee mit modernen Robotern.',
        translation: 'Các nhà sinh vật biển nghiên cứu đáy đại dương bằng robot hiện đại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_19',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'nachweisen',
    wordType: StudyWordType.verb,
    grammarForm: 'weist nach · hat nachgewiesen',
    phonetic: '/ˈnaːxˌvaɪ̯zn̩/',
    meanings: ['Chứng minh rõ ràng (bằng số liệu/giấy tờ)'],
    explanation:
        'Thuộc chuẩn B2. Động từ tách, danh từ là "der Nachweis" (giấy chứng nhận/bằng chứng, VD: Sprachnachweis).',
    examples: [
      StudyExampleSentence(
        sentence: 'Für die Einschreibung muss man Sprachkenntnisse auf B2-Niveau nachweisen.',
        translation: 'Để nhập học phải chứng minh trình độ ngoại ngữ ở mức B2.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_20',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'anwenden',
    wordType: StudyWordType.verb,
    grammarForm: 'wendet an · hat angewendet/angewandt',
    phonetic: '/ˈanˌvɛndn̩/',
    meanings: ['Áp dụng vào thực tiễn', 'Ứng dụng'],
    explanation:
        'Thuộc chuẩn B2. Động từ tách đi cùng "auf + Akkusativ" hoặc trực tiếp Akkusativ ("Gelerntes sofort anwenden").',
    examples: [
      StudyExampleSentence(
        sentence: 'Neue Wörter merkt man sich am besten, wenn man sie aktiv anwendet.',
        translation: 'Từ mới nhớ lâu nhất khi ta chủ động áp dụng chúng vào thực tế.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_21',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'optimieren',
    wordType: StudyWordType.verb,
    grammarForm: 'optimiert · hat optimiert',
    phonetic: '/ɔptiˈmiːʁən/',
    meanings: ['Tối ưu hóa', 'Cải tiến đạt mức tốt nhất'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ieren" không thêm "ge-" ở Perfekt.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir möchten unseren Arbeitsablauf Schritt für Schritt optimieren.',
        translation: 'Chúng tôi muốn từng bước tối ưu hóa quy trình làm việc của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_22',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'automatisieren',
    wordType: StudyWordType.verb,
    grammarForm: 'automatisiert · hat automatisiert',
    phonetic: '/aʊ̯tomatiˈziːʁən/',
    meanings: ['Tự động hóa'],
    explanation:
        'Thuộc chuẩn B2. Từ khóa chủ chốt về công nghiệp 4.0 và AI tại Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Routineaufgaben lassen sich heute leicht automatisieren.',
        translation: 'Các tác vụ lặp đi lặp lại ngày nay rất dễ tự động hóa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_23',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'innovativ',
    wordType: StudyWordType.adjective,
    grammarForm: 'innovativer · am innovativsten',
    phonetic: '/ɪnovaˈtiːf/',
    meanings: ['Đổi mới sáng tạo', 'Đột phá'],
    explanation:
        'Thuộc chuẩn B2. Tính từ chuẩn quốc tế, danh từ là "die Innovation".',
    examples: [
      StudyExampleSentence(
        sentence: 'Das junge Start-up überzeugt mit einer innovativen Lösung.',
        translation: 'Công ty khởi nghiệp trẻ thuyết phục bằng một giải pháp đầy sáng tạo.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_sci_24',
    topicId: 'b2_science_innovation',
    cefrLevel: GermanCefrLevel.b2,
    word: 'komplex',
    wordType: StudyWordType.adjective,
    grammarForm: 'komplexer · am komplexesten',
    phonetic: '/kɔmˈplɛks/',
    meanings: ['Phức tạp', 'Đa chiều'],
    explanation:
        'Thuộc chuẩn B2. Sắc thái học thuật chuẩn hơn "kompliziert" (rắc rối).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Klimaschutz ist ein äußerst komplexes Thema.',
        translation: 'Bảo vệ khí hậu là một chủ đề hết sức phức tạp.',
      ),
    ],
  ),

  // ===========================================================================
  // B2 — QUẢN TRỊ, KHỞI NGHIỆP & ĐÀM PHÁN B2 (b2_business_leadership) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b2_biz_01',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Unternehmen',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Unternehmen',
    phonetic: '/ʊntɐˈneːmən/',
    meanings: ['Doanh nghiệp', 'Tập đoàn / Công ty'],
    explanation:
        'Thuộc chuẩn B2. Trang trọng và phổ biến hơn "die Firma" trong báo chí kinh tế. Mang giống trung (das).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Unternehmen beschäftigt über fünfhundert Mitarbeiter.',
        translation: 'Doanh nghiệp này sử dụng hơn năm trăm nhân viên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_02',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Strategie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Strategien',
    phonetic: '/ʃtʁateˈɡiː/',
    meanings: ['Chiến lược'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ie" giống cái (die). Cụm: "eine Strategie entwickeln / verfolgen" (xây dựng / theo đuổi chiến lược).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ohne klare Strategie verliert man leicht das Ziel aus den Augen.',
        translation: 'Không có chiến lược rõ ràng người ta rất dễ lạc mất mục tiêu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_03',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Konkurrenz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/kɔŋkuˈʁɛnts/',
    meanings: ['Đối thủ cạnh tranh', 'Sự cạnh tranh'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-enz" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Starke Konkurrenz motiviert viele Firmen zu besseren Produkten.',
        translation: 'Sự cạnh tranh gay gắt thúc đẩy nhiều công ty tạo ra sản phẩm tốt hơn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_04',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Wettbewerb',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wettbewerbe',
    phonetic: '/ˈvɛtbəˌvɛʁp/',
    meanings: ['Cuộc thi đấu', 'Sự cạnh tranh thị trường'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống đực (der). Dùng cho cả cuộc thi học thuật/thể thao lẫn cạnh tranh thương mại.',
    examples: [
      StudyExampleSentence(
        sentence: 'Unser Team hat den ersten Preis im Innovationswettbewerb gewonnen.',
        translation: 'Đội chúng tôi đã giành giải nhất cuộc thi đổi mới sáng tạo.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_05',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Effizienz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɛfiˈtsjɛnts/',
    meanings: ['Tính hiệu quả', 'Hiệu suất'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-enz" giống cái (die). Tính từ là "effizient".',
    examples: [
      StudyExampleSentence(
        sentence: 'Klare Prioritäten steigern die Effizienz im Arbeitsalltag enorm.',
        translation: 'Thứ tự ưu tiên rõ ràng nâng cao vượt trội hiệu suất làm việc hằng ngày.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_06',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Produktivität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/pʁodʊktiviˈtɛːt/',
    meanings: ['Năng suất lao động'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-tät" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Regelmäßige Pausen erhalten die Produktivität über den ganzen Tag.',
        translation: 'Nghỉ giải lao đều đặn giúp duy trì năng suất suốt cả ngày.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_07',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Herausforderung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Herausforderungen',
    phonetic: '/hɛˈʁaʊ̯sˌfɔʁdəʁʊŋ/',
    meanings: ['Thách thức', 'Thử thách lớn'],
    explanation:
        'Thuộc chuẩn B2. Từ ghi điểm cực mạnh ở B2 (thay cho "Problem" mang nghĩa tiêu cực): "eine Herausforderung meistern / annehmen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Jede neue Herausforderung ist zugleich eine Chance zum Wachsen.',
        translation: 'Mỗi thách thức mới đồng thời là một cơ hội để trưởng thành.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_08',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Risiko',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Risiken',
    phonetic: '/ˈʁiːziko/',
    meanings: ['Rủi ro', 'Nguy cơ'],
    explanation:
        'Thuộc chuẩn B2. Giống trung (das), số nhiều bất quy tắc "die Risiken". Cụm: "ein Risiko eingehen" (chấp nhận mạo hiểm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Vor einer großen Investition muss man alle Risiken genau abwägen.',
        translation: 'Trước một khoản đầu tư lớn cần cân nhắc kỹ mọi rủi ro.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_09',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Maßnahme',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Maßnahmen',
    phonetic: '/ˈmaːsnaːmə/',
    meanings: ['Biện pháp', 'Phương án hành động cụ thể'],
    explanation:
        'Thuộc chuẩn B2. Cụm cố định cực hay gặp trong đề B2/C1: "Maßnahmen ergreifen" (áp dụng / triển khai biện pháp).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Stadt ergreift wirksame Maßnahmen für sauberere Luft.',
        translation: 'Thành phố đang triển khai các biện pháp hiệu quả cho không khí sạch hơn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_10',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Voraussetzung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Voraussetzungen',
    phonetic: '/foˈʁaʊ̯sˌzɛtsʊŋ/',
    meanings: ['Điều kiện tiên quyết', 'Yêu cầu đầu vào'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" giống cái (die). Hay thấy trong tin tuyển dụng và điều kiện nhập học Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Gute Teamfähigkeit ist eine wichtige Voraussetzung für diese Stelle.',
        translation: 'Khả năng làm việc nhóm tốt là điều kiện quan trọng cho vị trí này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_11',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Zusammenarbeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/tsuˈzamənˌʔaʁbaɪ̯t/',
    meanings: ['Sự hợp tác', 'Phối hợp công việc'],
    explanation:
        'Thuộc chuẩn B2. Ghép với "die Arbeit" → giống cái (die). Cụm kết email chuyên nghiệp: "Vielen Dank für die gute Zusammenarbeit!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir freuen uns auf eine langfristige Zusammenarbeit mit Ihnen.',
        translation: 'Chúng tôi mong đợi một sự hợp tác lâu dài cùng quý đối tác.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_12',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Verhandlung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Verhandlungen',
    phonetic: '/fɛɐ̯ˈhandlʊŋ/',
    meanings: ['Cuộc đàm phán', 'Phiên xét xử'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" giống cái (die). Cụm: "Verhandlungen führen" (tiến hành đàm phán).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach langen Verhandlungen haben beide Seiten den Vertrag unterzeichnet.',
        translation: 'Sau những cuộc đàm phán dài, hai bên đã ký kết hợp đồng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_13',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Umsatz',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Umsätze',
    phonetic: '/ˈʊmzats/',
    meanings: ['Doanh thu'],
    explanation:
        'Thuộc chuẩn B2. Phân biệt rõ: "der Umsatz" (tổng doanh thu trước chi phí) khác với "der Gewinn" (lợi nhuận ròng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch den Online-Shop konnte der Umsatz verdoppelt werden.',
        translation: 'Nhờ cửa hàng trực tuyến mà doanh thu đã tăng gấp đôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_14',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Branche',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Branchen',
    phonetic: '/ˈbʁɑ̃ːʃə/',
    meanings: ['Ngành công nghiệp / Lĩnh vực kinh doanh'],
    explanation:
        'Thuộc chuẩn B2. Từ mượn tiếng Pháp, giống cái (die): die IT-Branche, die Automobilbranche, die Gesundheitsbranche.',
    examples: [
      StudyExampleSentence(
        sentence: 'In dieser Branche herrscht derzeit ein großer Fachkräftemangel.',
        translation: 'Trong ngành này hiện đang thiếu hụt nghiêm trọng nhân lực có tay nghề.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_15',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'leiten',
    wordType: StudyWordType.verb,
    grammarForm: 'leitet · hat geleitet',
    phonetic: '/ˈlaɪ̯tn̩/',
    meanings: ['Lãnh đạo', 'Điều hành (nhóm, dự án, công ty)'],
    explanation:
        'Thuộc chuẩn B2. Người quản lý bộ phận gọi là "der Abteilungsleiter / der Projektleiter".',
    examples: [
      StudyExampleSentence(
        sentence: 'Seit zwei Jahren leitet sie ein internationales Entwicklungsteam.',
        translation: 'Hai năm nay cô ấy điều hành một nhóm phát triển quốc tế.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_16',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'gründen',
    wordType: StudyWordType.verb,
    grammarForm: 'gründet · hat gegründet',
    phonetic: '/ˈɡʁʏndn̩/',
    meanings: ['Thành lập (công ty, tổ chức)', 'Lập gia đình'],
    explanation:
        'Thuộc chuẩn B2. Cụm phổ biến: "ein Unternehmen / ein Start-up gründen" (khởi nghiệp lập công ty), "eine Familie gründen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach dem Studium gründeten zwei Freunde ihr eigenes Start-up.',
        translation: 'Sau khi ra trường, hai người bạn đã sáng lập công ty khởi nghiệp riêng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_17',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'umsetzen',
    wordType: StudyWordType.verb,
    grammarForm: 'setzt um · hat umgesetzt',
    phonetic: '/ˈʊmˌzɛtsn̩/',
    meanings: ['Triển khai thực hiện (ý tưởng, kế hoạch)'],
    explanation:
        'Thuộc chuẩn B2. Động từ tách cực kỳ chuyên nghiệp ("eine Idee in die Praxis umsetzen").',
    examples: [
      StudyExampleSentence(
        sentence: 'Gute Ideen sind erst wertvoll, wenn man sie konsequent umsetzt.',
        translation: 'Ý tưởng hay chỉ thật sự giá trị khi ta kiên trì triển khai chúng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_18',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'koordinieren',
    wordType: StudyWordType.verb,
    grammarForm: 'koordiniert · hat koordiniert',
    phonetic: '/koʔɔʁdiˈniːʁən/',
    meanings: ['Điều phối', 'Phối hợp nhịp nhàng'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ieren" không thêm "ge-" ở Perfekt.',
    examples: [
      StudyExampleSentence(
        sentence: 'Er koordiniert die Termine zwischen allen Projektpartnern.',
        translation: 'Anh ấy điều phối lịch trình giữa tất cả các đối tác dự án.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_19',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'delegieren',
    wordType: StudyWordType.verb,
    grammarForm: 'delegiert · hat delegiert',
    phonetic: '/deleˈɡiːʁən/',
    meanings: ['Ủy quyền', 'Phân công giao việc'],
    explanation:
        'Thuộc chuẩn B2. Kỹ năng cốt lõi của nhà quản lý: "Aufgaben sinnvoll delegieren".',
    examples: [
      StudyExampleSentence(
        sentence: 'Eine gute Führungskraft weiß, wann sie Aufgaben delegieren sollte.',
        translation: 'Một nhà lãnh đạo giỏi biết khi nào nên phân công giao việc.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_20',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'scheitern',
    wordType: StudyWordType.verb,
    grammarForm: 'scheitert · ist gescheitert',
    phonetic: '/ˈʃaɪ̯tɐn/',
    meanings: ['Thất bại', 'Đổ vỡ (kế hoạch, dự án)'],
    explanation:
        'Thuộc chuẩn B2. Lưu ý: Perfekt chia với "sein" (ist gescheitert)! Đi với giới từ "an + Dativ" (thất bại vì nguyên nhân gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Viele Projekte scheitern an mangelnder Kommunikation.',
        translation: 'Nhiều dự án thất bại vì thiếu sự giao tiếp trao đổi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_21',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'kalkulieren',
    wordType: StudyWordType.verb,
    grammarForm: 'kalkuliert · hat kalkuliert',
    phonetic: '/kalkuˈliːʁən/',
    meanings: ['Tính toán chi phí / Dự trù ngân sách'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ieren" không thêm "ge-".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir müssen das Budget für das nächste Quartal genau kalkulieren.',
        translation: 'Chúng ta cần tính toán chính xác ngân sách cho quý tới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_22',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'fördern',
    wordType: StudyWordType.verb,
    grammarForm: 'fördert · hat gefördert',
    phonetic: '/ˈfœʁdɐn/',
    meanings: ['Khuyến khích', 'Tài trợ / Thúc đẩy phát triển'],
    explanation:
        'Thuộc chuẩn B2. Phân biệt rõ: "fördern" (có Umlaut ö) = thúc đẩy/hỗ trợ; còn "fordern" (không Umlaut) = đòi hỏi/yêu cầu!',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Staat fördert junge Talente mit verschiedenen Stipendien.',
        translation: 'Nhà nước hỗ trợ các tài năng trẻ bằng nhiều chương trình học bổng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_23',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'strategisch',
    wordType: StudyWordType.adjective,
    phonetic: '/ʃtʁaˈteːɡɪʃ/',
    meanings: ['Mang tính chiến lược'],
    explanation:
        'Thuộc chuẩn B2. Hay đi cùng "Entscheidung", "Planung", "Partner".',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese Kooperation ist für beide Unternehmen strategisch bedeutsam.',
        translation: 'Sự hợp tác này có ý nghĩa chiến lược đối với cả hai doanh nghiệp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_biz_24',
    topicId: 'b2_business_leadership',
    cefrLevel: GermanCefrLevel.b2,
    word: 'wettbewerbsfähig',
    wordType: StudyWordType.adjective,
    grammarForm: 'wettbewerbsfähiger · am wettbewerbsfähigsten',
    phonetic: '/ˈvɛtbəvɛʁpsˌfɛːɪç/',
    meanings: ['Có năng lực cạnh tranh'],
    explanation:
        'Thuộc chuẩn B2. Hậu tố "-fähig" nghĩa là "có khả năng..." (teamfähig, leistungsfähig, wettbewerbsfähig).',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch Digitalisierung bleiben mittelständische Betriebe wettbewerbsfähig.',
        translation: 'Nhờ số hóa, các doanh nghiệp vừa và nhỏ duy trì được sức cạnh tranh.',
      ),
    ],
  ),

  // ===========================================================================
  // B2 — TÂM LÝ, ĐẠO ĐỨC & ĐỜI SỐNG HIỆN ĐẠI (b2_psychology_society) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b2_psy_01',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Bewusstsein',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/bəˈvʊstzaɪ̯n/',
    meanings: ['Ý thức', 'Nhận thức tỉnh táo'],
    explanation:
        'Thuộc chuẩn B2. Ghép với "das Sein" → giống trung (das). Ví dụ: "das Umweltbewusstsein" (ý thức bảo vệ môi trường).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Bewusstsein für mentale Gesundheit wächst stetig.',
        translation: 'Nhận thức về sức khỏe tinh thần đang ngày càng tăng lên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_02',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Wahrnehmung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wahrnehmungen',
    phonetic: '/ˈvaːɐ̯neːmʊŋ/',
    meanings: ['Sự cảm nhận / Tri giác', 'Góc nhìn tiếp nhận'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" giống cái (die). Động từ tách tương ứng là "wahrnehmen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Unsere eigene Wahrnehmung ist nicht immer völlig objektiv.',
        translation: 'Cảm nhận của bản thân chúng ta không phải lúc nào cũng hoàn toàn khách quan.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_03',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Motivation',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Motivationen',
    phonetic: '/motivaˈtsjoːn/',
    meanings: ['Động lực'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-tion" luôn giống cái (die). "Das Motivationsschreiben" là thư bày tỏ động lực khi xin học bổng/du học Đức!',
    examples: [
      StudyExampleSentence(
        sentence: 'Kleine tägliche Erfolge halten die Motivation langfristig hoch.',
        translation: 'Những thành công nhỏ mỗi ngày giữ động lực luôn cao về lâu dài.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_04',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Gewohnheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gewohnheiten',
    phonetic: '/ɡəˈvoːnhaɪ̯t/',
    meanings: ['Thói quen'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-heit" luôn giống cái (die). Cụm: "eine gute Gewohnheit entwickeln" (xây dựng thói quen tốt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Alte Gewohnheiten zu ändern erfordert Disziplin und Zeit.',
        translation: 'Thay đổi những thói quen cũ đòi hỏi sự kỷ luật và thời gian.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_05',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Konzentration',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/kɔntsɛntʁaˈtsjoːn/',
    meanings: ['Sự tập trung'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-tion" giống cái (die). Động từ phản thân: "sich konzentrieren auf + Akkusativ".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ohne ständige Benachrichtigungen bleibt die Konzentration deutlich stabiler.',
        translation: 'Không có thông báo làm phiền liên tục, sự tập trung ổn định hơn hẳn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_06',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Selbstvertrauen',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈzɛlpstfɛɐ̯ˌtʁaʊ̯ən/',
    meanings: ['Sự tự tin vào bản thân'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống trung (das). Tính từ tương ứng: "selbstbewusst" (tự tin).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wer regelmäßig übt, gewinnt beim Sprechen schnell an Selbstvertrauen.',
        translation: 'Ai luyện tập đều đặn sẽ nhanh chóng có thêm sự tự tin khi nói.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_07',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Einsamkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈaɪ̯nzaːmkaɪ̯t/',
    meanings: ['Sự cô đơn'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-keit" luôn giống cái (die). Tính từ là "einsam".',
    examples: [
      StudyExampleSentence(
        sentence: 'Echte Freundschaften sind der beste Schutz gegen Einsamkeit.',
        translation: 'Những tình bạn chân thành là liều thuốc tốt nhất chống lại sự cô đơn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_08',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Vorurteil',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Vorurteile',
    phonetic: '/ˈfoːɐ̯ʔʊʁtaɪ̯l/',
    meanings: ['Định kiến', 'Thành kiến'],
    explanation:
        'Thuộc chuẩn B2. Ghép từ "vor" + "das Urteil" (phán xét trước khi biết rõ) → giống trung (das). Cụm: "Vorurteile abbauen" (xóa bỏ định kiến).',
    examples: [
      StudyExampleSentence(
        sentence: 'Persönliche Begegnungen helfen dabei, Vorurteile abzubauen.',
        translation: 'Những cuộc gặp gỡ trực tiếp giúp xóa bỏ các định kiến.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_09',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Konflikt',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Konflikte',
    phonetic: '/kɔnˈflɪkt/',
    meanings: ['Xung đột', 'Mâu thuẫn'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống đực (der). Cụm: "einen Konflikt friedlich lösen" (giải quyết mâu thuẫn hòa bình).',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch offene Gespräche lassen sich viele Konflikte frühzeitig lösen.',
        translation: 'Nhờ trò chuyện cởi mở mà nhiều mâu thuẫn có thể giải quyết sớm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_10',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Toleranz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/toleˈʁants/',
    meanings: ['Sự khoan dung', 'Lòng bao dung tôn trọng khác biệt'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-anz" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Respekt und Toleranz sind unverzichtbar für ein friedliches Miteinander.',
        translation: 'Sự tôn trọng và khoan dung là không thể thiếu để chung sống hòa bình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_11',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Gerechtigkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɡəˈʁɛçtɪçkaɪ̯t/',
    meanings: ['Công bằng', 'Công lý'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-keit" luôn giống cái (die). Cụm: "soziale Gerechtigkeit" (công bằng xã hội).',
    examples: [
      StudyExampleSentence(
        sentence: 'Alle Menschen wünschen sich faire Chancen und Gerechtigkeit.',
        translation: 'Mọi người đều mong muốn những cơ hội công bằng và công lý.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_12',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Vielfalt',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈfiːlfalt/',
    meanings: ['Sự đa dạng', 'Phong phú'],
    explanation:
        'Thuộc chuẩn B2. Cụm rất phổ biến: "kulturelle Vielfalt" (đa dạng văn hóa), "Artenvielfalt" (đa dạng sinh học).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die kulturelle Vielfalt macht Großstädte besonders lebendig.',
        translation: 'Sự đa dạng văn hóa khiến các thành phố lớn đặc biệt sống động.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_13',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Solidarität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/zolidaʁiˈtɛːt/',
    meanings: ['Tình đoàn kết', 'Sự tương trợ cộng đồng'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-tät" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'In schwierigen Zeiten zeigt sich wahre Solidarität.',
        translation: 'Trong thời khắc khó khăn, tình đoàn kết thật sự mới bộc lộ rõ nhất.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_14',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Generation',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Generationen',
    phonetic: '/ɡeneʁaˈtsjoːn/',
    meanings: ['Thế hệ'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-tion" giống cái (die). Chủ đề B2 kinh điển: "Zusammenleben der Generationen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Jüngere und ältere Generationen können viel voneinander lernen.',
        translation: 'Các thế hệ trẻ và lớn tuổi có thể học hỏi rất nhiều từ nhau.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_15',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'reflektieren',
    wordType: StudyWordType.verb,
    grammarForm: 'reflektiert · hat reflektiert',
    phonetic: '/ʁeflɛkˈtiːʁən/',
    meanings: ['Suy ngẫm tự nhìn lại', 'Phản chiếu'],
    explanation:
        'Thuộc chuẩn B2. Dùng rất đẹp trong việc viết nhật ký tự chiêm nghiệm ("den eigenen Tag reflektieren").',
    examples: [
      StudyExampleSentence(
        sentence: 'Abends nehme ich mir fünf Minuten, um meinen Tag zu reflektieren.',
        translation: 'Buổi tối tôi dành năm phút để suy ngẫm lại ngày hôm nay của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_16',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'beeinflussen',
    wordType: StudyWordType.verb,
    grammarForm: 'beeinflusst · hat beeinflusst',
    phonetic: '/bəˈʔaɪ̯nflʊsn̩/',
    meanings: ['Ảnh hưởng đến', 'Tác động tới'],
    explanation:
        'Thuộc chuẩn B2. Tiền tố "be-" không tách (hat beeinflusst), đi trực tiếp với tân ngữ Akkusativ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Unser Umfeld beeinflusst unsere Stimmung stärker, als wir denken.',
        translation: 'Môi trường xung quanh tác động đến tâm trạng ta mạnh hơn ta tưởng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_17',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'bewältigen',
    wordType: StudyWordType.verb,
    grammarForm: 'bewältigt · hat bewältigt',
    phonetic: '/bəˈvɛltɪɡn̩/',
    meanings: ['Vượt qua (khó khăn, stress, khủng hoảng)'],
    explanation:
        'Thuộc chuẩn B2. Tiền tố "be-" không tách. Cụm đắt giá: "Stress bewältigen", "eine Krise bewältigen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mit Ruhe und Struktur lässt sich auch hoher Druck bewältigen.',
        translation: 'Với sự bình tĩnh và trật tự, ngay cả áp lực lớn cũng có thể vượt qua.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_18',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'respektieren',
    wordType: StudyWordType.verb,
    grammarForm: 'respektiert · hat respektiert',
    phonetic: '/ʁɛspɛkˈtiːʁən/',
    meanings: ['Tôn trọng'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ieren" không thêm "ge-".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir sollten unterschiedliche Meinungen stets respektieren.',
        translation: 'Chúng ta nên luôn tôn trọng những quan điểm khác biệt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_19',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'ausgrenzen',
    wordType: StudyWordType.verb,
    grammarForm: 'grenzt aus · hat ausgegrenzt',
    phonetic: '/ˈaʊ̯sˌɡʁɛntsn̩/',
    meanings: ['Cô lập', 'Loại trừ ai ra khỏi cộng đồng'],
    explanation:
        'Thuộc chuẩn B2. Động từ tách, trái nghĩa với "integrieren / einbeziehen" (hòa nhập / gắn kết).',
    examples: [
      StudyExampleSentence(
        sentence: 'Niemand darf wegen seiner Herkunft ausgegrenzt werden.',
        translation: 'Không ai được phép bị cô lập vì nguồn gốc xuất thân của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_20',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'prägen',
    wordType: StudyWordType.verb,
    grammarForm: 'prägt · hat geprägt',
    phonetic: '/ˈpʁɛːɡn̩/',
    meanings: ['Định hình sâu sắc', 'In dấu ấn lên (tính cách, văn hóa)'],
    explanation:
        'Thuộc chuẩn B2. Động từ tinh tế cực ăn điểm khi viết văn B2/C1.',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Auslandsjahr hat meine Persönlichkeit nachhaltig geprägt.',
        translation: 'Năm sống ở nước ngoài đã định hình sâu sắc tính cách của tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_21',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'empathisch',
    wordType: StudyWordType.adjective,
    grammarForm: 'empathischer · am empathischsten',
    phonetic: '/ɛmˈpaːtɪʃ/',
    meanings: ['Giàu lòng thấu cảm', 'Biết đặt mình vào vị trí người khác'],
    explanation:
        'Thuộc chuẩn B2. Danh từ tương ứng là "die Empathie" (sự thấu cảm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Empathische Zuhörer schaffen sofort eine vertrauensvolle Atmosphäre.',
        translation: 'Những người biết lắng nghe thấu cảm tạo ngay bầu không khí tin cậy.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_22',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'belastbar',
    wordType: StudyWordType.adjective,
    grammarForm: 'belastbarer · am belastbarsten',
    phonetic: '/bəˈlastbaːɐ̯/',
    meanings: ['Chịu được áp lực cao', 'Bền bỉ'],
    explanation:
        'Thuộc chuẩn B2. Từ khóa rất phổ biến trong hồ sơ xin việc tiếng Đức!',
    examples: [
      StudyExampleSentence(
        sentence: 'Auch in stressigen Projektphasen bleibt sie ruhig und belastbar.',
        translation: 'Ngay cả trong những giai đoạn dự án căng thẳng cô ấy vẫn bình tĩnh và chịu áp lực tốt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_23',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'vielfältig',
    wordType: StudyWordType.adjective,
    grammarForm: 'vielfältiger · am vielfältigsten',
    phonetic: '/ˈfiːlfɛltɪç/',
    meanings: ['Đa dạng', 'Nhiều màu sắc / Phong phú'],
    explanation:
        'Thuộc chuẩn B2. Tính từ của "die Vielfalt".',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Kursangebot an der Volkshochschule ist sehr vielfältig.',
        translation: 'Danh mục khóa học tại trung tâm giáo dục cộng đồng rất phong phú.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_psy_24',
    topicId: 'b2_psychology_society',
    cefrLevel: GermanCefrLevel.b2,
    word: 'bewusst',
    wordType: StudyWordType.adjective,
    grammarForm: 'bewusster · am bewusstesten',
    phonetic: '/bəˈvʊst/',
    meanings: ['Có ý thức / Chủ động', 'Tỉnh táo nhận ra'],
    explanation:
        'Thuộc chuẩn B2. Rất hay dùng làm trạng từ: "bewusst leben" (sống tỉnh thức), "bewusst entscheiden" (quyết định có chủ đích).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich entscheide mich bewusst für weniger Bildschirmzeit am Abend.',
        translation: 'Tôi chủ động chọn giảm thời gian nhìn màn hình vào buổi tối.',
      ),
    ],
  ),

  // ===========================================================================
  // B2 — TOÀN CẦU HÓA, CHÍNH SÁCH & SINH THÁI B2 (b2_environment_global) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b2_env_01',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Globalisierung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɡlobaliˈziːʁʊŋ/',
    meanings: ['Sự toàn cầu hóa'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" giống cái (die). Chủ đề tủ của đề thi viết luận Goethe B2.',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Globalisierung erleichtert den internationalen Austausch enorm.',
        translation: 'Toàn cầu hóa giúp việc giao lưu quốc tế dễ dàng hơn rất nhiều.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_02',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Nachhaltigkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈnaːxhaltɪçkaɪ̯t/',
    meanings: ['Tính bền vững'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-keit" luôn giống cái (die). Danh từ của "nachhaltig".',
    examples: [
      StudyExampleSentence(
        sentence: 'Nachhaltigkeit spielt heute in fast jeder Branche eine zentrale Rolle.',
        translation: 'Tính bền vững ngày nay đóng vai trò trung tâm ở hầu hết mọi ngành.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_03',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Rohstoff',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Rohstoffe',
    phonetic: '/ˈʁoːʃtɔf/',
    meanings: ['Nguyên liệu thô', 'Tài nguyên tự nhiên'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống đực (der). Cụm: "knappe Rohstoffe" (tài nguyên khan hiếm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir müssen sparsamer mit natürlichen Rohstoffen umgehen.',
        translation: 'Chúng ta phải sử dụng tiết kiệm hơn các nguồn tài nguyên thiên nhiên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_04',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Emission',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Emissionen',
    phonetic: '/emiˈsjoːn/',
    meanings: ['Khí thải', 'Sự phát thải'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-sion" giống cái (die). Phổ biến: "CO2-Emissionen senken" (giảm phát thải CO2).',
    examples: [
      StudyExampleSentence(
        sentence: 'Öffentliche Verkehrsmittel helfen, Emissionen drastisch zu reduzieren.',
        translation: 'Giao thông công cộng giúp cắt giảm mạnh lượng khí thải.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_05',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Verschmutzung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Verschmutzungen',
    phonetic: '/fɛɐ̯ˈʃmʊtsʊŋ/',
    meanings: ['Sự ô nhiễm'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ung" giống cái (die): die Luftverschmutzung (ô nhiễm không khí), die Umweltverschmutzung (ô nhiễm môi trường).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Verschmutzung der Meere durch Plastik ist ein ernstes Problem.',
        translation: 'Tình trạng ô nhiễm đại dương do rác nhựa là một vấn đề nghiêm trọng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_06',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Verbrauch',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/fɛɐ̯ˈbʁaʊ̯x/',
    meanings: ['Mức tiêu thụ (điện, nước, nhiên liệu)'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống đực (der). Người tiêu dùng là "der Verbraucher".',
    examples: [
      StudyExampleSentence(
        sentence: 'LED-Lampen senken den Stromverbrauch im Haushalt erheblich.',
        translation: 'Đèn LED giảm đáng kể mức tiêu thụ điện trong gia đình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_07',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Ökosystem',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ökosysteme',
    phonetic: '/ˈøːkozʏsˌteːm/',
    meanings: ['Hệ sinh thái'],
    explanation:
        'Thuộc chuẩn B2. Ghép với "das System" → giống trung (das).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wälder sind ein unersetzliches Ökosystem für das Weltklima.',
        translation: 'Các khu rừng là hệ sinh thái không thể thay thế đối với khí hậu toàn cầu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_08',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Biodiversität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/biodivɛʁziˈtɛːt/',
    meanings: ['Đa dạng sinh học'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-tät" luôn giống cái (die). Từ thuần Đức đồng nghĩa là "die Artenvielfalt".',
    examples: [
      StudyExampleSentence(
        sentence: 'Nationalparks leisten einen wichtigen Beitrag zum Erhalt der Biodiversität.',
        translation: 'Các vườn quốc gia đóng góp quan trọng vào việc gìn giữ đa dạng sinh học.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_09',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Politik',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/poliˈtiːk/',
    meanings: ['Chính trị', 'Chính sách công'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ik" giống cái (die). Chính trị gia là "der Politiker / die Politikerin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Immer mehr junge Menschen interessieren sich aktiv für Politik.',
        translation: 'Ngày càng nhiều người trẻ chủ động quan tâm đến chính trị và chính sách.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_10',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Demokratie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Demokratien',
    phonetic: '/demokʁaˈtiː/',
    meanings: ['Nền dân chủ'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ie" giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Eine lebendige Demokratie lebt von der Beteiligung ihrer Bürger.',
        translation: 'Một nền dân chủ sống động phát triển nhờ sự tham gia của người dân.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_11',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Wahl',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wahlen',
    phonetic: '/vaːl/',
    meanings: ['Cuộc bầu cử', 'Sự lựa chọn'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống cái (die). Cụm: "zur Wahl gehen" (đi bỏ phiếu), "keine andere Wahl haben" (không còn lựa chọn nào khác).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei dieser Frage hast du die freie Wahl.',
        translation: 'Với câu hỏi này bạn có toàn quyền tự do lựa chọn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_12',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Reform',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Reformen',
    phonetic: '/ʁeˈfɔʁm/',
    meanings: ['Cuộc cải cách', 'Đổi mới thể chế'],
    explanation:
        'Thuộc chuẩn B2. Phổ biến trong báo chí Đức: "die Bildungsreform" (cải cách giáo dục), "die Gesundheitsreform".',
    examples: [
      StudyExampleSentence(
        sentence: 'Experten fordern eine umfassende Reform des Bildungssystems.',
        translation: 'Các chuyên gia kêu gọi một cuộc cải cách toàn diện hệ thống giáo dục.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_13',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Krise',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Krisen',
    phonetic: '/ˈkʁiːzə/',
    meanings: ['Cuộc khủng hoảng'],
    explanation:
        'Thuộc chuẩn B2. Danh từ giống cái (die): die Wirtschaftskrise, die Energiekrise, die Klimakrise.',
    examples: [
      StudyExampleSentence(
        sentence: 'Internationale Krisen lassen sich nur gemeinsam überwinden.',
        translation: 'Các cuộc khủng hoảng quốc tế chỉ có thể vượt qua khi cùng hợp sức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_14',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'Migration',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/miɡʁaˈtsjoːn/',
    meanings: ['Sự di cư / Di chuyển dân cư quốc tế'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-tion" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Migration gehört seit Jahrhunderten zur Menschheitsgeschichte.',
        translation: 'Sự di cư đã là một phần của lịch sử nhân loại hàng thế kỷ nay.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_15',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'verursachen',
    wordType: StudyWordType.verb,
    grammarForm: 'verursacht · hat verursacht',
    phonetic: '/fɛɐ̯ˈʔuːɐ̯zaxn̩/',
    meanings: ['Gây ra (nguyên nhân dẫn đến hậu quả)'],
    explanation:
        'Thuộc chuẩn B2. Tiền tố "ver-" không tách (hat verursacht). Danh từ gốc là "die Ursache" (nguyên nhân).',
    examples: [
      StudyExampleSentence(
        sentence: 'Hoher Autoverkehr verursacht Lärm und Luftverschmutzung.',
        translation: 'Mật độ ô tô dày đặc gây ra tiếng ồn và ô nhiễm không khí.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_16',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'reduzieren',
    wordType: StudyWordType.verb,
    grammarForm: 'reduziert · hat reduziert',
    phonetic: '/ʁeduˈtsiːʁən/',
    meanings: ['Cắt giảm', 'Giảm thiểu'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ieren" không thêm "ge-". Đi với "auf + Akkusativ" (giảm xuống mức nào).',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch Mehrwegverpackungen lässt sich viel Müll reduzieren.',
        translation: 'Nhờ bao bì tái sử dụng mà lượng rác thải giảm đi rất nhiều.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_17',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'verbrauchen',
    wordType: StudyWordType.verb,
    grammarForm: 'verbraucht · hat verbraucht',
    phonetic: '/fɛɐ̯ˈbʁaʊ̯xn̩/',
    meanings: ['Tiêu thụ hết (năng lượng, nước, tài nguyên)'],
    explanation:
        'Thuộc chuẩn B2. Phân biệt với "brauchen" (cần): "verbrauchen" là dùng hết, tiêu hao đi.',
    examples: [
      StudyExampleSentence(
        sentence: 'Moderne Elektroautos verbrauchen deutlich weniger Energie.',
        translation: 'Ô tô điện hiện đại tiêu thụ ít năng lượng hơn hẳn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_18',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'verbieten',
    wordType: StudyWordType.verb,
    grammarForm: 'verbietet · hat verboten',
    phonetic: '/fɛɐ̯ˈbiːtn̩/',
    meanings: ['Cấm đoán', 'Nghiêm cấm'],
    explanation:
        'Thuộc chuẩn B2. Perfekt bất quy tắc "hat verboten". Trái nghĩa là "erlauben" (cho phép).',
    examples: [
      StudyExampleSentence(
        sentence: 'In vielen europäischen Städten wurden Einwegplastiktüten verboten.',
        translation: 'Tại nhiều thành phố châu Âu, túi ni-lông dùng một lần đã bị cấm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_19',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'regulieren',
    wordType: StudyWordType.verb,
    grammarForm: 'reguliert · hat reguliert',
    phonetic: '/ʁeɡuˈliːʁən/',
    meanings: ['Điều tiết', 'Quản lý bằng quy định'],
    explanation:
        'Thuộc chuẩn B2. Đuôi "-ieren" không thêm "ge-".',
    examples: [
      StudyExampleSentence(
        sentence: 'Klare Gesetze regulieren den Einsatz neuer KI-Systeme.',
        translation: 'Các đạo luật rõ ràng điều tiết việc sử dụng những hệ thống AI mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_20',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'gefährden',
    wordType: StudyWordType.verb,
    grammarForm: 'gefährdet · hat gefährdet',
    phonetic: '/ɡəˈfɛːɐ̯dn̩/',
    meanings: ['Gây nguy hiểm cho', 'Đe dọa'],
    explanation:
        'Thuộc chuẩn B2. Tiền tố "ge-" liền gốc nên không thêm "ge-" lần hai (hat gefährdet).',
    examples: [
      StudyExampleSentence(
        sentence: 'Anhaltende Dürre gefährdet die Ernte in vielen Regionen.',
        translation: 'Hạn hán kéo dài đe dọa mùa màng tại nhiều khu vực.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_21',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'global',
    wordType: StudyWordType.adjective,
    phonetic: '/ɡloˈbaːl/',
    meanings: ['Mang tính toàn cầu'],
    explanation:
        'Thuộc chuẩn B2. Hay ghép trong "globale Erwärmung" (nóng lên toàn cầu), "globale Zusammenarbeit".',
    examples: [
      StudyExampleSentence(
        sentence: 'Globale Probleme erfordern internationale Lösungen.',
        translation: 'Những vấn đề toàn cầu đòi hỏi các giải pháp tầm quốc tế.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_22',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'ökologisch',
    wordType: StudyWordType.adjective,
    phonetic: '/økoˈloːɡɪʃ/',
    meanings: ['Thuộc về sinh thái', 'Thân thiện môi trường'],
    explanation:
        'Thuộc chuẩn B2. Cụm rất nổi tiếng: "der ökologische Fußabdruck" (dấu chân sinh thái).',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch bewussten Konsum verkleinert man seinen ökologischen Fußabdruck.',
        translation: 'Nhờ tiêu dùng có ý thức, ta thu nhỏ được dấu chân sinh thái của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_23',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'politisch',
    wordType: StudyWordType.adjective,
    phonetic: '/poˈliːtɪʃ/',
    meanings: ['Thuộc về chính trị / chính sách'],
    explanation:
        'Thuộc chuẩn B2. Tính từ của "die Politik".',
    examples: [
      StudyExampleSentence(
        sentence: 'Über dieses Thema wird derzeit intensiv politisch debattiert.',
        translation: 'Chủ đề này hiện đang được tranh luận sôi nổi trên nghị trường.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b2_env_24',
    topicId: 'b2_environment_global',
    cefrLevel: GermanCefrLevel.b2,
    word: 'langfristig',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈlaŋfʁɪstɪç/',
    meanings: ['Dài hạn', 'Lâu dài'],
    explanation:
        'Thuộc chuẩn B2. Bộ ba thời hạn chuẩn B2/C1: "kurzfristig" (ngắn hạn) · "mittelfristig" (trung hạn) · "langfristig" (dài hạn).',
    examples: [
      StudyExampleSentence(
        sentence: 'Konsequentes Lernen zahlt sich langfristig immer aus.',
        translation: 'Việc học kiên trì bền bỉ về lâu dài luôn đền đáp xứng đáng.',
      ),
    ],
  ),
];
