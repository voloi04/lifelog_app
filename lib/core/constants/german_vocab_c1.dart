import '../../models/study_model.dart';

/// Toàn bộ từ vựng tiếng Đức trình độ **C1 (Goethe-Zertifikat C1 / TestDaF / DSH — Cao cấp Học thuật)**
/// gồm 3 chủ đề học thuật & diễn đạt tinh tế (72 từ chọn lọc), đầy đủ `der/die/das`, chia động từ,
/// phiên âm IPA, giải thích chuẩn C1 & câu ví dụ học thuật sắc bén.
const List<GermanVocabWord> kGermanVocabC1 = <GermanVocabWord>[
  // ===========================================================================
  // C1 — NGÔN NGỮ HỌC THUẬT & LUẬN VĂN (c1_academic_discourse) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_c1_aca_01',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Hypothese',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hypothesen',
    phonetic: '/hypoˈteːzə/',
    meanings: ['Giả thuyết nghiên cứu'],
    explanation:
        'Thuộc chuẩn C1 / TestDaF. Cụm học thuật chuẩn: "eine Hypothese aufstellen / überprüfen / widerlegen" (đặt ra / kiểm chứng / bác bỏ giả thuyết).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die empirischen Daten bestätigen die ursprüngliche Hypothese.',
        translation: 'Dữ liệu thực nghiệm xác nhận giả thuyết ban đầu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_02',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'These',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Thesen',
    phonetic: '/ˈteːzə/',
    meanings: ['Luận đề', 'Luận điểm trung tâm'],
    explanation:
        'Thuộc chuẩn C1. Cụm chuẩn: "eine These vertreten / stützen" (bảo vệ / củng cố một luận điểm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Autor vertritt die These, dass lebenslanges Lernen unverzichtbar wird.',
        translation: 'Tác giả bảo vệ luận điểm rằng học tập suốt đời đang trở nên tất yếu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_03',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Erkenntnis',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Erkenntnisse',
    phonetic: '/ɛɐ̯ˈkɛntnɪs/',
    meanings: ['Nhận thức sâu sắc', 'Phát hiện tri thức mới'],
    explanation:
        'Thuộc chuẩn C1. Lưu ý ngoại lệ: dù đuôi "-nis", "die Erkenntnis" mang giống cái (die)! Cụm: "zur Erkenntnis gelangen" (đi đến nhận thức).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die neuen Erkenntnisse der Hirnforschung sind äußerst aufschlussreich.',
        translation: 'Những phát hiện mới của khoa học thần kinh hết sức sáng tỏ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_04',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Zusammenhang',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Zusammenhänge',
    phonetic: '/tsuˈzamənhaŋ/',
    meanings: ['Mối liên hệ', 'Ngữ cảnh / Bối cảnh'],
    explanation:
        'Thuộc chuẩn C1. Cụm viết bài C1 cực đắt giá: "in diesem Zusammenhang" (trong bối cảnh này), "ein enger Zusammenhang zwischen...".',
    examples: [
      StudyExampleSentence(
        sentence: 'Es besteht ein direkter Zusammenhang zwischen Schlafqualität und Gedächtnis.',
        translation: 'Tồn tại mối liên hệ trực tiếp giữa chất lượng giấc ngủ và trí nhớ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_05',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Wechselwirkung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wechselwirkungen',
    phonetic: '/ˈvɛksl̩ˌvɪʁkʊŋ/',
    meanings: ['Sự tương tác qua lại hai chiều'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ung" giống cái (die). Rất phổ biến trong bài đọc khoa học TestDaF/DSH và cả tờ hướng dẫn thuốc (tương tác thuốc).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sprache und Denken stehen in einer ständigen Wechselwirkung.',
        translation: 'Ngôn ngữ và tư duy luôn có sự tương tác qua lại không ngừng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_06',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Perspektive',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Perspektiven',
    phonetic: '/pɛʁspɛkˈtiːvə/',
    meanings: ['Góc nhìn / Quan điểm', 'Triển vọng tương lai'],
    explanation:
        'Thuộc chuẩn C1. Cụm chuẩn: "aus meiner Perspektive" (từ góc nhìn của tôi), "neue Perspektiven eröffnen" (mở ra triển vọng mới).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ein Thema aus verschiedenen Perspektiven zu betrachten schärft das Urteil.',
        translation: 'Nhìn nhận một vấn đề từ nhiều góc độ giúp mài sắc khả năng đánh giá.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_07',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Relevanz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ʁeleˈvants/',
    meanings: ['Tính xác đáng', 'Tầm quan trọng thực tiễn'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-anz" giống cái (die). Cụm: "von großer Relevanz sein" (có tầm quan trọng lớn).',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese Fragestellung ist von hoher gesellschaftlicher Relevanz.',
        translation: 'Câu hỏi nghiên cứu này mang tầm quan trọng xã hội rất cao.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_08',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Plausibilität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/plaʊ̯zibiliˈtɛːt/',
    meanings: ['Tính hợp lý / Có sức thuyết phục logic'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-tät" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Gutachter prüften die Plausibilität sämtlicher Berechnungen.',
        translation: 'Các nhà phản biện đã kiểm tra tính hợp lý của toàn bộ các phép tính.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_09',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Widerspruch',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Widersprüche',
    phonetic: '/ˈviːdɐʃpʁʊx/',
    meanings: ['Sự mâu thuẫn', 'Đơn kháng nghị pháp lý'],
    explanation:
        'Thuộc chuẩn C1. Cụm C1 kinh điển: "im Widerspruch stehen zu + Dativ" (mâu thuẫn với điều gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Seine Aussagen stehen im offenen Widerspruch zu den vorliegenden Fakten.',
        translation: 'Phát ngôn của ông ấy mâu thuẫn công khai với các sự kiện hiện có.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_10',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Schlussfolgerung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schlussfolgerungen',
    phonetic: '/ˈʃlʊsˌfɔlɡəʁʊŋ/',
    meanings: ['Kết luận rút ra', 'Hệ luận logic'],
    explanation:
        'Thuộc chuẩn C1. Cụm động từ cố định: "eine Schlussfolgerung ziehen" (rút ra kết luận).',
    examples: [
      StudyExampleSentence(
        sentence: 'Aus dieser Studie lassen sich weitreichende Schlussfolgerungen ziehen.',
        translation: 'Từ nghiên cứu này có thể rút ra những kết luận sâu rộng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_11',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Differenzierung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Differenzierungen',
    phonetic: '/dɪfəʁɛnˈtsiːʁʊŋ/',
    meanings: ['Sự phân tách tinh tế', 'Phân biệt rạch ròi các khía cạnh'],
    explanation:
        'Thuộc chuẩn C1. Văn phong học thuật Đức cực chuộng tư duy phân tích sắc nét ("eine differenzierte Betrachtung").',
    examples: [
      StudyExampleSentence(
        sentence: 'Eine klare Differenzierung zwischen Ursache und Wirkung ist unerlässlich.',
        translation: 'Việc phân biệt rạch ròi giữa nguyên nhân và kết quả là điều không thể thiếu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_12',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Kriterium',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kriterien',
    phonetic: '/kʁiˈteːʁiʊm/',
    meanings: ['Tiêu chí đánh giá'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ium" luôn giống trung (das), số nhiều "die Kriterien".',
    examples: [
      StudyExampleSentence(
        sentence: 'Welches Kriterium war bei Ihrer Entscheidung ausschlaggebend?',
        translation: 'Tiêu chí nào đóng vai trò quyết định trong lựa chọn của ông/bà?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_13',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Tendenz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Tendenzen',
    phonetic: '/tɛnˈdɛnts/',
    meanings: ['Xu hướng', 'Khuynh hướng biến động (biểu đồ)'],
    explanation:
        'Thuộc chuẩn C1. Cực hay dùng trong phần mô tả biểu đồ TestDaF ("Die Tendenz ist eindeutig steigend").',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Grafik zeigt eine klar steigende Tendenz bei erneuerbaren Energien.',
        translation: 'Biểu đồ cho thấy xu hướng tăng rõ rệt ở mảng năng lượng tái tạo.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_14',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Grundlage',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Grundlagen',
    phonetic: '/ˈɡʁʊntlaːɡə/',
    meanings: ['Nền tảng', 'Cơ sở lý luận'],
    explanation:
        'Thuộc chuẩn C1. Cụm: "auf der Grundlage + Genitiv" (trên cơ sở của...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Solide Grundkenntnisse bilden die Grundlage für jedes Fachstudium.',
        translation: 'Kiến thức cơ bản vững chắc tạo nên nền tảng cho mọi ngành học chuyên sâu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_15',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'hinterfragen',
    wordType: StudyWordType.verb,
    grammarForm: 'hinterfragt · hat hinterfragt',
    phonetic: '/hɪntɐˈfʁaːɡn̩/',
    meanings: ['Đặt câu hỏi phản biện', 'Chất vấn bản chất'],
    explanation:
        'Thuộc chuẩn C1. Tiền tố "hinter-" KHÔNG tách (hat hinterfragt). Động từ cốt lõi của tư duy phản biện C1.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wissenschaftler müssen auch etablierte Annahmen kritisch hinterfragen.',
        translation: 'Các nhà khoa học phải phản biện cả những giả định đã ăn sâu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_16',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'erörtern',
    wordType: StudyWordType.verb,
    grammarForm: 'erörtert · hat erörtert',
    phonetic: '/ɛɐ̯ˈʔœʁtɐn/',
    meanings: ['Bàn luận thấu đáo hai mặt (Pro & Contra)'],
    explanation:
        'Thuộc chuẩn C1. Chính là tên dạng bài luận kinh điển của Đức ("die Erörterung" — nghị luận cân nhắc ưu/nhược điểm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im folgenden Abschnitt werden die Vor- und Nachteile ausführlich erörtert.',
        translation: 'Trong phần tiếp theo, các ưu và nhược điểm sẽ được bàn luận kỹ lưỡng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_17',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'verdeutlichen',
    wordType: StudyWordType.verb,
    grammarForm: 'verdeutlicht · hat verdeutlicht',
    phonetic: '/fɛɐ̯ˈdɔɪ̯tlɪçn̩/',
    meanings: ['Làm sáng tỏ', 'Nhấn mạnh làm rõ'],
    explanation:
        'Thuộc chuẩn C1. Tiền tố "ver-" không tách. Cách diễn đạt C1 nâng cấp của "klar machen / zeigen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Dieses Beispiel verdeutlicht die Tragweite der neuen Regelung.',
        translation: 'Ví dụ này làm sáng tỏ tầm ảnh hưởng của quy định mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_18',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'widerlegen',
    wordType: StudyWordType.verb,
    grammarForm: 'widerlegt · hat widerlegt',
    phonetic: '/viːdɐˈleːɡn̩/',
    meanings: ['Bác bỏ bằng chứng cứ', 'Chứng minh là sai'],
    explanation:
        'Thuộc chuẩn C1. Tiền tố "wider-" KHÔNG tách. Trái nghĩa với "belegen / bestätigen" (chứng minh / xác nhận).',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch neue Messungen konnte die ältere Annahme eindeutig widerlegt werden.',
        translation: 'Nhờ các phép đo mới, giả định cũ đã bị bác bỏ hoàn toàn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_19',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'belegen',
    wordType: StudyWordType.verb,
    grammarForm: 'belegt · hat belegt',
    phonetic: '/bəˈleːɡn̩/',
    meanings: ['Chứng minh bằng dẫn chứng', 'Đăng ký học phần (ein Seminar belegen)'],
    explanation:
        'Thuộc chuẩn C1. Vừa là động từ học thuật (chứng minh luận cứ) vừa dùng ở đại học Đức để nói "đăng ký môn học".',
    examples: [
      StudyExampleSentence(
        sentence: 'Zahlreiche Studien belegen den positiven Effekt täglicher Bewegung.',
        translation: 'Vô số nghiên cứu chứng minh tác động tích cực của vận động hằng ngày.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_20',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'veranschaulichen',
    wordType: StudyWordType.verb,
    grammarForm: 'veranschaulicht · hat veranschaulicht',
    phonetic: '/fɛɐ̯ˈʔanʃaʊ̯lɪçn̩/',
    meanings: ['Minh họa trực quan cho dễ hình dung'],
    explanation:
        'Thuộc chuẩn C1. Rất hữu ích khi thuyết trình biểu đồ/sơ đồ ở bậc đại học.',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Diagramm veranschaulicht den Wandel der Arbeitswelt seit 1990.',
        translation: 'Biểu đồ minh họa trực quan sự chuyển dịch của thế giới việc làm từ năm 1990.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_21',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'differenzieren',
    wordType: StudyWordType.verb,
    grammarForm: 'differenziert · hat differenziert',
    phonetic: '/dɪfəʁɛnˈtsiːʁən/',
    meanings: ['Phân biệt rạch ròi', 'Phân loại chi tiết'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ieren" không thêm "ge-". Đi với "zwischen + Dativ".',
    examples: [
      StudyExampleSentence(
        sentence: 'Man muss genau zwischen bloßer Meinung und gesicherten Fakten differenzieren.',
        translation: 'Phải phân biệt rạch ròi giữa ý kiến cá nhân đơn thuần và sự thật đã kiểm chứng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_22',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'abwägen',
    wordType: StudyWordType.verb,
    grammarForm: 'wägt ab · hat abgewogen',
    phonetic: '/ˈapˌvɛːɡn̩/',
    meanings: ['Cân nhắc thiệt hơn cẩn trọng'],
    explanation:
        'Thuộc chuẩn C1. Động từ tách, cụm kinh điển: "Chancen und Risiken sorgfältig abwägen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Vor wichtigen Weichenstellungen sollte man alle Optionen in Ruhe abwägen.',
        translation: 'Trước những quyết định bước ngoặt, nên bình tĩnh cân nhắc mọi phương án.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_23',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'maßgeblich',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈmaːsɡeːplɪç/',
    meanings: ['Đóng vai trò quyết định', 'Then chốt / Chủ đạo'],
    explanation:
        'Thuộc chuẩn C1. Nâng tầm câu văn thay cho "sehr wichtig": "maßgeblich dazu beitragen, dass...".',
    examples: [
      StudyExampleSentence(
        sentence: 'Disziplin trägt maßgeblich zum langfristigen Lernerfolg bei.',
        translation: 'Kỷ luật góp phần mang tính quyết định vào thành công học tập lâu dài.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_aca_24',
    topicId: 'c1_academic_discourse',
    cefrLevel: GermanCefrLevel.c1,
    word: 'plausibel',
    wordType: StudyWordType.adjective,
    grammarForm: 'plausibler · am plausibelsten',
    phonetic: '/plaʊ̯ˈziːbl̩/',
    meanings: ['Hợp lý', 'Thuyết phục về mặt logic'],
    explanation:
        'Thuộc chuẩn C1. Rụng chữ "e" khi chia đuôi: "eine plausible Erklärung" (lời giải thích hợp lý).',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese Erklärung klingt ausgesprochen logisch und plausibel.',
        translation: 'Lời giải thích này nghe vô cùng logic và thuyết phục.',
      ),
    ],
  ),

  // ===========================================================================
  // C1 — DIỄN ĐẠT SẮC BÉN & LIÊN KẾT HỌC THUẬT (c1_connectors_precision) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_c1_con_01',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'dennoch',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈdɛnɔx/',
    meanings: ['Tuy nhiên', 'Dẫu vậy (văn phong trang trọng của trotzdem)'],
    explanation:
        'Thuộc chuẩn C1. Trạng từ liên kết đứng Vị trí 1 → động từ chia đứng ngay Vị trí 2 ("Es regnete stark; dennoch gingen wir wandern").',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Aufgabe war anspruchsvoll, dennoch haben wir sie pünktlich gelöst.',
        translation: 'Nhiệm vụ rất đòi hỏi cao, dẫu vậy chúng tôi vẫn giải quyết đúng hạn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_02',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'allerdings',
    wordType: StudyWordType.adverb,
    phonetic: '/alɐˈdɪŋs/',
    meanings: ['Tuy nhiên (nêu điểm giới hạn / ngoại lệ)', 'Quả thật vậy'],
    explanation:
        'Thuộc chuẩn C1. Nêu sắc thái hạn chế tinh tế, mềm mại hơn "aber".',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Plan klingt hervorragend, allerdings fehlen noch die finanziellen Mittel.',
        translation: 'Kế hoạch nghe rất xuất sắc, tuy nhiên vẫn còn thiếu nguồn tài chính.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_03',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'hingegen',
    wordType: StudyWordType.adverb,
    phonetic: '/hɪnˈɡeːɡn̩/',
    meanings: ['Ngược lại', 'Trái lại (so sánh đối lập 2 đối tượng)'],
    explanation:
        'Thuộc chuẩn C1. Từ nối cực ăn điểm khi mô tả biểu đồ TestDaF để so sánh 2 nhóm trái ngược nhau!',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Süden steigt die Zahl, im Norden hingegen bleibt sie konstant.',
        translation: 'Ở miền Nam con số tăng lên, trái lại ở miền Bắc vẫn giữ nguyên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_04',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'insofern',
    wordType: StudyWordType.adverb,
    phonetic: '/ɪnˈzoːfɛʁn/',
    meanings: ['Xét ở khía cạnh đó', 'Trong chừng mực đó'],
    explanation:
        'Thuộc chuẩn C1. Rất hay đi trong cặp "insofern ..., als ..." (ở mức độ mà...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Insofern stimme ich dem Vorschlag unter gewissen Bedingungen zu.',
        translation: 'Xét ở khía cạnh đó, tôi tán thành đề xuất với một vài điều kiện.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_05',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'folglich',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈfɔlklɪç/',
    meanings: ['Do đó', 'Hệ quả tất yếu là'],
    explanation:
        'Thuộc chuẩn C1. Phiên bản học thuật tinh gọn của "deshalb / deswegen". Đứng Vị trí 1 kéo động từ về Vị trí 2.',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Nachfrage steigt rasant, folglich müssen die Kapazitäten erweitert werden.',
        translation: 'Nhu cầu tăng vọt, do đó công suất cần phải được mở rộng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_06',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'demzufolge',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈdeːmtsuˌfɔlɡə/',
    meanings: ['Theo đó', 'Vì vậy mà (suy ra từ ý trước)'],
    explanation:
        'Thuộc chuẩn C1. Dùng để chốt ý kết luận logic mượt mà trong bài viết C1/DSH.',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Daten sind unvollständig; demzufolge ist Vorsicht geboten.',
        translation: 'Dữ liệu chưa đầy đủ; vì vậy cần hết sức thận trọng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_07',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'keineswegs',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈkaɪ̯nəsveːks/',
    meanings: ['Hoàn toàn không', 'Tuyệt đối không phải vậy'],
    explanation:
        'Thuộc chuẩn C1. Cách phủ định nhấn mạnh đầy uy lực và lịch lãm thay cho "gar nicht".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ein Fehler bedeutet keineswegs das Ende, sondern einen Lernmoment.',
        translation: 'Một sai lầm hoàn toàn không phải dấu chấm hết, mà là khoảnh khắc để học hỏi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_08',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'zweifellos',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈtsvaɪ̯fl̩loːs/',
    meanings: ['Không còn nghi ngờ gì nữa', 'Hiển nhiên là'],
    explanation:
        'Thuộc chuẩn C1. Ghép từ "der Zweifel" (sự nghi ngờ) + "-los" (không có).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mehrsprachigkeit bringt zweifellos enorme kognitive Vorteile mit sich.',
        translation: 'Biết nhiều ngôn ngữ hiển nhiên mang lại những lợi ích nhận thức to lớn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_09',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'gewissermaßen',
    wordType: StudyWordType.adverb,
    phonetic: '/ɡəˈvɪsɐmaːsn̩/',
    meanings: ['Ở một chừng mực nào đó', 'Có thể nói như là'],
    explanation:
        'Thuộc chuẩn C1. Trạng từ sắc thái tinh tế giúp diễn đạt ẩn dụ hoặc nhận định thận trọng.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ein gutes Wörterbuch ist gewissermaßen ein Kompass beim Lernen.',
        translation: 'Một cuốn từ điển tốt ở chừng mực nào đó giống như chiếc la bàn khi học.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_10',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'vorwiegend',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈfoːɐ̯viːɡn̩t/',
    meanings: ['Chủ yếu', 'Phần lớn là'],
    explanation:
        'Thuộc chuẩn C1. Từ đồng nghĩa học thuật của "hauptsächlich / meistens".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Umfrage richtete sich vorwiegend an junge Berufstätige.',
        translation: 'Cuộc khảo sát hướng chủ yếu đến những người trẻ đang đi làm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_11',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'ausdrücklich',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈaʊ̯sdʁʏklɪç/',
    meanings: ['Rõ ràng minh bạch', 'Nhấn mạnh đặc biệt'],
    explanation:
        'Thuộc chuẩn C1. Rất hay gặp trong văn bản chính thức: "ausdrücklich betonen / darauf hinweisen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich möchte ausdrücklich betonen, wie wertvoll Ihre Mitarbeit war.',
        translation: 'Tôi muốn nhấn mạnh đặc biệt rằng sự đóng góp của ông/bà quý giá đến nhường nào.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_12',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'grundsätzlich',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈɡʁʊntˌzɛtslɪç/',
    meanings: ['Về nguyên tắc', 'Căn bản mà nói'],
    explanation:
        'Thuộc chuẩn C1. Trong giao tiếp Đức: "Grundsätzlich ja, aber..." (Về nguyên tắc thì đồng ý, nhưng...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Grundsätzlich halte ich diesen Ansatz für sehr sinnvoll.',
        translation: 'Về mặt nguyên tắc, tôi cho rằng hướng tiếp cận này rất hợp lý.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_13',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'unumgänglich',
    wordType: StudyWordType.adjective,
    phonetic: '/ʊnʔʊmˈɡɛŋlɪç/',
    meanings: ['Không thể tránh khỏi', 'Bắt buộc phải có'],
    explanation:
        'Thuộc chuẩn C1. Sắc thái mạnh mẽ, trang trọng hơn "notwendig".',
    examples: [
      StudyExampleSentence(
        sentence: 'Angesichts des Wandels sind tiefgreifende Reformen unumgänglich.',
        translation: 'Trước bối cảnh biến đổi, các cải cách sâu rộng là điều không thể tránh khỏi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_14',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'ambivalent',
    wordType: StudyWordType.adjective,
    phonetic: '/ambivaˈlɛnt/',
    meanings: ['Hai mặt trái chiều', 'Mâu thuẫn nửa mừng nửa lo'],
    explanation:
        'Thuộc chuẩn C1. Tính từ vàng khi bình luận chủ đề công nghệ, AI hoặc toàn cầu hóa!',
    examples: [
      StudyExampleSentence(
        sentence: 'Viele Nutzer haben ein ambivalentes Verhältnis zu sozialen Medien.',
        translation: 'Nhiều người dùng có thái độ hai mặt trái chiều đối với mạng xã hội.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_15',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'fragwürdig',
    wordType: StudyWordType.adjective,
    grammarForm: 'fragwürdiger · am fragwürdigsten',
    phonetic: '/ˈfʁaːkvʏʁdɪç/',
    meanings: ['Đáng ngờ', 'Gây tranh cãi về đạo đức/tính xác thực'],
    explanation:
        'Thuộc chuẩn C1. Sắc thái phê phán tinh tế trong báo chí và bài luận.',
    examples: [
      StudyExampleSentence(
        sentence: 'Solche Werbemethoden erscheinen aus ethischer Sicht äußerst fragwürdig.',
        translation: 'Những phương thức quảng cáo như vậy xét về đạo đức thật sự rất đáng ngờ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_16',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'bemerkenswert',
    wordType: StudyWordType.adjective,
    grammarForm: 'bemerkenswerter · am bemerkenswertesten',
    phonetic: '/bəˈmɛʁkn̩sveːɐ̯t/',
    meanings: ['Đáng chú ý', 'Ấn tượng xuất sắc'],
    explanation:
        'Thuộc chuẩn C1. Cách khen thanh lịch, chuẩn học thuật thay cho "toll / super".',
    examples: [
      StudyExampleSentence(
        sentence: 'Es ist bemerkenswert, wie schnell sich Kinder neue Laute aneignen.',
        translation: 'Thật đáng kinh ngạc khi trẻ nhỏ tiếp thu âm vị mới nhanh đến vậy.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_17',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'ausschlaggebend',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈaʊ̯sʃlaːkˌɡeːbn̩t/',
    meanings: ['Mang tính quyết định', 'Yếu tố then chốt định đoạt'],
    explanation:
        'Thuộc chuẩn C1. Đi cùng giới từ "für + Akkusativ".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ausschlaggebend für den Erfolg war die konsequente Vorbereitung.',
        translation: 'Yếu tố quyết định thành công chính là sự chuẩn bị kiên định.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_18',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'richtungsweisend',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈʁɪçtʊŋsˌvaɪ̯zn̩t/',
    meanings: ['Mang tính định hướng mở đường', 'Đột phá tiên phong'],
    explanation:
        'Thuộc chuẩn C1. Dùng cho quyết định lịch sử, công trình khoa học hoặc đạo luật mở đường.',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Urteil des Gerichts gilt als richtungsweisend für den Datenschutz.',
        translation: 'Phán quyết của tòa án được xem là bước ngoặt định hướng cho bảo vệ dữ liệu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_19',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'voraussetzen',
    wordType: StudyWordType.verb,
    grammarForm: 'setzt voraus · hat vorausgesetzt',
    phonetic: '/foˈʁaʊ̯sˌzɛtsn̩/',
    meanings: ['Đòi hỏi điều kiện tiên quyết', 'Giả định trước'],
    explanation:
        'Thuộc chuẩn C1. Động từ tách của danh từ "die Voraussetzung".',
    examples: [
      StudyExampleSentence(
        sentence: 'Gute Führung setzt gegenseitiges Vertrauen und klare Kommunikation voraus.',
        translation: 'Lãnh đạo tốt đòi hỏi sự tin tưởng lẫn nhau và giao tiếp minh bạch.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_20',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'gewährleisten',
    wordType: StudyWordType.verb,
    grammarForm: 'gewährleistet · hat gewährleistet',
    phonetic: '/ɡəˈvɛːɐ̯ˌlaɪ̯stn̩/',
    meanings: ['Đảm bảo chắc chắn', 'Bảo chứng duy trì'],
    explanation:
        'Thuộc chuẩn C1. Không tách (hat gewährleistet). Từ chuẩn hành chính & khoa học thay cho "garantieren".',
    examples: [
      StudyExampleSentence(
        sentence: 'Strenge Kontrollen sollen dauerhaft höchste Sicherheit gewährleisten.',
        translation: 'Các đợt kiểm soát nghiêm ngặt nhằm đảm bảo lâu dài mức an toàn cao nhất.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_21',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'beeinträchtigen',
    wordType: StudyWordType.verb,
    grammarForm: 'beeinträchtigt · hat beeinträchtigt',
    phonetic: '/bəˈʔaɪ̯ntʁɛçtɪɡn̩/',
    meanings: ['Làm suy giảm / Gây ảnh hưởng tiêu cực tới'],
    explanation:
        'Thuộc chuẩn C1. Tiền tố "be-" không tách. Cách nói học thuật sắc nét thay cho "schlecht beeinflussen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Dauerhafter Lärm kann die Gesundheit erheblich beeinträchtigen.',
        translation: 'Tiếng ồn kéo dài có thể làm suy giảm nghiêm trọng sức khỏe.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_22',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'hervorheben',
    wordType: StudyWordType.verb,
    grammarForm: 'hebt hervor · hat hervorgehoben',
    phonetic: '/hɛɐ̯ˈfoːɐ̯ˌheːbn̩/',
    meanings: ['Nêu bật', 'Nhấn mạnh làm nổi bật'],
    explanation:
        'Thuộc chuẩn C1. Động từ tách, Perfekt bất quy tắc "hat hervorgehoben".',
    examples: [
      StudyExampleSentence(
        sentence: 'Besonders hervorzuheben ist das große Engagement aller Beteiligten.',
        translation: 'Điều đặc biệt cần nêu bật là tinh thần tận tâm to lớn của mọi người tham gia.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_23',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'relativieren',
    wordType: StudyWordType.verb,
    grammarForm: 'relativiert · hat relativiert',
    phonetic: '/ʁelatiˈviːʁən/',
    meanings: ['Đặt lại trong tương quan / Giảm nhẹ mức độ tuyệt đối'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ieren" không thêm "ge-". Rất hay gặp trong tranh luận trí tuệ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Mit etwas Abstand relativieren sich viele alltägliche Sorgen.',
        translation: 'Khi lùi lại nhìn từ xa, nhiều nỗi lo thường nhật trở nên nhẹ nhàng hơn nhiều.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_con_24',
    topicId: 'c1_connectors_precision',
    cefrLevel: GermanCefrLevel.c1,
    word: 'einräumen',
    wordType: StudyWordType.verb,
    grammarForm: 'räumt ein · hat eingeräumt',
    phonetic: '/ˈaɪ̯nˌʁɔɪ̯mən/',
    meanings: ['Thừa nhận (một điểm đối lập/sai sót)', 'Xếp đồ vào tủ'],
    explanation:
        'Thuộc chuẩn C1. Nghĩa C1 cực lịch sự khi nhượng bộ lập luận: "Man muss jedoch einräumen, dass..." (Tuy nhiên phải thừa nhận rằng...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Obwohl ich die Idee unterstütze, muss ich gewisse Risiken einräumen.',
        translation: 'Dù ủng hộ ý tưởng này, tôi vẫn phải thừa nhận tồn tại những rủi ro nhất định.',
      ),
    ],
  ),

  // ===========================================================================
  // C1 — VĂN HÓA, TRIẾT HỌC & LUẬT PHÁP (c1_culture_philosophy) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_c1_cul_01',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Ästhetik',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɛsˈteːtɪk/',
    meanings: ['Mỹ học', 'Tính thẩm mỹ'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ik" giống cái (die). Dùng cho nghệ thuật, kiến trúc và thiết kế sản phẩm.',
    examples: [
      StudyExampleSentence(
        sentence: 'Gutes Design verbindet Funktionalität mit zeitloser Ästhetik.',
        translation: 'Thiết kế tốt kết hợp tính ứng dụng với vẻ đẹp thẩm mỹ vượt thời gian.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_02',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Identität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Identitäten',
    phonetic: '/idɛntiˈtɛːt/',
    meanings: ['Bản sắc', 'Danh tính cá nhân / văn hóa'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-tät" luôn giống cái (die). Phổ biến: "kulturelle Identität".',
    examples: [
      StudyExampleSentence(
        sentence: 'Sprache und Erinnerungen bilden zentrale Säulen unserer Identität.',
        translation: 'Ngôn ngữ và ký ức tạo nên những trụ cột cốt lõi cho bản sắc của chúng ta.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_03',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Autonomie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/aʊ̯tonoˈmiː/',
    meanings: ['Quyền tự chủ', 'Sự tự quyết độc lập'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ie" giống cái (die). Rất phổ biến trong triết học Kant và tâm lý học hiện đại.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ein hohes Maß an Autonomie steigert die Zufriedenheit im Beruf.',
        translation: 'Mức độ tự chủ cao giúp gia tăng sự hài lòng trong công việc.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_04',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Würde',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈvʏʁdə/',
    meanings: ['Nhân phẩm', 'Phẩm giá con người'],
    explanation:
        'Thuộc chuẩn C1. Viết hoa là danh từ giống cái (die) — câu mở đầu Điều 1 Hiến pháp Đức nổi tiếng: "Die Würde des Menschen ist unantastbar."',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Würde des Menschen ist unantastbar.',
        translation: 'Nhân phẩm của con người là bất khả xâm phạm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_05',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Ethik',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈeːtɪk/',
    meanings: ['Đạo đức học', 'Chuẩn mực đạo đức nghề nghiệp'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ik" giống cái (die). Rất nóng trong chủ đề "KI-Ethik" (đạo đức AI) và "Medizinethik".',
    examples: [
      StudyExampleSentence(
        sentence: 'Fortschritt ohne Ethik birgt erhebliche gesellschaftliche Gefahren.',
        translation: 'Tiến bộ thiếu đi đạo đức tiềm ẩn những hiểm họa xã hội to lớn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_06',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Dilemma',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Dilemmas / Dilemmata',
    phonetic: '/diˈlɛma/',
    meanings: ['Thế tiến thoái lưỡng nan', 'Tình huống khó xử hai chiều'],
    explanation:
        'Thuộc chuẩn C1. Danh từ gốc Hy Lạp mang giống trung (das). Cụm: "in einem ethischen Dilemma stecken".',
    examples: [
      StudyExampleSentence(
        sentence: 'Zwischen Datenschutz und Komfort entsteht oft ein klassisches Dilemma.',
        translation: 'Giữa bảo mật dữ liệu và sự tiện lợi thường nảy sinh thế lưỡng nan kinh điển.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_07',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Wertewandel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈveːɐ̯təˌvandl̩/',
    meanings: ['Sự chuyển dịch hệ giá trị xã hội'],
    explanation:
        'Thuộc chuẩn C1. Ghép với "der Wandel" → giống đực (der). Chủ đề xã hội học rất hay xuất hiện trong đề thi C1.',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Wertewandel zeigt sich deutlich in neuen Arbeitsmodellen.',
        translation: 'Sự chuyển dịch hệ giá trị thể hiện rõ rệt qua các mô hình làm việc mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_08',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Souveränität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/zuveʁɛniˈtɛːt/',
    meanings: ['Chủ quyền quốc gia', 'Phong thái tự tin làm chủ tình huống'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-tät" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie beantwortete selbst kritische Rückfragen mit beeindruckender Souveränität.',
        translation: 'Cô ấy trả lời cả những câu chất vấn gay gắt bằng phong thái đầy bản lĩnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_09',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Verfassung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Verfassungen',
    phonetic: '/fɛɐ̯ˈfasʊŋ/',
    meanings: ['Hiến pháp', 'Trạng thái tinh thần / thể chất'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ung" giống cái (die). Hiến pháp nước Đức gọi là "das Grundgesetz".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Verfassung schützt die Grundrechte jedes einzelnen Bürgers.',
        translation: 'Hiến pháp bảo vệ các quyền cơ bản của từng người dân.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_10',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Rechtsprechung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈʁɛçtˌʃpʁɛçʊŋ/',
    meanings: ['Hoạt động xét xử tư pháp / Án lệ'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ung" giống cái (die). Một trong ba nhánh quyền lực của nhà nước pháp quyền Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Eine unabhängige Rechtsprechung ist das Herzstück des Rechtsstaates.',
        translation: 'Nền tư pháp độc lập là trái tim của nhà nước pháp quyền.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_11',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Zeitgeist',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈtsaɪ̯tɡaɪ̯st/',
    meanings: ['Tinh thần thời đại'],
    explanation:
        'Thuộc chuẩn C1. Từ tiếng Đức nổi tiếng được mượn sang hầu hết các ngôn ngữ thế giới! Mang giống đực (der Geist).',
    examples: [
      StudyExampleSentence(
        sentence: 'Architektur und Literatur spiegeln immer auch den Zeitgeist wider.',
        translation: 'Kiến trúc và văn học luôn phản chiếu tinh thần của thời đại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_12',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Utopie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Utopien',
    phonetic: '/utoˈpiː/',
    meanings: ['Xã hội lý tưởng / Lý tưởng không tưởng'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ie" giống cái (die). Trái nghĩa là "die Dystopie" (phản địa đàng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Was gestern als Utopie galt, ist heute teilweise schon Wirklichkeit.',
        translation: 'Điều hôm qua tưởng chừng không tưởng, hôm nay phần nào đã thành hiện thực.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_13',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Ambiguität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ambiguitäten',
    phonetic: '/ambiɡuiˈtɛːt/',
    meanings: ['Tính đa nghĩa / Sự mơ hồ không trắng-đen rạch ròi'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-tät" giống cái (die). Cụm nổi tiếng: "Ambiguitätstoleranz" (khả năng chấp nhận sự bất định).',
    examples: [
      StudyExampleSentence(
        sentence: 'In einer komplexen Welt gewinnt der Umgang mit Ambiguität an Bedeutung.',
        translation: 'Trong một thế giới phức tạp, khả năng đối mặt với sự bất định ngày càng quan trọng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_14',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'Resilienz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ʁeziˈli̯ɛnts/',
    meanings: ['Khả năng phục hồi tinh thần / Sức bền vượt nghịch cảnh'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-enz" luôn giống cái (die). Từ khóa hiện đại cực phổ biến trong tâm lý học Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Tägliche Reflexion und soziale Bindungen stärken die persönliche Resilienz.',
        translation: 'Sự chiêm nghiệm mỗi ngày và kết nối cộng đồng củng cố sức bền tinh thần cá nhân.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_15',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'verankern',
    wordType: StudyWordType.verb,
    grammarForm: 'verankert · hat verankert',
    phonetic: '/fɛɐ̯ˈʔaŋkɐn/',
    meanings: ['Ghi nhận vững chắc (trong luật, trong văn hóa, trong ký ức)'],
    explanation:
        'Thuộc chuẩn C1. Nghĩa bóng từ "der Anker" (mỏ neo): "gesetzlich verankern" (luật hóa vững chắc).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Recht auf Bildung ist weltweit in wichtigen Abkommen verankert.',
        translation: 'Quyền được giáo dục được ghi nhận vững chắc trong các công ước toàn cầu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_16',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'legitimieren',
    wordType: StudyWordType.verb,
    grammarForm: 'legitimiert · hat legitimiert',
    phonetic: '/leɡitiˈmiːʁən/',
    meanings: ['Hợp thức hóa', 'Chứng minh tính chính danh'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ieren" không thêm "ge-".',
    examples: [
      StudyExampleSentence(
        sentence: 'Freie Wahlen legitimieren das politische Handeln der Regierung.',
        translation: 'Bầu cử tự do tạo nên tính chính danh cho hành động của chính phủ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_17',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'etablieren',
    wordType: StudyWordType.verb,
    grammarForm: 'etabliert · hat etabliert',
    phonetic: '/etaˈbliːʁən/',
    meanings: ['Thiết lập vững chắc', 'Khẳng định chỗ đứng (sich etablieren)'],
    explanation:
        'Thuộc chuẩn C1. Dùng rất hay ở dạng phản thân: "sich am Markt etablieren" (khẳng định vị thế trên thị trường).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das neue Lernformat hat sich binnen kurzer Zeit erfolgreich etabliert.',
        translation: 'Mô hình học tập mới đã nhanh chóng khẳng định được chỗ đứng vững chắc.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_18',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'hinterlassen',
    wordType: StudyWordType.verb,
    grammarForm: 'hinterlässt · hat hinterlassen',
    phonetic: '/hɪntɐˈlasn̩/',
    meanings: ['Để lại (dấu ấn, di sản, lời nhắn)'],
    explanation:
        'Thuộc chuẩn C1. Không tách (hat hinterlassen). Cụm đẹp: "einen bleibenden Eindruck hinterlassen" (để lại ấn tượng sâu đậm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Reise durch Bayern hat bei uns unvergessliche Eindrücke hinterlassen.',
        translation: 'Chuyến đi qua bang Bayern đã để lại trong chúng tôi những ấn tượng khó phai.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_19',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'verkörpern',
    wordType: StudyWordType.verb,
    grammarForm: 'verkörpert · hat verkörpert',
    phonetic: '/fɛɐ̯ˈkœʁpɐn/',
    meanings: ['Hiện thân cho', 'Biểu trưng sống động cho'],
    explanation:
        'Thuộc chuẩn C1. Tiền tố "ver-" không tách.',
    examples: [
      StudyExampleSentence(
        sentence: 'Dieses Bauwerk verkörpert den Übergang von Tradition zur Moderne.',
        translation: 'Công trình kiến trúc này là hiện thân cho sự giao thoa giữa truyền thống và hiện đại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_20',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'transformieren',
    wordType: StudyWordType.verb,
    grammarForm: 'transformiert · hat transformiert',
    phonetic: '/tʁansfɔʁˈmiːʁən/',
    meanings: ['Chuyển đổi sâu rộng', 'Biến đổi căn bản'],
    explanation:
        'Thuộc chuẩn C1. Đuôi "-ieren" không thêm "ge-". Danh từ: "die Transformation" (sự chuyển đổi).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Energiewende transformiert ganze Industriezweige grundlegend.',
        translation: 'Quá trình chuyển dịch năng lượng đang biến đổi căn bản nhiều ngành công nghiệp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_21',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'ethisch',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈeːtɪʃ/',
    meanings: ['Thuộc về đạo đức / Chuẩn mực lương tâm'],
    explanation:
        'Thuộc chuẩn C1. Tính từ của "die Ethik".',
    examples: [
      StudyExampleSentence(
        sentence: 'Jede technologische Neuerung wirft auch ethische Fragen auf.',
        translation: 'Mọi đổi mới công nghệ đều đặt ra những câu hỏi về đạo đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_22',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'souverän',
    wordType: StudyWordType.adjective,
    grammarForm: 'souveräner · am souveränsten',
    phonetic: '/zuveˈʁɛːn/',
    meanings: ['Tự tin làm chủ', 'Vững vàng bản lĩnh'],
    explanation:
        'Thuộc chuẩn C1. Rất được khen trong đánh giá kỹ năng nói C1: "Sie beherrscht die Sprache souverän".',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach intensiver Übung meisterte er das Prüfungsgespräch souverän.',
        translation: 'Sau thời gian luyện tập chăm chỉ, anh ấy làm chủ buổi thi nói đầy bản lĩnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_23',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'tiefgründig',
    wordType: StudyWordType.adjective,
    grammarForm: 'tiefgründiger · am tiefgründigsten',
    phonetic: '/ˈtiːfɡʁʏndɪç/',
    meanings: ['Sâu sắc', 'Giàu chiều sâu tư tưởng'],
    explanation:
        'Thuộc chuẩn C1. Dùng để khen cuốn sách, cuộc trò chuyện hoặc tác phẩm nghệ thuật sâu sắc.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich schätze tiefgründige Gespräche viel mehr als oberflächlichen Smalltalk.',
        translation: 'Tôi trân trọng những cuộc trò chuyện sâu sắc hơn nhiều so với xã giao bề mặt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c1_cul_24',
    topicId: 'c1_culture_philosophy',
    cefrLevel: GermanCefrLevel.c1,
    word: 'zeitlos',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈtsaɪ̯tloːs/',
    meanings: ['Vượt thời gian', 'Không bao giờ lỗi mốt'],
    explanation:
        'Thuộc chuẩn C1. Ghép từ "die Zeit" + "-los".',
    examples: [
      StudyExampleSentence(
        sentence: 'Goethes Werke enthalten zeitlose Einsichten über das menschliche Leben.',
        translation: 'Các tác phẩm của Goethe chứa đựng những chiêm nghiệm vượt thời gian về kiếp nhân sinh.',
      ),
    ],
  ),
];
